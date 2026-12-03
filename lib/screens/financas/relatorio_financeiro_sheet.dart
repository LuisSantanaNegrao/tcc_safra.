import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../database/database_helper.dart';
import '../../models/financa.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/financa_repository.dart';
import '../../services/relatorio_financeiro_dados.dart';
import '../../services/relatorio_financeiro_exportador.dart';
import '../../core/help/help_topics.dart';
import '../../widgets/help/help_widgets.dart';

enum _Atalho { mesAtual, mesPassado, trimestre, ano, personalizado }

enum _Formato { pdf, excel }

class RelatorioFinanceiroSheet extends StatefulWidget {
  /// Opcional: ligue ao PIN da proteção financeira. Retorne true para liberar.
  final Future<bool> Function()? autorizar;

  const RelatorioFinanceiroSheet({super.key, this.autorizar});

  static Future<void> abrir(
    BuildContext context, {
    Future<bool> Function()? autorizar,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => RelatorioFinanceiroSheet(autorizar: autorizar),
    );
  }

  @override
  State<RelatorioFinanceiroSheet> createState() =>
      _RelatorioFinanceiroSheetState();
}

class _RelatorioFinanceiroSheetState extends State<RelatorioFinanceiroSheet> {
  _Atalho _atalho = _Atalho.mesAtual;
  _Formato _formato = _Formato.pdf;
  DateTimeRange? _custom;
  int? _plantacaoId;
  int? _safraId;

  List<Financa> _todas = [];
  Map<int, String> _safras = {};
  bool _carregando = true;
  bool _gerando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final uid = context.read<AuthProvider>().usuario?.id;
      if (uid == null) throw 'Sessão expirada. Entre novamente.';
      final lista = await FinancaRepository().listar(uid);

      final safras = <int, String>{
        for (final f in lista)
          if (f.safraId != null) f.safraId!: 'Safra #${f.safraId}',
      };
      try {
        final db = await DatabaseHelper.instancia.banco;
        final rows = await db.query(
          'safras',
          columns: ['id', 'nome'],
          where: 'usuario_id = ?',
          whereArgs: [uid],
        );
        for (final m in rows) {
          safras[m['id'] as int] = m['nome'] as String;
        }
      } catch (_) {
        // Mantém "Safra #id" se a tabela/colunas forem diferentes.
      }

