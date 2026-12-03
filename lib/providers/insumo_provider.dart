import 'package:flutter/foundation.dart';

import '../models/insumo.dart';
import '../repositories/insumo_repository.dart';

class InsumoProvider extends ChangeNotifier {
  final InsumoRepository _repo = InsumoRepository();

  List<Insumo> _itens = [];
  List<SafraBasica> _safras = [];
  bool _carregando = false;

  List<Insumo> get itens => List.unmodifiable(_itens);
  List<SafraBasica> get safras => List.unmodifiable(_safras);
  bool get carregando => _carregando;

  Future<void> carregar(int usuarioId) async {
    _carregando = true;
    notifyListeners();
    try {
      _itens = await _repo.listar(usuarioId);
      _safras = await _repo.listarSafras(usuarioId);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> salvar(Insumo insumo) async {
    if (insumo.id == null) {
      await _repo.criar(insumo);
    } else {
      await _repo.atualizar(insumo);
    }
    await carregar(insumo.usuarioId);
  }

  Future<void> excluir(Insumo insumo) async {
    if (insumo.id == null) return;
    await _repo.excluir(insumo.id!);
    await carregar(insumo.usuarioId);
  }

  Future<Set<int>> plantacoesVinculadas(List<int> safraIds) =>
      _repo.plantacoesVinculadas(safraIds);
}
