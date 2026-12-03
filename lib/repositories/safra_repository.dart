import '../database/database_helper.dart';
import '../models/safra.dart';

class SafraRepository {
  Future<int> inserir(Safra s) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.insert('safras', {
      ...s.toMap(),
      'data_criacao': DateTime.now().toIso8601String(),
    });
  }

  Future<int> atualizar(Safra s) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.update('safras', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  Future<int> excluir(int id) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.delete('safras', where: 'id = ?', whereArgs: [id]);
  }

  Future<Safra?> buscarPorId(int id) async {
    final db = await DatabaseHelper.instancia.banco;
    final r = await db.query(
      'safras',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return r.isEmpty ? null : Safra.fromMap(r.first);
  }

  Future<List<Safra>> listarPorUsuario(int usuarioId) async {
    final db = await DatabaseHelper.instancia.banco;
    final r = await db.query(
      'safras',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'data_inicio DESC, id DESC',
    );
    return r.map(Safra.fromMap).toList();
  }
}
