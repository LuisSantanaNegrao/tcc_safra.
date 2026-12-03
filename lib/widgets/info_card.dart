import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_card.dart';

class InfoCardLinha {
  final String titulo;

  final String valor;

  final IconData? icone;

  const InfoCardLinha(this.titulo, this.valor, {this.icone});
}

class InfoCard extends StatelessWidget {
  final List<InfoCardLinha> linhas;

  const InfoCard({super.key, required this.linhas});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        children: [
          for (var index = 0; index < linhas.length; index++) ...[
            _InfoLinha(linha: linhas[index]),
            if (index != linhas.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

class _InfoLinha extends StatelessWidget {
  final InfoCardLinha linha;

  const _InfoLinha({required this.linha});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (linha.icone != null) ...[
            Icon(linha.icone, size: 19, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.sm),
          ],
          SizedBox(
            width: linha.icone == null ? 126 : 106,
            child: Text(
              linha.titulo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              linha.valor,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
