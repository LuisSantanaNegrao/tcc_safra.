import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/clima.dart';
import '../../providers/clima_provider.dart';
import '../../widgets/app_card.dart';

class ClimaScreen extends StatelessWidget {
  const ClimaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClimaProvider>();

    final tema = Theme.of(context);

    final clima = provider.clima;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Previsão do tempo'),
        actions: [
          IconButton(
            tooltip: 'Atualizar previsão',
            onPressed: provider.atualizando
                ? null
                : () {
                    provider.atualizar();
                  },
            icon: provider.atualizando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: clima == null
          ? _SemDados(
              carregando: provider.carregando || provider.atualizando,
              erro: provider.erro,
              onAtualizar: () {
                provider.atualizar();
              },
            )
          : RefreshIndicator(
              onRefresh: provider.atualizar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxxl,
                ),
                children: [
                  _CabecalhoLocalizacao(clima: clima),

                  const SizedBox(height: AppSpacing.md),

                  if (provider.usandoCache) ...[
                    _AvisoCache(clima: clima),

                    const SizedBox(height: AppSpacing.md),
                  ],

                  _ClimaAtualCard(clima: clima),

                  const SizedBox(height: AppSpacing.xxl),

                  Text('Próximos 7 dias', style: tema.textTheme.titleLarge),

                  const SizedBox(height: 4),

                  Text(
                    provider.previsaoDisponivel.isEmpty
                        ? 'Não há dias futuros disponíveis na última previsão salva.'
                        : 'Temperatura, chuva e vento previstos para sua região.',
                    style: tema.textTheme.bodySmall,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  if (provider.previsaoDisponivel.isEmpty)
                    const _PrevisaoExpirada()
                  else
                    ...provider.previsaoDisponivel.map((dia) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _PrevisaoDiaCard(dia: dia),
                      );
                    }),

                  const SizedBox(height: AppSpacing.lg),

                  _UltimaAtualizacao(
                    clima: clima,
                    usandoCache: provider.usandoCache,
                  ),
                ],
              ),
            ),
    );
  }
}

// ============================================================
// LOCALIZAÇÃO
// ============================================================

class _CabecalhoLocalizacao extends StatelessWidget {
  final Clima clima;

