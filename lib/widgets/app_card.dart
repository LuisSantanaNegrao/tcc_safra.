import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class AppCard extends StatelessWidget {
  final Widget child;

  final EdgeInsetsGeometry padding;

  final Color? corDeFundo;
  final Color? corDaBorda;

  final VoidCallback? onTap;

  final double raio;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.corDeFundo,
    this.corDaBorda,
    this.onTap,
    this.raio = AppRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final fundo = corDeFundo ?? tema.colorScheme.surface;

    final borda = corDaBorda ?? tema.colorScheme.outlineVariant;

    final decoracao = BoxDecoration(
      color: fundo,
      borderRadius: BorderRadius.circular(raio),
      border: Border.all(color: borda),
    );

    if (onTap == null) {
      return Container(padding: padding, decoration: decoracao, child: child);
    }

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: decoracao,
        child: InkWell(
          borderRadius: BorderRadius.circular(raio),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
