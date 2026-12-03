import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class AppSelectionField extends StatelessWidget {
  final String titulo;
  final String? valor;
  final String? subtitulo;
  final String? auxiliar;

  final IconData icone;
  final Color? corIcone;

  final VoidCallback onTap;

  final bool habilitado;
  final String? erro;

  const AppSelectionField({
    super.key,
    required this.titulo,
    required this.icone,
    required this.onTap,
    this.valor,
    this.subtitulo,
    this.auxiliar,
    this.corIcone,
    this.habilitado = true,
    this.erro,
  });

  bool get _possuiValor {
    return valor != null && valor!.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final corPrincipal = corIcone ?? esquema.primary;

    final corBorda = erro != null ? esquema.error : esquema.outlineVariant;

    final fundo = habilitado
        ? esquema.surface
        : esquema.surfaceContainerHighest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: habilitado ? onTap : null,
            child: Ink(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: fundo,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: corBorda,
                  width: erro == null ? 1 : 1.3,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: corPrincipal.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      icone,
                      color: habilitado ? corPrincipal : esquema.outline,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: AppSpacing.md),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo, style: tema.textTheme.bodySmall),

                        const SizedBox(height: 2),

                        Text(
                          _possuiValor ? valor! : 'Selecionar',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.titleMedium?.copyWith(
                            color: _possuiValor
                                ? esquema.onSurface
                                : tema.textTheme.bodySmall?.color,
                          ),
                        ),

                        if (subtitulo != null &&
                            subtitulo!.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitulo!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodySmall,
                          ),
                        ],

                        if (auxiliar != null &&
                            auxiliar!.trim().isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            auxiliar!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: corPrincipal,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: AppSpacing.sm),

                  Icon(
                    Icons.chevron_right_rounded,
                    color: habilitado
                        ? esquema.outline
                        : esquema.outline.withValues(alpha: 0.5),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (erro != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Text(
              erro!,
              style: TextStyle(color: esquema.error, fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }
}
