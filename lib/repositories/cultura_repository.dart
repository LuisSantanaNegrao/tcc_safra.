import '../database/database_helper.dart';
import '../models/cultura.dart';

class CulturaRepository {
  final DatabaseHelper _database = DatabaseHelper.instancia;

  Future<List<Cultura>> listar() async {
    final db = await _database.banco;

    final resultado = await db.query('culturas', orderBy: 'nome ASC');

    return resultado.map((map) {
      return Cultura.fromMap(map);
    }).toList();
  }

  Future<Cultura?> buscarPorId(int id) async {
    final db = await _database.banco;

    final resultado = await db.query(
      'culturas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (resultado.isEmpty) {
      return null;
    }

    return Cultura.fromMap(resultado.first);
  }
}
