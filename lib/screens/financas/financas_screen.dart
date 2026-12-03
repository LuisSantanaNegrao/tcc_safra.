import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculos_financeiros.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/status_financa.dart';
import '../../models/financa.dart';
import '../../providers/auth_provider.dart';
import '../../providers/financa_provider.dart';
import '../../providers/financial_security_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../providers/safra_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/grafico_financas.dart';
import 'desbloquear_financas_screen.dart';
import 'nova_financa_screen.dart';
import 'relatorio_financeiro_sheet.dart';
import '../../core/help/help_topics.dart';
import '../../widgets/help/help_widgets.dart';

class FinancasScreen extends StatefulWidget {
  const FinancasScreen({super.key});

  @override
  State<FinancasScreen> createState() => _FinancasScreenState();
}

class _FinancasScreenState extends State<FinancasScreen> {
  bool _verificandoAcesso = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepararTela();
    });
  }

  Future<void> _prepararTela() async {
    final acessoLiberado = await _garantirAcesso();

    if (!mounted) {
      return;
    }

    if (!acessoLiberado) {
      Navigator.pop(context);
      return;
    }

    await _carregar();

    if (!mounted) {
      return;
    }

    setState(() {
      _verificandoAcesso = false;
    });
  }

  Future<bool> _garantirAcesso() async {
    final security = context.read<FinancialSecurityProvider>();

    if (!security.precisaDesbloquear) {
      return true;
    }

    final desbloqueado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) {
          return const DesbloquearFinancasScreen();
        },
      ),
    );

    if (!mounted) {
      return false;
    }

    return desbloqueado == true &&
        context.read<FinancialSecurityProvider>().desbloqueado;
  }

  Future<void> _carregar() async {
    /*
     * Nunca carregamos os dados financeiros
     * nesta tela enquanto a proteção exige PIN.
     */
    final security = context.read<FinancialSecurityProvider>();

    if (security.precisaDesbloquear) {
      return;
    }

    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    final financas = context.read<FinancaProvider>();
    final plantacoes = context.read<PlantacaoProvider>();
    final safras = context.read<SafraProvider>();

    await Future.wait([
      financas.carregar(usuario.id!),
      plantacoes.carregar(usuario.id!),
      safras.carregar(usuario.id!),
    ]);
  }

  Future<void> _abrirRelatorio() async {
    final acessoLiberado = await _garantirAcesso();

    if (!acessoLiberado || !mounted) {
      return;
    }

    RelatorioFinanceiroSheet.abrir(context);
  }

  Future<void> _novoLancamento() async {
    final acessoLiberado = await _garantirAcesso();

    if (!acessoLiberado || !mounted) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return const NovaFinancaScreen();
        },
      ),
    );

    if (!mounted) {
      return;
    }

    await _carregar();
  }

  Future<void> _marcarComoRealizada(Financa financa) async {
    final acessoLiberado = await _garantirAcesso();

    if (!acessoLiberado || !mounted) {
      return;
    }

    await context.read<FinancaProvider>().marcarComoRealizada(financa);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lançamento marcado como realizado.')),
    );
  }

  Future<void> _confirmarExclusao(Financa financa) async {
    final acessoLiberado = await _garantirAcesso();

    if (!acessoLiberado || !mounted) {
      return;
    }

    final esquema = Theme.of(context).colorScheme;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: esquema.error),
          title: const Text('Excluir lançamento?'),
          content: const Text(
            'Esta movimentação será removida permanentemente.',
          ),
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

    await context.read<FinancaProvider>().excluir(financa);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final security = context.watch<FinancialSecurityProvider>();

    /*
     * Proteção adicional contra exposição
     * momentânea durante rebuild.
     */
    if (_verificandoAcesso || security.precisaDesbloquear) {
      return Scaffold(
        backgroundColor: tema.scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('Finanças')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final provider = context.watch<FinancaProvider>();
    final plantacoes = context.watch<PlantacaoProvider>();
    final safras = context.watch<SafraProvider>();

    final lista = provider.filtrados;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Finanças'),
        actions: [
          HelpButton(topic: HelpTopics.financas),
          HelpTarget(
            id: 'financas.relatorio',
            child: IconButton(
              tooltip: 'Relatório financeiro',
              icon: const Icon(Icons.assessment_outlined),
              onPressed: _abrirRelatorio,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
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
            _CabecalhoFinancas(onNovo: _novoLancamento),

            const SizedBox(height: AppSpacing.lg),

            HelpTarget(
              id: 'financas.filtros',
              child: _Filtros(
                periodo: provider.periodo,
                status: provider.status,
                safraId: provider.safraId,
                safras: safras.itens
                    .where((s) => s.id != null)
                    .map((s) => MapEntry<int, String>(s.id!, s.nome))
                    .toList(),
                onSafra: provider.definirSafra,
                plantacaoId: provider.plantacaoId,
                plantacoes: plantacoes.itens
                    .where((p) => p.id != null)
                    .map((p) => MapEntry<int, String>(p.id!, p.nome))
                    .toList(),
                onPeriodo: provider.definirPeriodo,
                onStatus: provider.definirStatus,
                onPlantacao: provider.definirPlantacao,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            HelpTarget(
              id: 'financas.resumo',
              child: _ResumoFinanceiro(
                resumo: provider.resumo,
                status: provider.status,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // O gráfico só mostra valores realizados.
            if (provider.status != StatusFinanca.previsto) ...[
              HelpTarget(
                id: 'financas.grafico',
                child: GraficoFinancas(itens: provider.baseGrafico),
              ),

              const SizedBox(height: AppSpacing.xxl),
            ],

            HelpTarget(
              id: 'financas.lista',
              child: Text('Movimentações', style: tema.textTheme.titleLarge),
            ),

            const SizedBox(height: 4),

            Text(
              lista.isEmpty
                  ? 'Seus lançamentos aparecerão aqui.'
                  : lista.length == 1
                  ? '1 lançamento'
                  : '${lista.length} lançamentos',
              style: tema.textTheme.bodySmall,
            ),

            const SizedBox(height: AppSpacing.md),

            if (provider.itens.isEmpty)
              EmptyState(
                icon: Icons.payments_outlined,
                titulo: 'Nenhum lançamento',
                mensagem: 'Registre uma receita ou despesa para acompanhar os resultados da propriedade.',
                botao: 'Registrar lançamento',
                acao: _novoLancamento,
              )
            else if (lista.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Center(
                  child: Text(
                    'Nenhum lançamento com esses filtros.',
                    style: tema.textTheme.bodyMedium,
                  ),
                ),
              )
            else
              ...lista.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _LancamentoCard(
                    financa: item,
                    onRealizar: () {
                      _marcarComoRealizada(item);
                    },
                    onExcluir: () {
                      _confirmarExclusao(item);
                    },
                  ),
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

class _CabecalhoFinancas extends StatelessWidget {
  final VoidCallback onNovo;

  const _CabecalhoFinancas({required this.onNovo});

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
              Text('Resultado financeiro', style: tema.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Acompanhe receitas e despesas da sua produção.',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        HelpTarget(
          id: 'financas.novo',
          child: FilledButton.icon(
            onPressed: onNovo,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Novo'),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// FILTROS
// ============================================================

class _Filtros extends StatelessWidget {
  final PeriodoFinanceiro periodo;
  final StatusFinanca? status;
  final int? plantacaoId;
  final List<MapEntry<int, String>> plantacoes;
  final int? safraId;
  final List<MapEntry<int, String>> safras;

  final ValueChanged<PeriodoFinanceiro> onPeriodo;
  final ValueChanged<StatusFinanca?> onStatus;
  final ValueChanged<int?> onPlantacao;
  final ValueChanged<int?> onSafra;

  const _Filtros({
    required this.periodo,
    required this.status,
    required this.plantacaoId,
    required this.plantacoes,
    required this.onPeriodo,
    required this.onStatus,
    required this.onPlantacao,
    required this.safraId,
    required this.safras,
    required this.onSafra,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    final plantacaoValida = plantacoes.any((p) => p.key == plantacaoId)
        ? plantacaoId
        : null;

    final safraValida = safras.any((s) => s.key == safraId) ? safraId : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: PeriodoFinanceiro.values.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: Text(p.rotulo),
                  selected: periodo == p,
                  onSelected: (_) => onPeriodo(p),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: const Text('Todos'),
                  selected: status == null,
                  onSelected: (_) => onStatus(null),
                ),
              ),
              ...StatusFinanca.values.map((s) {
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(s.rotulo),
                    selected: status == s,
                    onSelected: (_) => onStatus(s),
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        DropdownButtonFormField<int?>(
          key: ValueKey('plantacao-$plantacaoValida-${plantacoes.length}'),
          initialValue: plantacaoValida,
          isExpanded: true,
          dropdownColor: esquema.surface,
          decoration: const InputDecoration(
            labelText: 'Plantação',
            prefixIcon: Icon(Icons.eco_outlined),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Todas as plantações'),
            ),
            ...plantacoes.map((p) {
              return DropdownMenuItem<int?>(
                value: p.key,
                child: Text(
                  p.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }),
          ],
          onChanged: onPlantacao,
        ),

        const SizedBox(height: AppSpacing.md),

        DropdownButtonFormField<int?>(
          key: ValueKey('safra-$safraValida-${safras.length}'),
          initialValue: safraValida,
          isExpanded: true,
          dropdownColor: esquema.surface,
          decoration: const InputDecoration(
            labelText: 'Safra',
            prefixIcon: Icon(Icons.event_note_outlined),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Todas as safras'),
            ),
            ...safras.map((s) {
              return DropdownMenuItem<int?>(
                value: s.key,
                child: Text(
                  s.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }),
          ],
          onChanged: onSafra,
        ),
      ],
    );
  }
}

// ============================================================
// RESUMO
// ============================================================

class _ResumoFinanceiro extends StatelessWidget {
  final ResumoFinanceiro resumo;

  /// null = todos.
  final StatusFinanca? status;

  const _ResumoFinanceiro({required this.resumo, this.status});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final escuro = tema.brightness == Brightness.dark;

    final saldo = resumo.lucroRealizadoReais;

    final mostrarRealizado = status != StatusFinanca.previsto;

    final mostrarPrevisto = status != StatusFinanca.realizado;

    final corSaldo = saldo >= 0 ? esquema.primary : esquema.error;

    return AppCard(
      raio: AppRadius.lg,
      corDeFundo: escuro
          ? esquema.surface
          : AppColors.primaryLight.withValues(alpha: 0.55),
      corDaBorda: escuro
          ? esquema.outlineVariant
          : AppColors.primary.withValues(alpha: 0.18),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          if (mostrarRealizado) ...[
            Text('Saldo realizado', style: tema.textTheme.bodySmall),

            const SizedBox(height: 5),

            Text(
              Fmt.moeda(saldo),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: corSaldo,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            Row(
              children: [
                Expanded(
                  child: _ResumoItem(
                    titulo: 'Receitas',
                    valor: resumo.receitaRealizadaReais,
                    icone: Icons.arrow_upward_rounded,
                    cor: esquema.primary,
                  ),
                ),

                const SizedBox(width: AppSpacing.sm),

                Expanded(
                  child: _ResumoItem(
                    titulo: 'Despesas',
                    valor: resumo.despesaRealizadaReais,
                    icone: Icons.arrow_downward_rounded,
                    cor: esquema.error,
                  ),
                ),
              ],
            ),
          ],

          if (mostrarRealizado && mostrarPrevisto)
            const SizedBox(height: AppSpacing.md),

          if (mostrarPrevisto)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: esquema.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: esquema.outline,
                      ),
                      const SizedBox(width: 6),
                      Text('Previsto', style: tema.textTheme.titleSmall),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _LinhaPrevista(
                    titulo: 'Receitas previstas',
                    valor: resumo.receitaPrevistaReais,
                  ),
                  _LinhaPrevista(
                    titulo: 'Despesas previstas',
                    valor: resumo.despesaPrevistaReais,
                  ),
                  _LinhaPrevista(
                    titulo: 'Resultado previsto',
                    valor: resumo.lucroPrevistoReais,
                    destaque: true,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LinhaPrevista extends StatelessWidget {
  final String titulo;
  final double valor;
  final bool destaque;

  const _LinhaPrevista({
    required this.titulo,
    required this.valor,
    this.destaque = false,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    final cor = !destaque
        ? esquema.onSurface
        : valor >= 0
        ? esquema.primary
        : esquema.error;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(titulo, style: tema.textTheme.bodySmall),
          Text(
            Fmt.moeda(valor),
            style: TextStyle(
              color: cor,
              fontSize: 13,
              fontWeight: destaque ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumoItem extends StatelessWidget {
  final String titulo;
  final double valor;
  final IconData icone;
  final Color cor;

  const _ResumoItem({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: esquema.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: esquema.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(icone, color: cor, size: 20),
          ),

          const SizedBox(height: 7),

          Text(titulo, style: tema.textTheme.bodySmall),

          const SizedBox(height: 3),

          Text(
            Fmt.moeda(valor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: cor,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// LANÇAMENTO
// ============================================================

class _LancamentoCard extends StatelessWidget {
  final Financa financa;
  final VoidCallback onRealizar;
  final VoidCallback onExcluir;

  const _LancamentoCard({
    required this.financa,
    required this.onRealizar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final receita = financa.ehReceita;

    final previsto = financa.ehPrevisto;

    final cor = receita ? esquema.primary : esquema.error;

    final dataExibida = CalculosFinanceiros.dataReferencia(financa);

    return AppCard(
      raio: AppRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              receita
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              color: cor,
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(financa.descricao, style: tema.textTheme.titleMedium),

                const SizedBox(height: 3),

                Text(financa.categoria, style: tema.textTheme.bodySmall),

                if (financa.nomePlantacao != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.eco_outlined,
                        size: 15,
                        color: esquema.outline,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          financa.nomePlantacao!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 5),

                Row(
                  children: [
                    Icon(
                      previsto
                          ? Icons.schedule_rounded
                          : Icons.calendar_today_outlined,
                      size: 14,
                      color: esquema.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      previsto
                          ? 'Previsto para ${Fmt.data(dataExibida)}'
                          : Fmt.data(dataExibida),
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${receita ? '+' : '-'} '
                        '${Fmt.moeda(financa.valor)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: previsto ? cor.withValues(alpha: 0.75) : cor,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (previsto) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: esquema.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: esquema.outlineVariant),
                        ),
                        child: Text(
                          'Previsto',
                          style: tema.textTheme.labelSmall,
                        ),
                      ),
                    ],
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
              if (opcao == 'realizar') {
                onRealizar();
              } else if (opcao == 'excluir') {
                onExcluir();
              }
            },
            itemBuilder: (context) {
              return [
                if (previsto)
                  PopupMenuItem<String>(
                    value: 'realizar',
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: esquema.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text('Marcar como realizado'),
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
}
