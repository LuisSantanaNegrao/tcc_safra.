import '../core/utils/enums.dart';
import '../core/utils/status_financa.dart';

class Financa {
  /// Atalhos usados nos cálculos e nos testes.
  static const receita = TipoFinanca.receita;
  static const despesa = TipoFinanca.despesa;

  final int? id;
  final int usuarioId;
  final int? plantacaoId;
  final int? safraId;
  final TipoFinanca tipo;
  final String categoria;
  final String descricao;
  final double valor;
  final DateTime data;
  final StatusFinanca status;
  final DateTime? dataRealizada;
  final String? nomePlantacao;

  const Financa({
    this.id,
    required this.usuarioId,
    this.plantacaoId,
    this.safraId,
    required this.tipo,
    required this.categoria,
    required this.descricao,
    required this.valor,
    required this.data,
    this.status = StatusFinanca.realizado,
    this.dataRealizada,
    this.nomePlantacao,
  });

  DateTime get dataLancamento => data;
  bool get ehReceita => tipo == TipoFinanca.receita;
  bool get ehDespesa => tipo == TipoFinanca.despesa;
  bool get ehPrevisto => status == StatusFinanca.previsto;
  int get valorCentavos => (valor * 100).round();

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'usuario_id': usuarioId,
    'plantacao_id': plantacaoId,
    'safra_id': safraId,
    'tipo': tipo.valor,
    'categoria': categoria,
    'descricao': descricao,
    'valor': valor,
    'data_lancamento': data.toIso8601String(),
    'status': status.valor,
    'data_realizada': dataRealizada?.toIso8601String(),
  };

  factory Financa.fromMap(Map<String, dynamic> m) {
    final status = StatusFinanca.fromString(m['status'] as String?);
    final lanc = DateTime.parse(m['data_lancamento'] as String);
    final realizadaStr = m['data_realizada'] as String?;

    return Financa(
      id: m['id'] as int?,
      usuarioId: m['usuario_id'] as int,
      plantacaoId: m['plantacao_id'] as int?,
      safraId: m['safra_id'] as int?,
      tipo: TipoFinancaX.from(m['tipo'] as String),
      categoria: (m['categoria'] as String?) ?? 'Outros',
      descricao: (m['descricao'] as String?) ?? '',
      valor: (m['valor'] as num).toDouble(),
      data: lanc,
      status: status,
      dataRealizada: realizadaStr != null
          ? DateTime.parse(realizadaStr)
          : (status == StatusFinanca.realizado ? lanc : null),
      nomePlantacao: m['nome_plantacao'] as String?,
    );
  }
}
