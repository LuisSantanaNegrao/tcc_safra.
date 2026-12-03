import 'package:flutter/material.dart';

enum EstiloAppButton { preenchido, contornado, texto }

class AppButton extends StatelessWidget {
  final String texto;

  final VoidCallback? onPressed;

  final bool carregando;

  final IconData? icone;

  final EstiloAppButton estilo;

  final bool ocuparLargura;

  final Color? cor;

  const AppButton({
    super.key,
    required this.texto,
    required this.onPressed,
    this.carregando = false,
    this.icone,
    this.estilo = EstiloAppButton.preenchido,
    this.ocuparLargura = true,
    this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final onPressedReal = carregando ? null : onPressed;

    final conteudo = carregando
        ? _IndicadorCarregamento(estilo: estilo, cor: cor)
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icone != null) ...[
                Icon(icone, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(texto, overflow: TextOverflow.ellipsis)),
            ],
          );

    final Widget botao;

    switch (estilo) {
      case EstiloAppButton.preenchido:
        botao = ElevatedButton(
          onPressed: onPressedReal,
          style: cor == null
              ? null
              : ElevatedButton.styleFrom(backgroundColor: cor),
          child: conteudo,
        );

      case EstiloAppButton.contornado:
        botao = OutlinedButton(
          onPressed: onPressedReal,
          style: cor == null
              ? null
              : OutlinedButton.styleFrom(
                  foregroundColor: cor,
                  side: BorderSide(color: cor!),
                ),
          child: conteudo,
        );

      case EstiloAppButton.texto:
        botao = TextButton(
          onPressed: onPressedReal,
          style: cor == null
              ? null
              : TextButton.styleFrom(foregroundColor: cor),
          child: conteudo,
        );
    }

    if (!ocuparLargura) {
      return botao;
    }

    return SizedBox(width: double.infinity, child: botao);
  }
}

class _IndicadorCarregamento extends StatelessWidget {
  final EstiloAppButton estilo;
  final Color? cor;

  const _IndicadorCarregamento({required this.estilo, required this.cor});

  @override
  Widget build(BuildContext context) {
    final corIndicador = estilo == EstiloAppButton.preenchido
        ? Colors.white
        : cor ?? Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2.4, color: corIndicador),
    );
  }
}
