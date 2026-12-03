import 'package:flutter/material.dart';

import '../services/financial_security_service.dart';

class FinancialSecurityProvider extends ChangeNotifier {
  final FinancialSecurityService _service = FinancialSecurityService();

  int? _usuarioId;

  bool _carregando = false;
  bool _protecaoAtiva = false;
  bool _desbloqueado = false;

  int _tentativasIncorretas = 0;

  DateTime? _bloqueadoAte;

  // ============================================================
  // GETTERS
  // ============================================================

  int? get usuarioId {
    return _usuarioId;
  }

  bool get carregando {
    return _carregando;
  }

  bool get protecaoAtiva {
    return _protecaoAtiva;
  }

  bool get desbloqueado {
    if (!_protecaoAtiva) {
      return true;
    }

    return _desbloqueado;
  }

  bool get precisaDesbloquear {
    return _usuarioId != null && _protecaoAtiva && !_desbloqueado;
  }

  int get tentativasIncorretas {
    return _tentativasIncorretas;
  }

  bool get temporariamenteBloqueado {
    final bloqueadoAte = _bloqueadoAte;

    if (bloqueadoAte == null) {
      return false;
    }

    return DateTime.now().isBefore(bloqueadoAte);
  }

  int get segundosRestantes {
    final bloqueadoAte = _bloqueadoAte;

    if (bloqueadoAte == null) {
      return 0;
    }

    final diferenca = bloqueadoAte.difference(DateTime.now());

    if (diferenca.isNegative) {
      return 0;
    }

    return diferenca.inSeconds + 1;
  }

  // ============================================================
  // DEFINIR USUÁRIO
  // ============================================================

  Future<void> definirUsuario(int? usuarioId) async {
    /*
     * Se o usuário continua sendo o mesmo,
     * não recarregamos a proteção.
     *
     * Isso evita bloquear as Finanças durante
     * rebuilds normais do aplicativo.
     */
    if (_usuarioId == usuarioId) {
      return;
    }

    /*
     * Define a nova conta atualmente ativa.
     */
    _usuarioId = usuarioId;

    /*
     * Toda troca de usuário encerra imediatamente
     * a autorização financeira da conta anterior.
     */
    _protecaoAtiva = false;
    _desbloqueado = false;
    _tentativasIncorretas = 0;
    _bloqueadoAte = null;

    /*
     * usuarioId == null significa que nenhuma conta
     * está autenticada.
     */
    if (usuarioId == null) {
      _carregando = false;

      notifyListeners();

      return;
    }

    _carregando = true;

    notifyListeners();

    try {
      /*
       * Consulta somente a configuração pertencente
       * ao usuário atual.
       */
      final ativa = await _service.protecaoAtiva(usuarioId);

      final possuiPin = await _service.possuiPinConfigurado(usuarioId);

      /*
       * Consideramos a proteção válida somente
       * quando:
       *
       * 1. ela está marcada como ativa;
       * 2. existe um PIN configurado para essa conta.
       */
      _protecaoAtiva = ativa && possuiPin;

      /*
       * Uma nova sessão sempre começa bloqueada
       * quando a conta possui proteção financeira.
       */
      _desbloqueado = false;
    } finally {
      _carregando = false;

      notifyListeners();
    }
  }

  // ============================================================
  // ATIVAR PROTEÇÃO
  // ============================================================

  Future<void> ativar(String pin) async {
    final id = _exigirUsuario();

    /*
     * O serviço grava o PIN utilizando chaves
     * específicas para esse usuarioId.
     */
    await _service.ativarProtecao(id, pin);

    _protecaoAtiva = true;

    /*
     * A proteção entra em vigor imediatamente.
     *
     * Portanto, após criar o PIN, valores financeiros
     * já ficam escondidos até a validação do PIN.
     */
    _desbloqueado = false;

    _tentativasIncorretas = 0;
    _bloqueadoAte = null;

    notifyListeners();
  }

  // ============================================================
  // VALIDAR PIN
  // ============================================================

  Future<bool> validarPin(String pin) async {
    /*
     * Se a proteção não estiver ativa para esta conta,
     * o acesso financeiro é permitido normalmente.
     */
    if (!_protecaoAtiva) {
      return true;
    }

    final id = _usuarioId;

    if (id == null) {
      return false;
    }

    /*
     * Durante o bloqueio temporário não fazemos
     * novas verificações do PIN.
     */
    if (temporariamenteBloqueado) {
      return false;
    }

    final valido = await _service.validarPin(id, pin);

    if (valido) {
      _desbloqueado = true;

      _tentativasIncorretas = 0;
      _bloqueadoAte = null;

      notifyListeners();

      return true;
    }

    /*
     * PIN incorreto.
     */
    _tentativasIncorretas++;

    /*
     * Após cinco tentativas incorretas consecutivas,
     * impedimos novas tentativas durante 30 segundos.
     */
    if (_tentativasIncorretas >= 5) {
      _bloqueadoAte = DateTime.now().add(const Duration(seconds: 30));

      _tentativasIncorretas = 0;
    }

    notifyListeners();

    return false;
  }

  // ============================================================
  // BLOQUEAR
  // ============================================================

  void bloquear() {
    /*
     * Não há nada para bloquear se esta conta
     * não utiliza proteção financeira.
     */
    if (!_protecaoAtiva) {
      return;
    }

    /*
     * Se já estiver bloqueada, não precisamos
     * disparar outro rebuild.
     */
    if (!_desbloqueado) {
      return;
    }

    _desbloqueado = false;

    notifyListeners();
  }

  // ============================================================
  // DESATIVAR PROTEÇÃO
  // ============================================================

  Future<bool> desativar(String pin) async {
    final id = _usuarioId;

    if (id == null) {
      return false;
    }

    /*
     * Se a proteção já estiver desativada,
     * consideramos a operação concluída.
     */
    if (!_protecaoAtiva) {
      return true;
    }

    /*
     * Para desativar a proteção é obrigatório
     * confirmar o PIN da conta atual.
     */
    final valido = await _service.validarPin(id, pin);

    if (!valido) {
      return false;
    }

    /*
     * Remove somente credenciais financeiras
     * pertencentes a esta conta.
     */
    await _service.desativarProtecao(id);

    _protecaoAtiva = false;
    _desbloqueado = false;

    _tentativasIncorretas = 0;
    _bloqueadoAte = null;

    notifyListeners();

    return true;
  }

  // ============================================================
  // UTILIDADES
  // ============================================================

  int _exigirUsuario() {
    final id = _usuarioId;

    if (id == null) {
      throw const FinancialSecurityException(
        'Nenhum usuário está autenticado.',
      );
    }

    return id;
  }
}
