import 'package:flutter/material.dart';

import '../models/clima.dart';
import '../services/clima_cache_service.dart';
import '../services/clima_service.dart';

class ClimaProvider extends ChangeNotifier {
  final ClimaService _service = ClimaService();

  final ClimaCacheService _cache = ClimaCacheService();

  Clima? _clima;

  bool _carregando = false;

  bool _atualizando = false;

  bool _usandoCache = false;

  String? _erro;

  String? _cidadeAtual;

  String? _estadoAtual;

  Clima? get clima {
    return _clima;
  }

  bool get carregando {
    return _carregando;
  }

  bool get atualizando {
    return _atualizando;
  }

  bool get usandoCache {
    return _usandoCache;
  }

  String? get erro {
    return _erro;
  }

  bool get possuiDados {
    return _clima != null;
  }

  List<PrevisaoDia> get previsaoDisponivel {
    final clima = _clima;

    if (clima == null) {
      return const [];
    }

    final agora = DateTime.now();

    final hoje = DateTime(agora.year, agora.month, agora.day);

    /*
     * Se estamos offline usando cache,
     * não exibimos dias que já passaram.
     */
    return clima.previsao
        .where((dia) {
          final data = DateTime(dia.data.year, dia.data.month, dia.data.day);

          return !data.isBefore(hoje);
        })
        .take(7)
        .toList();
  }

  Future<void> carregar({
    required String? cidade,
    required String? estado,
  }) async {
    final cidadeLimpa = cidade?.trim() ?? '';

    final estadoLimpo = estado?.trim() ?? '';

    if (cidadeLimpa.isEmpty || estadoLimpo.isEmpty) {
      _clima = null;
      _erro = 'Informe cidade e estado no Perfil para consultar o clima.';
      _usandoCache = false;
      _carregando = false;
      _atualizando = false;

      notifyListeners();

      return;
    }

    final mudouLocal =
        _cidadeAtual != cidadeLimpa || _estadoAtual != estadoLimpo;

    _cidadeAtual = cidadeLimpa;

    _estadoAtual = estadoLimpo;

    /*
     * Primeiro carregamos o cache.
     * Isso permite mostrar algo imediatamente.
     */
    if (mudouLocal || _clima == null) {
      _carregando = true;
      _erro = null;

      notifyListeners();

      final cache = await _cache.carregar(
        cidade: cidadeLimpa,
        estado: estadoLimpo,
      );

      if (cache != null) {
        _clima = cache;
        _usandoCache = true;
      }

      _carregando = false;

      notifyListeners();
    }

    /*
     * Depois tentamos atualizar pela internet.
     */
    await atualizar(cidade: cidadeLimpa, estado: estadoLimpo);
  }

  Future<void> atualizar({String? cidade, String? estado}) async {
    final cidadeConsulta = cidade?.trim().isNotEmpty == true
        ? cidade!.trim()
        : _cidadeAtual;

    final estadoConsulta = estado?.trim().isNotEmpty == true
        ? estado!.trim()
        : _estadoAtual;

    if (cidadeConsulta == null ||
        estadoConsulta == null ||
        cidadeConsulta.isEmpty ||
        estadoConsulta.isEmpty) {
      _erro = 'Localização não informada.';

      notifyListeners();

      return;
    }

    if (_atualizando) {
      return;
    }

    _atualizando = true;

    _erro = null;

    notifyListeners();

    try {
      final atualizado = await _service.buscar(
        cidade: cidadeConsulta,
        estado: estadoConsulta,
      );

      _clima = atualizado;

      _usandoCache = false;

      _erro = null;

      await _cache.salvar(atualizado);
    } on ClimaException catch (erro) {
      /*
       * Se temos cache, mantemos os dados visíveis.
       */
      if (_clima != null) {
        _usandoCache = true;

        _erro =
            'Não foi possível atualizar. '
            'Exibindo a última previsão disponível.';
      } else {
        _erro = erro.mensagem;
      }
    } finally {
      _atualizando = false;

      notifyListeners();
    }
  }

  void limpar() {
    _clima = null;

    _erro = null;

    _usandoCache = false;

    _cidadeAtual = null;

    _estadoAtual = null;

    notifyListeners();
  }
}
