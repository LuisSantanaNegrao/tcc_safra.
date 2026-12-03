enum StatusFinanca {
  previsto,
  realizado;

  String get valor => name;

  String get rotulo => this == previsto ? 'Previsto' : 'Realizado';

  /// Registros antigos (sem status) são tratados como realizados.
  static StatusFinanca fromString(String? v) =>
      v == 'previsto' ? StatusFinanca.previsto : StatusFinanca.realizado;
}
