enum StatusPlantacao { plantado, crescendo, pronto, finalizado }

extension StatusPlantacaoX on StatusPlantacao {
  String get valor =>
      ['Plantado', 'Crescendo', 'Pronto para colher', 'Finalizado'][index];
  static StatusPlantacao from(String v) => StatusPlantacao.values.firstWhere(
    (e) => e.valor == v,
    orElse: () => StatusPlantacao.plantado,
  );
}

enum StatusTarefa { pendente, concluida, atrasada }

extension StatusTarefaX on StatusTarefa {
  String get valor => ['Pendente', 'Concluida', 'Atrasada'][index];
  static StatusTarefa from(String v) => StatusTarefa.values.firstWhere(
    (e) => e.valor == v,
    orElse: () => StatusTarefa.pendente,
  );
}

enum PrioridadeTarefa { baixa, media, alta }

extension PrioridadeTarefaX on PrioridadeTarefa {
  String get valor => ['Baixa', 'Media', 'Alta'][index];
  static PrioridadeTarefa from(String v) => PrioridadeTarefa.values.firstWhere(
    (e) => e.valor == v,
    orElse: () => PrioridadeTarefa.media,
  );
}

enum TipoFinanca { receita, despesa }

extension TipoFinancaX on TipoFinanca {
  String get valor => this == TipoFinanca.receita ? 'Receita' : 'Despesa';
  static TipoFinanca from(String v) =>
      v == 'Despesa' ? TipoFinanca.despesa : TipoFinanca.receita;
}
