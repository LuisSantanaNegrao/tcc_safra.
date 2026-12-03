import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../core/utils/formatters.dart';
import '../../models/plantacao.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clima_provider.dart';
import '../../providers/financa_provider.dart';
import '../../providers/financial_security_provider.dart';
import '../../providers/notificacao_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../providers/tarefa_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/metric_card.dart';
import '../clima/clima_screen.dart';
import '../financas/desbloquear_financas_screen.dart';
import '../financas/financas_screen.dart';
import '../financas/nova_financa_screen.dart';
import '../notificacoes/notificacoes_screen.dart';
import '../plantacoes/nova_plantacao_screen.dart';
import '../tarefas/nova_tarefa_screen.dart';
import '../tarefas/tarefas_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregar();
    });
  }

  // ============================================================
  // CARREGAMENTO
  // ============================================================

  Future<void> _carregar() async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    final usuarioId = usuario.id!;

    /*
     * Os dados principais continuam sendo carregados
     * independentemente de internet.
     */
    await Future.wait([
      context.read<PlantacaoProvider>().carregar(usuarioId),
      context.read<TarefaProvider>().carregar(usuarioId),
      context.read<FinancaProvider>().carregar(usuarioId),
      context.read<NotificacaoProvider>().carregar(usuarioId),
    ]);

    if (!mounted) {
      return;
    }

    /*
     * O clima é complementar.
     *
     * ClimaProvider:
     * 1. tenta carregar o cache local;
     * 2. tenta atualizar pela internet;
     * 3. mantém o cache caso a atualização falhe.
     */
    await context.read<ClimaProvider>().carregar(
      cidade: usuario.cidade,
      estado: usuario.estado,
    );
  }

  // ============================================================
  // NAVEGAÇÃO
  // ============================================================

  Future<void> _navegar(Widget tela) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return tela;
        },
      ),
    );

    if (!mounted) {
      return;
    }

    await _carregar();
  }

  Future<void> _abrirClima() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return const ClimaScreen();
        },
      ),
    );

    if (!mounted) {
      return;
    }

    /*
     * Não precisamos recarregar plantações,
     * tarefas e finanças apenas porque o usuário
     * voltou da previsão do tempo.
     */
    setState(() {});
  }

  // ============================================================
  // PROTEÇÃO FINANCEIRA
  // ============================================================

  Future<bool> _garantirAcessoFinanceiro() async {
    final security = context.read<FinancialSecurityProvider>();

    if (!security.precisaDesbloquear) {
      return true;
    }

    final resultado = await Navigator.push<bool>(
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

    return resultado == true &&
        context.read<FinancialSecurityProvider>().desbloqueado;
  }

  Future<void> _abrirFinancas() async {
    final permitido = await _garantirAcessoFinanceiro();

    if (!permitido || !mounted) {
      return;
    }

    await _navegar(const FinancasScreen());
  }

  Future<void> _abrirNovoLancamento(TipoFinanca tipo) async {
    final permitido = await _garantirAcessoFinanceiro();

    if (!permitido || !mounted) {
      return;
    }

    await _navegar(NovaFinancaScreen(tipoInicial: tipo));
  }

  // ============================================================
  // PLANTAÇÃO
  // ============================================================

  Plantacao? _proximaPlantacao(List<Plantacao> plantacoes) {
    final agora = DateTime.now();

    final hoje = DateTime(agora.year, agora.month, agora.day);

    final candidatas = plantacoes.where((plantacao) {
      if (plantacao.status == StatusPlantacao.finalizado) {
        return false;
      }

      if (plantacao.colheitaInicio == null) {
        return false;
      }

      final fim = plantacao.colheitaFim;

      if (fim != null) {
        final fimSemHorario = DateTime(fim.year, fim.month, fim.day);

        if (fimSemHorario.isBefore(hoje)) {
          return false;
        }
      }

      return true;
    }).toList();

    if (candidatas.isEmpty) {
      return null;
    }

    candidatas.sort((primeira, segunda) {
      return primeira.colheitaInicio!.compareTo(segunda.colheitaInicio!);
    });

    return candidatas.first;
  }

  // ============================================================
  // SAUDAÇÃO
  // ============================================================

  String _saudacao() {
    final hora = DateTime.now().hour;

    if (hora < 12) {
      return 'Bom dia';
    }

    if (hora < 18) {
      return 'Boa tarde';
    }

    return 'Boa noite';
  }

  String _primeiroNome(String nome) {
    final nomeLimpo = nome.trim();

    if (nomeLimpo.isEmpty) {
      return 'Produtor';
    }

    return nomeLimpo.split(' ').first;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final auth = context.watch<AuthProvider>();

    final plantacoes = context.watch<PlantacaoProvider>();

    final tarefas = context.watch<TarefaProvider>();

    final financas = context.watch<FinancaProvider>();

    final notificacoes = context.watch<NotificacaoProvider>();

    final financialSecurity = context.watch<FinancialSecurityProvider>();

    final climaProvider = context.watch<ClimaProvider>();

    final usuario = auth.usuario;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tarefasAtrasadas = tarefas.itens.where((tarefa) {
      return tarefa.status == StatusTarefa.atrasada;
    }).length;

    final tarefasPendentes = tarefas.itens.where((tarefa) {
      return tarefa.status != StatusTarefa.concluida;
    }).length;

    final plantacoesAtivas = plantacoes.totalAtivas;

    final proximaColheita = _proximaPlantacao(plantacoes.itens);

    final valoresProtegidos = financialSecurity.precisaDesbloquear;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      body: RefreshIndicator(
        color: tema.colorScheme.primary,
        onRefresh: _carregar,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ==================================================
            // CABEÇALHO
            // ==================================================

            SliverToBoxAdapter(
              child: _CabecalhoDashboard(
                nome: _primeiroNome(usuario.nome),
                saudacao: _saudacao(),
                quantidadeNotificacoes: notificacoes.quantidadeNaoLidas,
                aoAbrirNotificacoes: () {
                  _navegar(const NotificacoesScreen());
                },
              ),
            ),

            // ==================================================
            // PRIORIDADE
            // ==================================================
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  14,
                  AppSpacing.lg,
                  0,
                ),
                child: _construirPrioridade(
                  quantidadeTarefasAtrasadas: tarefasAtrasadas,
                  proximaColheita: proximaColheita,
                ),
              ),
            ),

            // ==================================================
            // CONTEÚDO
            // ==================================================
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                138,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ==========================================
                  // MÉTRICAS
                  // ==========================================

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 136,
                          child: MetricCard(
                            titulo: 'Plantações ativas',
                            valor: '$plantacoesAtivas',
                            icone: Icons.eco_outlined,
                            cor: tema.colorScheme.primary,
                          ),
                        ),
                      ),

                      const SizedBox(width: AppSpacing.md),

                      Expanded(
                        child: SizedBox(
                          height: 136,
                          child: MetricCard(
                            titulo: 'Tarefas pendentes',
                            valor: '$tarefasPendentes',
                            icone: Icons.task_alt_outlined,
                            cor: tarefasAtrasadas > 0
                                ? tema.colorScheme.error
                                : _corInfo(context),
                            onTap: () {
                              _navegar(const TarefasScreen());
                            },
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // ==========================================
                  // RESULTADO FINANCEIRO
                  // ==========================================
                  if (valoresProtegidos)
                    _CardResultadoProtegido(onTap: _abrirFinancas)
                  else
                    _CardResultadoFinanceiro(
                      saldo: financas.saldo,
                      receitas: financas.receitas,
                      despesas: financas.despesas,
                      onTap: _abrirFinancas,
                    ),

                  const SizedBox(height: AppSpacing.md),

                  // ==========================================
                  // CLIMA
                  // ==========================================
                  _CardClimaDashboard(
                    provider: climaProvider,
                    possuiLocalizacao:
                        (usuario.cidade?.trim().isNotEmpty ?? false) &&
                        (usuario.estado?.trim().isNotEmpty ?? false),
                    onTap: _abrirClima,
                    onAtualizar: () {
                      climaProvider.carregar(
                        cidade: usuario.cidade,
                        estado: usuario.estado,
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // ==========================================
                  // AÇÕES RÁPIDAS
                  // ==========================================
                  Text('Ações rápidas', style: tema.textTheme.titleLarge),

                  const SizedBox(height: AppSpacing.md),

                  _AcoesRapidas(
                    aoTocarPlantacao: () {
                      _navegar(const NovaPlantacaoScreen());
                    },
                    aoTocarTarefa: () {
                      _navegar(const NovaTarefaScreen());
                    },
                    aoTocarReceita: () {
                      _abrirNovoLancamento(TipoFinanca.receita);
                    },
                    aoTocarDespesa: () {
                      _abrirNovoLancamento(TipoFinanca.despesa);
                    },
                    financasProtegidas: valoresProtegidos,
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _corInfo(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkInfo
        : AppColors.info;
  }

  Widget _construirPrioridade({
    required int quantidadeTarefasAtrasadas,
    required Plantacao? proximaColheita,
  }) {
    if (quantidadeTarefasAtrasadas > 0) {
      return _CardAtencao(
        quantidade: quantidadeTarefasAtrasadas,
        onTap: () {
          _navegar(const TarefasScreen());
        },
      );
    }

    if (proximaColheita != null) {
      return _CardColheita(
        plantacao: proximaColheita,
        destaque:
            proximaColheita.colheitaProxima ||
            proximaColheita.entrouNaJanelaColheita,
      );
    }

    return const _CardTudoTranquilo();
  }
}

// ============================================================
// CABEÇALHO
// ============================================================

class _CabecalhoDashboard extends StatelessWidget {
  final String nome;
  final String saudacao;
  final int quantidadeNotificacoes;
  final VoidCallback aoAbrirNotificacoes;

  const _CabecalhoDashboard({
    required this.nome,
    required this.saudacao,
    required this.quantidadeNotificacoes,
    required this.aoAbrirNotificacoes,
  });

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;

    final fundo = escuro ? const Color(0xFF1E5B35) : AppColors.primaryDark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            2,
            AppSpacing.lg,
            18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.spa_rounded,
                          color: Color(0xFFDDF2E3),
                          size: 21,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Safra+',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _BotaoNotificacoesTopo(
                    quantidade: quantidadeNotificacoes,
                    onPressed: aoAbrirNotificacoes,
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Text(
                '$saudacao, $nome 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),

              const SizedBox(height: 3),

              const Text(
                'Veja o que precisa de atenção hoje.',
                style: TextStyle(
                  color: Color(0xFFD5E8DA),
                  fontSize: 13,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotaoNotificacoesTopo extends StatelessWidget {
  final int quantidade;
  final VoidCallback onPressed;

  const _BotaoNotificacoesTopo({
    required this.quantidade,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                color: Colors.white,
                size: 22,
              ),

              if (quantidade > 0)
                Positioned(
                  right: -1,
                  top: -1,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      quantidade > 9 ? '9+' : '$quantidade',
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ATENÇÃO
// ============================================================

class _CardAtencao extends StatelessWidget {
  final int quantidade;
  final VoidCallback onTap;

  const _CardAtencao({required this.quantidade, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final escuro = tema.brightness == Brightness.dark;

    final fundo = escuro
        ? esquema.error.withValues(alpha: 0.10)
        : const Color(0xFFFFF8F5);

    return AppCard(
      raio: AppRadius.lg,
      corDeFundo: fundo,
      corDaBorda: esquema.error.withValues(alpha: escuro ? 0.35 : 0.25),
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: esquema.error.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(Icons.warning_amber_rounded, color: esquema.error),
          ),

          const SizedBox(width: AppSpacing.md),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Atenção',
                  style: TextStyle(
                    color: esquema.error,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  quantidade == 1
                      ? '1 tarefa está atrasada.'
                      : '$quantidade tarefas estão atrasadas.',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: esquema.onSurface,
                  ),
                ),
              ],
            ),
          ),

          Icon(Icons.chevron_right, color: esquema.error),
        ],
      ),
    );
  }
}

// ============================================================
// COLHEITA
// ============================================================

class _CardColheita extends StatelessWidget {
  final Plantacao plantacao;
  final bool destaque;

  const _CardColheita({required this.plantacao, required this.destaque});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final escuro = tema.brightness == Brightness.dark;

    final corColheita = escuro ? AppColors.darkAccent : AppColors.accent;

    final inicio = plantacao.colheitaInicio;

    final fim = plantacao.colheitaFim;

    final dias = plantacao.diasParaInicioColheita;

    return AppCard(
      raio: AppRadius.lg,
      corDaBorda: destaque
          ? corColheita.withValues(alpha: 0.40)
          : esquema.outlineVariant,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: corColheita.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.agriculture_rounded,
                  color: corColheita,
                  size: 24,
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destaque ? 'Colheita se aproximando' : 'Próxima colheita',
                      style: tema.textTheme.titleMedium?.copyWith(
                        color: esquema.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      plantacao.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleMedium,
                    ),

                    Text(
                      plantacao.nomeCultura ?? 'Cultura não informada',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (inicio != null && fim != null) ...[
            const SizedBox(height: AppSpacing.md),

            Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: corColheita,
                  size: 18,
                ),

                const SizedBox(width: 7),

                Expanded(
                  child: Text(
                    '${Fmt.data(inicio)} a ${Fmt.data(fim)}',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: corColheita,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (dias != null) ...[
            const SizedBox(height: 5),

            Text(_textoPrazo(plantacao, dias), style: tema.textTheme.bodySmall),
          ],

          const SizedBox(height: AppSpacing.sm),

          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: plantacao.progressoTemporal,
              minHeight: 6,
              backgroundColor: esquema.primaryContainer,
              color: destaque ? corColheita : esquema.primary,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            plantacao.progressoPercentual <= 0
                ? 'Início do ciclo temporal estimado'
                : '${plantacao.progressoPercentual}% do ciclo temporal estimado',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _textoPrazo(Plantacao plantacao, int dias) {
    if (plantacao.entrouNaJanelaColheita && !plantacao.passouDaJanelaColheita) {
      return 'Dentro da janela estimada de colheita.';
    }

    if (dias == 0) {
      return 'A janela estimada começa hoje.';
    }

    if (dias == 1) {
      return 'A janela estimada começa amanhã.';
    }

    if (dias > 1) {
      return 'Faltam aproximadamente $dias dias.';
    }

    return 'Verifique a situação da colheita.';
  }
}

// ============================================================
// TUDO TRANQUILO
// ============================================================

class _CardTudoTranquilo extends StatelessWidget {
  const _CardTudoTranquilo();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    return AppCard(
      raio: AppRadius.lg,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: esquema.primaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              color: esquema.primary,
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tudo organizado por aqui',
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  'Nenhuma tarefa atrasada ou colheita próxima exige atenção agora.',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CLIMA NO DASHBOARD
// ============================================================

class _CardClimaDashboard extends StatelessWidget {
  final ClimaProvider provider;

  final bool possuiLocalizacao;

  final VoidCallback onTap;

  final VoidCallback onAtualizar;

  const _CardClimaDashboard({
    required this.provider,
    required this.possuiLocalizacao,
    required this.onTap,
    required this.onAtualizar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final clima = provider.clima;

    if (!possuiLocalizacao) {
      return AppCard(
        raio: AppRadius.lg,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: esquema.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.location_off_outlined, color: esquema.primary),
            ),

            const SizedBox(width: AppSpacing.md),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Clima', style: tema.textTheme.titleMedium),

                  const SizedBox(height: 3),

                  Text(
                    'Informe cidade e estado no Perfil para consultar a previsão.',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (clima == null) {
      return AppCard(
        raio: AppRadius.lg,
        padding: const EdgeInsets.all(AppSpacing.lg),
        onTap: provider.atualizando ? null : onAtualizar,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: esquema.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: provider.carregando || provider.atualizando
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.cloud_off_outlined, color: esquema.primary),
            ),

            const SizedBox(width: AppSpacing.md),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.carregando || provider.atualizando
                        ? 'Consultando clima'
                        : 'Clima indisponível',
                    style: tema.textTheme.titleMedium,
                  ),

                  const SizedBox(height: 3),

                  Text(
                    provider.carregando || provider.atualizando
                        ? 'Buscando a previsão da sua localização.'
                        : provider.erro ?? 'Toque para tentar novamente.',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),

            if (!provider.carregando && !provider.atualizando)
              Icon(Icons.refresh_rounded, color: esquema.outline),
          ],
        ),
      );
    }

    final visual = _visualClimaDashboard(clima.atual.codigoClima);

    return AppCard(
      raio: AppRadius.lg,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: esquema.primary,
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        'Clima em ${clima.cidade}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Icon(Icons.chevron_right_rounded, color: esquema.outline),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: visual.cor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(visual.icone, color: visual.cor, size: 28),
              ),

              const SizedBox(width: AppSpacing.md),

              Text(
                '${clima.atual.temperatura.round()}°',
                style: tema.textTheme.headlineMedium?.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visual.descricao,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Sensação '
                      '${clima.atual.sensacaoTermica.round()}°',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          Row(
            children: [
              Expanded(
                child: _InfoClimaDashboard(
                  icone: Icons.water_drop_outlined,
                  texto: '${clima.atual.umidade}%',
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              Expanded(
                child: _InfoClimaDashboard(
                  icone: Icons.air_rounded,
                  texto: '${clima.atual.vento.round()} km/h',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          Row(
            children: [
              Icon(
                provider.usandoCache
                    ? Icons.history_rounded
                    : Icons.update_rounded,
                size: 14,
                color: provider.usandoCache
                    ? _corAvisoClima(context)
                    : esquema.outline,
              ),

              const SizedBox(width: 5),

              Expanded(
                child: Text(
                  provider.usandoCache
                      ? 'Últimos dados: '
                            '${_formatarAtualizacao(clima.atualizadoEm)}'
                      : 'Atualizado '
                            '${_formatarAtualizacao(clima.atualizadoEm)}',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: provider.usandoCache
                        ? _corAvisoClima(context)
                        : null,
                    fontWeight: provider.usandoCache ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _corAvisoClima(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkAccent
        : AppColors.accent;
  }

  String _formatarAtualizacao(DateTime data) {
    final agora = DateTime.now();

    final hoje = DateTime(agora.year, agora.month, agora.day);

    final dataLimpa = DateTime(data.year, data.month, data.day);

    final horario = DateFormat('HH:mm', 'pt_BR').format(data);

    if (dataLimpa == hoje) {
      return 'hoje às $horario';
    }

    return DateFormat("dd/MM/yyyy 'às' HH:mm", 'pt_BR').format(data);
  }
}

class _InfoClimaDashboard extends StatelessWidget {
  final IconData icone;
  final String texto;

  const _InfoClimaDashboard({required this.icone, required this.texto});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, size: 16, color: tema.colorScheme.primary),

          const SizedBox(width: 5),

          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisualClimaDashboard {
  final IconData icone;
  final String descricao;
  final Color cor;

  const _VisualClimaDashboard({
    required this.icone,
    required this.descricao,
    required this.cor,
  });
}

_VisualClimaDashboard _visualClimaDashboard(int codigo) {
  if (codigo == 0) {
    return const _VisualClimaDashboard(
      icone: Icons.wb_sunny_rounded,
      descricao: 'Céu limpo',
      cor: Color(0xFFE0A126),
    );
  }

  if (codigo == 1 || codigo == 2) {
    return const _VisualClimaDashboard(
      icone: Icons.wb_cloudy_outlined,
      descricao: 'Parcialmente nublado',
      cor: Color(0xFF6B91BA),
    );
  }

  if (codigo == 3) {
    return const _VisualClimaDashboard(
      icone: Icons.cloud_rounded,
      descricao: 'Nublado',
      cor: Color(0xFF75808A),
    );
  }

  if (codigo == 45 || codigo == 48) {
    return const _VisualClimaDashboard(
      icone: Icons.foggy,
      descricao: 'Neblina',
      cor: Color(0xFF82929A),
    );
  }

  if ((codigo >= 51 && codigo <= 67) || (codigo >= 80 && codigo <= 82)) {
    return const _VisualClimaDashboard(
      icone: Icons.water_drop_rounded,
      descricao: 'Chuva',
      cor: Color(0xFF4A83C2),
    );
  }

  if (codigo >= 71 && codigo <= 77) {
    return const _VisualClimaDashboard(
      icone: Icons.ac_unit_rounded,
      descricao: 'Neve',
      cor: Color(0xFF7AA6C2),
    );
  }

  if (codigo >= 95) {
    return const _VisualClimaDashboard(
      icone: Icons.thunderstorm_rounded,
      descricao: 'Tempestade',
      cor: Color(0xFF8068AD),
    );
  }

  return const _VisualClimaDashboard(
    icone: Icons.cloud_outlined,
    descricao: 'Condição variável',
    cor: Color(0xFF748D9F),
  );
}

// ============================================================
// RESULTADO PROTEGIDO
// ============================================================

class _CardResultadoProtegido extends StatelessWidget {
  final VoidCallback onTap;

  const _CardResultadoProtegido({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;

    final fundo = escuro ? const Color(0xFF1D5A34) : AppColors.primaryDark;

    return AppCard(
      raio: AppRadius.lg,
      corDeFundo: fundo,
      corDaBorda: fundo,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: Color(0xFFD6E8DA),
              size: 23,
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Seu resultado',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'Valores protegidos',
                  style: TextStyle(
                    color: Color(0xFFC8DBCD),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 2),

                Text(
                  'Toque para visualizar',
                  style: TextStyle(color: Color(0xFFAEC8B5), fontSize: 11.5),
                ),
              ],
            ),
          ),

          const Icon(Icons.chevron_right_rounded, color: Color(0xFFC8DBCD)),
        ],
      ),
    );
  }
}

// ============================================================
// RESULTADO FINANCEIRO
// ============================================================

class _CardResultadoFinanceiro extends StatelessWidget {
  final double saldo;
  final double receitas;
  final double despesas;
  final VoidCallback onTap;

  const _CardResultadoFinanceiro({
    required this.saldo,
    required this.receitas,
    required this.despesas,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;

    final fundo = escuro ? const Color(0xFF1D5A34) : AppColors.primaryDark;

    return AppCard(
      raio: AppRadius.lg,
      corDeFundo: fundo,
      corDaBorda: fundo,
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Seu resultado',
                  style: TextStyle(
                    color: Color(0xFFC8DBCD),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),

              Icon(Icons.chevron_right, color: Color(0xFFC8DBCD)),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            Fmt.moeda(saldo),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),

          const Text(
            'saldo atual',
            style: TextStyle(color: Color(0xFFC8DBCD), fontSize: 11.5),
          ),

          const SizedBox(height: AppSpacing.md),

          Row(
            children: [
              Expanded(
                child: _ValorFinanceiro(
                  titulo: 'Receitas',
                  valor: receitas,
                  icone: Icons.arrow_upward,
                  cor: const Color(0xFF9BDBAE),
                ),
              ),

              Container(
                width: 1,
                height: 38,
                color: Colors.white.withValues(alpha: 0.14),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: _ValorFinanceiro(
                  titulo: 'Despesas',
                  valor: despesas,
                  icone: Icons.arrow_downward,
                  cor: const Color(0xFFF2AD97),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ValorFinanceiro extends StatelessWidget {
  final String titulo;
  final double valor;
  final IconData icone;
  final Color cor;

  const _ValorFinanceiro({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, color: cor, size: 17),

        const SizedBox(width: 5),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: Color(0xFFC8DBCD),
                  fontSize: 11.5,
                ),
              ),

              Text(
                Fmt.moeda(valor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// AÇÕES RÁPIDAS
// ============================================================

class _AcoesRapidas extends StatelessWidget {
  final VoidCallback aoTocarPlantacao;
  final VoidCallback aoTocarTarefa;
  final VoidCallback aoTocarReceita;
  final VoidCallback aoTocarDespesa;

  final bool financasProtegidas;

  const _AcoesRapidas({
    required this.aoTocarPlantacao,
    required this.aoTocarTarefa,
    required this.aoTocarReceita,
    required this.aoTocarDespesa,
    required this.financasProtegidas,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final escuro = tema.brightness == Brightness.dark;

    final corInformacao = escuro ? AppColors.darkInfo : AppColors.info;

    return LayoutBuilder(
      builder: (context, constraints) {
        final larguraItem = (constraints.maxWidth - AppSpacing.sm) / 2;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            SizedBox(
              width: larguraItem,
              child: _AcaoRapida(
                texto: 'Plantação',
                icone: Icons.eco_outlined,
                cor: tema.colorScheme.primary,
                onTap: aoTocarPlantacao,
              ),
            ),

            SizedBox(
              width: larguraItem,
              child: _AcaoRapida(
                texto: 'Tarefa',
                icone: Icons.task_alt_outlined,
                cor: corInformacao,
                onTap: aoTocarTarefa,
              ),
            ),

            SizedBox(
              width: larguraItem,
              child: _AcaoRapida(
                texto: 'Receita',
                icone: Icons.trending_up,
                cor: tema.colorScheme.primary,
                onTap: aoTocarReceita,
                protegido: financasProtegidas,
              ),
            ),

            SizedBox(
              width: larguraItem,
              child: _AcaoRapida(
                texto: 'Despesa',
                icone: Icons.trending_down,
                cor: tema.colorScheme.error,
                onTap: aoTocarDespesa,
                protegido: financasProtegidas,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AcaoRapida extends StatelessWidget {
  final String texto;
  final IconData icone;
  final Color cor;
  final VoidCallback onTap;

  final bool protegido;

  const _AcaoRapida({
    required this.texto,
    required this.icone,
    required this.cor,
    required this.onTap,
    this.protegido = false,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    return AppCard(
      raio: AppRadius.md,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 11,
      ),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icone, color: cor, size: 19),
          ),

          const SizedBox(width: AppSpacing.sm),

          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: esquema.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),

          Icon(
            protegido ? Icons.lock_outline_rounded : Icons.add_rounded,
            size: 17,
            color: protegido ? esquema.primary : esquema.outline,
          ),
        ],
      ),
    );
  }
}
