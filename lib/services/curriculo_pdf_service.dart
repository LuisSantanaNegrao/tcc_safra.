import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/utils/enums.dart';
import '../models/insumo.dart';
import '../models/plantacao.dart';
import '../models/tarefa.dart';
import '../models/usuario.dart';

class CurriculoOpcoes {
  final bool produtor;
  final bool contato;
  final bool plantacoes;
  final bool agroquimicos;
  final bool outrosInsumos;
  final bool tarefas;
  final String propriedade;
  final String apresentacao;
  final String produtos;
  final String certificacoes;

  const CurriculoOpcoes({
    this.produtor = true,
    this.contato = true,
    this.plantacoes = true,
    this.agroquimicos = true,
    this.outrosInsumos = true,
    this.tarefas = false,
    this.propriedade = '',
    this.apresentacao = '',
    this.produtos = '',
    this.certificacoes = '',
  });
}

/// Gera o PDF. Recebe listas já filtradas e NUNCA usa valores financeiros.
class CurriculoPdfService {
  static const _unidadeArea = 'ha';
  static final _fmt = DateFormat('dd/MM/yyyy');
  static final _verde = PdfColor.fromInt(0xFF1E5B35);
  static final _claro = PdfColor.fromInt(0xFFE8F1EA);
  static final _cinza = PdfColor.fromInt(0xFF555555);

  static String _d(DateTime? d) => d == null ? '-' : _fmt.format(d);

