import '../core/utils/enums.dart';

class Plantacao {
  final int? id;
  final int usuarioId;
  final int culturaId;

  final String nome;

  final double? area;
  final int? quantidade;

  final DateTime plantio;

  /// Início da janela estimada de colheita.
  final DateTime? colheitaInicio;

  /// Fim da janela estimada de colheita.
  final DateTime? colheitaFim;

  final StatusPlantacao status;

  final String? observacoes;

  /// Nome trazido através do JOIN com a tabela culturas.
  final String? nomeCultura;

  Plantacao({
    this.id,
    required this.usuarioId,
    required this.culturaId,
    required this.nome,
    this.area,
    this.quantidade,
    required this.plantio,
    this.colheitaInicio,
    this.colheitaFim,
    this.status = StatusPlantacao.plantado,
    this.observacoes,
    this.nomeCultura,
  });

  Map<String, dynamic> toMap() {
    return {
      'usuario_id': usuarioId,
      'cultura_id': culturaId,
      'nome_plantacao': nome,
      'area_plantada': area,
      'quantidade_plantada': quantidade,
      'data_plantio': _formatarDataBanco(plantio),
      'previsao_colheita_inicio': colheitaInicio == null
          ? null
          : _formatarDataBanco(colheitaInicio!),
      'previsao_colheita_fim': colheitaFim == null
          ? null
          : _formatarDataBanco(colheitaFim!),
      'status': status.valor,
      'observacoes': observacoes,
      'data_criacao': DateTime.now().toIso8601String(),
    };
  }

  factory Plantacao.fromMap(Map<String, dynamic> map) {
    return Plantacao(
      id: map['id'] as int?,
      usuarioId: map['usuario_id'] as int,
      culturaId: map['cultura_id'] as int,
      nome: map['nome_plantacao'] as String,
      area: (map['area_plantada'] as num?)?.toDouble(),
      quantidade: (map['quantidade_plantada'] as num?)?.toInt(),
      plantio: DateTime.parse(map['data_plantio'] as String),
      colheitaInicio: map['previsao_colheita_inicio'] == null
          ? null
          : DateTime.parse(map['previsao_colheita_inicio'] as String),
      colheitaFim: map['previsao_colheita_fim'] == null
          ? null
          : DateTime.parse(map['previsao_colheita_fim'] as String),
      status: StatusPlantacaoX.from(map['status'] as String),
      observacoes: map['observacoes'] as String?,
      nomeCultura: map['nome_cultura'] as String?,
    );
  }

  // ==========================================================
  // AUTOMAÇÕES DO SAFRA+
  // ==========================================================

  /// Quantidade de dias decorridos desde o plantio.
  int get diasDesdePlantio {
    final hoje = _removerHorario(DateTime.now());

    final dataPlantio = _removerHorario(plantio);

    final diferenca = hoje.difference(dataPlantio);

    if (diferenca.inDays < 0) {
      return 0;
    }

    return diferenca.inDays;
  }

  /// Quantidade estimada de dias entre o plantio
  /// e o final da janela de colheita.
  int? get duracaoEstimadaDias {
    if (colheitaFim == null) {
      return null;
    }

    return colheitaFim!.difference(plantio).inDays;
  }

  /// Progresso baseado exclusivamente no tempo decorrido.
  ///
  /// Importante:
  /// isso NÃO significa maturação agronômica real.
  double get progressoTemporal {
    final duracao = duracaoEstimadaDias;

    if (duracao == null || duracao <= 0) {
      return 0.0;
    }

    final progresso = diasDesdePlantio / duracao;

    return progresso.clamp(0.0, 1.0);
  }

  /// Progresso convertido para porcentagem.
  ///
  /// Exemplo:
  /// 0.50 -> 50
  int get progressoPercentual {
    return (progressoTemporal * 100).round();
  }

  /// Número de dias até o início da janela estimada.
  ///
  /// Exemplo:
  /// 7  -> faltam 7 dias.
  /// 0  -> começa hoje.
  /// -2 -> começou há 2 dias.
  int? get diasParaInicioColheita {
    if (colheitaInicio == null) {
      return null;
    }

    final hoje = _removerHorario(DateTime.now());

    final inicio = _removerHorario(colheitaInicio!);

    return inicio.difference(hoje).inDays;
  }

  /// Retorna true quando a plantação já chegou
  /// ao início da janela estimada de colheita.
  bool get entrouNaJanelaColheita {
    final dias = diasParaInicioColheita;

    if (dias == null) {
      return false;
    }

    return dias <= 0;
  }

  /// Retorna true quando já passou do fim da
  /// janela estimada de colheita.
  bool get passouDaJanelaColheita {
    if (colheitaFim == null) {
      return false;
    }

    final hoje = _removerHorario(DateTime.now());

    final fim = _removerHorario(colheitaFim!);

    return hoje.isAfter(fim);
  }

  /// Consideraremos "colheita próxima" quando
  /// faltarem no máximo 7 dias para o início
  /// da janela estimada.
  bool get colheitaProxima {
    final dias = diasParaInicioColheita;

    if (dias == null) {
      return false;
    }

    return dias >= 0 && dias <= 7;
  }

  static DateTime _removerHorario(DateTime data) {
    return DateTime(data.year, data.month, data.day);
  }

  static String _formatarDataBanco(DateTime data) {
    return data.toIso8601String().split('T').first;
  }
}
