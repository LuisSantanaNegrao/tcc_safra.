import 'package:flutter/material.dart';

import '../../screens/financas/financas_screen.dart';
import '../../screens/financas/nova_financa_screen.dart';
import '../../screens/safras/safras_screen.dart';

/// Leva o usuário à tela de cada etapa da ajuda.
class HelpNavegacao {
  /// Passe para `MaterialApp(navigatorKey: ...)`.
  static final navigatorKey = GlobalKey<NavigatorState>();

  /// Para telas que são abas ('plantacoes', 'tarefas').
  /// No ShellScreen, escute este notifier e troque a aba:
  ///
  /// HelpNavegacao.abaSolicitada.addListener(() {
  ///   final t = HelpNavegacao.abaSolicitada.value;
  ///   if (t == 'plantacoes') setState(() => _indice = X);
  ///   if (t == 'tarefas') setState(() => _indice = Y);
  /// });
  static final abaSolicitada = ValueNotifier<String?>(null);

  static void ir(String tela) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;

    // Volta para a raiz (shell) antes de abrir a nova tela.
    nav.popUntil((r) => r.isFirst);

    switch (tela) {
      case 'financas':
        nav.push(MaterialPageRoute(builder: (_) => const FinancasScreen()));
      case 'nova_financa':
        nav.push(MaterialPageRoute(builder: (_) => const NovaFinancaScreen()));
      case 'safras':
        nav.push(MaterialPageRoute(builder: (_) => const SafrasScreen()));
      default:
        abaSolicitada.value = null;
        abaSolicitada.value = tela;
    }
  }
}
