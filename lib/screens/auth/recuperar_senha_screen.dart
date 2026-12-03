import 'package:flutter/material.dart';

class RecuperarSenhaScreen extends StatelessWidget {
  const RecuperarSenhaScreen({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Recuperar senha')),
    body: const Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'Nesta versão offline, a recuperação por e-mail não está disponível. Esta função é prevista para uma versão com serviço online.',
      ),
    ),
  );
}
