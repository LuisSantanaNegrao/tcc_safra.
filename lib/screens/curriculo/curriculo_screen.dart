import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/insumo_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../providers/tarefa_provider.dart';
import '../../services/curriculo_pdf_service.dart';
import '../../widgets/app_card.dart';

class CurriculoScreen extends StatefulWidget {
  const CurriculoScreen({super.key});

  @override
  State<CurriculoScreen> createState() => _CurriculoScreenState();
}

class _CurriculoScreenState extends State<CurriculoScreen> {
  final Set<int> _safrasSel = {};
  bool _produtor = true;
  bool _contato = true;
  bool _plantacoes = true;
  bool _agroquimicos = true;
  bool _outros = true;
  bool _tarefas = false;
  bool _gerando = false;

  final _propriedade = TextEditingController();
  final _apresentacao = TextEditingController();
  final _produtos = TextEditingController();
  final _certificacoes = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = context.read<AuthProvider>().usuario?.id;
      if (id != null) context.read<InsumoProvider>().carregar(id);
    });
  }

  @override
  void dispose() {
    _propriedade.dispose();
    _apresentacao.dispose();
    _produtos.dispose();
    _certificacoes.dispose();
    super.dispose();
  }

  Future<void> _gerar() async {
    final usuario = context.read<AuthProvider>().usuario;
    if (usuario == null) return;

    setState(() => _gerando = true);
    try {
      final insumoProv = context.read<InsumoProvider>();
      final todasSafras = insumoProv.safras;
      final sel = todasSafras.where((s) => _safrasSel.contains(s.id)).toList();
      final vinculadas = await insumoProv.plantacoesVinculadas(
        sel.map((s) => s.id).toList(),
      );
      if (!mounted) return;

      bool noPeriodo(DateTime d) => sel.any((s) {
        if (s.inicio == null && s.fim == null) return false;
        return (s.inicio == null || !d.isBefore(s.inicio!)) &&
            (s.fim == null || !d.isAfter(s.fim!));
      });

      final todas = context.read<PlantacaoProvider>().itens;
      final plantacoes = todasSafras.isEmpty
          ? todas
          : todas
                .where(
                  (p) =>
                      (p.id != null && vinculadas.contains(p.id)) ||
                      noPeriodo(p.plantio),
                )
                .toList();
      final ids = plantacoes.map((p) => p.id).whereType<int>().toSet();

      final insumos = insumoProv.itens
          .where(
            (i) =>
                todasSafras.isEmpty ||
                (i.safraId != null && _safrasSel.contains(i.safraId)) ||
                (i.plantacaoId != null && ids.contains(i.plantacaoId)),
          )
          .toList();

      final tarefas = context
          .read<TarefaProvider>()
          .itens
          .where(
            (t) =>
                t.status == StatusTarefa.concluida &&
                t.plantacaoId != null &&
                ids.contains(t.plantacaoId),
          )
          .toList();

      final bytes = await CurriculoPdfService.gerar(
        usuario: usuario,
        safras: sel,
        plantacoes: plantacoes,
        insumos: insumos,
        tarefas: tarefas,
        opcoes: CurriculoOpcoes(
          produtor: _produtor,
          contato: _contato,
          plantacoes: _plantacoes,
          agroquimicos: _agroquimicos,
          outrosInsumos: _outros,
          tarefas: _tarefas,
          propriedade: _propriedade.text,
          apresentacao: _apresentacao.text,
          produtos: _produtos.text,
          certificacoes: _certificacoes.text,
        ),
      );
      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _PreviaCurriculo(bytes: bytes)),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível gerar o PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _gerando = false);
    }
  }

  Widget _titulo(String t) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
    child: Text(t, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _chave(String titulo, String? sub, bool v, ValueChanged<bool> f) =>
      SwitchListTile(
        title: Text(titulo),
        subtitle: sub == null ? null : Text(sub),
        value: v,
        onChanged: f,
      );

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final safras = context.watch<InsumoProvider>().safras;
    final todasMarcadas =
        safras.isNotEmpty && _safrasSel.length == safras.length;
    final podeGerar = !_gerando && (safras.isEmpty || _safrasSel.isNotEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Currículo agrícola')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FilledButton.icon(
            onPressed: podeGerar ? _gerar : null,
            icon: _gerando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(_gerando ? 'Gerando...' : 'Gerar e visualizar PDF'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            'Monte um documento para apresentar sua produção a clientes e '
            'parceiros. Valores financeiros nunca entram no PDF.',
            style: tema.textTheme.bodyMedium,
          ),

          _titulo('Safras incluídas'),
          if (safras.isEmpty)
            Text(
              'Nenhuma safra cadastrada. O currículo usará todas as suas '
              'plantações.',
              style: tema.textTheme.bodySmall,
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('Selecionar todas'),
                    value: todasMarcadas,
                    onChanged: (v) => setState(() {
                      _safrasSel.clear();
                      if (v == true) _safrasSel.addAll(safras.map((s) => s.id));
                    }),
                  ),
                  const Divider(height: 1),
                  for (final s in safras)
                    CheckboxListTile(
                      title: Text(s.nome),
                      value: _safrasSel.contains(s.id),
                      onChanged: (v) => setState(() {
                        v == true
                            ? _safrasSel.add(s.id)
                            : _safrasSel.remove(s.id);
                      }),
                    ),
                ],
              ),
            ),

          _titulo('O que mostrar'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _chave(
                  'Produtor e propriedade',
                  'Nome, local e área',
                  _produtor,
                  (v) => setState(() => _produtor = v),
                ),
                _chave(
                  'Contato',
                  'Telefone e e-mail',
                  _contato,
                  (v) => setState(() => _contato = v),
                ),
                _chave(
                  'Plantações',
                  'Cultura, períodos e área',
                  _plantacoes,
                  (v) => setState(() => _plantacoes = v),
                ),
                _chave(
                  'Fertilizantes e defensivos',
                  'Produto, quantidade e data',
                  _agroquimicos,
                  (v) => setState(() => _agroquimicos = v),
                ),
                _chave(
                  'Outros insumos',
                  'Sementes, irrigação e demais',
                  _outros,
                  (v) => setState(() => _outros = v),
                ),
                _chave(
                  'Tarefas realizadas',
                  'Manejos concluídos',
                  _tarefas,
                  (v) => setState(() => _tarefas = v),
                ),
              ],
            ),
          ),

          _titulo('Textos do currículo (opcionais)'),
          TextField(
            controller: _propriedade,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nome da propriedade',
              hintText: 'Ex.: Sítio Boa Esperança',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _apresentacao,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Apresentação',
              hintText: 'Conte sua experiência e como você trabalha.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _produtos,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Produtos disponíveis',
              hintText: 'Ex.: Milho em grãos, soja, hortaliças.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _certificacoes,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Certificações e registros',
              hintText: 'Só o que você realmente possui.',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviaCurriculo extends StatelessWidget {
  final Uint8List bytes;

  const _PreviaCurriculo({required this.bytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prévia do currículo')),
      body: PdfPreview(
        build: (_) async => bytes,
        pdfFileName: 'curriculo_agricola.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      ),
    );
  }
}
