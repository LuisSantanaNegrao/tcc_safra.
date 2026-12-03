import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/help/help_topics.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/help_provider.dart';
import '../../widgets/help/help_widgets.dart';
import '../ajuda/ajuda_screen.dart';
import '../../providers/financial_security_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_card.dart';
import '../curriculo/curriculo_screen.dart';
import '../financas/desbloquear_financas_screen.dart';
import '../financas/relatorio_financeiro_sheet.dart';
import '../insumos/insumos_screen.dart';
import '../notificacoes/notificacoes_screen.dart';
import '../safras/safras_screen.dart';
import 'editar_perfil_screen.dart';
import 'protecao_financeira_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final themeProvider = context.watch<ThemeProvider>();

    final financialSecurity = context.watch<FinancialSecurityProvider>();

    final usuario = auth.usuario;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final localizacao = _montarLocalizacao(usuario.cidade, usuario.estado);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [HelpButton(topic: HelpTopics.perfil)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          125,
        ),
        children: [
          _CabecalhoPerfil(
            nome: usuario.nome,
            email: usuario.email,
            localizacao: localizacao,
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ==================================================
          // MINHA CONTA
          // ==================================================
          const _TituloSecao(titulo: 'Minha conta'),

          const SizedBox(height: AppSpacing.sm),

          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ItemPerfil(
                  icone: Icons.person_outline_rounded,
                  titulo: 'Editar perfil',
                  subtitulo: 'Nome, telefone e localização',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) {
                          return const EditarPerfilScreen();
                        },
                      ),
                    );
                  },
                ),

                const Divider(),

                _ItemPerfil(
                  icone: Icons.notifications_none_rounded,
                  titulo: 'Notificações',
                  subtitulo: 'Veja os avisos do Safra+',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) {
                          return const NotificacoesScreen();
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ==================================================
          // PRODUÇÃO
          // ==================================================
          const _TituloSecao(titulo: 'Produção'),

          const SizedBox(height: AppSpacing.sm),

          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ItemPerfil(
                  icone: Icons.event_note_outlined,
                  titulo: 'Safras',
                  subtitulo: 'Períodos de produção e seus resultados',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) {
                          return const SafrasScreen();
                        },
                      ),
                    );
                  },
                ),

                const Divider(),

                _ItemPerfil(
                  icone: Icons.science_outlined,
                  titulo: 'Insumos',
                  subtitulo: 'Fertilizantes, defensivos, sementes e outros',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) {
                          return const InsumosScreen();
                        },
                      ),
                    );
                  },
                ),

                const Divider(),

                _ItemPerfil(
                  icone: Icons.picture_as_pdf_outlined,
                  titulo: 'Currículo agrícola',
                  subtitulo: 'Gere um PDF para clientes e parceiros',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) {
                          return const CurriculoScreen();
                        },
                      ),
                    );
                  },
                ),

                const Divider(),

                HelpTarget(
                  id: 'perfil.relatorio',
                  child: _ItemPerfil(
                    icone: Icons.assessment_outlined,
                    titulo: 'Relatório financeiro',
                    subtitulo: 'PDF ou Excel com receitas, despesas e lucro',
                    onTap: () {
                      _abrirRelatorio(context);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ==================================================
          // PREFERÊNCIAS
          // ==================================================
          const _TituloSecao(titulo: 'Preferências'),

          const SizedBox(height: AppSpacing.sm),

          AppCard(
            padding: EdgeInsets.zero,
            child: _ItemPerfil(
              icone: Icons.palette_outlined,
              titulo: 'Aparência',
              subtitulo: _textoAparencia(themeProvider.preferencia),
              onTap: () {
                _abrirSeletorTema(context);
              },
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ==================================================
          // PRIVACIDADE E SEGURANÇA
          // ==================================================
          const _TituloSecao(titulo: 'Privacidade e segurança'),

          const SizedBox(height: AppSpacing.sm),

          AppCard(
            padding: EdgeInsets.zero,
            child: _ItemPerfil(
              icone: financialSecurity.protecaoAtiva
                  ? Icons.lock_rounded
                  : Icons.lock_open_rounded,
              titulo: 'Proteção financeira',
              subtitulo: financialSecurity.protecaoAtiva
                  ? 'Ativada'
                  : 'Desativada',
              cor: financialSecurity.protecaoAtiva
                  ? Theme.of(context).colorScheme.primary
                  : null,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) {
                      return const ProtecaoFinanceiraScreen();
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ==================================================
          // APLICATIVO
          // ==================================================
          const _TituloSecao(titulo: 'Aplicativo'),

          const SizedBox(height: AppSpacing.sm),

          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                HelpTarget(
                  id: 'perfil.tour',
                  child: _ItemPerfil(
                    icone: Icons.route_outlined,
                    titulo: 'Refazer o tour',
                    subtitulo: 'Veja novamente o guia do aplicativo',
                    onTap: () {
                      context.read<HelpProvider>().iniciar(
                        HelpTopics.inicial,
                      );
                    },
                  ),
                ),

                const Divider(),

                HelpTarget(
                  id: 'perfil.ajuda',
                  child: _ItemPerfil(
                    icone: Icons.menu_book_outlined,
                    titulo: 'Central de ajuda',
                    subtitulo: 'Explicações de cada tela',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) {
                            return const AjudaScreen();
                          },
                        ),
                      );
                    },
                  ),
                ),

                const Divider(),

                _ItemPerfil(
                  icone: Icons.info_outline_rounded,
                  titulo: 'Sobre o Safra+',
                  subtitulo: 'Informações sobre o aplicativo',
                  onTap: () {
                    _mostrarSobre(context);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ==================================================
          // SAIR
          // ==================================================
          AppCard(
            padding: EdgeInsets.zero,
            child: _ItemPerfil(
              icone: Icons.logout_rounded,
              titulo: 'Sair da conta',
              subtitulo: 'Encerrar a sessão neste dispositivo',
              cor: Theme.of(context).colorScheme.error,
              mostrarSeta: false,
              onTap: () {
                _confirmarSaida(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _abrirRelatorio(BuildContext context) async {
    final security = context.read<FinancialSecurityProvider>();

    if (security.precisaDesbloquear) {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) {
            return const DesbloquearFinancasScreen();
          },
        ),
      );

      if (!context.mounted) {
        return;
      }

      if (ok != true ||
          !context.read<FinancialSecurityProvider>().desbloqueado) {
        return;
      }
    }

    RelatorioFinanceiroSheet.abrir(context);
  }

  static String? _montarLocalizacao(String? cidade, String? estado) {
    final cidadeLimpa = cidade?.trim() ?? '';

    final estadoLimpo = estado?.trim() ?? '';

    if (cidadeLimpa.isEmpty && estadoLimpo.isEmpty) {
      return null;
    }

    if (cidadeLimpa.isEmpty) {
      return estadoLimpo;
    }

    if (estadoLimpo.isEmpty) {
      return cidadeLimpa;
    }

    return '$cidadeLimpa - $estadoLimpo';
  }

  static String _textoAparencia(PreferenciaTema preferencia) {
    switch (preferencia) {
      case PreferenciaTema.sistema:
        return 'Usar configuração do dispositivo';

      case PreferenciaTema.claro:
        return 'Tema claro';

      case PreferenciaTema.escuro:
        return 'Tema escuro';
    }
  }

  static Future<void> _abrirSeletorTema(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return const _SeletorTema();
      },
    );
  }

  static Future<void> _mostrarSobre(BuildContext context) async {
    final esquema = Theme.of(context).colorScheme;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.spa_rounded, color: esquema.primary, size: 40),
          title: const Text('Safra+', textAlign: TextAlign.center),
          content: const Text(
            'Aplicativo para organização da produção agrícola, '
            'acompanhamento de plantações, tarefas, colheitas e finanças.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }

  static Future<void> _confirmarSaida(BuildContext context) async {
    final esquema = Theme.of(context).colorScheme;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.logout_rounded, color: esquema.error),
          title: const Text('Sair da conta?'),
          content: const Text('Você será direcionado para a tela de login.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(foregroundColor: esquema.error),
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !context.mounted) {
      return;
    }

    /*
     * Ao sair da conta também bloqueamos
     * novamente as informações financeiras.
     *
     * A proteção continua configurada,
     * mas uma nova sessão precisará informar
     * o PIN para visualizar os dados.
     */
    context.read<FinancialSecurityProvider>().bloquear();

    await context.read<AuthProvider>().sair();
  }
}

// ============================================================
// CABEÇALHO DO PERFIL
// ============================================================

class _CabecalhoPerfil extends StatelessWidget {
  final String nome;
  final String email;
  final String? localizacao;

  const _CabecalhoPerfil({
    required this.nome,
    required this.email,
    required this.localizacao,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final letra = nome.trim().isEmpty ? 'S' : nome.trim()[0].toUpperCase();

    return AppCard(
      raio: AppRadius.lg,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: esquema.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              letra,
              style: TextStyle(
                color: esquema.primary,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.lg),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleLarge,
                ),

                const SizedBox(height: 3),

                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall,
                ),

                if (localizacao != null) ...[
                  const SizedBox(height: 7),

                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: esquema.primary,
                      ),

                      const SizedBox(width: 4),

                      Expanded(
                        child: Text(
                          localizacao!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: esquema.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TÍTULO DA SEÇÃO
// ============================================================

class _TituloSecao extends StatelessWidget {
  final String titulo;

  const _TituloSecao({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Text(
      titulo,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

// ============================================================
// ITEM DO PERFIL
// ============================================================

class _ItemPerfil extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? subtitulo;
  final VoidCallback onTap;

  final Color? cor;
  final bool mostrarSeta;

  const _ItemPerfil({
    required this.icone,
    required this.titulo,
    required this.onTap,
    this.subtitulo,
    this.cor,
    this.mostrarSeta = true,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final corPrincipal = cor ?? esquema.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: corPrincipal.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icone, color: corPrincipal, size: 21),
            ),

            const SizedBox(width: AppSpacing.md),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: tema.textTheme.titleMedium?.copyWith(color: cor),
                  ),

                  if (subtitulo != null) ...[
                    const SizedBox(height: 2),

                    Text(subtitulo!, style: tema.textTheme.bodySmall),
                  ],
                ],
              ),
            ),

            if (mostrarSeta)
              Icon(Icons.chevron_right_rounded, color: esquema.outline),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SELETOR DE TEMA
// ============================================================

class _SeletorTema extends StatelessWidget {
  const _SeletorTema();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            10,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Aparência', style: theme.textTheme.titleLarge),

                        const SizedBox(height: 3),

                        Text(
                          'Escolha como o Safra+ deve aparecer neste dispositivo.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'Fechar',
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              _OpcaoTema(
                icone: Icons.phone_android_rounded,
                titulo: 'Sistema',
                subtitulo: 'Acompanhar a configuração do dispositivo',
                selecionada:
                    themeProvider.preferencia == PreferenciaTema.sistema,
                onTap: () {
                  themeProvider.alterarTema(PreferenciaTema.sistema);
                },
              ),

              const SizedBox(height: AppSpacing.sm),

              _OpcaoTema(
                icone: Icons.light_mode_rounded,
                titulo: 'Claro',
                subtitulo: 'Usar sempre o tema claro',
                selecionada: themeProvider.preferencia == PreferenciaTema.claro,
                onTap: () {
                  themeProvider.alterarTema(PreferenciaTema.claro);
                },
              ),

              const SizedBox(height: AppSpacing.sm),

              _OpcaoTema(
                icone: Icons.dark_mode_rounded,
                titulo: 'Escuro',
                subtitulo: 'Usar sempre o tema escuro',
                selecionada:
                    themeProvider.preferencia == PreferenciaTema.escuro,
                onTap: () {
                  themeProvider.alterarTema(PreferenciaTema.escuro);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpcaoTema extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String subtitulo;
  final bool selecionada;
  final VoidCallback onTap;

  const _OpcaoTema({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.selecionada,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final corPrincipal = theme.colorScheme.primary;

    return Material(
      color: selecionada
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selecionada
                  ? corPrincipal.withValues(alpha: 0.55)
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: corPrincipal.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icone, color: corPrincipal),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: theme.textTheme.titleMedium),

                    const SizedBox(height: 2),

                    Text(subtitulo, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              Icon(
                selecionada
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selecionada ? corPrincipal : theme.colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
