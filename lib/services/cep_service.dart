import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/endereco_cep.dart';

class CepException implements Exception {
  final String mensagem;

  const CepException(this.mensagem);

  @override
  String toString() {
    return mensagem;
  }
}

class CepService {
  static const Duration _timeout = Duration(seconds: 8);

  Future<EnderecoCep> buscar(String cepDigitado) async {
    final cep = somenteNumeros(cepDigitado);

    if (cep.length != 8) {
      throw const CepException('Informe um CEP com 8 números.');
    }

    final uri = Uri.https('viacep.com.br', '/ws/$cep/json/');

    try {
      final resposta = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_timeout);

      if (resposta.statusCode != 200) {
        throw const CepException('Não foi possível consultar o CEP.');
      }

      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is! Map<String, dynamic>) {
        throw const CepException('Resposta inválida ao consultar o CEP.');
      }

      if (dados['erro'] == true || dados['erro'] == 'true') {
        throw const CepException('CEP não encontrado.');
      }

      final endereco = EnderecoCep.fromJson(dados);

      if (endereco.cidade.trim().isEmpty || endereco.uf.trim().isEmpty) {
        throw const CepException(
          'O CEP foi encontrado, mas não possui cidade e estado válidos.',
        );
      }

      return endereco;
    } on CepException {
      rethrow;
    } on SocketException {
      throw const CepException(
        'Sem conexão com a internet. Informe cidade e estado manualmente.',
      );
    } on http.ClientException {
      throw const CepException('Não foi possível acessar o serviço de CEP.');
    } on FormatException {
      throw const CepException('Não foi possível interpretar os dados do CEP.');
    } catch (_) {
      throw const CepException('Não foi possível consultar o CEP agora.');
    }
  }

  static String somenteNumeros(String valor) {
    return valor.replaceAll(RegExp(r'[^0-9]'), '');
  }
}
