class Validators {
  Validators._();

  static String? obrigatorio(String? valor, {String campo = 'Campo'}) {
    if (valor == null || valor.trim().isEmpty) {
      return '$campo é obrigatório';
    }

    return null;
  }

  static String? nome(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe seu nome';
    }

    final nomeLimpo = valor.trim();

    if (nomeLimpo.length < 2) {
      return 'Informe um nome válido';
    }

    /*
     * Importante:
     *
     * Não usamos uma expressão como:
     *
     * RegExp(r'[a-zA-Z ]')
     *
     * porque isso bloquearia caracteres válidos
     * do português, como:
     *
     * João
     * José
     * Gonçalves
     * Conceição
     * Antônio
     *
     * O campo de nome fica livre para Unicode.
     */

    return null;
  }

  static String? email(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe seu e-mail';
    }

    final email = valor.trim();

    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!regex.hasMatch(email)) {
      return 'Informe um e-mail válido';
    }

    return null;
  }

  static String? senha(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Informe sua senha';
    }

    if (valor.length < 6) {
      return 'A senha deve ter pelo menos 6 caracteres';
    }

    /*
     * Não restringimos a senha a letras e números.
     *
     * São aceitos, por exemplo:
     *
     * Safra@2026
     * João#123
     * Produção!25
     */

    return null;
  }

  static String? confirmarSenha(String? valor, String senha) {
    if (valor == null || valor.isEmpty) {
      return 'Confirme sua senha';
    }

    if (valor != senha) {
      return 'As senhas não são iguais';
    }

    return null;
  }

  static String? telefone(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return null;
    }

    final numeros = somenteNumeros(valor);

    /*
     * Telefone brasileiro:
     *
     * 10 dígitos:
     * DDD + telefone fixo
     *
     * 11 dígitos:
     * DDD + celular
     */

    if (numeros.length != 10 && numeros.length != 11) {
      return 'Informe um telefone válido';
    }

    return null;
  }

  static String? cep(String? valor, {bool obrigatorio = false}) {
    if (valor == null || valor.trim().isEmpty) {
      if (obrigatorio) {
        return 'Informe o CEP';
      }

      return null;
    }

    final numeros = somenteNumeros(valor);

    if (numeros.length != 8) {
      return 'Informe um CEP com 8 números';
    }

    return null;
  }

  static String? numeroPositivo(
    String? valor, {
    String campo = 'Valor',
    bool obrigatorio = true,
  }) {
    if (valor == null || valor.trim().isEmpty) {
      if (obrigatorio) {
        return '$campo é obrigatório';
      }

      return null;
    }

    final textoNormalizado = valor
        .trim()
        .replaceAll('.', '')
        .replaceAll(',', '.');

    final numero = double.tryParse(textoNormalizado);

    if (numero == null || numero <= 0) {
      return 'Informe um $campo válido';
    }

    return null;
  }

  static String somenteNumeros(String valor) {
    return valor.replaceAll(RegExp(r'[^0-9]'), '');
  }
}
