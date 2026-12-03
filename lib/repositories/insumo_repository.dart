import '../database/database_helper.dart';
import '../models/insumo.dart';

class InsumoRepository {
  Future<int> criar(Insumo i) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.insert('insumos', {
      ...i.toMap(),
      'data_criacao': DateTime.now().toIso8601String(),
    });
  }

  Future<int> atualizar(Insumo i) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.update('insumos', i.toMap(), where: 'id = ?', whereArgs: [i.id]);
  }

  Future<int> excluir(int id) async {
    final db = await DatabaseHelper.instancia.banco;
    return db.delete('insumos', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Insumo>> listar(int usuarioId) async {
    final db = await DatabaseHelper.instancia.banco;
    final r = await db.rawQuery(
      '''
      SELECT i.*, p.nome_plantacao AS nome_plantacao, s.nome AS nome_safra
      FROM insumos i
      LEFT JOIN plantacoes p ON p.id = i.plantacao_id
      LEFT JOIN safras s ON s.id = i.safra_id
      WHERE i.usuario_id = ?
      ORDER BY COALESCE(i.data_aplicacao, i.data_criacao) DESC, i.id DESC
    ''',
      [usuarioId],
    );
    return r.map(Insumo.fromMap).toList();
  }

  Future<List<SafraBasica>> listarSafras(int usuarioId) async {
    final db = await DatabaseHelper.instancia.banco;
    final r = await db.query(
      'safras',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'COALESCE(data_inicio, data_criacao) DESC, id DESC',
    );
    return r.map(SafraBasica.fromMap).toList();
  }

  /// IDs de plantações ligadas às safras (por lançamento financeiro ou
  /// insumo). Só lê IDs: nenhum valor financeiro é consultado.
  Future<Set<int>> plantacoesVinculadas(List<int> safraIds) async {
    if (safraIds.isEmpty) return {};
    final db = await DatabaseHelper.instancia.banco;
    final marcas = List.filled(safraIds.length, '?').join(',');
    final r = await db.rawQuery(
      '''
      SELECT plantacao_id AS id FROM financas
        WHERE safra_id IN ($marcas) AND plantacao_id IS NOT NULL
      UNION
      SELECT plantacao_id AS id FROM insumos
        WHERE safra_id IN ($marcas) AND plantacao_id IS NOT NULL
    ''',
      [...safraIds, ...safraIds],
    );
    return r.map((e) => e['id'] as int).toSet();
  }
}
