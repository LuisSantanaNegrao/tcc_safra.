import '../core/utils/calculos_financeiros.dart';
import '../models/financa.dart';

enum ResultadoPeriodo { lucro, prejuizo, equilibrio }

class Fmt {
  static String moeda(int centavos) {
    final v = centavos.abs();
    final inteiro = (v ~/ 100).toString();
    final cent = (v % 100).toString().padLeft(2, '0');
    final b = StringBuffer();
    for (var i = 0; i < inteiro.length; i++) {
      if (i > 0 && (inteiro.length - i) % 3 == 0) b.write('.');
      b.write(inteiro[i]);
    }
    return '${centavos < 0 ? '-' : ''}R\$ $b,$cent';
  }

  static String data(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String dataHora(DateTime d) =>
      '${data(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String pct(double v) =>
      '${v.toStringAsFixed(1).replaceAll('.', ',')}%';
}

class FiltroRelatorio {
  final DateTime inicio;
  final DateTime fim;
  final int? plantacaoId;
  final int? safraId;

  const FiltroRelatorio({
    required this.inicio,
    required this.fim,
    this.plantacaoId,
    this.safraId,
  });
}

class LinhaRelatorio {
  final String nome;
  final int receita;
  final int despesa;

  const LinhaRelatorio(this.nome, this.receita, this.despesa);

  int get resultado => receita - despesa;
  double? get margem => receita > 0 ? resultado / receita * 100 : null;
}

class DadosRelatorio {
  static const semPlantacao = 'Sem plantação';

  final FiltroRelatorio filtro;
  final String produtor;
  final String? plantacaoNome;
  final String? safraNome;
  final DateTime geradoEm;
  final ResumoFinanceiro resumo;
  final List<Financa> lancamentos;
  final List<LinhaRelatorio> porPlantacao;
  final List<LinhaRelatorio> porSafra;
  final List<LinhaRelatorio> despesasPorCategoria;
  final List<LinhaRelatorio> receitasPorCategoria;
  final List<LinhaRelatorio> porMes;
  final List<String> destaques;

  const DadosRelatorio._({
    required this.filtro,
    required this.produtor,
    required this.plantacaoNome,
    required this.safraNome,
    required this.geradoEm,
    required this.resumo,
    required this.lancamentos,
    required this.porPlantacao,
    required this.porSafra,
    required this.despesasPorCategoria,
    required this.receitasPorCategoria,
    required this.porMes,
    required this.destaques,
  });

  ResultadoPeriodo get resultado => resumo.lucroRealizado > 0
      ? ResultadoPeriodo.lucro
      : resumo.lucroRealizado < 0
      ? ResultadoPeriodo.prejuizo
      : ResultadoPeriodo.equilibrio;

  String get tituloResultado => switch (resultado) {
    ResultadoPeriodo.lucro => 'LUCRO NO PERÍODO',
    ResultadoPeriodo.prejuizo => 'PREJUÍZO NO PERÍODO',
    ResultadoPeriodo.equilibrio => 'RESULTADO EM EQUILÍBRIO',
  };

  double? get margem => resumo.receitaRealizada > 0
      ? resumo.lucroRealizado / resumo.receitaRealizada * 100
      : null;

  String get periodoTexto =>
      '${Fmt.data(filtro.inicio)} a ${Fmt.data(filtro.fim)}';

  String get filtrosTexto {
    final p = <String>[
      if (plantacaoNome != null) 'Plantação: $plantacaoNome',
      if (safraNome != null) 'Safra: $safraNome',
    ];
    return p.isEmpty ? 'Todas as plantações e safras' : p.join(' | ');
  }

  static String _chaveMes(Financa f) {
    final r = CalculosFinanceiros.dataReferencia(f);
    return '${r.year}-${r.month.toString().padLeft(2, '0')}';
  }

  static List<LinhaRelatorio> _agrupar(
    Iterable<Financa> itens,
    String Function(Financa) chave,
  ) {
    final r = <String, int>{};
    final d = <String, int>{};
    for (final f in itens) {
      final k = chave(f);
      if (f.ehReceita) {
        r[k] = (r[k] ?? 0) + f.valorCentavos;
      } else {
        d[k] = (d[k] ?? 0) + f.valorCentavos;
      }
    }
    return {
      ...r.keys,
      ...d.keys,
    }.map((n) => LinhaRelatorio(n, r[n] ?? 0, d[n] ?? 0)).toList();
  }

