class Safra {
  final int? id;
  final int usuarioId;
  final String nome;
  final DateTime? dataInicio;
  final DateTime? dataFim;

  const Safra({
    this.id,
    required this.usuarioId,
    required this.nome,
    this.dataInicio,
    this.dataFim,
  });

  Safra copyWith({
    int? id,
    int? usuarioId,
    String? nome,
    DateTime? dataInicio,
    DateTime? dataFim,
  }) {
    return Safra(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      nome: nome ?? this.nome,
      dataInicio: dataInicio ?? this.dataInicio,
      dataFim: dataFim ?? this.dataFim,
    );
  }

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'usuario_id': usuarioId,
    'nome': nome,
    'data_inicio': dataInicio?.toIso8601String(),
    'data_fim': dataFim?.toIso8601String(),
  };

  factory Safra.fromMap(Map<String, dynamic> m) => Safra(
    id: m['id'] as int?,
    usuarioId: m['usuario_id'] as int,
    nome: m['nome'] as String,
    dataInicio: m['data_inicio'] != null
        ? DateTime.parse(m['data_inicio'] as String)
        : null,
    dataFim: m['data_fim'] != null
        ? DateTime.parse(m['data_fim'] as String)
        : null,
  );
}
