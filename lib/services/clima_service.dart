import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/clima.dart';

class ClimaException implements Exception {
  final String mensagem;

  const ClimaException(this.mensagem);

  @override
  String toString() {
    return mensagem;
  }
}

class ClimaService {
  static const Duration _timeout = Duration(seconds: 10);

  Future<Clima> buscar({required String cidade, required String estado}) async {
    final cidadeLimpa = cidade.trim();

    final estadoLimpo = estado.trim();

    if (cidadeLimpa.isEmpty || estadoLimpo.isEmpty) {
      throw const ClimaException(
        'Informe cidade e estado para consultar o clima.',
      );
    }

    try {
      final coordenadas = await _buscarCoordenadas(
        cidade: cidadeLimpa,
        estado: estadoLimpo,
      );

      return await _buscarPrevisao(
        cidade: cidadeLimpa,
        estado: estadoLimpo,
        latitude: coordenadas.latitude,
        longitude: coordenadas.longitude,
      );
    } on ClimaException {
      rethrow;
    } on SocketException {
      throw const ClimaException('Sem conexão com a internet.');
    } on http.ClientException {
      throw const ClimaException(
        'Não foi possível acessar o serviço climático.',
      );
    } on FormatException {
      throw const ClimaException(
        'Não foi possível interpretar os dados climáticos.',
      );
    } catch (_) {
      throw const ClimaException('Não foi possível atualizar o clima agora.');
    }
  }

