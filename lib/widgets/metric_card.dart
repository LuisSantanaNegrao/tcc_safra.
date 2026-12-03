import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_card.dart';

class MetricCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final VoidCallback? onTap;

  const MetricCard({
    super.key,
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final textoPrincipal = tema.colorScheme.onSurface;

    final textoSecundario =
        tema.textTheme.bodySmall?.color ?? tema.colorScheme.onSurfaceVariant;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: cor, size: 22),
          ),

          const Spacer(),

          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.titleLarge?.copyWith(
              color: textoPrincipal,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.bodySmall?.copyWith(
              color: textoSecundario,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
