import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/help/help_topics.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../core/utils/formatters.dart';
import '../../models/tarefa.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tarefa_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/help/help_widgets.dart';
import '../../widgets/status_badge.dart';
import 'nova_tarefa_screen.dart';

class TarefasScreen extends StatefulWidget {
  const TarefasScreen({super.key});

  @override
  State<TarefasScreen> createState() => _TarefasScreenState();
}

class _TarefasScreenState extends State<TarefasScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarTarefas();
    });
  }

  Future<void> _carregarTarefas() async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    await context.read<TarefaProvider>().carregar(usuario.id!);
  }

  Future<void> _abrirNovaTarefa() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return const NovaTarefaScreen();
        },
      ),
    );

    if (!mounted) {
      return;
    }

    await _carregarTarefas();
  }

  Future<void> _editarTarefa(Tarefa tarefa) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return NovaTarefaScreen(existente: tarefa);
        },
      ),
    );

    if (!mounted) {
      return;
    }

    await _carregarTarefas();
  }

  Future<void> _alternarConclusao(Tarefa tarefa, bool concluida) async {
    final tarefaAtualizada = Tarefa(
      id: tarefa.id,
      usuarioId: tarefa.usuarioId,
      plantacaoId: tarefa.plantacaoId,
      titulo: tarefa.titulo,
      descricao: tarefa.descricao,
      data: tarefa.data,
      status: concluida
          ? StatusTarefa.concluida
          : _statusAoReabrir(tarefa.data),
      prioridade: tarefa.prioridade,
      nomePlantacao: tarefa.nomePlantacao,
    );

    await context.read<TarefaProvider>().salvar(tarefaAtualizada);
  }

  StatusTarefa _statusAoReabrir(DateTime prazo) {
    final agora = DateTime.now();

    final hoje = DateTime(agora.year, agora.month, agora.day);

    final prazoSemHorario = DateTime(prazo.year, prazo.month, prazo.day);

    if (prazoSemHorario.isBefore(hoje)) {
      return StatusTarefa.atrasada;
    }

    return StatusTarefa.pendente;
  }

  Future<void> _excluirTarefa(Tarefa tarefa) async {
    final confirmar = await confirmarExclusao(
      context,
      titulo: 'Excluir tarefa?',
      mensagem: 'A tarefa "${tarefa.titulo}" será removida permanentemente.',
    );

    if (!confirmar || !mounted) {
      return;
    }

    await context.read<TarefaProvider>().excluir(tarefa);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TarefaProvider>();

    final tema = Theme.of(context);

    if (provider.itens.isEmpty) {
      return Scaffold(
        backgroundColor: tema.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Tarefas'),
          actions: [HelpButton(topic: HelpTopics.tarefas)],
        ),
        body: Padding(
          padding: const EdgeInsets.only(bottom: 90),
          child: HelpTarget(
            id: 'tarefas.nova',
            child: EmptyState(
              icon: Icons.task_alt_outlined,
              titulo: 'Tudo organizado por aqui',
              mensagem: 'Crie uma tarefa, defina um prazo e deixe o Safra+ acompanhar o vencimento para você.',
              botao: 'Criar tarefa',
              acao: _abrirNovaTarefa,
            ),
          ),
        ),
      );
    }

    final pendentes = provider.itens.where((tarefa) {
      return tarefa.status != StatusTarefa.concluida;
    }).length;

    final atrasadas = provider.itens.where((tarefa) {
      return tarefa.status == StatusTarefa.atrasada;
    }).length;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Tarefas'),
        actions: [HelpButton(topic: HelpTopics.tarefas)],
      ),
      body: RefreshIndicator(
        onRefresh: _carregarTarefas,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            125,
          ),
          children: [
            _CabecalhoTarefas(
              pendentes: pendentes,
              atrasadas: atrasadas,
              onNovaTarefa: _abrirNovaTarefa,
            ),

            const SizedBox(height: AppSpacing.xl),

            ...provider.itens.indexed.map((entrada) {
              final indice = entrada.$1;
              final tarefa = entrada.$2;

              final card = _TarefaCard(
                tarefa: tarefa,
                onConclusao: (valor) {
                  _alternarConclusao(tarefa, valor);
                },
                onEditar: () {
                  _editarTarefa(tarefa);
                },
                onExcluir: () {
                  _excluirTarefa(tarefa);
                },
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                // Só o primeiro card recebe o alvo (id único).
                child: indice == 0
                    ? HelpTarget(id: 'tarefas.lista', child: card)
                    : card,
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// CABEÇALHO
// ============================================================

class _CabecalhoTarefas extends StatelessWidget {
  final int pendentes;
  final int atrasadas;

  final VoidCallback onNovaTarefa;

  const _CabecalhoTarefas({
    required this.pendentes,
    required this.atrasadas,
    required this.onNovaTarefa,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Seus próximos trabalhos',
                style: tema.textTheme.headlineSmall,
              ),

              const SizedBox(height: 4),

              Text(_resumo(), style: tema.textTheme.bodySmall),
            ],
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        HelpTarget(
          id: 'tarefas.nova',
          child: FilledButton.icon(
            onPressed: onNovaTarefa,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Nova'),
          ),
        ),
      ],
    );
  }

  String _resumo() {
    if (atrasadas > 0) {
      if (atrasadas == 1) {
        return '1 tarefa precisa de atenção.';
      }

      return '$atrasadas tarefas precisam de atenção.';
    }

    if (pendentes == 0) {
      return 'Nenhuma tarefa pendente.';
    }

    if (pendentes == 1) {
      return '1 tarefa pendente.';
    }

    return '$pendentes tarefas pendentes.';
  }
}

// ============================================================
// CARD DE TAREFA
// ============================================================

class _TarefaCard extends StatelessWidget {
  final Tarefa tarefa;

  final ValueChanged<bool> onConclusao;

  final VoidCallback onEditar;

  final VoidCallback onExcluir;

  const _TarefaCard({
    required this.tarefa,
    required this.onConclusao,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final concluida = tarefa.status == StatusTarefa.concluida;

    final visualPrazo = _calcularVisualPrazo(context);

    final visualPrioridade = _calcularVisualPrioridade(context);

    return AppCard(
      raio: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Checkbox(
              value: concluida,
              onChanged: (valor) {
                onConclusao(valor ?? false);
              },
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tarefa.titulo,
                  style: tema.textTheme.titleMedium?.copyWith(
                    decoration: concluida ? TextDecoration.lineThrough : null,
                    color: concluida
                        ? tema.textTheme.bodySmall?.color
                        : esquema.onSurface,
                  ),
                ),

                if (tarefa.nomePlantacao != null) ...[
                  const SizedBox(height: 7),

                  Row(
                    children: [
                      Icon(
                        Icons.eco_outlined,
                        size: 16,
                        color: esquema.outline,
                      ),

                      const SizedBox(width: 5),

                      Expanded(
                        child: Text(
                          tarefa.nomePlantacao!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 16,
                      color: visualPrazo.cor,
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        'Prazo: ${Fmt.data(tarefa.data)}',
                        style: TextStyle(
                          color: visualPrazo.cor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    StatusBadge(
                      texto: visualPrazo.texto,
                      cor: visualPrazo.cor,
                      icone: visualPrazo.icone,
                    ),

                    StatusBadge(
                      texto: tarefa.prioridade.valor,
                      cor: visualPrioridade.cor,
                      icone: visualPrioridade.icone,
                    ),
                  ],
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            tooltip: 'Opções',
            color: esquema.surface,
            iconColor: esquema.onSurface,
            onSelected: (opcao) {
              if (opcao == 'editar') {
                onEditar();
              }

              if (opcao == 'excluir') {
                onExcluir();
              }
            },
            itemBuilder: (context) {
              return [
                PopupMenuItem<String>(
                  value: 'editar',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, color: esquema.onSurface),

                      const SizedBox(width: 8),

                      const Text('Editar'),
                    ],
                  ),
                ),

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
    );
  }

  _VisualTarefa _calcularVisualPrazo(BuildContext context) {
    final tema = Theme.of(context);

    final escuro = tema.brightness == Brightness.dark;

    if (tarefa.status == StatusTarefa.concluida) {
      return _VisualTarefa(
        texto: 'Concluída',
        cor: tema.colorScheme.primary,
        icone: Icons.check_rounded,
      );
    }

    final agora = DateTime.now();

    final hoje = DateTime(agora.year, agora.month, agora.day);

    final prazo = DateTime(
      tarefa.data.year,
      tarefa.data.month,
      tarefa.data.day,
    );

    final dias = prazo.difference(hoje).inDays;

    if (dias < 0) {
      final atraso = dias.abs();

      return _VisualTarefa(
        texto: atraso == 1 ? '1 dia atrasada' : '$atraso dias atrasada',
        cor: tema.colorScheme.error,
        icone: Icons.warning_amber_rounded,
      );
    }

    if (dias == 0) {
      return _VisualTarefa(
        texto: 'Vence hoje',
        cor: escuro ? AppColors.darkAccent : AppColors.accent,
        icone: Icons.today_rounded,
      );
    }

    if (dias == 1) {
      return _VisualTarefa(
        texto: 'Vence amanhã',
        cor: escuro ? AppColors.darkInfo : AppColors.info,
        icone: Icons.schedule_rounded,
      );
    }

    return _VisualTarefa(
      texto: 'Faltam $dias dias',
      cor: tema.colorScheme.primary,
      icone: Icons.schedule_rounded,
    );
  }

  _VisualTarefa _calcularVisualPrioridade(BuildContext context) {
    final tema = Theme.of(context);

    final escuro = tema.brightness == Brightness.dark;

    switch (tarefa.prioridade) {
      case PrioridadeTarefa.baixa:
        return _VisualTarefa(
          texto: 'Baixa',
          cor: tema.colorScheme.primary,
          icone: Icons.arrow_downward_rounded,
        );

      case PrioridadeTarefa.media:
        return _VisualTarefa(
          texto: 'Média',
          cor: escuro ? AppColors.darkAccent : AppColors.accent,
          icone: Icons.remove_rounded,
        );

      case PrioridadeTarefa.alta:
        return _VisualTarefa(
          texto: 'Alta',
          cor: tema.colorScheme.error,
          icone: Icons.arrow_upward_rounded,
        );
    }
  }
}

class _VisualTarefa {
  final String texto;

  final Color cor;

  final IconData icone;

  const _VisualTarefa({
    required this.texto,
    required this.cor,
    required this.icone,
  });
}
