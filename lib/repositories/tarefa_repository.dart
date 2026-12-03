import '../database/database_helper.dart';
import '../models/tarefa.dart';

class TarefaRepository {
  Future<List<Tarefa>> listar(int uid) async {
    final d = await DatabaseHelper.instancia.banco;
    await d.rawUpdate(
      "UPDATE tarefas SET status='Atrasada' WHERE usuario_id=? AND status='Pendente' AND data_tarefa<date('now')",
      [uid],
    );
    final r = await d.rawQuery(
      'SELECT t.*,p.nome_plantacao nome_plantacao FROM tarefas t LEFT JOIN plantacoes p ON p.id=t.plantacao_id WHERE t.usuario_id=? ORDER BY t.data_tarefa',
      [uid],
    );
    return r.map(Tarefa.fromMap).toList();
  }

  Future<void> criar(Tarefa t) async {
    final d = await DatabaseHelper.instancia.banco;
    await d.insert('tarefas', t.toMap());
  }

  Future<void> atualizar(Tarefa t) async {
    final d = await DatabaseHelper.instancia.banco;
    await d.update('tarefas', t.toMap(), where: 'id=?', whereArgs: [t.id]);
  }

  Future<void> excluir(int id) async {
    final d = await DatabaseHelper.instancia.banco;
    await d.delete('tarefas', where: 'id=?', whereArgs: [id]);
  }
}
