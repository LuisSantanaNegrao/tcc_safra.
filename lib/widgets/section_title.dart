import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class SectionTitle extends StatelessWidget {
  final String titulo;

  final String? subtitulo;

  final Widget? acao;

  final EdgeInsetsGeometry padding;

  const SectionTitle({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.acao,
    this.padding = const EdgeInsets.only(bottom: AppSpacing.md),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Theme.of(context).textTheme.titleLarge),
                if (subtitulo != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitulo!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          if (acao != null) ...[const SizedBox(width: AppSpacing.md), acao!],
        ],
      ),
    );
  }
}
