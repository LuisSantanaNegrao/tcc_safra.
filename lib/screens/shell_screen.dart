import 'package:flutter/material.dart';

import '../core/help/help_navegacao.dart';
import 'dashboard/dashboard_screen.dart';
import 'perfil/perfil_screen.dart';
import 'plantacoes/plantacoes_screen.dart';
import 'tarefas/tarefas_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _indiceSelecionado = 0;

  final List<Widget> _telas = const [
    DashboardScreen(),
    TarefasScreen(),
    PlantacoesScreen(),
    PerfilScreen(),
  ];

  @override
  void initState() {
    super.initState();
    HelpNavegacao.abaSolicitada.addListener(_aoSolicitarAba);
  }

  @override
  void dispose() {
    HelpNavegacao.abaSolicitada.removeListener(_aoSolicitarAba);
    super.dispose();
  }

  /// A ajuda pede para trocar de aba.
  void _aoSolicitarAba() {
    final indice = switch (HelpNavegacao.abaSolicitada.value) {
      'inicio' => 0,
      'tarefas' => 1,
      'plantacoes' => 2,
      'perfil' => 3,
      _ => null,
    };

    if (indice == null || !mounted || indice == _indiceSelecionado) return;

    setState(() {
      _indiceSelecionado = indice;
    });
  }

  void _selecionarDestino(int indice) {
    setState(() {
      _indiceSelecionado = indice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(index: _indiceSelecionado, children: _telas),
      bottomNavigationBar: _PainelNavegacao(
        indiceSelecionado: _indiceSelecionado,
        aoSelecionar: _selecionarDestino,
      ),
    );
  }
}

class _PainelNavegacao extends StatelessWidget {
  final int indiceSelecionado;

  final ValueChanged<int> aoSelecionar;

  const _PainelNavegacao({
    required this.indiceSelecionado,
    required this.aoSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final escuro = tema.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: esquema.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: esquema.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: escuro ? 0.28 : 0.055),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: NavigationBar(
            selectedIndex: indiceSelecionado,
            onDestinationSelected: aoSelecionar,
            height: 66,
            elevation: 0,
            backgroundColor: esquema.surface,
            surfaceTintColor: Colors.transparent,
            indicatorColor: esquema.primaryContainer,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                tooltip: 'Início',
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Início',
              ),
              NavigationDestination(
                tooltip: 'Tarefas',
                icon: Icon(Icons.task_alt_outlined),
                selectedIcon: Icon(Icons.task_alt_rounded),
                label: 'Tarefas',
              ),
              NavigationDestination(
                tooltip: 'Plantações',
                icon: Icon(Icons.eco_outlined),
                selectedIcon: Icon(Icons.eco_rounded),
                label: 'Plantações',
              ),
              NavigationDestination(
                tooltip: 'Perfil',
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Perfil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