  static Future<Uint8List> gerar({
    required Usuario usuario,
    required CurriculoOpcoes opcoes,
    required List<SafraBasica> safras,
    required List<Plantacao> plantacoes,
    required List<Insumo> insumos,
    required List<Tarefa> tarefas,
  }) async {
    final doc = pw.Document(
      title: 'Currículo Agrícola - ${usuario.nome}',
      author: usuario.nome,
    );

    final local = [
      if ((usuario.cidade ?? '').trim().isNotEmpty) usuario.cidade!.trim(),
      if ((usuario.estado ?? '').trim().isNotEmpty) usuario.estado!.trim(),
    ].join(' - ');

    final area = plantacoes.fold<double>(0, (s, p) => s + (p.area ?? 0));
    final conteudo = <pw.Widget>[];

    if (opcoes.apresentacao.trim().isNotEmpty) {
      conteudo.add(_secao('Apresentação', [_texto(opcoes.apresentacao)]));
    }

    if (opcoes.produtor) {
      conteudo.add(
        _secao('Produtor e propriedade', [
          _linha('Produtor', usuario.nome),
          if (opcoes.propriedade.trim().isNotEmpty)
            _linha('Propriedade', opcoes.propriedade.trim()),
          if (local.isNotEmpty) _linha('Localização', local),
          if (area > 0)
            _linha(
              'Área cultivada',
              '${Insumo.formatarNumero(area)} $_unidadeArea '
                  '(soma das plantações incluídas)',
            ),
        ]),
      );
    }

    if (opcoes.contato) {
      final tel = (usuario.telefone ?? '').trim();
      conteudo.add(
        _secao('Contato', [
          if (tel.isNotEmpty) _linha('Telefone', tel),
          _linha('E-mail', usuario.email),
        ]),
      );
    }

    if (opcoes.plantacoes) {
      conteudo.add(
        _secao('Histórico de plantações', [
          if (plantacoes.isEmpty) _vazio(),
          for (final p in plantacoes) _cartaoPlantacao(p),
        ]),
      );
    }

    if (opcoes.agroquimicos) {
      conteudo.add(
        _secao('Fertilizantes e defensivos utilizados', [
          _tabelaInsumos(insumos.where((i) => i.tipo.ehAgroquimico).toList()),
        ]),
      );
    }

    if (opcoes.outrosInsumos) {
      conteudo.add(
        _secao('Outros insumos', [
          _tabelaInsumos(insumos.where((i) => !i.tipo.ehAgroquimico).toList()),
        ]),
      );
    }

    if (opcoes.tarefas) {
      final ord = [...tarefas]..sort((a, b) => b.data.compareTo(a.data));
      conteudo.add(
        _secao('Manejos e tarefas realizadas', [
          if (ord.isEmpty) _vazio(),
          for (final t in ord)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text(
                '- ${t.titulo}'
                '${t.nomePlantacao == null ? '' : ' (${t.nomePlantacao})'}'
                ' - ${_d(t.data)}',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
        ]),
      );
    }

    if (opcoes.produtos.trim().isNotEmpty) {
      conteudo.add(_secao('Produtos disponíveis', [_texto(opcoes.produtos)]));
    }

    if (opcoes.certificacoes.trim().isNotEmpty) {
      conteudo.add(
        _secao('Certificações e registros (informados pelo produtor)', [
          _texto(opcoes.certificacoes),
        ]),
      );
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        header: (c) => c.pageNumber == 1
            ? _cabecalho(usuario.nome, local, safras)
            : pw.SizedBox(),
        footer: (c) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Gerado pelo Safra+ em ${_d(DateTime.now())}',
              style: pw.TextStyle(fontSize: 8, color: _cinza),
            ),
            pw.Text(
              'Página ${c.pageNumber} de ${c.pagesCount}',
              style: pw.TextStyle(fontSize: 8, color: _cinza),
            ),
          ],
        ),
        build: (_) => conteudo,
      ),
    );

    return doc.save();
  }

  static pw.Widget _cabecalho(
    String nome,
    String local,
    List<SafraBasica> safras,
  ) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 6),
      padding: const pw.EdgeInsets.all(18),
      decoration: pw.BoxDecoration(
        color: _verde,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'CURRÍCULO AGRÍCOLA',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.white),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            nome,
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          if (local.isNotEmpty)
            pw.Text(
              local,
              style: const pw.TextStyle(fontSize: 11, color: PdfColors.white),
            ),
          if (safras.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              'Safras: ${safras.map((s) => s.nome).join(', ')}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.white),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _secao(String titulo, List<pw.Widget> filhos) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 14),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.only(bottom: 3),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _verde, width: 1.2)),
          ),
          child: pw.Text(
            titulo.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: _verde,
            ),
          ),
        ),
        pw.SizedBox(height: 8),
        ...filhos,
      ],
    );
  }

  static pw.Widget _texto(String t) => pw.Text(
    t.trim(),
    style: const pw.TextStyle(fontSize: 10, lineSpacing: 2),
  );

  static pw.Widget _vazio() => pw.Text(
    'Nenhum registro para as safras selecionadas.',
    style: pw.TextStyle(fontSize: 10, color: _cinza),
  );

  static pw.Widget _linha(String rotulo, String valor) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 95,
          child: pw.Text(
            rotulo,
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Expanded(
          child: pw.Text(valor, style: const pw.TextStyle(fontSize: 10)),
        ),
      ],
    ),
  );

  static pw.Widget _cartaoPlantacao(Plantacao p) {
    final finalizada = p.status == StatusPlantacao.finalizado;
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 6),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: _claro,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '${p.nome}${p.nomeCultura == null ? '' : ' - ${p.nomeCultura}'}',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            [
              'Plantio: ${_d(p.plantio)}',
              if (p.colheitaInicio != null)
                'Colheita prevista: ${_d(p.colheitaInicio)}'
                    '${p.colheitaFim == null ? '' : ' a ${_d(p.colheitaFim)}'}',
              if (p.area != null)
                'Área: ${Insumo.formatarNumero(p.area!)} $_unidadeArea',
              if (p.quantidade != null) 'Quantidade plantada: ${p.quantidade}',
              finalizada ? 'Ciclo finalizado' : 'Em andamento',
            ].join('  |  '),
            style: const pw.TextStyle(fontSize: 9),
          ),
          if ((p.observacoes ?? '').trim().isNotEmpty) ...[
            pw.SizedBox(height: 3),
            pw.Text(
              p.observacoes!.trim(),
              style: pw.TextStyle(fontSize: 9, color: _cinza),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _tabelaInsumos(List<Insumo> lista) {
    if (lista.isEmpty) return _vazio();
    return pw.TableHelper.fromTextArray(
      headers: ['Produto', 'Tipo', 'Quantidade', 'Plantação', 'Data'],
      data: [
        for (final i in lista)
          [
            i.produto,
            i.tipo.rotulo,
            i.quantidadeTexto ?? '-',
            i.nomePlantacao ?? '-',
            _d(i.data),
          ],
      ],
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      headerDecoration: pw.BoxDecoration(color: _claro),
      headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(4),
    );
  }
}
