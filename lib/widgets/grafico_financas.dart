import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/calculos_financeiros.dart';
import '../models/financa.dart';
import 'app_card.dart';

/// Receitas x despesas realizadas nos últimos [meses] meses.
class GraficoFinancas extends StatelessWidget {
  final List<Financa> itens;
  final int meses;

  const GraficoFinancas({super.key, required this.itens, this.meses = 6});

  static const _nomesMes = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  static String _compacto(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k';
    return v.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    final agora = DateTime.now();
    final lista = List.generate(
      meses,
      (i) => DateTime(agora.year, agora.month - (meses - 1) + i, 1),
    );

    final receitas = List<double>.filled(meses, 0);
    final despesas = List<double>.filled(meses, 0);

    for (final f in itens) {
      if (f.ehPrevisto) continue;

      final ref = CalculosFinanceiros.dataReferencia(f);
      final idx = lista.indexWhere(
        (m) => m.year == ref.year && m.month == ref.month,
      );
      if (idx < 0) continue;

      final valor = f.valorCentavos / 100;
      if (f.ehReceita) {
        receitas[idx] += valor;
      } else {
        despesas[idx] += valor;
      }
    }

    final maior = [...receitas, ...despesas].fold<double>(0, math.max);
    final temDados = maior > 0;
    final maxY = temDados ? maior * 1.2 : 1.0;
    final intervalo = maxY / 4;

    return AppCard(
      raio: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Receitas x despesas', style: tema.textTheme.titleMedium),
          const SizedBox(height: 3),
          Text(
            'Valores realizados nos últimos $meses meses',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _Legenda(cor: esquema.primary, texto: 'Receitas'),
              const SizedBox(width: AppSpacing.lg),
              _Legenda(cor: esquema.error, texto: 'Despesas'),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 200,
            child: !temDados
                ? Center(
                    child: Text(
                      'Sem lançamentos realizados no período.',
                      style: tema.textTheme.bodySmall,
                    ),
                  )
                : BarChart(
                    BarChartData(
                      maxY: maxY,
                      minY: 0,
                      alignment: BarChartAlignment.spaceAround,
                      barTouchData: BarTouchData(enabled: false),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: intervalo,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: esquema.outlineVariant,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            interval: intervalo,
                            getTitlesWidget: (valor, meta) {
                              return Text(
                                _compacto(valor),
                                style: tema.textTheme.labelSmall,
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (valor, meta) {
                              final i = valor.toInt();
                              if (i < 0 || i >= lista.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _nomesMes[lista[i].month - 1],
                                  style: tema.textTheme.labelSmall,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(meses, (i) {
                        return BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: receitas[i],
                              width: 10,
                              color: esquema.primary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                            BarChartRodData(
                              toY: despesas[i],
                              width: 10,
                              color: esquema.error,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  final Color cor;
  final String texto;

  const _Legenda({required this.cor, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(texto, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
