import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/clima.dart';

class ClimaCacheService {
  static const String _prefixo = 'clima_cache';

  Future<void> salvar(Clima clima) async {
    final preferences = await SharedPreferences.getInstance();

    final chave = _chave(clima.cidade, clima.estado);

    await preferences.setString(chave, jsonEncode(clima.toJson()));
  }

  Future<Clima?> carregar({
    required String cidade,
    required String estado,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    final chave = _chave(cidade, estado);

    final conteudo = preferences.getString(chave);

    if (conteudo == null || conteudo.isEmpty) {
      return null;
    }

    try {
      final json = jsonDecode(conteudo);

      if (json is! Map) {
        return null;
      }

      return Clima.fromJson(Map<String, dynamic>.from(json));
    } catch (_) {
      /*
       * Cache é descartável.
       * Dados corrompidos não devem impedir
       * o Safra+ de abrir.
       */
      await preferences.remove(chave);

      return null;
    }
  }

  Future<void> remover({required String cidade, required String estado}) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_chave(cidade, estado));
  }

  String _chave(String cidade, String estado) {
    final local = '${cidade.trim()}_${estado.trim()}'.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '_',
    );

    return '${_prefixo}_$local';
  }
}