  const _CabecalhoLocalizacao({required this.clima});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 18,
              color: tema.colorScheme.primary,
            ),

            const SizedBox(width: 5),

            Expanded(
              child: Text(
                '${clima.cidade} - ${clima.estado}',
                style: tema.textTheme.titleMedium,
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        Text(
          'Condições atuais e previsão meteorológica.',
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }
}

// ============================================================
// CLIMA ATUAL
// ============================================================

class _ClimaAtualCard extends StatelessWidget {
  final Clima clima;

  const _ClimaAtualCard({required this.clima});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final visual = climaVisual(clima.atual.codigoClima);

    return AppCard(
      raio: AppRadius.lg,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: visual.cor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(visual.icone, color: visual.cor, size: 37),
              ),

              const SizedBox(width: AppSpacing.lg),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${clima.atual.temperatura.round()}°C',
                      style: tema.textTheme.headlineMedium?.copyWith(
                        fontSize: 35,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(visual.descricao, style: tema.textTheme.titleMedium),

                    const SizedBox(height: 3),

                    Text(
                      'Sensação de '
                      '${clima.atual.sensacaoTermica.round()}°C',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          Row(
            children: [
              Expanded(
                child: _IndicadorClima(
                  icone: Icons.water_drop_outlined,
                  titulo: 'Umidade',
                  valor: '${clima.atual.umidade}%',
                  cor: tema.brightness == Brightness.dark
                      ? AppColors.darkInfo
                      : AppColors.info,
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              Expanded(
                child: _IndicadorClima(
                  icone: Icons.air_rounded,
                  titulo: 'Vento',
                  valor: '${clima.atual.vento.round()} km/h',
                  cor: tema.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IndicadorClima extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String valor;
  final Color cor;

  const _IndicadorClima({
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 21),

          const SizedBox(width: AppSpacing.sm),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: tema.textTheme.bodySmall),

                const SizedBox(height: 2),

                Text(
                  valor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleMedium,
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
// PREVISÃO DE UM DIA
// ============================================================

class _PrevisaoDiaCard extends StatelessWidget {
  final PrevisaoDia dia;

  const _PrevisaoDiaCard({required this.dia});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final visual = climaVisual(dia.codigoClima);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_nomeDia(dia.data), style: tema.textTheme.titleMedium),

                const SizedBox(height: 2),

                Text(
                  DateFormat('dd/MM', 'pt_BR').format(dia.data),
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),

          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: visual.cor.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(visual.icone, color: visual.cor, size: 22),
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

                const SizedBox(height: 5),

                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    _MiniInfo(
                      icone: Icons.water_drop_outlined,
                      texto: '${dia.probabilidadeChuva}%',
                    ),

                    _MiniInfo(
                      icone: Icons.umbrella_outlined,
                      texto: '${dia.precipitacao.toStringAsFixed(1)} mm',
                    ),

                    _MiniInfo(
                      icone: Icons.air_rounded,
                      texto: '${dia.ventoMaximo.round()} km/h',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${dia.temperaturaMaxima.round()}°',
                style: tema.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                '${dia.temperaturaMinima.round()}°',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _nomeDia(DateTime data) {
    final agora = DateTime.now();

    final hoje = DateTime(agora.year, agora.month, agora.day);

    final dataLimpa = DateTime(data.year, data.month, data.day);

    final diferenca = dataLimpa.difference(hoje).inDays;

    if (diferenca == 0) {
      return 'Hoje';
    }

    if (diferenca == 1) {
      return 'Amanhã';
    }

    final nome = DateFormat('EEE', 'pt_BR').format(data);

    if (nome.isEmpty) {
      return '';
    }

    return '${nome[0].toUpperCase()}'
        '${nome.substring(1)}';
  }
}

class _MiniInfo extends StatelessWidget {
  final IconData icone;
  final String texto;

  const _MiniInfo({required this.icone, required this.texto});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 13, color: tema.colorScheme.outline),

        const SizedBox(width: 3),

        Text(texto, style: tema.textTheme.bodySmall?.copyWith(fontSize: 11)),
      ],
    );
  }
}

// ============================================================
// CACHE
// ============================================================

class _AvisoCache extends StatelessWidget {
  final Clima clima;

  const _AvisoCache({required this.clima});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final cor = tema.brightness == Brightness.dark
        ? AppColors.darkAccent
        : AppColors.accent;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: cor.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off_outlined, color: cor, size: 20),

          const SizedBox(width: AppSpacing.sm),

          Expanded(
            child: Text(
              'Sem atualização recente. '
              'Exibindo a previsão salva em '
              '${_dataHora(clima.atualizadoEm)}.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: cor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UltimaAtualizacao extends StatelessWidget {
  final Clima clima;

  final bool usandoCache;

  const _UltimaAtualizacao({required this.clima, required this.usandoCache});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          usandoCache
              ? Icons.history_rounded
              : Icons.check_circle_outline_rounded,
          size: 15,
          color: tema.colorScheme.outline,
        ),

        const SizedBox(width: 5),

        Flexible(
          child: Text(
            'Última atualização: '
            '${_dataHora(clima.atualizadoEm)}',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SEM DADOS
// ============================================================

class _SemDados extends StatelessWidget {
  final bool carregando;
  final String? erro;

  final VoidCallback onAtualizar;

  const _SemDados({
    required this.carregando,
    required this.erro,
    required this.onAtualizar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: tema.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_outlined,
                size: 40,
                color: tema.colorScheme.primary,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            Text(
              carregando ? 'Consultando previsão' : 'Previsão indisponível',
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge,
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              carregando
                  ? 'Buscando as condições meteorológicas da sua localização.'
                  : erro ??
                        'Conecte-se à internet para obter a primeira previsão.',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyMedium,
            ),

            if (carregando) ...[
              const SizedBox(height: AppSpacing.xl),

              const CircularProgressIndicator(),
            ] else ...[
              const SizedBox(height: AppSpacing.xl),

              FilledButton.icon(
                onPressed: onAtualizar,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tentar novamente'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrevisaoExpirada extends StatelessWidget {
  const _PrevisaoExpirada();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return AppCard(
      child: Column(
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: 32,
            color: tema.colorScheme.outline,
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            'A previsão armazenada já expirou.',
            textAlign: TextAlign.center,
            style: tema.textTheme.titleMedium,
          ),

          const SizedBox(height: 4),

          Text(
            'Conecte-se à internet para atualizar os próximos dias.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// VISUAL DO CLIMA
// ============================================================

class ClimaVisual {
  final IconData icone;
  final String descricao;
  final Color cor;

  const ClimaVisual({
    required this.icone,
    required this.descricao,
    required this.cor,
  });
}

ClimaVisual climaVisual(int codigo) {
  if (codigo == 0) {
    return const ClimaVisual(
      icone: Icons.wb_sunny_rounded,
      descricao: 'Céu limpo',
      cor: Color(0xFFE0A126),
    );
  }

  if (codigo == 1 || codigo == 2) {
    return const ClimaVisual(
      icone: Icons.wb_cloudy_outlined,
      descricao: 'Parcialmente nublado',
      cor: Color(0xFF6B91BA),
    );
  }

  if (codigo == 3) {
    return const ClimaVisual(
      icone: Icons.cloud_rounded,
      descricao: 'Nublado',
      cor: Color(0xFF75808A),
    );
  }

  if (codigo == 45 || codigo == 48) {
    return const ClimaVisual(
      icone: Icons.foggy,
      descricao: 'Neblina',
      cor: Color(0xFF82929A),
    );
  }

  if ((codigo >= 51 && codigo <= 57) || (codigo >= 61 && codigo <= 67)) {
    return const ClimaVisual(
      icone: Icons.grain_rounded,
      descricao: 'Chuva leve a moderada',
      cor: Color(0xFF4A83C2),
    );
  }

  if (codigo >= 71 && codigo <= 77) {
    return const ClimaVisual(
      icone: Icons.ac_unit_rounded,
      descricao: 'Neve',
      cor: Color(0xFF7AA6C2),
    );
  }

  if (codigo >= 80 && codigo <= 82) {
    return const ClimaVisual(
      icone: Icons.water_drop_rounded,
      descricao: 'Pancadas de chuva',
      cor: Color(0xFF3E78B5),
    );
  }

  if (codigo >= 95 && codigo <= 99) {
    return const ClimaVisual(
      icone: Icons.thunderstorm_rounded,
      descricao: 'Tempestade',
      cor: Color(0xFF8068AD),
    );
  }

  return const ClimaVisual(
    icone: Icons.cloud_outlined,
    descricao: 'Condição variável',
    cor: Color(0xFF748D9F),
  );
}

// ============================================================
// DATA/HORA
// ============================================================

String _dataHora(DateTime data) {
  return DateFormat("dd/MM/yyyy 'às' HH:mm", 'pt_BR').format(data);
}
