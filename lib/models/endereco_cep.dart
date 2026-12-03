class EnderecoCep {
  final String cep;
  final String? logradouro;
  final String? bairro;
  final String cidade;
  final String uf;
  final String? estado;
  final String? codigoIbge;

  const EnderecoCep({
    required this.cep,
    this.logradouro,
    this.bairro,
    required this.cidade,
    required this.uf,
    this.estado,
    this.codigoIbge,
  });

  factory EnderecoCep.fromJson(Map<String, dynamic> json) {
    return EnderecoCep(
      cep: json['cep']?.toString() ?? '',
      logradouro: _textoOuNull(json['logradouro']),
      bairro: _textoOuNull(json['bairro']),
      cidade: json['localidade']?.toString().trim() ?? '',
      uf: json['uf']?.toString().trim() ?? '',
      estado: _textoOuNull(json['estado']),
      codigoIbge: _textoOuNull(json['ibge']),
    );
  }

  static String? _textoOuNull(dynamic valor) {
    if (valor == null) {
      return null;
    }

    final texto = valor.toString().trim();

    if (texto.isEmpty) {
      return null;
    }

    return texto;
  }

  bool get possuiLocalizacaoValida {
    return cidade.isNotEmpty && uf.isNotEmpty;
  }

  String get cidadeUf {
    if (cidade.isEmpty && uf.isEmpty) {
      return '';
    }

    if (cidade.isEmpty) {
      return uf;
    }

    if (uf.isEmpty) {
      return cidade;
    }

    return '$cidade - $uf';
  }
}
