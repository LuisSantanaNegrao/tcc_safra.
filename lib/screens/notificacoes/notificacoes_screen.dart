import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/notificacao.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notificacao_provider.dart';
import '../../widgets/app_card.dart';

class NotificacoesScreen extends StatefulWidget {
  const NotificacoesScreen({super.key});

  @override
  State<NotificacoesScreen> createState() => _NotificacoesScreenState();
}

class _NotificacoesScreenState extends State<NotificacoesScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarNotificacoes();
    });
  }

  Future<void> _carregarNotificacoes() async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    await context.read<NotificacaoProvider>().carregar(usuario.id!);
  }

  Future<void> _marcarTodasComoLidas() async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    await context.read<NotificacaoProvider>().marcarTodasComoLidas(usuario.id!);
  }

  Future<void> _confirmarExclusao(Notificacao notificacao) async {
    final esquema = Theme.of(context).colorScheme;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: esquema.error),
          title: const Text('Excluir notificação?'),
          content: const Text('Esta notificação será removida da lista.'),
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
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) {
      return;
    }

    await context.read<NotificacaoProvider>().excluir(notificacao);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificacaoProvider>();

    final tema = Theme.of(context);

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Notificações'),
        actions: [
          if (provider.quantidadeNaoLidas > 0)
            TextButton(
              onPressed: _marcarTodasComoLidas,
              child: const Text('Marcar lidas'),
            ),
        ],
      ),
      body: _conteudo(provider),
    );
  }

  Widget _conteudo(NotificacaoProvider provider) {
    if (provider.carregando && provider.notificacoes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.notificacoes.isEmpty) {
      return RefreshIndicator(
        onRefresh: _carregarNotificacoes,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.68,
              child: const _EstadoVazio(),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarNotificacoes,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        itemCount: provider.notificacoes.length,
        separatorBuilder: (context, index) {
          return const SizedBox(height: AppSpacing.sm);
        },
        itemBuilder: (context, index) {
          final notificacao = provider.notificacoes[index];

          return _NotificacaoCard(
            notificacao: notificacao,
            onTap: () {
              provider.marcarComoLida(notificacao);
            },
            onExcluir: () {
              _confirmarExclusao(notificacao);
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// CARD
// ============================================================

class _NotificacaoCard extends StatelessWidget {
  final Notificacao notificacao;

  final VoidCallback onTap;

  final VoidCallback onExcluir;

  const _NotificacaoCard({
    required this.notificacao,
    required this.onTap,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final visual = _visualNotificacao(context, notificacao.tipo);

    final corFundo = notificacao.lida
        ? esquema.surface
        : Color.alphaBlend(visual.cor.withValues(alpha: 0.08), esquema.surface);

    final corBorda = notificacao.lida
        ? esquema.outlineVariant
        : visual.cor.withValues(alpha: 0.32);

    return AppCard(
      raio: AppRadius.md,
      corDeFundo: corFundo,
      corDaBorda: corBorda,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: visual.cor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(visual.icone, color: visual.cor),
            ),

            const SizedBox(width: AppSpacing.md),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notificacao.titulo,
                          style: tema.textTheme.titleMedium?.copyWith(
                            color: esquema.onSurface,
                            fontWeight: notificacao.lida
                                ? FontWeight.w600
                                : FontWeight.w800,
                          ),
                        ),
                      ),

                      if (!notificacao.lida) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: visual.cor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    notificacao.mensagem,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: notificacao.lida
                          ? tema.textTheme.bodySmall?.color
                          : esquema.onSurface.withValues(alpha: 0.83),
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Row(
                    children: [
                      Icon(
                        Icons.schedule_outlined,
                        size: 14,
                        color: esquema.outline,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _formatarData(notificacao.dataCriacao),
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 4),

            PopupMenuButton<String>(
              tooltip: 'Opções',
              color: esquema.surface,
              iconColor: esquema.onSurface,
              padding: EdgeInsets.zero,
              onSelected: (opcao) {
                if (opcao == 'excluir') {
                  onExcluir();
                }
              },
              itemBuilder: (context) {
                return [
                  PopupMenuItem<String>(
                    value: 'excluir',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: esquema.error),
                        const SizedBox(width: 8),
                        Text('Excluir', style: TextStyle(color: esquema.error)),
                      ],
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatarData(DateTime data) {
    final agora = DateTime.now();

    final hoje = DateTime(agora.year, agora.month, agora.day);

    final dataSemHora = DateTime(data.year, data.month, data.day);

    final diferenca = dataSemHora.difference(hoje).inDays;

    final hora = data.hour.toString().padLeft(2, '0');

    final minuto = data.minute.toString().padLeft(2, '0');

    if (diferenca == 0) {
      return 'Hoje, $hora:$minuto';
    }

    if (diferenca == -1) {
      return 'Ontem, $hora:$minuto';
    }

    final dia = data.day.toString().padLeft(2, '0');

    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year}, $hora:$minuto';
  }
}

// ============================================================
// VISUAL POR TIPO
// ============================================================

class _VisualNotificacao {
  final IconData icone;
  final Color cor;

  const _VisualNotificacao({required this.icone, required this.cor});
}

_VisualNotificacao _visualNotificacao(BuildContext context, String tipo) {
  final tema = Theme.of(context);

  final esquema = tema.colorScheme;

  final escuro = tema.brightness == Brightness.dark;

  switch (tipo) {
    case 'colheita_proxima':
      return _VisualNotificacao(
        icone: Icons.notifications_active_outlined,
        cor: escuro ? AppColors.darkAccent : AppColors.accent,
      );

    case 'colheita_iniciada':
      return _VisualNotificacao(
        icone: Icons.agriculture_rounded,
        cor: esquema.primary,
      );

    case 'colheita_atrasada':
      return _VisualNotificacao(
        icone: Icons.warning_amber_rounded,
        cor: esquema.error,
      );

    case 'tarefa_hoje':
      return _VisualNotificacao(
        icone: Icons.today_rounded,
        cor: escuro ? AppColors.darkInfo : AppColors.info,
      );

    case 'tarefa_atrasada':
      return _VisualNotificacao(
        icone: Icons.assignment_late_outlined,
        cor: esquema.error,
      );

    default:
      return _VisualNotificacao(
        icone: Icons.notifications_outlined,
        cor: esquema.outline,
      );
  }
}

// ============================================================
// ESTADO VAZIO
// ============================================================

class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: esquema.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 42,
                color: esquema.primary,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            Text(
              'Nenhuma notificação',
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge,
            ),

            const SizedBox(height: AppSpacing.sm),

            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 330),
              child: Text(
                'Quando uma tarefa estiver próxima ou uma plantação chegar perto da colheita, o Safra+ avisará você aqui.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.textTheme.bodySmall?.color,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
