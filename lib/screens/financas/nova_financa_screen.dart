import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/status_financa.dart';
import '../../models/financa.dart';
import '../../models/plantacao.dart';
import '../../models/safra.dart';
import '../../providers/auth_provider.dart';
import '../../providers/financa_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../providers/safra_provider.dart';
import '../../widgets/app_card.dart';
import '../../core/help/help_topics.dart';
import '../../widgets/help/help_widgets.dart';

class NovaFinancaScreen extends StatefulWidget {
  final TipoFinanca tipoInicial;

  const NovaFinancaScreen({super.key, this.tipoInicial = TipoFinanca.receita});

  @override
  State<NovaFinancaScreen> createState() => _NovaFinancaScreenState();
}

class _NovaFinancaScreenState extends State<NovaFinancaScreen> {
  final _formKey = GlobalKey<FormState>();

  final _descricaoController = TextEditingController();

  final _valorController = TextEditingController();

  TipoFinanca _tipo = TipoFinanca.receita;

  StatusFinanca _status = StatusFinanca.realizado;

  String _categoria = 'Venda da produção';

  int? _plantacaoId;

  int? _safraId;

  DateTime _data = DateTime.now();

  bool _salvando = false;

  bool _carregandoDados = true;

  static const List<String> _categoriasReceita = [
    'Venda da produção',
    'Venda direta',
    'Feira',
    'Outros',
  ];

  static const List<String> _categoriasDespesa = [
    'Sementes e mudas',
    'Adubação',
    'Irrigação',
    'Defensivos',
    'Ferramentas',
    'Transporte',
    'Mão de obra',
    'Manutenção',
    'Outros',
  ];

  List<String> get _categorias {
    if (_tipo == TipoFinanca.receita) {
      return _categoriasReceita;
    }

    return _categoriasDespesa;
  }

  bool get _previsto => _status == StatusFinanca.previsto;

