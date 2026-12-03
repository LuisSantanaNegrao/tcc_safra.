import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/clima_provider.dart';
import 'providers/financa_provider.dart';
import 'providers/financial_security_provider.dart';
import 'providers/help_provider.dart';
import 'providers/insumo_provider.dart';
import 'core/help/help_navegacao.dart';
import 'widgets/help/help_widgets.dart';
import 'providers/notificacao_provider.dart';
import 'providers/plantacao_provider.dart';
import 'providers/safra_provider.dart';
import 'providers/tarefa_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/shell_screen.dart';

class SafraApp extends StatelessWidget {
  const SafraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..restaurar()),
        ChangeNotifierProvider(create: (_) => PlantacaoProvider()),
        ChangeNotifierProvider(create: (_) => TarefaProvider()),
        ChangeNotifierProvider(create: (_) => FinancaProvider()),
        ChangeNotifierProvider(create: (_) => SafraProvider()),
        ChangeNotifierProvider(create: (_) => InsumoProvider()),
        ChangeNotifierProvider(create: (_) => NotificacaoProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..restaurar()),
        ChangeNotifierProvider(create: (_) => ClimaProvider()),
        ChangeNotifierProvider(create: (_) => FinancialSecurityProvider()),
        ChangeNotifierProvider(create: (_) => HelpProvider()..restaurar()),
      ],
      child: const _AplicativoTematico(),
    );
  }
}

// ============================================================
// MATERIAL APP + TEMA
// ============================================================

class _AplicativoTematico extends StatelessWidget {
  const _AplicativoTematico();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Safra+',
      debugShowCheckedModeBanner: false,
      navigatorKey: HelpNavegacao.navigatorKey,
      theme: AppTheme.temaClaro,
      darkTheme: AppTheme.temaEscuro,
      themeMode: themeProvider.themeMode,
      builder: (context, child) =>
          HelpOverlayHost(child: child ?? const SizedBox.shrink()),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _PortaEntrada(),
    );
  }
}

// ============================================================
// PORTA DE ENTRADA
//
// - aguarda restauração da sessão e do tema
// - identifica troca de usuário
// - carrega proteção financeira da conta correta
// ============================================================

class _PortaEntrada extends StatefulWidget {
  const _PortaEntrada();

  @override
  State<_PortaEntrada> createState() => _PortaEntradaState();
}

class _PortaEntradaState extends State<_PortaEntrada> {
  int? _ultimoUsuarioConfigurado;

  bool _sincronizandoSeguranca = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final financialSecurity = context.watch<FinancialSecurityProvider>();

    if (auth.carregando || themeProvider.carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final usuarioId = auth.usuario?.id;

    if (_ultimoUsuarioConfigurado != usuarioId && !_sincronizandoSeguranca) {
      _sincronizandoSeguranca = true;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        await context.read<FinancialSecurityProvider>().definirUsuario(
          usuarioId,
        );

        if (!mounted) return;

        setState(() {
          _ultimoUsuarioConfigurado = usuarioId;
          _sincronizandoSeguranca = false;
        });
      });

      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_sincronizandoSeguranca || financialSecurity.carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (auth.logado) {
      return const ShellScreen();
    }

    return const LoginScreen();
  }
}
