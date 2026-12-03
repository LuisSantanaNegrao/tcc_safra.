import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/help/help_topics.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/help_provider.dart';
import '../../widgets/app_card.dart';

class AjudaScreen extends StatelessWidget {
  const AjudaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final help = context.watch<HelpProvider>();

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Ajuda')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          AppCard(
            raio: AppRadius.lg,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(HelpTopics.inicial.icone, color: esquema.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        HelpTopics.inicial.titulo,
                        style: tema.textTheme.titleMedium,
                      ),
                    ),
                    if (help.concluido)
                      const Chip(
                        avatar: Icon(Icons.check_circle_outline, size: 16),
                        label: Text('Concluído'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  HelpTopics.inicial.descricao,
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () {
                    final h = context.read<HelpProvider>();
                    Navigator.pop(context);
                    h.iniciar(HelpTopics.inicial);
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(help.concluido ? 'Refazer tour' : 'Iniciar tour'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Explicações por tela', style: tema.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Para ver o guia destacando os botões, abra a tela e toque em ?.',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          ...HelpTopics.telas.map((topico) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                raio: AppRadius.md,
                padding: EdgeInsets.zero,
                child: Theme(
                  data: tema.copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: Icon(topico.icone, color: esquema.primary),
                    title: Text(
                      topico.titulo,
                      style: tema.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      topico.descricao,
                      style: tema.textTheme.bodySmall,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: topico.passos.map((p) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.titulo,
                              style: tema.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(p.texto, style: tema.textTheme.bodySmall),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