      if (!mounted) return;
      setState(() {
        _todas = lista;
        _safras = safras;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = '$e';
        _carregando = false;
      });
    }
  }

  Map<int, String> get _plantacoes => {
    for (final f in _todas)
      if (f.plantacaoId != null)
        f.plantacaoId!: f.nomePlantacao ?? 'Plantação #${f.plantacaoId}',
  };

  DateTimeRange get _periodo {
    final h = DateTime.now();
    return switch (_atalho) {
      _Atalho.mesAtual => DateTimeRange(
        start: DateTime(h.year, h.month, 1),
        end: DateTime(h.year, h.month + 1, 0),
      ),
      _Atalho.mesPassado => DateTimeRange(
        start: DateTime(h.year, h.month - 1, 1),
        end: DateTime(h.year, h.month, 0),
      ),
      _Atalho.trimestre => () {
        final q = (h.month - 1) ~/ 3 * 3 + 1;
        return DateTimeRange(
          start: DateTime(h.year, q, 1),
          end: DateTime(h.year, q + 3, 0),
        );
      }(),
      _Atalho.ano => DateTimeRange(
        start: DateTime(h.year, 1, 1),
        end: DateTime(h.year, 12, 31),
      ),
      _Atalho.personalizado =>
        _custom ??
            DateTimeRange(
              start: DateTime(h.year, h.month, 1),
              end: DateTime(h.year, h.month + 1, 0),
            ),
    };
  }

  static String _rotulo(_Atalho a) => switch (a) {
    _Atalho.mesAtual => 'Mês atual',
    _Atalho.mesPassado => 'Mês passado',
    _Atalho.trimestre => 'Trimestre',
    _Atalho.ano => 'Ano',
    _Atalho.personalizado => 'Personalizado',
  };

  Future<void> _escolherPeriodo() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _periodo,
    );
    if (r != null && mounted) {
      setState(() {
        _custom = r;
        _atalho = _Atalho.personalizado;
      });
    }
  }

  String _produtor() {
    try {
      final u = context.read<AuthProvider>().usuario as dynamic;
      return (u?.nome as String?) ?? '';
    } catch (_) {
      return '';
    }
  }

  void _aviso(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  Future<void> _compartilhar(List<int> bytes, String nome, String mime) async {
    final dir = await getTemporaryDirectory();
    final arq = File('${dir.path}/$nome');
    await arq.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(arq.path, mimeType: mime)],
        subject: 'Relatório financeiro - Safra+',
      ),
    );
  }

  Future<void> _gerar({required bool compartilhar}) async {
    final autorizar = widget.autorizar;
    if (autorizar != null && !await autorizar()) return;
    if (!mounted) return;

    setState(() => _gerando = true);
    try {
      final p = _periodo;
      final dados = DadosRelatorio.montar(
        todas: _todas,
        filtro: FiltroRelatorio(
          inicio: p.start,
          fim: p.end,
          plantacaoId: _plantacaoId,
          safraId: _safraId,
        ),
        produtor: _produtor(),
        plantacaoNome: _plantacoes[_plantacaoId],
        safraNome: _safras[_safraId],
        safraNomes: _safras,
      );

      String d2(DateTime d) =>
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final base = 'relatorio_financeiro_${d2(p.start)}_a_${d2(p.end)}';

      if (_formato == _Formato.pdf) {
        final Uint8List bytes = await RelatorioFinanceiroExportador.pdf(dados);
        if (compartilhar) {
          await _compartilhar(bytes, '$base.pdf', 'application/pdf');
        } else {
          await Printing.layoutPdf(name: base, onLayout: (_) async => bytes);
        }
      } else {
        final bytes = RelatorioFinanceiroExportador.excel(dados);
        await _compartilhar(
          bytes,
          '$base.xlsx',
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
      }
    } catch (e) {
      _aviso('Não foi possível gerar o relatório: $e');
    } finally {
      if (mounted) setState(() => _gerando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = _periodo;
    final plantacoes = _plantacoes;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Relatório financeiro',
                    style: tema.textTheme.titleLarge,
                  ),
                ),
                HelpButton(topic: HelpTopics.relatorio),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Receitas, despesas, resultado do período e destaques.',
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (_carregando)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_erro != null)
              Text(_erro!, style: TextStyle(color: tema.colorScheme.error))
            else ...[
              HelpTarget(
                id: 'relatorio.periodo',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Período', style: tema.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final a in _Atalho.values)
                          ChoiceChip(
                            label: Text(_rotulo(a)),
                            selected: _atalho == a,
                            onSelected: (_) {
                              if (a == _Atalho.personalizado) {
                                _escolherPeriodo();
                              } else {
                                setState(() => _atalho = a);
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${Fmt.data(p.start)} a ${Fmt.data(p.end)}',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              HelpTarget(
                id: 'relatorio.filtros',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<int?>(
                      initialValue: _plantacaoId,
                      decoration: const InputDecoration(labelText: 'Plantação'),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Todas'),
                        ),
                        for (final e in plantacoes.entries)
                          DropdownMenuItem<int?>(
                            value: e.key,
                            child: Text(e.value),
                          ),
                      ],
                      onChanged: (v) => setState(() => _plantacaoId = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int?>(
                      initialValue: _safraId,
                      decoration: const InputDecoration(labelText: 'Safra'),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Todas'),
                        ),
                        for (final e in _safras.entries)
                          DropdownMenuItem<int?>(
                            value: e.key,
                            child: Text(e.value),
                          ),
                      ],
                      onChanged: (v) => setState(() => _safraId = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              HelpTarget(
                id: 'relatorio.gerar',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<_Formato>(
                        segments: const [
                          ButtonSegment(
                            value: _Formato.pdf,
                            icon: Icon(Icons.picture_as_pdf_outlined),
                            label: Text('PDF'),
                          ),
                          ButtonSegment(
                            value: _Formato.excel,
                            icon: Icon(Icons.table_chart_outlined),
                            label: Text('Excel'),
                          ),
                        ],
                        selected: {_formato},
                        onSelectionChanged: (s) =>
                            setState(() => _formato = s.first),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _gerando || _formato == _Formato.excel
                                ? null
                                : () => _gerar(compartilhar: false),
                            icon: const Icon(Icons.visibility_outlined),
                            label: const Text('Visualizar'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _gerando
                                ? null
                                : () => _gerar(compartilhar: true),
                            icon: _gerando
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.share_outlined),
                            label: Text(
                              _gerando ? 'Gerando...' : 'Compartilhar',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
