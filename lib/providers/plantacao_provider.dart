import 'package:flutter/material.dart';

import '../core/utils/enums.dart';
import '../models/cultura.dart';
import '../models/plantacao.dart';
import '../repositories/cultura_repository.dart';
import '../repositories/plantacao_repository.dart';

class PlantacaoProvider extends ChangeNotifier {
  final PlantacaoRepository _plantacaoRepository = PlantacaoRepository();

  final CulturaRepository _culturaRepository = CulturaRepository();

  List<Plantacao> _itens = [];
  List<Cultura> _culturas = [];

  bool _carregando = false;

  List<Plantacao> get itens => _itens;

  List<Cultura> get culturas => _culturas;

  bool get carregando => _carregando;

  int get totalAtivas {
    return _itens.where((plantacao) {
      return plantacao.status != StatusPlantacao.finalizado;
    }).length;
  }

  Future<void> carregar(int usuarioId) async {
    _carregando = true;
    notifyListeners();

    try {
      _itens = await _plantacaoRepository.listar(usuarioId);

      _culturas = await _culturaRepository.listar();
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> carregarCulturas() async {
    _culturas = await _culturaRepository.listar();

    notifyListeners();
  }

  Cultura? buscarCulturaPorId(int culturaId) {
    for (final cultura in _culturas) {
      if (cultura.id == culturaId) {
        return cultura;
      }
    }

    return null;
  }

  DateTime? calcularInicioColheita({
    required int culturaId,
    required DateTime dataPlantio,
  }) {
    final cultura = buscarCulturaPorId(culturaId);

    if (cultura == null) {
      return null;
    }

    return cultura.calcularInicioColheita(dataPlantio);
  }

  DateTime? calcularFimColheita({
    required int culturaId,
    required DateTime dataPlantio,
  }) {
    final cultura = buscarCulturaPorId(culturaId);

    if (cultura == null) {
      return null;
    }

    return cultura.calcularFimColheita(dataPlantio);
  }

  Future<void> salvar(Plantacao plantacao) async {
    if (plantacao.id == null) {
      await _plantacaoRepository.criar(plantacao);
    } else {
      await _plantacaoRepository.atualizar(plantacao);
    }

    await carregar(plantacao.usuarioId);
  }

  Future<void> excluir(Plantacao plantacao) async {
    if (plantacao.id == null) {
      return;
    }

    await _plantacaoRepository.excluir(plantacao.id!);

    await carregar(plantacao.usuarioId);
  }
}
