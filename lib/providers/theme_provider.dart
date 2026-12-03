import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PreferenciaTema { sistema, claro, escuro }

class ThemeProvider extends ChangeNotifier {
  static const String _chavePreferenciaTema = 'preferencia_tema';

  PreferenciaTema _preferencia = PreferenciaTema.sistema;

  bool _carregando = true;

  PreferenciaTema get preferencia {
    return _preferencia;
  }

  bool get carregando {
    return _carregando;
  }

  ThemeMode get themeMode {
    switch (_preferencia) {
      case PreferenciaTema.sistema:
        return ThemeMode.system;

      case PreferenciaTema.claro:
        return ThemeMode.light;

      case PreferenciaTema.escuro:
        return ThemeMode.dark;
    }
  }

  bool get usandoSistema {
    return _preferencia == PreferenciaTema.sistema;
  }

  bool get temaClaroSelecionado {
    return _preferencia == PreferenciaTema.claro;
  }

  bool get temaEscuroSelecionado {
    return _preferencia == PreferenciaTema.escuro;
  }

  // ============================================================
  // RESTAURAR PREFERÊNCIA
  // ============================================================

  Future<void> restaurar() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      final valorSalvo = preferences.getString(_chavePreferenciaTema);

      _preferencia = _preferenciaPorValor(valorSalvo);
    } catch (_) {
      /*
       * Se ocorrer qualquer problema ao acessar
       * as preferências locais, usamos o tema
       * do dispositivo como fallback.
       *
       * O erro de aparência nunca pode impedir
       * o Safra+ de abrir.
       */
      _preferencia = PreferenciaTema.sistema;
    } finally {
      _carregando = false;

      notifyListeners();
    }
  }

  // ============================================================
  // ALTERAR TEMA
  // ============================================================

  Future<void> alterarTema(PreferenciaTema novaPreferencia) async {
    if (_preferencia == novaPreferencia) {
      return;
    }

    _preferencia = novaPreferencia;

    /*
     * Atualizamos a interface imediatamente.
     *
     * Assim o usuário vê a mudança de tema
     * antes mesmo da gravação terminar.
     */
    notifyListeners();

    try {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString(
        _chavePreferenciaTema,
        _valorDaPreferencia(novaPreferencia),
      );
    } catch (_) {
      /*
       * A preferência continuará válida
       * durante a execução atual.
       *
       * Se a persistência falhar, não impedimos
       * o usuário de utilizar o aplicativo.
       */
    }
  }

  Future<void> usarSistema() async {
    await alterarTema(PreferenciaTema.sistema);
  }

  Future<void> usarTemaClaro() async {
    await alterarTema(PreferenciaTema.claro);
  }

  Future<void> usarTemaEscuro() async {
    await alterarTema(PreferenciaTema.escuro);
  }

  // ============================================================
  // CONVERSÃO
  // ============================================================

  String _valorDaPreferencia(PreferenciaTema preferencia) {
    switch (preferencia) {
      case PreferenciaTema.sistema:
        return 'sistema';

      case PreferenciaTema.claro:
        return 'claro';

      case PreferenciaTema.escuro:
        return 'escuro';
    }
  }

  PreferenciaTema _preferenciaPorValor(String? valor) {
    switch (valor) {
      case 'claro':
        return PreferenciaTema.claro;

      case 'escuro':
        return PreferenciaTema.escuro;

      case 'sistema':
      default:
        return PreferenciaTema.sistema;
    }
  }
}
