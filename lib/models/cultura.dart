class Cultura {
  final int? id;
  final String nome;
  final int cicloMinimoDias;
  final int cicloMaximoDias;
  final String? fonte;

  const Cultura({
    this.id,
    required this.nome,
    required this.cicloMinimoDias,
    required this.cicloMaximoDias,
    this.fonte,
  });

  factory Cultura.fromMap(Map<String, dynamic> map) {
    return Cultura(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      cicloMinimoDias: (map['ciclo_minimo_dias'] as num?)?.toInt() ?? 0,
      cicloMaximoDias: (map['ciclo_maximo_dias'] as num?)?.toInt() ?? 0,
      fonte: map['fonte'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'ciclo_minimo_dias': cicloMinimoDias,
      'ciclo_maximo_dias': cicloMaximoDias,
      'fonte': fonte,
    };
  }

  bool get possuiCicloEstimado {
    return cicloMinimoDias > 0 && cicloMaximoDias >= cicloMinimoDias;
  }

  DateTime? calcularInicioColheita(DateTime dataPlantio) {
    if (!possuiCicloEstimado) {
      return null;
    }

    return dataPlantio.add(Duration(days: cicloMinimoDias));
  }

  DateTime? calcularFimColheita(DateTime dataPlantio) {
    if (!possuiCicloEstimado) {
      return null;
    }

    return dataPlantio.add(Duration(days: cicloMaximoDias));
  }
}
