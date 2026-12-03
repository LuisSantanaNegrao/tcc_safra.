import 'dart:typed_data';

import 'package:excel/excel.dart' as xl;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/utils/calculos_financeiros.dart';
import 'relatorio_financeiro_dados.dart';

class RelatorioFinanceiroExportador {
  // ============================================================
  // PDF
  // ============================================================
  static Future<Uint8List> pdf(DadosRelatorio d) async {
    final verde = PdfColor.fromHex('#2E7D4F');
    final vermelho = PdfColor.fromHex('#C62828');
    final corRes = switch (d.resultado) {
      ResultadoPeriodo.lucro => verde,
      ResultadoPeriodo.prejuizo => vermelho,
      ResultadoPeriodo.equilibrio => PdfColors.grey700,
    };
    final r = d.resumo;

    pw.Widget secao(String t) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
      child: pw.Text(
        t,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: verde,
        ),
      ),
    );

    pw.Widget tabela(
      List<String> h,
      List<List<String>> linhas, {
      Set<int> direita = const {},
      double fonte = 9,
    }) {
      final al = {for (final i in direita) i: pw.Alignment.centerRight};
      return pw.TableHelper.fromTextArray(
        headers: h,
        data: linhas.isEmpty
            ? [
                [
                  'Sem lançamentos no período',
                  ...List.filled(h.length - 1, ''),
                ],
              ]
            : linhas,
        headerStyle: pw.TextStyle(
          fontSize: fonte,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
        headerDecoration: pw.BoxDecoration(color: verde),
        cellStyle: pw.TextStyle(fontSize: fonte),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        cellAlignments: al,
        headerAlignments: al,
        oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
      );
    }

    List<String> linhaRes(LinhaRelatorio l) => [
      l.nome,
      Fmt.moeda(l.receita),
      Fmt.moeda(l.despesa),
      Fmt.moeda(l.resultado),
      l.margem == null ? '-' : Fmt.pct(l.margem!),
    ];

    List<List<String>> categorias(List<LinhaRelatorio> ls, bool receita) {
      final total = receita ? r.receitaRealizada : r.despesaRealizada;
      return ls.map((l) {
        final v = receita ? l.receita : l.despesa;
        return [
          l.nome,
          Fmt.moeda(v),
          total > 0 ? Fmt.pct(v / total * 100) : '-',
        ];
      }).toList();
    }

    final doc = pw.Document(title: 'Relatório financeiro');
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (c) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Safra+  |  Página ${c.pageNumber} de ${c.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (_) => [
          pw.Text(
            'Safra+',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: verde,
            ),
          ),
          pw.Text(
            'Relatório financeiro',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          if (d.produtor.isNotEmpty) pw.Text('Produtor: ${d.produtor}'),
          pw.Text('Período: ${d.periodoTexto}'),
          pw.Text(d.filtrosTexto),
          pw.Text(
            'Gerado em ${Fmt.dataHora(d.geradoEm)}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 12),
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: corRes, width: 1.5),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  d.tituloResultado,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: corRes,
                  ),
                ),
                pw.Text(
                  Fmt.moeda(r.lucroRealizado),
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: corRes,
                  ),
                ),
              ],
            ),
          ),
          secao('Resumo (valores realizados)'),
          tabela(
            ['Item', 'Valor'],
            [
              ['Receitas', Fmt.moeda(r.receitaRealizada)],
              ['Despesas', Fmt.moeda(r.despesaRealizada)],
              ['Resultado', Fmt.moeda(r.lucroRealizado)],
              ['Margem', d.margem == null ? '-' : Fmt.pct(d.margem!)],
            ],
            direita: {1},
          ),
          ...[
            secao('Destaques'),
            if (d.destaques.isEmpty)
              pw.Text(
                'Sem destaques no período',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ...d.destaques.map(
              (t) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text('- $t', style: const pw.TextStyle(fontSize: 10)),
              ),
            ),
          ],
          ...[
            secao('Resultado por plantação'),
            tabela(
              ['Plantação', 'Receitas', 'Despesas', 'Resultado', 'Margem'],
              d.porPlantacao.map(linhaRes).toList(),
              direita: {1, 2, 3, 4},
            ),
          ],
          ...[
            secao('Resultado por safra'),
            tabela(
              ['Safra', 'Receitas', 'Despesas', 'Resultado', 'Margem'],
              d.porSafra.map(linhaRes).toList(),
              direita: {1, 2, 3, 4},
            ),
          ],
          ...[
            secao('Despesas por categoria'),
            tabela(
              ['Categoria', 'Valor', '% das despesas'],
              categorias(d.despesasPorCategoria, false),
              direita: {1, 2},
            ),
          ],
          ...[
            secao('Receitas por categoria'),
            tabela(
              ['Categoria', 'Valor', '% das receitas'],
              categorias(d.receitasPorCategoria, true),
              direita: {1, 2},
            ),
          ],
          ...[
            secao('Evolução mensal'),
            tabela(
              ['Mês', 'Receitas', 'Despesas', 'Resultado'],
              d.porMes
                  .map(
                    (l) => [
                      l.nome,
                      Fmt.moeda(l.receita),
                      Fmt.moeda(l.despesa),
                      Fmt.moeda(l.resultado),
                    ],
                  )
                  .toList(),
              direita: {1, 2, 3},
            ),
          ],
          secao('Previsto (ainda não realizado)'),
          tabela(
            ['Item', 'Valor'],
            [
              ['A receber', Fmt.moeda(r.receitaPrevista)],
              ['A pagar', Fmt.moeda(r.despesaPrevista)],
              ['Resultado previsto', Fmt.moeda(r.lucroPrevisto)],
            ],
            direita: {1},
          ),
          secao('Lançamentos detalhados'),
          tabela(
            [
              'Data',
              'Tipo',
              'Categoria',
              'Descrição',
              'Plantação',
              'Status',
              'Valor',
            ],
            d.lancamentos
                .map(
                  (f) => [
                    Fmt.data(CalculosFinanceiros.dataReferencia(f)),
                    f.ehReceita ? 'Receita' : 'Despesa',
                    f.categoria,
                    f.descricao,
                    f.nomePlantacao ?? '-',
                    f.ehPrevisto ? 'Previsto' : 'Realizado',
                    Fmt.moeda(f.valorCentavos),
                  ],
                )
                .toList(),
            direita: {6},
            fonte: 8,
          ),
        ],
      ),
    );
    return doc.save();
  }

  // ============================================================
  // EXCEL
  // ============================================================
  static xl.CellValue _t(String s) => xl.TextCellValue(s);
  static xl.CellValue _n(int centavos) => xl.DoubleCellValue(centavos / 100);

  static void _linha(
    xl.Sheet s,
    List<xl.CellValue?> v, {
    bool negrito = false,
  }) {
    s.appendRow(v);
    if (!negrito) return;
    final row = s.maxRows - 1;
    for (var c = 0; c < v.length; c++) {
      s
          .cell(xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row))
          .cellStyle = xl.CellStyle(
        bold: true,
      );
    }
  }

  static void _larguras(xl.Sheet s, List<double> l) {
    for (var i = 0; i < l.length; i++) {
      s.setColumnWidth(i, l[i]);
    }
  }

  static List<int> excel(DadosRelatorio d) {
    final x = xl.Excel.createExcel();
    final padrao = x.getDefaultSheet();
    if (padrao != null) x.rename(padrao, 'Resumo');
    final r = d.resumo;

    // Resumo
    final s = x['Resumo'];
    _linha(s, [_t('Relatório financeiro - Safra+')], negrito: true);
    if (d.produtor.isNotEmpty) _linha(s, [_t('Produtor'), _t(d.produtor)]);
    _linha(s, [_t('Período'), _t(d.periodoTexto)]);
    _linha(s, [_t('Filtros'), _t(d.filtrosTexto)]);
    _linha(s, [_t('Gerado em'), _t(Fmt.dataHora(d.geradoEm))]);
    _linha(s, []);
    _linha(s, [_t('Situação'), _t(d.tituloResultado)], negrito: true);
    _linha(s, [_t('Receitas realizadas (R\$)'), _n(r.receitaRealizada)]);
    _linha(s, [_t('Despesas realizadas (R\$)'), _n(r.despesaRealizada)]);
    _linha(s, [
      _t('Resultado realizado (R\$)'),
      _n(r.lucroRealizado),
    ], negrito: true);
    _linha(s, [
      _t('Margem (%)'),
      d.margem == null
          ? _t('-')
          : xl.DoubleCellValue(double.parse(d.margem!.toStringAsFixed(2))),
    ]);
    _linha(s, []);
    _linha(s, [_t('Previsto')], negrito: true);
    _linha(s, [_t('A receber (R\$)'), _n(r.receitaPrevista)]);
    _linha(s, [_t('A pagar (R\$)'), _n(r.despesaPrevista)]);
    _linha(s, [_t('Resultado previsto (R\$)'), _n(r.lucroPrevisto)]);
    {
      _linha(s, []);
      _linha(s, [_t('Destaques')], negrito: true);
      if (d.destaques.isEmpty) _linha(s, [_t('Sem destaques no período')]);
      for (final t in d.destaques) {
        _linha(s, [_t(t)]);
      }
    }
    _larguras(s, [32, 40]);

    // Lançamentos
    final l = x['Lançamentos'];
    _linha(l, [
      _t('Data'),
      _t('Tipo'),
      _t('Categoria'),
      _t('Descrição'),
      _t('Plantação'),
      _t('Status'),
      _t('Valor (R\$)'),
    ], negrito: true);
    for (final f in d.lancamentos) {
      _linha(l, [
        _t(Fmt.data(CalculosFinanceiros.dataReferencia(f))),
        _t(f.ehReceita ? 'Receita' : 'Despesa'),
        _t(f.categoria),
        _t(f.descricao),
        _t(f.nomePlantacao ?? '-'),
        _t(f.ehPrevisto ? 'Previsto' : 'Realizado'),
        _n(f.valorCentavos),
      ]);
    }
    _larguras(l, [12, 10, 22, 34, 24, 12, 14]);

    // Por plantação
    final p = x['Por plantação'];
    _linha(p, [
      _t('Plantação'),
      _t('Receitas (R\$)'),
      _t('Despesas (R\$)'),
      _t('Resultado (R\$)'),
      _t('Margem (%)'),
    ], negrito: true);
    for (final e in d.porPlantacao) {
      _linha(p, [
        _t(e.nome),
        _n(e.receita),
        _n(e.despesa),
        _n(e.resultado),
        e.margem == null
            ? _t('-')
            : xl.DoubleCellValue(double.parse(e.margem!.toStringAsFixed(2))),
      ]);
    }
    if (d.porPlantacao.isEmpty) {
      _linha(p, [_t('Sem lançamentos no período')]);
    }
    _larguras(p, [28, 16, 16, 16, 12]);

    // Por safra
    final sf = x['Por safra'];
    _linha(sf, [
      _t('Safra'),
      _t('Receitas (R\$)'),
      _t('Despesas (R\$)'),
      _t('Resultado (R\$)'),
      _t('Margem (%)'),
    ], negrito: true);
    for (final e in d.porSafra) {
      _linha(sf, [
        _t(e.nome),
        _n(e.receita),
        _n(e.despesa),
        _n(e.resultado),
        e.margem == null
            ? _t('-')
            : xl.DoubleCellValue(double.parse(e.margem!.toStringAsFixed(2))),
      ]);
    }
    if (d.porSafra.isEmpty) {
      _linha(sf, [_t('Sem lançamentos no período')]);
    }
    _larguras(sf, [28, 16, 16, 16, 12]);

    // Por categoria
    final c = x['Por categoria'];
    _linha(c, [
      _t('Tipo'),
      _t('Categoria'),
      _t('Valor (R\$)'),
      _t('% do total'),
    ], negrito: true);
    for (final e in d.despesasPorCategoria) {
      _linha(c, [
        _t('Despesa'),
        _t(e.nome),
        _n(e.despesa),
        r.despesaRealizada > 0
            ? xl.DoubleCellValue(
                double.parse(
                  (e.despesa / r.despesaRealizada * 100).toStringAsFixed(2),
                ),
              )
            : _t('-'),
      ]);
    }
    for (final e in d.receitasPorCategoria) {
      _linha(c, [
        _t('Receita'),
        _t(e.nome),
        _n(e.receita),
        r.receitaRealizada > 0
            ? xl.DoubleCellValue(
                double.parse(
                  (e.receita / r.receitaRealizada * 100).toStringAsFixed(2),
                ),
              )
            : _t('-'),
      ]);
    }
    if (d.despesasPorCategoria.isEmpty && d.receitasPorCategoria.isEmpty) {
      _linha(c, [_t('Sem lançamentos no período')]);
    }
    _larguras(c, [10, 28, 16, 12]);

    // Mensal
    final m = x['Mensal'];
    _linha(m, [
      _t('Mês'),
      _t('Receitas (R\$)'),
      _t('Despesas (R\$)'),
      _t('Resultado (R\$)'),
    ], negrito: true);
    for (final e in d.porMes) {
      _linha(m, [_t(e.nome), _n(e.receita), _n(e.despesa), _n(e.resultado)]);
    }
    if (d.porMes.isEmpty) {
      _linha(m, [_t('Sem lançamentos no período')]);
    }
    _larguras(m, [12, 16, 16, 16]);

    return x.save() ?? <int>[];
  }
}
