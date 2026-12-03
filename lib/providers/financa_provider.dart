import 'package:flutter/material.dart';

import '../core/utils/calculos_financeiros.dart';
import '../core/utils/status_financa.dart';
import '../models/financa.dart';
import '../repositories/financa_repository.dart';

enum PeriodoFinanceiro {
  todos('Tudo'),
  mesAtual('Este mês'),
  tresMeses('3 meses'),
  ano('Este ano');

  final String rotulo;
  const PeriodoFinanceiro(this.rotulo);
}

class FinancaProvider extends ChangeNotifier {
  final FinancaRepository _repository = FinancaRepository();

  List<Financa> _itens = [];
  bool _carregando = false;

  PeriodoFinanceiro _periodo = PeriodoFinanceiro.todos;
  int? _plantacaoId;
  int? _safraId;
  StatusFinanca? _status;

  List<Financa> get itens => _itens;
  bool get carregando => _carregando;

  PeriodoFinanceiro get periodo => _periodo;
  int? get plantacaoId => _plantacaoId;
  int? get safraId => _safraId;
  StatusFinanca? get status => _status;

  // ============================================================
  // FILTROS
  // ============================================================

  FiltroFinanceiro get filtro {
    final h = DateTime.now();
    DateTime? ini;
    DateTime? fim;

    switch (_periodo) {
      case PeriodoFinanceiro.todos:
        break;
      case PeriodoFinanceiro.mesAtual:
        ini = DateTime(h.year, h.month, 1);
        fim = DateTime(h.year, h.month + 1, 0);
        break;
      case PeriodoFinanceiro.tresMeses:
        ini = DateTime(h.year, h.month - 2, 1);
        fim = DateTime(h.year, h.month + 1, 0);
        break;
      case PeriodoFinanceiro.ano:
        ini = DateTime(h.year, 1, 1);
        fim = DateTime(h.year, 12, 31);
        break;
    }

    return FiltroFinanceiro(
      inicio: ini,
      fim: fim,
      plantacaoId: _plantacaoId,
      safraId: _safraId,
    );
  }

  void definirPeriodo(PeriodoFinanceiro p) {
    _periodo = p;
    notifyListeners();
  }

  void definirPlantacao(int? id) {
    _plantacaoId = id;
    notifyListeners();
  }

  void definirSafra(int? id) {
    _safraId = id;
    notifyListeners();
  }

  void definirStatus(StatusFinanca? s) {
    _status = s;
    notifyListeners();
  }

  // ============================================================
  // DADOS DERIVADOS
  // ============================================================

  /// Lista exibida: filtros de período/plantação + status escolhido.
  List<Financa> get filtrados {
    final f = filtro;
    return _itens.where((i) {
      if (_status != null && i.status != _status) return false;
      return CalculosFinanceiros.aplica(i, f);
    }).toList();
  }

  ResumoFinanceiro get resumo => CalculosFinanceiros.resumir(_itens, filtro);

  /// Base do gráfico: realizados, respeitando só o filtro de plantação.
  List<Financa> get baseGrafico => _itens.where((i) {
    return i.status == StatusFinanca.realizado &&
        (_plantacaoId == null || i.plantacaoId == _plantacaoId) &&
        (_safraId == null || i.safraId == _safraId);
  }).toList();

  /// Resumo geral: ignora período, plantação e safra.
  ResumoFinanceiro get resumoGeral => CalculosFinanceiros.resumir(_itens);

  // Totais realizados gerais (usados pelo dashboard)
  double get receitas => resumoGeral.receitaRealizadaReais;
  double get despesas => resumoGeral.despesaRealizadaReais;
  double get saldo => resumoGeral.lucroRealizadoReais;

  // ============================================================
  // AÇÕES
  // ============================================================

  Future<void> carregar(int usuarioId) async {
    _carregando = true;
    notifyListeners();

    try {
      _itens = await _repository.listar(usuarioId);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> salvar(Financa financa) async {
    await _repository.criar(financa);
    await carregar(financa.usuarioId);
  }

  Future<void> excluir(Financa financa) async {
    if (financa.id == null) return;
    await _repository.excluir(financa.id!);
    await carregar(financa.usuarioId);
  }

  Future<void> marcarComoRealizada(Financa financa) async {
    if (financa.id == null) return;
    await _repository.marcarComoRealizada(financa.id!, data: DateTime.now());
    await carregar(financa.usuarioId);
  }

  // ============================================================
  // POR PLANTAÇÃO (realizado)
  // ============================================================

  ResumoFinanceiro _resumoPlantacao(int id) =>
      CalculosFinanceiros.resumir(_itens, FiltroFinanceiro(plantacaoId: id));

  double receitasDaPlantacao(int plantacaoId) =>
      _resumoPlantacao(plantacaoId).receitaRealizadaReais;

  double despesasDaPlantacao(int plantacaoId) =>
      _resumoPlantacao(plantacaoId).despesaRealizadaReais;

  double resultadoDaPlantacao(int plantacaoId) =>
      _resumoPlantacao(plantacaoId).lucroRealizadoReais;
}
