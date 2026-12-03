import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import 'cadastro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _S();
}

class _S extends State<LoginScreen> {
  final f = GlobalKey<FormState>(),
      e = TextEditingController(),
      s = TextEditingController();
  @override
  Widget build(BuildContext c) {
    final a = c.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: f,
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 42,
                    backgroundColor: Color(0xFF3F7D4F),
                    child: Icon(Icons.eco, color: Colors.white, size: 46),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Safra+',
                    style: Theme.of(c).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Text('Bem-vindo de volta'),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: e,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: s,
                    validator: Validators.senha,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: a.carregando
                          ? null
                          : () async {
                              if (!f.currentState!.validate()) return;
                              if (!await a.entrar(e.text, s.text) && c.mounted)
                                ScaffoldMessenger.of(c).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      a.erro ?? 'Não foi possível entrar.',
                                    ),
                                  ),
                                );
                            },
                      child: const Text('Entrar'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      c,
                      MaterialPageRoute(builder: (_) => const CadastroScreen()),
                    ),
                    child: const Text('Criar conta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
