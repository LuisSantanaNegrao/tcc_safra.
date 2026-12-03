import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

Future<bool> mostrarConfirmacao(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String textoConfirmar = 'Confirmar',
  String textoCancelar = 'Cancelar',
  bool destrutivo = false,
  IconData? icone,
}) async {
  final cor = destrutivo ? AppColors.error : AppColors.primary;

  final resultado = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        icon: icone == null ? null : Icon(icone, size: 36, color: cor),
        title: Text(titulo),
        content: Text(mensagem, style: const TextStyle(height: 1.4)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: Text(textoCancelar),
          ),
          if (destrutivo)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text(
                textoConfirmar,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          else
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(textoConfirmar),
            ),
        ],
      );
    },
  );

  return resultado ?? false;
}

Future<bool> confirmarExclusao(
  BuildContext context, {
  required String titulo,
  String mensagem = 'Esta ação não poderá ser desfeita.',
}) {
  return mostrarConfirmacao(
    context,
    titulo: titulo,
    mensagem: mensagem,
    textoConfirmar: 'Excluir',
    destrutivo: true,
    icone: Icons.warning_amber_rounded,
  );
}
