import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/safra.dart';
import '../../providers/auth_provider.dart';
import '../../providers/financa_provider.dart';
import '../../providers/safra_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../core/help/help_topics.dart';
import '../../widgets/help/help_widgets.dart';

class SafrasScreen extends StatefulWidget {
  const SafrasScreen({super.key});

  @override
  State<SafrasScreen> createState() => _SafrasScreenState();
}

class _SafrasScreenState extends State<SafrasScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregar();
    });
  }

  Future<void> _carregar() async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    await context.read<SafraProvider>().carregar(usuario.id!);
  }

  Future<void> _abrirFormulario([Safra? safra]) async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    final resultado = await showModalBottomSheet<Safra>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        return _FormularioSafra(usuarioId: usuario.id!, safra: safra);
      },
    );

    if (resultado == null || !mounted) {
      return;
    }

    await context.read<SafraProvider>().salvar(resultado);
  }

  Future<void> _confirmarExclusao(Safra safra) async {
    final esquema = Theme.of(context).colorScheme;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: esquema.error),
          title: const Text('Excluir safra?'),
          content: const Text(
            'Os lançamentos continuam salvos, mas ficam sem safra.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(foregroundColor: esquema.error),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) {
      return;
    }

    final safras = context.read<SafraProvider>();
    final financas = context.read<FinancaProvider>();

    if (financas.safraId == safra.id) {
      financas.definirSafra(null);
    }

    await safras.excluir(safra);

    // Os lançamentos perderam o vínculo no banco.
    await financas.carregar(safra.usuarioId);
  }

  String _periodo(Safra safra) {
    final inicio = safra.dataInicio;
    final fim = safra.dataFim;

    if (inicio != null && fim != null) {
      return '${Fmt.data(inicio)} a ${Fmt.data(fim)}';
    }

    if (inicio != null) {
      return 'Desde ${Fmt.data(inicio)}';
    }

    if (fim != null) {
      return 'Até ${Fmt.data(fim)}';
    }

    return 'Sem período definido';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    final provider = context.watch<SafraProvider>();

    final lista = provider.itens;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Safras'),
        actions: [HelpButton(topic: HelpTopics.safras)],
      ),
      body: RefreshIndicator(
        onRefresh: _carregar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            125,
          ),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Suas safras', style: tema.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Agrupe os lançamentos por período de produção.',
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: AppSpacing.md),

                HelpTarget(
                  id: 'safras.nova',
                  child: FilledButton.icon(
                    onPressed: () {
                      _abrirFormulario();
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Nova'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            if (provider.carregando && lista.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (lista.isEmpty)
              EmptyState(
                icon: Icons.event_note_outlined,
                titulo: 'Nenhuma safra',
                mensagem: 'Crie uma safra para acompanhar receitas e despesas de cada ciclo.',
                botao: 'Criar safra',
                acao: () {
                  _abrirFormulario();
                },
              )
            else
              ...lista.map((safra) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    raio: AppRadius.md,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    onTap: () {
                      _abrirFormulario(safra);
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: esquema.primary.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            Icons.event_note_outlined,
                            color: esquema.primary,
                          ),
                        ),

                        const SizedBox(width: AppSpacing.md),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                safra.nome,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tema.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _periodo(safra),
                                style: tema.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),

                        PopupMenuButton<String>(
                          tooltip: 'Opções',
                          color: esquema.surface,
                          iconColor: esquema.onSurface,
                          onSelected: (opcao) {
                            if (opcao == 'editar') {
                              _abrirFormulario(safra);
                            } else if (opcao == 'excluir') {
                              _confirmarExclusao(safra);
                            }
                          },
                          itemBuilder: (context) {
                            return [
                              const PopupMenuItem<String>(
                                value: 'editar',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined),
                                    SizedBox(width: 8),
                                    Text('Editar'),
                                  ],
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'excluir',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_outline,
                                      color: esquema.error,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Excluir',
                                      style: TextStyle(color: esquema.error),
                                    ),
                                  ],
                                ),
                              ),
                            ];
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// FORMULÁRIO (BOTTOM SHEET)
// ============================================================

