import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FinancialSecurityService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // ============================================================
  // CHAVES POR USUÁRIO
  // ============================================================

  String _chaveProtecao(int usuarioId) {
    return 'usuario_${usuarioId}_financas_protecao_ativa';
  }

  String _chavePinHash(int usuarioId) {
    return 'usuario_${usuarioId}_financas_pin_hash';
  }

  String _chavePinSalt(int usuarioId) {
    return 'usuario_${usuarioId}_financas_pin_salt';
  }

  // ============================================================
  // ESTADO DA PROTEÇÃO
  // ============================================================

  Future<bool> protecaoAtiva(int usuarioId) async {
    final valor = await _storage.read(key: _chaveProtecao(usuarioId));

    return valor == 'true';
  }

  Future<bool> possuiPinConfigurado(int usuarioId) async {
    final hash = await _storage.read(key: _chavePinHash(usuarioId));

    final salt = await _storage.read(key: _chavePinSalt(usuarioId));

    return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  // ============================================================
  // ATIVAR
  // ============================================================

  Future<void> ativarProtecao(int usuarioId, String pin) async {
    _validarFormatoPin(pin);

    final salt = _gerarSalt();

    final hash = _gerarHash(pin, salt);

    await _storage.write(key: _chavePinSalt(usuarioId), value: salt);

    await _storage.write(key: _chavePinHash(usuarioId), value: hash);

    await _storage.write(key: _chaveProtecao(usuarioId), value: 'true');
  }

  // ============================================================
  // VALIDAR PIN
  // ============================================================

  Future<bool> validarPin(int usuarioId, String pin) async {
    if (!_formatoPinValido(pin)) {
      return false;
    }

    final hashSalvo = await _storage.read(key: _chavePinHash(usuarioId));

    final salt = await _storage.read(key: _chavePinSalt(usuarioId));

    if (hashSalvo == null || salt == null) {
      return false;
    }

    final hashDigitado = _gerarHash(pin, salt);

    return _comparacaoConstante(hashSalvo, hashDigitado);
  }

  // ============================================================
  // DESATIVAR
  // ============================================================

  Future<void> desativarProtecao(int usuarioId) async {
    await _storage.delete(key: _chaveProtecao(usuarioId));

    await _storage.delete(key: _chavePinHash(usuarioId));

    await _storage.delete(key: _chavePinSalt(usuarioId));
  }

  // ============================================================
  // PIN
  // ============================================================

  bool _formatoPinValido(String pin) {
    return RegExp(r'^\d{4,6}$').hasMatch(pin);
  }

  void _validarFormatoPin(String pin) {
    if (!_formatoPinValido(pin)) {
      throw const FinancialSecurityException(
        'O PIN deve ter entre 4 e 6 números.',
      );
    }
  }

  String _gerarSalt() {
    final random = Random.secure();

    final bytes = List<int>.generate(32, (_) {
      return random.nextInt(256);
    });

    return base64UrlEncode(bytes);
  }

  String _gerarHash(String pin, String salt) {
    final conteudo = utf8.encode('$salt:$pin');

    return sha256.convert(conteudo).toString();
  }

  bool _comparacaoConstante(String primeiro, String segundo) {
    if (primeiro.length != segundo.length) {
      return false;
    }

    var diferenca = 0;

    for (var i = 0; i < primeiro.length; i++) {
      diferenca |= primeiro.codeUnitAt(i) ^ segundo.codeUnitAt(i);
    }

    return diferenca == 0;
  }
}

class FinancialSecurityException implements Exception {
  final String mensagem;

  const FinancialSecurityException(this.mensagem);

  @override
  String toString() {
    return mensagem;
  }
}
