import 'package:flutter/material.dart';

enum TipoInsumo { fertilizante, defensivo, semente, irrigacao, outro }

extension TipoInsumoX on TipoInsumo {
  String get valor => name;

  String get rotulo => switch (this) {
    TipoInsumo.fertilizante => 'Fertilizante',
    TipoInsumo.defensivo => 'Defensivo',
    TipoInsumo.semente => 'Semente',
    TipoInsumo.irrigacao => 'Irrigação',
    TipoInsumo.outro => 'Outro',
  };

  IconData get icone => switch (this) {
    TipoInsumo.fertilizante => Icons.grass_rounded,
    TipoInsumo.defensivo => Icons.bug_report_outlined,
    TipoInsumo.semente => Icons.eco_outlined,
    TipoInsumo.irrigacao => Icons.water_drop_outlined,
    TipoInsumo.outro => Icons.inventory_2_outlined,
  };

  /// Fertilizantes e defensivos ficam juntos no currículo.
  bool get ehAgroquimico =>
      this == TipoInsumo.fertilizante || this == TipoInsumo.defensivo;

  static TipoInsumo from(String? v) => TipoInsumo.values.firstWhere(
    (t) => t.name == v,
    orElse: () => TipoInsumo.outro,
  );
}

/// Dados mínimos de uma safra (usados para filtros e currículo).
class SafraBasica {
  final int id;
  final String nome;
  final DateTime? inicio;
  final DateTime? fim;

  const SafraBasica({
    required this.id,
    required this.nome,
    this.inicio,
    this.fim,
  });

  factory SafraBasica.fromMap(Map<String, dynamic> m) => SafraBasica(
    id: m['id'] as int,
    nome: m['nome'] as String,
    inicio: m['data_inicio'] == null
        ? null
        : DateTime.tryParse(m['data_inicio'] as String),
    fim: m['data_fim'] == null
        ? null
        : DateTime.tryParse(m['data_fim'] as String),
  );
}

class Insumo {
  final int? id;
  final int usuarioId;
  final int? plantacaoId;
  final int? safraId;
  final TipoInsumo tipo;
  final String produto;
  final double? quantidade;
  final String? unidade;
  final DateTime? data;
  final String? observacoes;
  final String? nomePlantacao;
  final String? nomeSafra;

  const Insumo({
    this.id,
    required this.usuarioId,
    this.plantacaoId,
    this.safraId,
    required this.tipo,
    required this.produto,
    this.quantidade,
    this.unidade,
    this.data,
    this.observacoes,
    this.nomePlantacao,
    this.nomeSafra,
  });

  static String formatarNumero(double v) => v
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'\.?0+$'), '')
      .replaceAll('.', ',');

  /// Ex.: "12,5 kg". Null quando não há quantidade registrada.
  String? get quantidadeTexto {
    if (quantidade == null) return null;
    final u = (unidade ?? '').trim();
    return u.isEmpty
        ? formatarNumero(quantidade!)
        : '${formatarNumero(quantidade!)} $u';
  }

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'usuario_id': usuarioId,
    'plantacao_id': plantacaoId,
    'safra_id': safraId,
    'tipo': tipo.valor,
    'produto': produto,
    'quantidade': quantidade,
    'unidade': unidade,
    'data_aplicacao': data?.toIso8601String().split('T').first,
    'observacoes': observacoes,
  };

  factory Insumo.fromMap(Map<String, dynamic> m) => Insumo(
    id: m['id'] as int?,
    usuarioId: m['usuario_id'] as int,
    plantacaoId: m['plantacao_id'] as int?,
    safraId: m['safra_id'] as int?,
    tipo: TipoInsumoX.from(m['tipo'] as String?),
    produto: (m['produto'] as String?) ?? '',
    quantidade: (m['quantidade'] as num?)?.toDouble(),
    unidade: m['unidade'] as String?,
    data: m['data_aplicacao'] == null
        ? null
        : DateTime.tryParse(m['data_aplicacao'] as String),
    observacoes: m['observacoes'] as String?,
    nomePlantacao: m['nome_plantacao'] as String?,
    nomeSafra: m['nome_safra'] as String?,
  );
}
