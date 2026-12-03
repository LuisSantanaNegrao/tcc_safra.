import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController controller;

  final String label;
  final String? hint;

  final IconData? icone;
  final Widget? sufixo;

  final String? prefixoTexto;
  final String? sufixoTexto;

  final String? erroExterno;

  final bool senha;
  final bool somenteLeitura;

  final int maxLinhas;

  final TextInputType? tipoTeclado;
  final TextInputAction? acaoTeclado;

  final TextCapitalization capitalizacao;

  final List<TextInputFormatter>? formatadores;

  final String? Function(String?)? validador;

  final ValueChanged<String>? aoMudar;
  final ValueChanged<String>? aoSubmeter;

  final VoidCallback? aoTocar;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icone,
    this.sufixo,
    this.prefixoTexto,
    this.sufixoTexto,
    this.erroExterno,
    this.senha = false,
    this.somenteLeitura = false,
    this.maxLinhas = 1,
    this.tipoTeclado,
    this.acaoTeclado,
    this.capitalizacao = TextCapitalization.none,
    this.formatadores,
    this.validador,
    this.aoMudar,
    this.aoSubmeter,
    this.aoTocar,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _mostrarSenha = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.senha && !_mostrarSenha,
      readOnly: widget.somenteLeitura,
      maxLines: widget.senha ? 1 : widget.maxLinhas,
      keyboardType: widget.tipoTeclado,
      textInputAction: widget.acaoTeclado,
      textCapitalization: widget.capitalizacao,
      inputFormatters: widget.formatadores,
      validator: widget.validador,
      onChanged: widget.aoMudar,
      onFieldSubmitted: widget.aoSubmeter,
      onTap: widget.aoTocar,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: widget.erroExterno,
        prefixIcon: widget.icone == null ? null : Icon(widget.icone),
        prefixText: widget.prefixoTexto,
        suffixText: widget.sufixoTexto,
        alignLabelWithHint: widget.maxLinhas > 1,
        suffixIcon: _construirSufixo(),
      ),
    );
  }

  Widget? _construirSufixo() {
    if (widget.senha) {
      return IconButton(
        tooltip: _mostrarSenha ? 'Ocultar senha' : 'Mostrar senha',
        onPressed: () {
          setState(() {
            _mostrarSenha = !_mostrarSenha;
          });
        },
        icon: Icon(
          _mostrarSenha
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
      );
    }

    return widget.sufixo;
  }
}
