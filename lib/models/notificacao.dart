class Notificacao {
  final int? id;
  final int usuarioId;

  final String titulo;
  final String mensagem;

  /// Exemplos:
  /// colheita_proxima
  /// colheita_iniciada
  /// colheita_atrasada
  /// tarefa_hoje
  /// tarefa_atrasada
  final String tipo;

  /// Identifica o registro relacionado à notificação.
  ///
  /// Pode representar, por exemplo:
  /// - ID da plantação
  /// - ID da tarefa
  final int? referenciaId;

  /// Chave utilizada para evitar notificações duplicadas.
  ///
  /// Exemplos:
  /// colheita_proxima_5
  /// tarefa_atrasada_12
  final String? chaveUnica;

  final bool lida;

  final DateTime dataCriacao;

  final DateTime? dataLeitura;

  Notificacao({
    this.id,
    required this.usuarioId,
    required this.titulo,
    required this.mensagem,
    required this.tipo,
    this.referenciaId,
    this.chaveUnica,
    this.lida = false,
    DateTime? dataCriacao,
    this.dataLeitura,
  }) : dataCriacao = dataCriacao ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'usuario_id': usuarioId,
      'titulo': titulo,
      'mensagem': mensagem,
      'tipo': tipo,
      'referencia_id': referenciaId,
      'chave_unica': chaveUnica,
      'lida': lida ? 1 : 0,
      'data_criacao': dataCriacao.toIso8601String(),
      'data_leitura': dataLeitura?.toIso8601String(),
    };
  }

  factory Notificacao.fromMap(Map<String, dynamic> map) {
    return Notificacao(
      id: map['id'] as int?,
      usuarioId: map['usuario_id'] as int,
      titulo: map['titulo'] as String,
      mensagem: map['mensagem'] as String,
      tipo: map['tipo'] as String,
      referenciaId: (map['referencia_id'] as num?)?.toInt(),
      chaveUnica: map['chave_unica'] as String?,
      lida: (map['lida'] as num?)?.toInt() == 1,
      dataCriacao: DateTime.parse(map['data_criacao'] as String),
      dataLeitura: map['data_leitura'] == null
          ? null
          : DateTime.parse(map['data_leitura'] as String),
    );
  }

  Notificacao copyWith({
    int? id,
    int? usuarioId,
    String? titulo,
    String? mensagem,
    String? tipo,
    int? referenciaId,
    String? chaveUnica,
    bool? lida,
    DateTime? dataCriacao,
    DateTime? dataLeitura,
  }) {
    return Notificacao(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      titulo: titulo ?? this.titulo,
      mensagem: mensagem ?? this.mensagem,
      tipo: tipo ?? this.tipo,
      referenciaId: referenciaId ?? this.referenciaId,
      chaveUnica: chaveUnica ?? this.chaveUnica,
      lida: lida ?? this.lida,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      dataLeitura: dataLeitura ?? this.dataLeitura,
    );
  }
}
