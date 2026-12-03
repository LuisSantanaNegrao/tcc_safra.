import '../core/utils/enums.dart';

class Tarefa {
  final int? id;
  final int usuarioId;
  final int? plantacaoId;
  final String titulo;
  final String? descricao;
  final DateTime data;
  final StatusTarefa status;
  final PrioridadeTarefa prioridade;
  final String? nomePlantacao;
  Tarefa({
    this.id,
    required this.usuarioId,
    this.plantacaoId,
    required this.titulo,
    this.descricao,
    required this.data,
    this.status = StatusTarefa.pendente,
    this.prioridade = PrioridadeTarefa.media,
    this.nomePlantacao,
  });
  Map<String, dynamic> toMap() => {
    'usuario_id': usuarioId,
    'plantacao_id': plantacaoId,
    'titulo': titulo,
    'descricao': descricao,
    'data_tarefa': data.toIso8601String().split('T')[0],
    'status': status.valor,
    'prioridade': prioridade.valor,
    'data_criacao': DateTime.now().toIso8601String(),
  };
  factory Tarefa.fromMap(Map<String, dynamic> m) => Tarefa(
    id: m['id'],
    usuarioId: m['usuario_id'],
    plantacaoId: m['plantacao_id'],
    titulo: m['titulo'],
    descricao: m['descricao'],
    data: DateTime.parse(m['data_tarefa']),
    status: StatusTarefaX.from(m['status']),
    prioridade: PrioridadeTarefaX.from(m['prioridade']),
    nomePlantacao: m['nome_plantacao'],
  );
}
