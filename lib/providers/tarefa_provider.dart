import 'package:flutter/material.dart';

import '../models/tarefa.dart';
import '../repositories/tarefa_repository.dart';

class TarefaProvider extends ChangeNotifier {
  final _r = TarefaRepository();
  List<Tarefa> itens = [];
  Future<void> carregar(int uid) async {
    itens = await _r.listar(uid);
    notifyListeners();
  }

  Future<void> salvar(Tarefa t) async {
    t.id == null ? await _r.criar(t) : await _r.atualizar(t);
    await carregar(t.usuarioId);
  }

  Future<void> excluir(Tarefa t) async {
    await _r.excluir(t.id!);
    await carregar(t.usuarioId);
  }
}