  Future<_Coordenadas> _buscarCoordenadas({
    required String cidade,
    required String estado,
  }) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': cidade,
      'count': '10',
      'language': 'pt',
      'format': 'json',
      'countryCode': 'BR',
    });

    final resposta = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(_timeout);

    if (resposta.statusCode != 200) {
      throw const ClimaException('Não foi possível localizar sua cidade.');
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

    if (dados is! Map<String, dynamic>) {
      throw const ClimaException('Resposta inválida ao localizar a cidade.');
    }

    final resultados = dados['results'];

    if (resultados is! List || resultados.isEmpty) {
      throw const ClimaException('Cidade não encontrada.');
    }

    Map<String, dynamic>? selecionado;

    for (final item in resultados) {
      if (item is! Map) {
        continue;
      }

      final mapa = Map<String, dynamic>.from(item);

      final codigoEstado = (mapa['admin1'] ?? '').toString().trim();

      final codigoUf = (mapa['admin1_code'] ?? '').toString().trim();

      if (_estadoCorresponde(estado, codigoEstado, codigoUf)) {
        selecionado = mapa;
        break;
      }
    }

    selecionado ??= Map<String, dynamic>.from(resultados.first as Map);

    final latitude = selecionado['latitude'];

    final longitude = selecionado['longitude'];

    if (latitude is! num || longitude is! num) {
      throw const ClimaException('A cidade não possui coordenadas válidas.');
    }

    return _Coordenadas(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }

  bool _estadoCorresponde(
    String estado,
    String nomeEstado,
    String codigoEstado,
  ) {
    final uf = estado.trim().toUpperCase();

    if (codigoEstado.toUpperCase().endsWith('-$uf')) {
      return true;
    }

    const nomesEstados = {
      'AC': 'ACRE',
      'AL': 'ALAGOAS',
      'AP': 'AMAPA',
      'AM': 'AMAZONAS',
      'BA': 'BAHIA',
      'CE': 'CEARA',
      'DF': 'DISTRITO FEDERAL',
      'ES': 'ESPIRITO SANTO',
      'GO': 'GOIAS',
      'MA': 'MARANHAO',
      'MT': 'MATO GROSSO',
      'MS': 'MATO GROSSO DO SUL',
      'MG': 'MINAS GERAIS',
      'PA': 'PARA',
      'PB': 'PARAIBA',
      'PR': 'PARANA',
      'PE': 'PERNAMBUCO',
      'PI': 'PIAUI',
      'RJ': 'RIO DE JANEIRO',
      'RN': 'RIO GRANDE DO NORTE',
      'RS': 'RIO GRANDE DO SUL',
      'RO': 'RONDONIA',
      'RR': 'RORAIMA',
      'SC': 'SANTA CATARINA',
      'SP': 'SAO PAULO',
      'SE': 'SERGIPE',
      'TO': 'TOCANTINS',
    };

    return _normalizar(nomeEstado) == _normalizar(nomesEstados[uf] ?? '');
  }

  Future<Clima> _buscarPrevisao({
    required String cidade,
    required String estado,
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'timezone': 'America/Sao_Paulo',
      'forecast_days': '7',
      'current': [
        'temperature_2m',
        'apparent_temperature',
        'relative_humidity_2m',
        'weather_code',
        'wind_speed_10m',
      ].join(','),
      'daily': [
        'weather_code',
        'temperature_2m_max',
        'temperature_2m_min',
        'precipitation_probability_max',
        'precipitation_sum',
        'wind_speed_10m_max',
      ].join(','),
    });

    final resposta = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(_timeout);

    if (resposta.statusCode != 200) {
      throw const ClimaException(
        'Não foi possível consultar a previsão do tempo.',
      );
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

    if (dados is! Map<String, dynamic>) {
      throw const ClimaException('Resposta climática inválida.');
    }

    final atual = dados['current'];

    final diario = dados['daily'];

    if (atual is! Map || diario is! Map) {
      throw const ClimaException('Dados climáticos incompletos.');
    }

    final atualMap = Map<String, dynamic>.from(atual);

    final diarioMap = Map<String, dynamic>.from(diario);

    final previsao = _converterPrevisaoDiaria(diarioMap);

    if (previsao.isEmpty) {
      throw const ClimaException('A previsão não contém dados diários.');
    }

    return Clima(
      cidade: cidade,
      estado: estado,
      latitude: latitude,
      longitude: longitude,
      atual: ClimaAtual(
        temperatura: _numero(atualMap['temperature_2m']),
        sensacaoTermica: _numero(atualMap['apparent_temperature']),
        umidade: _numero(atualMap['relative_humidity_2m']).round(),
        vento: _numero(atualMap['wind_speed_10m']),
        codigoClima: _numero(atualMap['weather_code']).round(),
      ),
      previsao: previsao,
      atualizadoEm: DateTime.now(),
    );
  }

  List<PrevisaoDia> _converterPrevisaoDiaria(Map<String, dynamic> diario) {
    final datas = _lista(diario['time']);

    final codigos = _lista(diario['weather_code']);

    final maximas = _lista(diario['temperature_2m_max']);

    final minimas = _lista(diario['temperature_2m_min']);

    final probabilidade = _lista(diario['precipitation_probability_max']);

    final precipitacao = _lista(diario['precipitation_sum']);

    final ventos = _lista(diario['wind_speed_10m_max']);

    final quantidade = [
      datas.length,
      codigos.length,
      maximas.length,
      minimas.length,
      probabilidade.length,
      precipitacao.length,
      ventos.length,
    ].reduce((a, b) => a < b ? a : b);

    final resultado = <PrevisaoDia>[];

    for (var i = 0; i < quantidade; i++) {
      final data = DateTime.tryParse(datas[i].toString());

      if (data == null) {
        continue;
      }

      resultado.add(
        PrevisaoDia(
          data: data,
          temperaturaMinima: _numero(minimas[i]),
          temperaturaMaxima: _numero(maximas[i]),
          codigoClima: _numero(codigos[i]).round(),
          probabilidadeChuva: _numero(probabilidade[i]).round(),
          precipitacao: _numero(precipitacao[i]),
          ventoMaximo: _numero(ventos[i]),
        ),
      );
    }

    return resultado;
  }

  List<dynamic> _lista(dynamic valor) {
    if (valor is List<dynamic>) {
      return valor;
    }

    if (valor is List) {
      return valor.toList();
    }

    return const [];
  }

  double _numero(dynamic valor) {
    if (valor is num) {
      return valor.toDouble();
    }

    return double.tryParse(valor?.toString() ?? '') ?? 0;
  }

  String _normalizar(String texto) {
    var resultado = texto.toUpperCase();

    const substituicoes = {
      'Á': 'A',
      'À': 'A',
      'Â': 'A',
      'Ã': 'A',
      'É': 'E',
      'Ê': 'E',
      'Í': 'I',
      'Ó': 'O',
      'Ô': 'O',
      'Õ': 'O',
      'Ú': 'U',
      'Ç': 'C',
    };

    substituicoes.forEach((origem, destino) {
      resultado = resultado.replaceAll(origem, destino);
    });

    return resultado.trim();
  }
}

class _Coordenadas {
  final double latitude;
  final double longitude;

  const _Coordenadas({required this.latitude, required this.longitude});
}
