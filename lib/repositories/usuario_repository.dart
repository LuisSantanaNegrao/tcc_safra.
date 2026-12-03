import '../database/database_helper.dart';
import '../models/usuario.dart';

class UsuarioRepository {
  Future<int> criar(Usuario u) async {
    final d = await DatabaseHelper.instancia.banco;
    final m = u.toMap()..remove('id');
    return d.insert('usuarios', m);
  }

  Future<Usuario?> porEmail(String e) async {
    final d = await DatabaseHelper.instancia.banco;
    final r = await d.query(
      'usuarios',
      where: 'email=?',
      whereArgs: [e.toLowerCase()],
      limit: 1,
    );
    return r.isEmpty ? null : Usuario.fromMap(r.first);
  }

  Future<Usuario?> porId(int id) async {
    final d = await DatabaseHelper.instancia.banco;
    final r = await d.query(
      'usuarios',
      where: 'id=?',
      whereArgs: [id],
      limit: 1,
    );
    return r.isEmpty ? null : Usuario.fromMap(r.first);
  }

  Future<void> atualizar(Usuario u) async {
    final d = await DatabaseHelper.instancia.banco;
    final m = u.toMap()..remove('id');
    await d.update('usuarios', m, where: 'id=?', whereArgs: [u.id]);
  }
}
