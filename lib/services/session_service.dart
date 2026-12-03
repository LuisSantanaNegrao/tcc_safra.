import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const k = 'usuario_id';
  Future<void> salvar(int id) async =>
      (await SharedPreferences.getInstance()).setInt(k, id);
  Future<int?> obter() async =>
      (await SharedPreferences.getInstance()).getInt(k);
  Future<void> sair() async =>
      (await SharedPreferences.getInstance()).remove(k);
}
