import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/help/help_topics.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../core/utils/formatters.dart';
import '../../models/plantacao.dart';
import '../../providers/auth_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/help/help_widgets.dart';
import '../../widgets/status_badge.dart';
import 'detalhes_plantacao_screen.dart';
import 'nova_plantacao_screen.dart';

class PlantacoesScreen extends StatefulWidget {
  const PlantacoesScreen({super.key});

  @override
  State<PlantacoesScreen> createState() => _PlantacoesScreenState();
}

class _PlantacoesScreenState extends State<PlantacoesScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregar();
    });
  }

  Future<void> _carregar() async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    await context.read<PlantacaoProvider>().carregar(usuario.id!);
  }

  Future<void> _novaPlantacao() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return const NovaPlantacaoScreen();
        },
      ),
    );

    if (!mounted) {
      return;
    }

    await _carregar();
  }

  Future<void> _abrirPlantacao(Plantacao plantacao) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return DetalhesPlantacaoScreen(p: plantacao);
        },
      ),
    );

    if (!mounted) {
      return;
    }

    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlantacaoProvider>();

    final tema = Theme.of(context);

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Plantações'),
        actions: [HelpButton(topic: HelpTopics.plantacoes)],
      ),
      body: provider.itens.isEmpty
          ? Padding(
              padding: const EdgeInsets.only(bottom: 90),
              child: HelpTarget(
                id: 'plantacoes.nova',
                child: EmptyState(
                  icon: Icons.eco_outlined,
                  titulo: 'Sua produção começa aqui',
                  mensagem: 'Cadastre sua primeira plantação para acompanhar o ciclo e receber previsões de colheita.',
                  botao: 'Criar plantação',
                  acao: _novaPlantacao,
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _carregar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  125,
                ),
                children: [
                  _CabecalhoPlantacoes(
                    totalAtivas: provider.totalAtivas,
                    onNovaPlantacao: _novaPlantacao,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  ...provider.itens.indexed.map((entrada) {
                    final indice = entrada.$1;
                    final plantacao = entrada.$2;

                    final card = _PlantacaoCard(
                      plantacao: plantacao,
                      onTap: () {
                        _abrirPlantacao(plantacao);
                      },
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      // Só o primeiro card recebe o alvo (id único).
                      child: indice == 0
                          ? HelpTarget(id: 'plantacoes.lista', child: card)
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

class _CabecalhoPlantacoes extends StatelessWidget {
  final int totalAtivas;

  final VoidCallback onNovaPlantacao;

  const _CabecalhoPlantacoes({
    required this.totalAtivas,
    required this.onNovaPlantacao,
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
              Text('Sua produção', style: tema.textTheme.headlineSmall),

              const SizedBox(height: 3),

              Text(
                totalAtivas == 1
                    ? '1 plantação ativa'
                    : '$totalAtivas plantações ativas',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        HelpTarget(
          id: 'plantacoes.nova',
          child: FilledButton.icon(
            onPressed: onNovaPlantacao,
            icon: const Icon(Icons.add_rounded, size: 19),
            label: const Text('Nova'),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// CARD
// ============================================================

class _PlantacaoCard extends StatelessWidget {
  final Plantacao plantacao;

  final VoidCallback onTap;

  const _PlantacaoCard({required this.plantacao, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final fase = _fasePlantacao(context, plantacao);

    final inicio = plantacao.colheitaInicio;

    final fim = plantacao.colheitaFim;

    return AppCard(
      onTap: onTap,
      raio: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: fase.cor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.eco_rounded, color: fase.cor),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plantacao.nome, style: tema.textTheme.titleLarge),

                    const SizedBox(height: 2),

                    Text(
                      plantacao.nomeCultura ?? 'Cultura não informada',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              Icon(Icons.chevron_right_rounded, color: esquema.outline),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          StatusBadge(texto: fase.texto, cor: fase.cor, icone: fase.icone),

          if (inicio != null && fim != null) ...[
            const SizedBox(height: AppSpacing.md),

            Text('Colheita estimada', style: tema.textTheme.bodySmall),

            const SizedBox(height: 3),

            Text(
              '${Fmt.data(inicio)} a ${Fmt.data(fim)}',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: esquema.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: plantacao.progressoTemporal,
              minHeight: 7,
              backgroundColor: esquema.primaryContainer,
              color: fase.cor,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            plantacao.status == StatusPlantacao.finalizado
                ? 'Ciclo finalizado'
                : plantacao.progressoPercentual <= 0
                ? 'Início do ciclo temporal estimado'
                : '${plantacao.progressoPercentual}% do ciclo temporal estimado',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  _FaseVisual _fasePlantacao(BuildContext context, Plantacao plantacao) {
    final tema = Theme.of(context);

    final escuro = tema.brightness == Brightness.dark;

    if (plantacao.status == StatusPlantacao.finalizado) {
      return _FaseVisual(
        texto: 'Finalizada',
        cor: tema.colorScheme.outline,
        icone: Icons.check_circle_outline,
      );
    }

    if (plantacao.passouDaJanelaColheita) {
      return _FaseVisual(
        texto: 'Verificar colheita',
        cor: tema.colorScheme.error,
        icone: Icons.warning_amber_rounded,
      );
    }

    if (plantacao.entrouNaJanelaColheita) {
      return _FaseVisual(
        texto: 'Período de colheita',
        cor: tema.colorScheme.primary,
        icone: Icons.agriculture_rounded,
      );
    }

    if (plantacao.colheitaProxima) {
      return _FaseVisual(
        texto: 'Colheita próxima',
        cor: escuro ? AppColors.darkAccent : AppColors.accent,
        icone: Icons.schedule_rounded,
      );
    }

    if (plantacao.progressoTemporal <= 0.15) {
      return _FaseVisual(
        texto: 'Plantio recente',
        cor: escuro ? AppColors.darkInfo : AppColors.info,
        icone: Icons.spa_outlined,
      );
    }

    return _FaseVisual(
      texto: 'Em desenvolvimento',
      cor: tema.colorScheme.primary,
      icone: Icons.eco_rounded,
    );
  }
}

class _FaseVisual {
  final String texto;

  final Color cor;

  final IconData icone;

  const _FaseVisual({
    required this.texto,
    required this.cor,
    required this.icone,
  });
}
