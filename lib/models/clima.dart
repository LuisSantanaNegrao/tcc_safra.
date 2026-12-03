class ClimaAtual {
  final double temperatura;
  final double sensacaoTermica;
  final int umidade;
  final double vento;
  final int codigoClima;

  const ClimaAtual({
    required this.temperatura,
    required this.sensacaoTermica,
    required this.umidade,
    required this.vento,
    required this.codigoClima,
  });

  Map<String, dynamic> toJson() {
    return {
      'temperatura': temperatura,
      'sensacaoTermica': sensacaoTermica,
      'umidade': umidade,
      'vento': vento,
      'codigoClima': codigoClima,
    };
  }

  factory ClimaAtual.fromJson(Map<String, dynamic> json) {
    return ClimaAtual(
      temperatura: (json['temperatura'] as num).toDouble(),
      sensacaoTermica: (json['sensacaoTermica'] as num).toDouble(),
      umidade: (json['umidade'] as num).toInt(),
      vento: (json['vento'] as num).toDouble(),
      codigoClima: (json['codigoClima'] as num).toInt(),
    );
  }
}

class PrevisaoDia {
  final DateTime data;

  final double temperaturaMinima;
  final double temperaturaMaxima;

  final int codigoClima;

  final int probabilidadeChuva;

  final double precipitacao;

  final double ventoMaximo;

  const PrevisaoDia({
    required this.data,
    required this.temperaturaMinima,
    required this.temperaturaMaxima,
    required this.codigoClima,
    required this.probabilidadeChuva,
    required this.precipitacao,
    required this.ventoMaximo,
  });

  Map<String, dynamic> toJson() {
    return {
      'data': data.toIso8601String(),
      'temperaturaMinima': temperaturaMinima,
      'temperaturaMaxima': temperaturaMaxima,
      'codigoClima': codigoClima,
      'probabilidadeChuva': probabilidadeChuva,
      'precipitacao': precipitacao,
      'ventoMaximo': ventoMaximo,
    };
  }

  factory PrevisaoDia.fromJson(Map<String, dynamic> json) {
    return PrevisaoDia(
      data: DateTime.parse(json['data'] as String),
      temperaturaMinima: (json['temperaturaMinima'] as num).toDouble(),
      temperaturaMaxima: (json['temperaturaMaxima'] as num).toDouble(),
      codigoClima: (json['codigoClima'] as num).toInt(),
      probabilidadeChuva: (json['probabilidadeChuva'] as num).toInt(),
      precipitacao: (json['precipitacao'] as num).toDouble(),
      ventoMaximo: (json['ventoMaximo'] as num).toDouble(),
    );
  }
}

class Clima {
  final String cidade;
  final String estado;

  final double latitude;
  final double longitude;

  final ClimaAtual atual;

  final List<PrevisaoDia> previsao;

  final DateTime atualizadoEm;

  const Clima({
    required this.cidade,
    required this.estado,
    required this.latitude,
    required this.longitude,
    required this.atual,
    required this.previsao,
    required this.atualizadoEm,
  });

  Map<String, dynamic> toJson() {
    return {
      'cidade': cidade,
      'estado': estado,
      'latitude': latitude,
      'longitude': longitude,
      'atual': atual.toJson(),
      'previsao': previsao.map((dia) => dia.toJson()).toList(),
      'atualizadoEm': atualizadoEm.toIso8601String(),
    };
  }

  factory Clima.fromJson(Map<String, dynamic> json) {
    final previsaoJson = json['previsao'] as List<dynamic>;

    return Clima(
      cidade: json['cidade'] as String,
      estado: json['estado'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      atual: ClimaAtual.fromJson(
        Map<String, dynamic>.from(json['atual'] as Map),
      ),
      previsao: previsaoJson
          .map(
            (dia) =>
                PrevisaoDia.fromJson(Map<String, dynamic>.from(dia as Map)),
          )
          .toList(),
      atualizadoEm: DateTime.parse(json['atualizadoEm'] as String),
    );
  }

  bool get possuiPrevisao {
    return previsao.isNotEmpty;
  }
}
