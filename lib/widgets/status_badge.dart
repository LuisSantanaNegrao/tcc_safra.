import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String texto;
  final Color cor;
  final IconData? icone;
  final bool preenchido;

  const StatusBadge({
    super.key,
    required this.texto,
    required this.cor,
    this.icone,
    this.preenchido = false,
  });

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;

    final corDoTexto = preenchido
        ? Colors.white
        : escuro
        ? _clarear(cor, 0.18)
        : cor;

    final corDoFundo = preenchido
        ? cor
        : cor.withValues(alpha: escuro ? 0.20 : 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: corDoFundo,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 14, color: corDoTexto),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: corDoTexto,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _clarear(Color cor, double quantidade) {
    final hsl = HSLColor.fromColor(cor);

    return hsl
        .withLightness((hsl.lightness + quantidade).clamp(0.0, 1.0))
        .toColor();
  }
}