  static DadosRelatorio montar({
    required List<Financa> todas,
    required FiltroRelatorio filtro,
    required String produtor,
    String? plantacaoNome,
    String? safraNome,
    Map<int, String> safraNomes = const {},
  }) {
    final lista =
        CalculosFinanceiros.filtrar(
          todas,
          FiltroFinanceiro(
            inicio: filtro.inicio,
            fim: filtro.fim,
            plantacaoId: filtro.plantacaoId,
            safraId: filtro.safraId,
          ),
        )..sort(
          (a, b) =>
              CalculosFinanceiros.dataReferencia(a)
                  .compareTo(CalculosFinanceiros.dataReferencia(b)),
        );

    final resumo = CalculosFinanceiros.resumir(lista);
    final real = lista.where((f) => !f.ehPrevisto).toList();

    final porPlantacao = _agrupar(
      real,
      (f) =>
          f.nomePlantacao ??
          (f.plantacaoId != null
              ? 'Plantação #${f.plantacaoId}'
              : semPlantacao),
    )..sort((a, b) => b.resultado.compareTo(a.resultado));

    final porSafra = _agrupar(
      real.where((f) => f.safraId != null),
      (f) => safraNomes[f.safraId] ?? 'Safra #${f.safraId}',
    )..sort((a, b) => b.resultado.compareTo(a.resultado));

    final despesas = _agrupar(
      real.where((f) => f.ehDespesa),
      (f) => f.categoria,
    )..sort((a, b) => b.despesa.compareTo(a.despesa));
    final receitas = _agrupar(
      real.where((f) => f.ehReceita),
      (f) => f.categoria,
    )..sort((a, b) => b.receita.compareTo(a.receita));

    final meses = _agrupar(real, _chaveMes)
      ..sort((a, b) => a.nome.compareTo(b.nome));
    final porMes = meses.map((l) {
      final p = l.nome.split('-');
      return LinhaRelatorio('${p[1]}/${p[0]}', l.receita, l.despesa);
    }).toList();

    // ---- Destaques ----
    final d = <String>[];
    final nomeadas = porPlantacao.where((l) => l.nome != semPlantacao).toList();
    if (nomeadas.isNotEmpty) {
      final m = nomeadas.first;
      d.add(
        m.resultado > 0
            ? 'Plantação mais lucrativa: ${m.nome} (${Fmt.moeda(m.resultado)})'
            : 'Melhor resultado entre as plantações: ${m.nome} (${Fmt.moeda(m.resultado)})',
      );
      final p = nomeadas.last;
      if (nomeadas.length > 1 && p.resultado < 0) {
        d.add('Plantação com prejuízo: ${p.nome} (${Fmt.moeda(p.resultado)})');
      }
    }
    for (final l in porPlantacao.where((l) => l.nome == semPlantacao)) {
      d.add(
        'Lançamentos sem plantação: resultado de ${Fmt.moeda(l.resultado)} '
        'fora do ranking de plantações.',
      );
    }
    if (despesas.isNotEmpty && resumo.despesaRealizada > 0) {
      final m = despesas.first;
      final p = m.despesa / resumo.despesaRealizada * 100;
      d.add(
        'Maior custo: ${m.nome} (${Fmt.moeda(m.despesa)}, ${Fmt.pct(p)} das despesas)',
      );
      if (p >= 40) {
        d.add(
          'Atenção: ${m.nome} concentra ${Fmt.pct(p)} dos custos do período.',
        );
      }
    }
    final recs = real.where((f) => f.ehReceita).toList();
    if (recs.isNotEmpty) {
      final m = recs.reduce(
        (a, b) => a.valorCentavos >= b.valorCentavos ? a : b,
      );
      d.add(
        'Maior receita: ${m.descricao.isEmpty ? m.categoria : m.descricao} '
        '(${Fmt.moeda(m.valorCentavos)})',
      );
    }
    if (porMes.length > 1) {
      final m = porMes.reduce((a, b) => a.resultado >= b.resultado ? a : b);
      d.add('Melhor mês: ${m.nome} (${Fmt.moeda(m.resultado)})');
    }

    return DadosRelatorio._(
      filtro: filtro,
      produtor: produtor,
      plantacaoNome: plantacaoNome,
      safraNome: safraNome,
      geradoEm: DateTime.now(),
      resumo: resumo,
      lancamentos: lista,
      porPlantacao: porPlantacao,
      porSafra: porSafra,
      despesasPorCategoria: despesas,
      receitasPorCategoria: receitas,
      porMes: porMes,
      destaques: d,
    );
  }
}
