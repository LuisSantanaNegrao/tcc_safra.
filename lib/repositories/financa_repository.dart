import '../core/utils/status_financa.dart';
import '../database/database_helper.dart';
import '../models/financa.dart';

class FinancaRepository {
  Future<int> criar(Financa f) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.insert('financas', {
      ...f.toMap(),
      'data_criacao': DateTime.now().toIso8601String(),
    });
  }

  Future<int> atualizar(Financa f) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.update('financas', f.toMap(), where: 'id = ?', whereArgs: [f.id]);
  }

  Future<int> excluir(int id) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.delete('financas', where: 'id = ?', whereArgs: [id]);
  }

  Future<Financa?> buscarPorId(int id) async {
    final db = await DatabaseHelper.instancia.banco;
    final r = await db.query(
      'financas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return r.isEmpty ? null : Financa.fromMap(r.first);
  }

  Future<List<Financa>> listar(int usuarioId) async {
    final db = await DatabaseHelper.instancia.banco;
    final r = await db.rawQuery(
      '''
      SELECT f.*, p.nome_plantacao AS nome_plantacao
      FROM financas f
      LEFT JOIN plantacoes p ON p.id = f.plantacao_id
      WHERE f.usuario_id = ?
      ORDER BY f.data_lancamento DESC, f.id DESC
    ''',
      [usuarioId],
    );
    return r.map(Financa.fromMap).toList();
  }

  /// Converte um lançamento previsto em realizado.
  Future<int> marcarComoRealizada(int id, {DateTime? data}) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.update(
      'financas',
      {
        'status': StatusFinanca.realizado.valor,
        'data_realizada': (data ?? DateTime.now()).toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
