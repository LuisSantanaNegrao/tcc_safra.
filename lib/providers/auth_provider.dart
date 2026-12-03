import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../repositories/usuario_repository.dart';
import '../services/session_service.dart';

class AuthProvider extends ChangeNotifier {
  final _r = UsuarioRepository();
  final _s = SessionService();
  Usuario? usuario;
  bool carregando = true;
  String? erro;
  bool get logado => usuario != null;
  String _h(String s) => sha256.convert(utf8.encode(s)).toString();
  Future<void> restaurar() async {
    final id = await _s.obter();
    if (id != null) usuario = await _r.porId(id);
    carregando = false;
    notifyListeners();
  }

  Future<bool> cadastrar({
    required String nome,
    required String email,
    required String senha,
    String? telefone,
    String? cidade,
    String? estado,
  }) async {
    carregando = true;
    notifyListeners();
    if (await _r.porEmail(email.trim().toLowerCase()) != null) {
      erro = 'Este e-mail já está cadastrado.';
      carregando = false;
      notifyListeners();
      return false;
    }
    final u = Usuario(
      nome: nome.trim(),
      email: email.trim().toLowerCase(),
      senha: _h(senha),
      telefone: telefone,
      cidade: cidade,
      estado: estado,
    );
    final id = await _r.criar(u);
    usuario = await _r.porId(id);
    await _s.salvar(id);
    carregando = false;
    notifyListeners();
    return true;
  }

  Future<bool> entrar(String email, String senha) async {
    carregando = true;
    notifyListeners();
    final u = await _r.porEmail(email.trim().toLowerCase());
    if (u == null || u.senha != _h(senha)) {
      erro = 'E-mail ou senha incorretos.';
      carregando = false;
      notifyListeners();
      return false;
    }
    usuario = u;
    await _s.salvar(u.id!);
    carregando = false;
    notifyListeners();
    return true;
  }

  Future<void> sair() async {
    usuario = null;
    await _s.sair();
    notifyListeners();
  }

  Future<void> atualizar(Usuario u) async {
    await _r.atualizar(u);
    usuario = u;
    notifyListeners();
  }
}
