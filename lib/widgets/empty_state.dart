import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_button.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String mensagem;
  final String botao;
  final VoidCallback? acao;

  const EmptyState({
    super.key,
    required this.icon,
    required this.titulo,
    required this.mensagem,
    this.botao = 'Adicionar',
    this.acao,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: esquema.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: esquema.primary),
            ),

            const SizedBox(height: AppSpacing.xl),

            Text(
              titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge,
            ),

            const SizedBox(height: AppSpacing.sm),

            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                mensagem,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.textTheme.bodySmall?.color,
                ),
              ),
            ),

            if (acao != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                texto: botao,
                onPressed: acao,
                icone: Icons.add_rounded,
                ocuparLargura: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
