import '../database/database_helper.dart';
import '../models/notificacao.dart';

class NotificacaoRepository {
  final DatabaseHelper _database = DatabaseHelper.instancia;

  Future<List<Notificacao>> listarPorUsuario(int usuarioId) async {
    final db = await _database.banco;

    final resultado = await db.query(
      'notificacoes',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'data_criacao DESC',
    );

    return resultado.map((map) {
      return Notificacao.fromMap(map);
    }).toList();
  }

  Future<int> inserir(Notificacao notificacao) async {
    final db = await _database.banco;

    return db.insert('notificacoes', notificacao.toMap());
  }

  Future<bool> existePorChave(int usuarioId, String chaveUnica) async {
    final db = await _database.banco;

    final resultado = await db.query(
      'notificacoes',
      columns: ['id'],
      where: 'usuario_id = ? AND chave_unica = ?',
      whereArgs: [usuarioId, chaveUnica],
      limit: 1,
    );

    return resultado.isNotEmpty;
  }

  Future<void> marcarComoLida(int notificacaoId) async {
    final db = await _database.banco;

    await db.update(
      'notificacoes',
      {'lida': 1, 'data_leitura': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [notificacaoId],
    );
  }

  Future<void> marcarTodasComoLidas(int usuarioId) async {
    final db = await _database.banco;

    await db.update(
      'notificacoes',
      {'lida': 1, 'data_leitura': DateTime.now().toIso8601String()},
      where: 'usuario_id = ? AND lida = 0',
      whereArgs: [usuarioId],
    );
  }

  Future<int> contarNaoLidas(int usuarioId) async {
    final db = await _database.banco;

    final resultado = await db.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM notificacoes
      WHERE usuario_id = ?
        AND lida = 0
      ''',
      [usuarioId],
    );

    return (resultado.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<void> excluir(int notificacaoId) async {
    final db = await _database.banco;

    await db.delete(
      'notificacoes',
      where: 'id = ?',
      whereArgs: [notificacaoId],
    );
  }

  Future<void> excluirTodas(int usuarioId) async {
    final db = await _database.banco;

    await db.delete(
      'notificacoes',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
    );
  }
}
