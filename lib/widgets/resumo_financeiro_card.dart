import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/utils/calculos_financeiros.dart';
import '../providers/financa_provider.dart';

class ResumoFinanceiroCard extends StatelessWidget {
  const ResumoFinanceiroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final itens = context.select<FinancaProvider, List<dynamic>>(
      (p) => p.itens,
    );
    final resumo = CalculosFinanceiros.resumir(
      context.read<FinancaProvider>().itens,
    );
    final moeda = NumberFormat.simpleCurrency(locale: 'pt_BR');
    final tema = Theme.of(context);
    final positivo = resumo.lucroRealizado >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resultado financeiro', style: tema.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              moeda.format(resumo.lucroRealizadoReais),
              style: tema.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: positivo ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Item(
                    rotulo: 'Receitas',
                    valor: moeda.format(resumo.receitaRealizadaReais),
                    cor: Colors.green.shade700,
                    icone: Icons.arrow_upward,
                  ),
                ),
                Expanded(
                  child: _Item(
                    rotulo: 'Despesas',
                    valor: moeda.format(resumo.despesaRealizadaReais),
                    cor: Colors.red.shade700,
                    icone: Icons.arrow_downward,
                  ),
                ),
              ],
            ),
            if (itens.isNotEmpty) ...[
              const Divider(height: 24),
              Text(
                'Lucro previsto: ${moeda.format(resumo.lucroPrevistoReais)}',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final String rotulo;
  final String valor;
  final Color cor;
  final IconData icone;

  const _Item({
    required this.rotulo,
    required this.valor,
    required this.cor,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, size: 18, color: cor),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
              Text(
                valor,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w600, color: cor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
