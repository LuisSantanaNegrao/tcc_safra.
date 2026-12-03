import '../database/database_helper.dart';
import '../models/plantacao.dart';

class PlantacaoRepository {
  Future<List<Plantacao>> listar(int uid) async {
    final d = await DatabaseHelper.instancia.banco;
    final r = await d.rawQuery(
      'SELECT p.*,c.nome nome_cultura FROM plantacoes p JOIN culturas c ON c.id=p.cultura_id WHERE p.usuario_id=? ORDER BY p.id DESC',
      [uid],
    );
    return r.map(Plantacao.fromMap).toList();
  }

  Future<void> criar(Plantacao p) async {
    final d = await DatabaseHelper.instancia.banco;
    await d.insert('plantacoes', p.toMap());
  }

  Future<void> atualizar(Plantacao p) async {
    final d = await DatabaseHelper.instancia.banco;
    await d.update('plantacoes', p.toMap(), where: 'id=?', whereArgs: [p.id]);
  }

  Future<void> excluir(int id) async {
    final d = await DatabaseHelper.instancia.banco;
    await d.delete('plantacoes', where: 'id=?', whereArgs: [id]);
  }
}
