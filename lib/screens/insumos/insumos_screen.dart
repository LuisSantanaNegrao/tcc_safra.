import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/insumo.dart';
import '../../providers/auth_provider.dart';
import '../../providers/insumo_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../widgets/app_card.dart';

class InsumosScreen extends StatefulWidget {
  const InsumosScreen({super.key});

  @override
  State<InsumosScreen> createState() => _InsumosScreenState();
}

class _InsumosScreenState extends State<InsumosScreen> {
  TipoInsumo? _filtro;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = context.read<AuthProvider>().usuario?.id;
      if (id != null) context.read<InsumoProvider>().carregar(id);
    });
  }

  Future<void> _abrirFormulario([Insumo? insumo]) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FormInsumo(insumo: insumo),
    );
  }

  Future<void> _excluir(Insumo insumo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir insumo?'),
        content: Text('"${insumo.produto}" será removido do histórico.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    await context.read<InsumoProvider>().excluir(insumo);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final provider = context.watch<InsumoProvider>();
    final lista = provider.itens
        .where((i) => _filtro == null || i.tipo == _filtro)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Insumos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo insumo'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 8,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Todos'),
                    selected: _filtro == null,
                    onSelected: (_) => setState(() => _filtro = null),
                  ),
                ),
                for (final t in TipoInsumo.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(t.rotulo),
                      selected: _filtro == t,
                      onSelected: (_) => setState(() => _filtro = t),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: provider.carregando && provider.itens.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : lista.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Text(
                        'Nenhum insumo registrado.\n'
                        'Toque em "Novo insumo" para cadastrar fertilizantes, '
                        'defensivos e outros produtos usados.',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodyMedium,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      96,
                    ),
                    itemCount: lista.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (_, i) => _ItemInsumo(
                      insumo: lista[i],
                      onEditar: () => _abrirFormulario(lista[i]),
                      onExcluir: () => _excluir(lista[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ItemInsumo extends StatelessWidget {
  final Insumo insumo;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const _ItemInsumo({
    required this.insumo,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = tema.colorScheme.primary;

    final partes = <String>[
      insumo.tipo.rotulo,
      if (insumo.quantidadeTexto != null) insumo.quantidadeTexto!,
      if (insumo.nomePlantacao != null) insumo.nomePlantacao!,
      if (insumo.nomeSafra != null) insumo.nomeSafra!,
      if (insumo.data != null) Fmt.data(insumo.data!),
    ];

    return AppCard(
      onTap: onEditar,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(insumo.tipo.icone, color: cor, size: 21),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insumo.produto, style: tema.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(partes.join(' · '), style: tema.textTheme.bodySmall),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opções',
            onSelected: (v) => v == 'editar' ? onEditar() : onExcluir(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'editar', child: Text('Editar')),
              PopupMenuItem(value: 'excluir', child: Text('Excluir')),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FORMULÁRIO
// ============================================================

class _FormInsumo extends StatefulWidget {
  final Insumo? insumo;

  const _FormInsumo({this.insumo});

  @override
  State<_FormInsumo> createState() => _FormInsumoState();
}

class _FormInsumoState extends State<_FormInsumo> {
  static const _unidades = ['kg', 'g', 'L', 'mL', 'sacas', 'un'];

  final _chave = GlobalKey<FormState>();
  late TipoInsumo _tipo;
  late final TextEditingController _produto;
  late final TextEditingController _quantidade;
  late final TextEditingController _obs;
  String? _unidade;
  DateTime? _data;
  int? _plantacaoId;
  int? _safraId;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final i = widget.insumo;
    _tipo = i?.tipo ?? TipoInsumo.fertilizante;
    _produto = TextEditingController(text: i?.produto ?? '');
    _quantidade = TextEditingController(
      text: i?.quantidade == null ? '' : Insumo.formatarNumero(i!.quantidade!),
    );
    _obs = TextEditingController(text: i?.observacoes ?? '');
    _unidade = i?.unidade;
    _data = i?.data;
    _plantacaoId = i?.plantacaoId;
    _safraId = i?.safraId;
  }

  @override
  void dispose() {
    _produto.dispose();
    _quantidade.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _data ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _data = d);
  }

  Future<void> _salvar() async {
    if (!_chave.currentState!.validate()) return;
    final usuarioId =
        widget.insumo?.usuarioId ?? context.read<AuthProvider>().usuario?.id;
    if (usuarioId == null) return;

    final textoQtd = _quantidade.text.trim().replaceAll(',', '.');
    final obs = _obs.text.trim();

    setState(() => _salvando = true);
    await context.read<InsumoProvider>().salvar(
      Insumo(
        id: widget.insumo?.id,
        usuarioId: usuarioId,
        plantacaoId: _plantacaoId,
        safraId: _safraId,
        tipo: _tipo,
        produto: _produto.text.trim(),
        quantidade: textoQtd.isEmpty ? null : double.parse(textoQtd),
        unidade: _unidade,
        data: _data,
        observacoes: obs.isEmpty ? null : obs,
      ),
    );
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Insumo salvo.')));
  }

  Widget _rotulo(String texto) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: 6),
    child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
  );

  @override
  Widget build(BuildContext context) {
    final plantacoes = context.watch<PlantacaoProvider>().itens;
    final safras = context.watch<InsumoProvider>().safras;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _chave,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.insumo == null ? 'Novo insumo' : 'Editar insumo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              _rotulo('Tipo'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final t in TipoInsumo.values)
                    ChoiceChip(
                      avatar: Icon(t.icone, size: 18),
                      label: Text(t.rotulo),
                      selected: _tipo == t,
                      onSelected: (_) => setState(() => _tipo = t),
                    ),
                ],
              ),
              _rotulo('Produto'),
              TextFormField(
                controller: _produto,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ex.: Ureia, NPK 20-05-20, Glifosato',
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? 'Informe o nome do produto.'
                    : null,
              ),
              _rotulo('Quantidade usada (opcional)'),
              TextFormField(
                controller: _quantidade,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(hintText: 'Ex.: 25'),
                validator: (v) {
                  final t = (v ?? '').trim().replaceAll(',', '.');
                  if (t.isEmpty) return null;
                  final n = double.tryParse(t);
                  return n == null || n < 0 ? 'Digite um número válido.' : null;
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final u in _unidades)
                    ChoiceChip(
                      label: Text(u),
                      selected: _unidade == u,
                      onSelected: (s) =>
                          setState(() => _unidade = s ? u : null),
                    ),
                ],
              ),
              _rotulo('Data de aplicação (opcional)'),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _escolherData,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        _data == null ? 'Escolher data' : Fmt.data(_data!),
                      ),
                    ),
                  ),
                  if (_data != null)
                    IconButton(
                      tooltip: 'Limpar data',
                      onPressed: () => setState(() => _data = null),
                      icon: const Icon(Icons.close_rounded),
                    ),
                ],
              ),
              _rotulo('Plantação (opcional)'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('Nenhuma'),
                    selected: _plantacaoId == null,
                    onSelected: (_) => setState(() => _plantacaoId = null),
                  ),
                  for (final p in plantacoes)
                    ChoiceChip(
                      label: Text(p.nome),
                      selected: _plantacaoId == p.id,
                      onSelected: (_) => setState(() => _plantacaoId = p.id),
                    ),
                ],
              ),
              if (safras.isNotEmpty) ...[
                _rotulo('Safra (opcional)'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      label: const Text('Nenhuma'),
                      selected: _safraId == null,
                      onSelected: (_) => setState(() => _safraId = null),
                    ),
                    for (final s in safras)
                      ChoiceChip(
                        label: Text(s.nome),
                        selected: _safraId == s.id,
                        onSelected: (_) => setState(() => _safraId = s.id),
                      ),
                  ],
                ),
              ],
              _rotulo('Observações (opcional)'),
              TextFormField(
                controller: _obs,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_salvando ? 'Salvando...' : 'Salvar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
