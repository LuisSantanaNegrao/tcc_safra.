import 'package:flutter/material.dart';

import '../models/safra.dart';
import '../repositories/safra_repository.dart';

class SafraProvider extends ChangeNotifier {
  final SafraRepository _repository = SafraRepository();

  List<Safra> _itens = [];
  bool _carregando = false;

  List<Safra> get itens => _itens;
  bool get carregando => _carregando;

  Safra? porId(int? id) {
    if (id == null) return null;

    for (final safra in _itens) {
      if (safra.id == id) return safra;
    }

    return null;
  }

  Future<void> carregar(int usuarioId) async {
    _carregando = true;
    notifyListeners();

    try {
      _itens = await _repository.listarPorUsuario(usuarioId);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Cria a safra (id nulo) ou atualiza uma existente.
  Future<void> salvar(Safra safra) async {
    if (safra.id == null) {
      await _repository.inserir(safra);
    } else {
      await _repository.atualizar(safra);
    }

    await carregar(safra.usuarioId);
  }

  Future<void> excluir(Safra safra) async {
    if (safra.id == null) return;

    await _repository.excluir(safra.id!);
    await carregar(safra.usuarioId);
  }
}