  @override
  void initState() {
    super.initState();

    _tipo = widget.tipoInicial;
    _categoria = _categorias.first;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarDados();
    });
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();

    super.dispose();
  }

  Future<void> _carregarDados() async {
    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      if (mounted) {
        setState(() {
          _carregandoDados = false;
        });
      }

      return;
    }

    await Future.wait([
      context.read<PlantacaoProvider>().carregar(usuario.id!),
      context.read<SafraProvider>().carregar(usuario.id!),
    ]);

    if (!mounted) {
      return;
    }

    setState(() {
      _carregandoDados = false;
    });
  }

  void _alterarTipo(TipoFinanca tipo) {
    setState(() {
      _tipo = tipo;

      if (tipo == TipoFinanca.receita) {
        _categoria = _categoriasReceita.first;
      } else {
        _categoria = _categoriasDespesa.first;
      }
    });
  }

  void _alterarStatus(StatusFinanca status) {
    setState(() {
      _status = status;

      final hoje = _somenteData(DateTime.now());

      // Lançamento realizado não pode ter data futura.
      if (status == StatusFinanca.realizado && _data.isAfter(hoje)) {
        _data = hoje;
      }
    });
  }

  void _usarHoje() {
    setState(() {
      _data = _somenteData(DateTime.now());
    });
  }

  void _usarOntem() {
    setState(() {
      _data = _somenteData(DateTime.now()).subtract(const Duration(days: 1));
    });
  }

  Future<void> _escolherData() async {
    final hoje = _somenteData(DateTime.now());

    final ultimaData = _previsto ? DateTime(hoje.year + 5, 12, 31) : hoje;

    final inicial = _data.isAfter(ultimaData) ? ultimaData : _data;

    final selecionada = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2020),
      lastDate: ultimaData,
      helpText: _previsto ? 'Data prevista' : 'Data do lançamento',
      cancelText: 'Cancelar',
      confirmText: 'Selecionar',
    );

    if (selecionada == null) {
      return;
    }

    setState(() {
      _data = selecionada;
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    final valor = double.tryParse(
      _valorController.text.trim().replaceAll('.', '').replaceAll(',', '.'),
    );

    if (valor == null || valor <= 0) {
      return;
    }

    setState(() {
      _salvando = true;
    });

    try {
      final descricaoDigitada = _descricaoController.text.trim();

      final financa = Financa(
        usuarioId: usuario.id!,
        plantacaoId: _plantacaoId,
        safraId: _safraId,
        tipo: _tipo,
        categoria: _categoria,
        descricao: descricaoDigitada.isEmpty ? _categoria : descricaoDigitada,
        valor: valor,
        data: _data,
        status: _status,
        dataRealizada: _previsto ? null : _data,
      );

      await context.read<FinancaProvider>().salvar(financa);

      if (!mounted) {
        return;
      }

      final receita = _tipo == TipoFinanca.receita;

      final mensagem = _previsto
          ? (receita
                ? 'Receita prevista salva com sucesso.'
                : 'Despesa prevista salva com sucesso.')
          : (receita
                ? 'Receita salva com sucesso.'
                : 'Despesa salva com sucesso.');

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));

      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final plantacoes = context.watch<PlantacaoProvider>();

    final safras = context.watch<SafraProvider>();

    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final receita = _tipo == TipoFinanca.receita;

    final corTipo = receita ? esquema.primary : esquema.error;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Novo lançamento'),
        actions: [HelpButton(topic: HelpTopics.novaFinanca)],
      ),
      body: _carregandoDados
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxxl,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Registre uma movimentação',
                        style: tema.textTheme.headlineSmall,
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Informe o tipo, a categoria e o valor. '
                        'Os outros campos são opcionais.',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.textTheme.bodySmall?.color,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      HelpTarget(
                        id: 'nova.tipo',
                        child: _SeletorTipoFinanceiro(
                          tipo: _tipo,
                          onChanged: _alterarTipo,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.md),

                      HelpTarget(
                        id: 'nova.status',
                        child: SegmentedButton<StatusFinanca>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: StatusFinanca.realizado,
                              icon: Icon(Icons.check_circle_outline),
                              label: Text('Realizado'),
                            ),
                            ButtonSegment(
                              value: StatusFinanca.previsto,
                              icon: Icon(Icons.schedule_rounded),
                              label: Text('Previsto'),
                            ),
                          ],
                          selected: {_status},
                          onSelectionChanged: (selecionado) {
                            _alterarStatus(selecionado.first);
                          },
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      _SecaoFormulario(
                        titulo: 'Detalhes do lançamento',
                        subtitulo: receita
                            ? 'Informe como essa receita entrou.'
                            : 'Informe onde esse valor foi gasto.',
                      ),

                      const SizedBox(height: AppSpacing.md),

                      Text('Categoria', style: tema.textTheme.titleSmall),

                      const SizedBox(height: AppSpacing.sm),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _categorias.map((categoria) {
                          return _ChipCategoria(
                            texto: categoria,
                            selecionado: categoria == _categoria,
                            cor: corTipo,
                            onTap: () {
                              setState(() {
                                _categoria = categoria;
                              });
                            },
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      _SeletorPlantacaoFinanceira(
                        plantacoes: plantacoes.itens,
                        plantacaoId: _plantacaoId,
                        onChanged: (valor) {
                          setState(() {
                            _plantacaoId = valor;
                          });
                        },
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      _SeletorSafra(
                        safras: safras.itens,
                        safraId: _safraId,
                        onChanged: (valor) {
                          setState(() {
                            _safraId = valor;
                          });
                        },
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      TextFormField(
                        controller: _valorController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Valor',
                          prefixText: 'R\$ ',
                          prefixIcon: Icon(
                            Icons.payments_outlined,
                            color: corTipo,
                          ),
                          hintText: '0,00',
                        ),
                        validator: (texto) {
                          if (texto == null || texto.trim().isEmpty) {
                            return 'Informe o valor';
                          }

                          final valor = double.tryParse(
                            texto
                                .trim()
                                .replaceAll('.', '')
                                .replaceAll(',', '.'),
                          );

                          if (valor == null || valor <= 0) {
                            return 'Informe um valor válido';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      _SecaoFormulario(
                        titulo: _previsto
                            ? 'Quando está previsto?'
                            : 'Quando aconteceu?',
                        subtitulo: _previsto
                            ? 'Escolha a data prevista da movimentação.'
                            : 'Escolha a data da movimentação.',
                      ),

                      const SizedBox(height: AppSpacing.md),

                      Row(
                        children: [
                          Expanded(
                            child: _AtalhoData(
                              texto: 'Hoje',
                              selecionado: _ehHoje(_data),
                              onPressed: _usarHoje,
                            ),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: _AtalhoData(
                              texto: 'Ontem',
                              selecionado: _ehOntem(_data),
                              onPressed: _usarOntem,
                            ),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: _AtalhoData(
                              texto: 'Escolher',
                              selecionado: !_ehHoje(_data) && !_ehOntem(_data),
                              onPressed: _escolherData,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.md),

                      InkWell(
                        onTap: _escolherData,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: _previsto
                                ? 'Data prevista'
                                : 'Data do lançamento',
                            prefixIcon: const Icon(
                              Icons.calendar_month_outlined,
                            ),
                            suffixIcon: const Icon(Icons.chevron_right_rounded),
                          ),
                          child: Text(
                            Fmt.data(_data),
                            style: tema.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      TextFormField(
                        controller: _descricaoController,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Descrição (opcional)',
                          hintText: 'Ex.: Venda realizada na feira municipal',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      ElevatedButton.icon(
                        onPressed: _salvando ? null : _salvar,
                        icon: _salvando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _salvando
                              ? 'Salvando...'
                              : _previsto
                              ? (receita
                                    ? 'Salvar receita prevista'
                                    : 'Salvar despesa prevista')
                              : (receita ? 'Salvar receita' : 'Salvar despesa'),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  bool _ehHoje(DateTime data) {
    return _mesmoDia(data, DateTime.now());
  }

  bool _ehOntem(DateTime data) {
    final ontem = _somenteData(DateTime.now())
        .subtract(const Duration(days: 1));

    return _mesmoDia(data, ontem);
  }

  bool _mesmoDia(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _somenteData(DateTime data) {
    return DateTime(data.year, data.month, data.day);
  }
}

// ============================================================
// SELETOR RECEITA / DESPESA
// ============================================================

class _SeletorTipoFinanceiro extends StatelessWidget {
  final TipoFinanca tipo;

  final ValueChanged<TipoFinanca> onChanged;

  const _SeletorTipoFinanceiro({required this.tipo, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: _TipoFinanceiroItem(
              texto: 'Receita',
              icone: Icons.arrow_upward_rounded,
              cor: esquema.primary,
              selecionado: tipo == TipoFinanca.receita,
              onTap: () {
                onChanged(TipoFinanca.receita);
              },
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          Expanded(
            child: _TipoFinanceiroItem(
              texto: 'Despesa',
              icone: Icons.arrow_downward_rounded,
              cor: esquema.error,
              selecionado: tipo == TipoFinanca.despesa,
              onTap: () {
                onChanged(TipoFinanca.despesa);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TipoFinanceiroItem extends StatelessWidget {
  final String texto;
  final IconData icone;
  final Color cor;
  final bool selecionado;
  final VoidCallback onTap;

  const _TipoFinanceiroItem({
    required this.texto,
    required this.icone,
    required this.cor,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Material(
      color: selecionado ? cor.withValues(alpha: 0.14) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selecionado
                  ? cor.withValues(alpha: 0.55)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icone, color: selecionado ? cor : esquema.outline, size: 19),

              const SizedBox(width: 7),

              Flexible(
                child: Text(
                  texto,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: selecionado ? cor : esquema.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// TÍTULO DE SEÇÃO
// ============================================================

/// Estilo do texto dos campos de seleção (igual ao da tela de tarefas).
TextStyle? _estiloSelecao(BuildContext context) {
  final tema = Theme.of(context);

  return tema.textTheme.bodyLarge?.copyWith(
    fontWeight: FontWeight.w700,
    color: tema.colorScheme.onSurface,
  );
}

class _SecaoFormulario extends StatelessWidget {
  final String titulo;
  final String? subtitulo;

  const _SecaoFormulario({required this.titulo, this.subtitulo});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: tema.textTheme.titleMedium),
        if (subtitulo != null) ...[
          const SizedBox(height: 3),
          Text(subtitulo!, style: tema.textTheme.bodySmall),
        ],
      ],
    );
  }
}

// ============================================================
// PLANTAÇÃO RELACIONADA
// ============================================================

class _SeletorPlantacaoFinanceira extends StatelessWidget {
  final List<Plantacao> plantacoes;

  final int? plantacaoId;

  final ValueChanged<int?> onChanged;

  const _SeletorPlantacaoFinanceira({
    required this.plantacoes,
    required this.plantacaoId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    final valorValido =
        plantacoes.any((plantacao) {
          return plantacao.id == plantacaoId;
        })
        ? plantacaoId
        : null;

    return DropdownButtonFormField<int?>(
      initialValue: valorValido,
      isExpanded: true,
      dropdownColor: esquema.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      menuMaxHeight: 320,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: _estiloSelecao(context),
      decoration: InputDecoration(
        labelText: 'Plantação relacionada',
        prefixIcon: Icon(Icons.eco_outlined, color: esquema.primary),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Movimentação geral'),
        ),
        ...plantacoes.map((plantacao) {
          return DropdownMenuItem<int?>(
            value: plantacao.id,
            child: Text(
              plantacao.nomeCultura == null
                  ? plantacao.nome
                  : '${plantacao.nome} • ${plantacao.nomeCultura}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }),
      ],
      onChanged: onChanged,
    );
  }
}

// ============================================================
// SAFRA
// ============================================================

class _SeletorSafra extends StatelessWidget {
  final List<Safra> safras;

  final int? safraId;

  final ValueChanged<int?> onChanged;

  const _SeletorSafra({
    required this.safras,
    required this.safraId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    final valorValido = safras.any((safra) => safra.id == safraId)
        ? safraId
        : null;

    return DropdownButtonFormField<int?>(
      initialValue: valorValido,
      isExpanded: true,
      dropdownColor: esquema.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      menuMaxHeight: 320,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: _estiloSelecao(context),
      decoration: InputDecoration(
        labelText: 'Safra (opcional)',
        prefixIcon: Icon(Icons.event_note_outlined, color: esquema.primary),
      ),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('Sem safra')),
        ...safras.map((safra) {
          return DropdownMenuItem<int?>(
            value: safra.id,
            child: Text(
              safra.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }),
      ],
      onChanged: onChanged,
    );
  }
}

// ============================================================
// CHIP DE CATEGORIA
// ============================================================

class _ChipCategoria extends StatelessWidget {
  final String texto;
  final bool selecionado;
  final Color cor;
  final VoidCallback onTap;

  const _ChipCategoria({
    required this.texto,
    required this.selecionado,
    required this.cor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Material(
      color: selecionado
          ? cor.withValues(alpha: 0.18)
          : esquema.surface.withValues(alpha: 0.6),
      shape: StadiumBorder(
        side: BorderSide(
          color: selecionado
              ? cor.withValues(alpha: 0.8)
              : esquema.outline.withValues(alpha: 0.35),
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text(
            texto,
            style: tema.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: selecionado ? cor : esquema.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ATALHOS DE DATA
// ============================================================

class _AtalhoData extends StatelessWidget {
  final String texto;
  final bool selecionado;
  final VoidCallback onPressed;

  const _AtalhoData({
    required this.texto,
    required this.selecionado,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (selecionado) {
      return FilledButton(onPressed: onPressed, child: Text(texto));
    }

    return OutlinedButton(onPressed: onPressed, child: Text(texto));
  }
}