class _FormularioSafra extends StatefulWidget {
  final int usuarioId;
  final Safra? safra;

  const _FormularioSafra({required this.usuarioId, this.safra});

  @override
  State<_FormularioSafra> createState() => _FormularioSafraState();
}

class _FormularioSafraState extends State<_FormularioSafra> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nomeController;

  DateTime? _inicio;
  DateTime? _fim;
  String? _erroData;

  @override
  void initState() {
    super.initState();

    _nomeController = TextEditingController(text: widget.safra?.nome ?? '');
    _inicio = widget.safra?.dataInicio;
    _fim = widget.safra?.dataFim;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _escolherData({required bool inicio}) async {
    final primeira = DateTime(2000);
    final ultima = DateTime(DateTime.now().year + 10, 12, 31);

    var base = (inicio ? _inicio : _fim) ?? DateTime.now();

    if (base.isBefore(primeira)) base = primeira;
    if (base.isAfter(ultima)) base = ultima;

    final selecionada = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: primeira,
      lastDate: ultima,
      helpText: inicio ? 'Início da safra' : 'Fim da safra',
      cancelText: 'Cancelar',
      confirmText: 'Selecionar',
    );

    if (selecionada == null) {
      return;
    }

    setState(() {
      if (inicio) {
        _inicio = selecionada;
      } else {
        _fim = selecionada;
      }

      _erroData = null;
    });
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final inicio = _inicio;
    final fim = _fim;

    if (inicio != null && fim != null && fim.isBefore(inicio)) {
      setState(() {
        _erroData = 'O fim não pode ser anterior ao início.';
      });
      return;
    }

    Navigator.pop(
      context,
      Safra(
        id: widget.safra?.id,
        usuarioId: widget.usuarioId,
        nome: _nomeController.text.trim(),
        dataInicio: inicio,
        dataFim: fim,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final editando = widget.safra != null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editando ? 'Editar safra' : 'Nova safra',
              style: tema.textTheme.titleLarge,
            ),

            const SizedBox(height: AppSpacing.lg),

            TextFormField(
              controller: _nomeController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Ex.: Safra 2026/2027',
                prefixIcon: Icon(Icons.event_note_outlined),
              ),
              validator: (texto) {
                if (texto == null || texto.trim().isEmpty) {
                  return 'Informe o nome da safra';
                }

                return null;
              },
            ),

            const SizedBox(height: AppSpacing.md),

            _CampoData(
              rotulo: 'Início (opcional)',
              data: _inicio,
              onTap: () {
                _escolherData(inicio: true);
              },
              onLimpar: () {
                setState(() {
                  _inicio = null;
                  _erroData = null;
                });
              },
            ),

            const SizedBox(height: AppSpacing.md),

            _CampoData(
              rotulo: 'Fim (opcional)',
              data: _fim,
              onTap: () {
                _escolherData(inicio: false);
              },
              onLimpar: () {
                setState(() {
                  _fim = null;
                  _erroData = null;
                });
              },
            ),

            if (_erroData != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _erroData!,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.error,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.save_outlined),
              label: Text(editando ? 'Salvar alterações' : 'Criar safra'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampoData extends StatelessWidget {
  final String rotulo;
  final DateTime? data;
  final VoidCallback onTap;
  final VoidCallback onLimpar;

  const _CampoData({
    required this.rotulo,
    required this.data,
    required this.onTap,
    required this.onLimpar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: rotulo,
          prefixIcon: const Icon(Icons.calendar_month_outlined),
          suffixIcon: data == null
              ? const Icon(Icons.chevron_right_rounded)
              : IconButton(
                  tooltip: 'Limpar',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onLimpar,
                ),
        ),
        child: Text(
          data == null ? 'Não definido' : Fmt.data(data!),
          style: tema.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
