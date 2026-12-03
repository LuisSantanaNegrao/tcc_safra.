import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/enums.dart';
import '../../core/utils/formatters.dart';
import '../../models/plantacao.dart';
import '../../models/tarefa.dart';
import '../../providers/auth_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../providers/tarefa_provider.dart';

class NovaTarefaScreen extends StatefulWidget {
  final Tarefa? existente;

  const NovaTarefaScreen({super.key, this.existente});

  @override
  State<NovaTarefaScreen> createState() => _NovaTarefaScreenState();
}

class _NovaTarefaScreenState extends State<NovaTarefaScreen> {
  final _formKey = GlobalKey<FormState>();

  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();

  final List<String> _sugestoes = [
    'Irrigação',
    'Adubação',
    'Inspeção',
    'Manejo',
    'Controle de pragas',
    'Preparar colheita',
  ];

  DateTime _prazo = DateTime.now();

  PrioridadeTarefa _prioridade = PrioridadeTarefa.media;

  int? _plantacaoId;

  bool _carregandoDados = true;
  bool _salvando = false;

  bool get _editando {
    return widget.existente != null;
  }

  @override
  void initState() {
    super.initState();

    final tarefa = widget.existente;

    if (tarefa != null) {
      _tituloController.text = tarefa.titulo;

      _descricaoController.text = tarefa.descricao ?? '';

      _prazo = tarefa.data;

      _prioridade = tarefa.prioridade;

      _plantacaoId = tarefa.plantacaoId;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarDados();
    });
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();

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

    await context.read<PlantacaoProvider>().carregar(usuario.id!);

    if (!mounted) {
      return;
    }

    setState(() {
      _carregandoDados = false;
    });
  }

  void _usarSugestao(String sugestao) {
    setState(() {
      _tituloController.text = sugestao;

      _tituloController.selection = TextSelection.fromPosition(
        TextPosition(offset: _tituloController.text.length),
      );
    });
  }

  void _definirPrazoHoje() {
    setState(() {
      _prazo = _somenteData(DateTime.now());
    });
  }

  void _definirPrazoAmanha() {
    final hoje = _somenteData(DateTime.now());

    setState(() {
      _prazo = hoje.add(const Duration(days: 1));
    });
  }

  void _definirPrazoSeteDias() {
    final hoje = _somenteData(DateTime.now());

    setState(() {
      _prazo = hoje.add(const Duration(days: 7));
    });
  }

  Future<void> _escolherPrazo() async {
    final hoje = _somenteData(DateTime.now());

    final dataInicial = _prazo.isBefore(hoje) && !_editando ? hoje : _prazo;

    final selecionada = await showDatePicker(
      context: context,
      initialDate: dataInicial,
      firstDate: _editando ? DateTime(2020) : hoje,
      lastDate: DateTime(2035),
      helpText: 'Selecione o prazo da tarefa',
      cancelText: 'Cancelar',
      confirmText: 'Selecionar',
    );

    if (selecionada == null) {
      return;
    }

    setState(() {
      _prazo = selecionada;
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

    setState(() {
      _salvando = true;
    });

    try {
      final tarefa = Tarefa(
        id: widget.existente?.id,
        usuarioId: usuario.id!,
        plantacaoId: _plantacaoId,
        titulo: _tituloController.text.trim(),
        descricao: _descricaoController.text.trim().isEmpty
            ? null
            : _descricaoController.text.trim(),

        // O campo "data" do model representa
        // o prazo da tarefa.
        data: _prazo,

        // Nova tarefa sempre começa pendente.
        // Em edição, preservamos o status atual.
        status: widget.existente?.status ?? StatusTarefa.pendente,

        prioridade: _prioridade,
      );

      await context.read<TarefaProvider>().salvar(tarefa);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editando
                ? 'Tarefa atualizada com sucesso.'
                : 'Tarefa criada com sucesso.',
          ),
        ),
      );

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

    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar tarefa' : 'Nova tarefa')),
      body: _carregandoDados
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Cabecalho(editando: _editando),

                    const SizedBox(height: 24),

                    _Secao(
                      titulo: 'Plantação',
                      subtitulo:
                          'Relacione a tarefa a uma plantação, se necessário.',
                      child: _SeletorPlantacao(
                        plantacoes: plantacoes.itens,
                        selecionada: _plantacaoId,
                        onChanged: (valor) {
                          setState(() {
                            _plantacaoId = valor;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    _Secao(
                      titulo: 'O que precisa ser feito?',
                      subtitulo: 'Escolha uma atividade comum ou escreva uma tarefa personalizada.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _sugestoes.map((sugestao) {
                              final selecionada =
                                  _tituloController.text.trim().toLowerCase() ==
                                  sugestao.toLowerCase();

                              return ChoiceChip(
                                label: Text(sugestao),
                                selected: selecionada,
                                avatar: selecionada
                                    ? const Icon(Icons.check, size: 18)
                                    : null,
                                onSelected: (_) {
                                  _usarSugestao(sugestao);
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _tituloController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Título da tarefa',
                              hintText: 'Ex.: Verificar irrigação',
                              prefixIcon: Icon(Icons.task_alt),
                            ),
                            onChanged: (_) {
                              setState(() {});
                            },
                            validator: (valor) {
                              if (valor == null || valor.trim().isEmpty) {
                                return 'Informe o que precisa ser feito';
                              }

                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    _Secao(
                      titulo: 'Prazo da tarefa',
                      subtitulo: 'Defina até quando esta atividade precisa ser concluída.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _AtalhoPrazo(
                                texto: 'Hoje',
                                icone: Icons.today_outlined,
                                selecionado: _ehHoje(_prazo),
                                onPressed: _definirPrazoHoje,
                              ),
                              _AtalhoPrazo(
                                texto: 'Amanhã',
                                icone: Icons.next_plan_outlined,
                                selecionado: _ehAmanha(_prazo),
                                onPressed: _definirPrazoAmanha,
                              ),
                              _AtalhoPrazo(
                                texto: '+7 dias',
                                icone: Icons.date_range_outlined,
                                selecionado: _ehEmSeteDias(_prazo),
                                onPressed: _definirPrazoSeteDias,
                              ),
                              _AtalhoPrazo(
                                texto: 'Escolher',
                                icone: Icons.calendar_month_outlined,
                                selecionado:
                                    !_ehHoje(_prazo) &&
                                    !_ehAmanha(_prazo) &&
                                    !_ehEmSeteDias(_prazo),
                                onPressed: _escolherPrazo,
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _escolherPrazo,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Data limite',
                                prefixIcon: Icon(Icons.event_available),
                                suffixIcon: Icon(Icons.chevron_right),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      Fmt.data(_prazo),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  _EtiquetaPrazo(prazo: _prazo),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          _ExplicacaoPrazo(prazo: _prazo),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    _Secao(
                      titulo: 'Prioridade',
                      subtitulo: 'Use a prioridade para destacar o que merece atenção primeiro.',
                      child: SegmentedButton<PrioridadeTarefa>(
                        segments: const [
                          ButtonSegment<PrioridadeTarefa>(
                            value: PrioridadeTarefa.baixa,
                            label: Text('Baixa'),
                            icon: Icon(Icons.arrow_downward),
                          ),
                          ButtonSegment<PrioridadeTarefa>(
                            value: PrioridadeTarefa.media,
                            label: Text('Média'),
                            icon: Icon(Icons.remove),
                          ),
                          ButtonSegment<PrioridadeTarefa>(
                            value: PrioridadeTarefa.alta,
                            label: Text('Alta'),
                            icon: Icon(Icons.arrow_upward),
                          ),
                        ],
                        selected: {_prioridade},
                        onSelectionChanged: (selecionadas) {
                          setState(() {
                            _prioridade = selecionadas.first;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _descricaoController,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Observações',
                        hintText: 'Informações adicionais (opcional)',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes),
                      ),
                    ),

                    if (!_editando) ...[
                      const SizedBox(height: 18),
                      const _AvisoAutomatico(),
                    ],

                    const SizedBox(height: 28),

                    ElevatedButton.icon(
                      onPressed: _salvando ? null : _salvar,
                      icon: _salvando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.add_task),
                      label: Text(
                        _salvando
                            ? 'Salvando...'
                            : _editando
                            ? 'Salvar alterações'
                            : 'Criar tarefa',
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  bool _ehHoje(DateTime data) {
    return _mesmoDia(data, DateTime.now());
  }

  bool _ehAmanha(DateTime data) {
    final amanha = _somenteData(DateTime.now()).add(const Duration(days: 1));

    return _mesmoDia(data, amanha);
  }

  bool _ehEmSeteDias(DateTime data) {
    final seteDias = _somenteData(DateTime.now()).add(const Duration(days: 7));

    return _mesmoDia(data, seteDias);
  }

  bool _mesmoDia(DateTime primeira, DateTime segunda) {
    return primeira.year == segunda.year &&
        primeira.month == segunda.month &&
        primeira.day == segunda.day;
  }

  DateTime _somenteData(DateTime data) {
    return DateTime(data.year, data.month, data.day);
  }
}

// ============================================================
// CABEÇALHO
// ============================================================

class _Cabecalho extends StatelessWidget {
  final bool editando;

  const _Cabecalho({required this.editando});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          editando ? 'Atualize a tarefa' : 'Organize seu próximo trabalho',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          editando ? 'Altere somente as informações necessárias.' : 'Defina a atividade, o prazo e a prioridade. O Safra+ acompanha o vencimento automaticamente.',
        ),
      ],
    );
  }
}

// ============================================================
// SEÇÕES
// ============================================================

class _Secao extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final Widget child;

  const _Secao({
    required this.titulo,
    required this.subtitulo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(subtitulo, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

// ============================================================
// PLANTAÇÃO
// ============================================================

class _SeletorPlantacao extends StatelessWidget {
  final List<Plantacao> plantacoes;
  final int? selecionada;
  final ValueChanged<int?> onChanged;

  const _SeletorPlantacao({
    required this.plantacoes,
    required this.selecionada,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ativas = plantacoes.where((plantacao) {
      return plantacao.status != StatusPlantacao.finalizado;
    }).toList();

    return DropdownButtonFormField<int?>(
      initialValue: _valorValido(ativas),
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Plantação relacionada',
        prefixIcon: Icon(Icons.eco),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Sem plantação específica'),
        ),
        ...ativas.map((plantacao) {
          return DropdownMenuItem<int?>(
            value: plantacao.id,
            child: Text(
              plantacao.nomeCultura == null
                  ? plantacao.nome
                  : '${plantacao.nome} • ${plantacao.nomeCultura}',
            ),
          );
        }),
      ],
      onChanged: onChanged,
    );
  }

  int? _valorValido(List<Plantacao> ativas) {
    if (selecionada == null) {
      return null;
    }

    final existe = ativas.any((plantacao) {
      return plantacao.id == selecionada;
    });

    return existe ? selecionada : null;
  }
}

// ============================================================
// PRAZO
// ============================================================

class _AtalhoPrazo extends StatelessWidget {
  final String texto;
  final IconData icone;
  final bool selecionado;
  final VoidCallback onPressed;

  const _AtalhoPrazo({
    required this.texto,
    required this.icone,
    required this.selecionado,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (selecionado) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icone, size: 18),
        label: Text(texto),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icone, size: 18),
      label: Text(texto),
    );
  }
}

class _EtiquetaPrazo extends StatelessWidget {
  final DateTime prazo;

  const _EtiquetaPrazo({required this.prazo});

  @override
  Widget build(BuildContext context) {
    final hoje = _somenteData(DateTime.now());

    final dataPrazo = _somenteData(prazo);

    final dias = dataPrazo.difference(hoje).inDays;

    String texto;
    Color cor;

    if (dias < 0) {
      texto = 'Vencida';
      cor = Colors.red;
    } else if (dias == 0) {
      texto = 'Hoje';
      cor = Colors.orange;
    } else if (dias == 1) {
      texto = 'Amanhã';
      cor = Colors.blue;
    } else {
      texto = '$dias dias';
      cor = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(color: cor, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  DateTime _somenteData(DateTime data) {
    return DateTime(data.year, data.month, data.day);
  }
}

class _ExplicacaoPrazo extends StatelessWidget {
  final DateTime prazo;

  const _ExplicacaoPrazo({required this.prazo});

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();

    final hojeSemHora = DateTime(hoje.year, hoje.month, hoje.day);

    final prazoSemHora = DateTime(prazo.year, prazo.month, prazo.day);

    final dias = prazoSemHora.difference(hojeSemHora).inDays;

    String texto;
    IconData icone;
    Color cor;

    if (dias < 0) {
      texto = 'Este prazo já venceu. Se a tarefa continuar pendente, ela será marcada como atrasada.';
      icone = Icons.warning_amber_rounded;
      cor = Colors.red;
    } else if (dias == 0) {
      texto = 'Esta tarefa vence hoje. O Safra+ vai destacá-la e gerar um aviso enquanto estiver pendente.';
      icone = Icons.today;
      cor = Colors.orange;
    } else if (dias == 1) {
      texto = 'Esta tarefa precisa ser concluída até amanhã.';
      icone = Icons.schedule_outlined;
      cor = Colors.blue;
    } else {
      texto = 'Esta tarefa precisa ser concluída em até $dias dias.';
      icone = Icons.event_available_outlined;
      cor = Colors.green;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, size: 18, color: cor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(fontSize: 13, color: cor, height: 1.35),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// AUTOMAÇÃO
// ============================================================

class _AvisoAutomatico extends StatelessWidget {
  const _AvisoAutomatico();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final escuro = tema.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: escuro ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.blue.withValues(alpha: escuro ? 0.40 : 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            color: escuro ? Colors.lightBlue.shade200 : Colors.blue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'A tarefa começará como pendente. No dia do prazo, o Safra+ gerará um aviso. Se o prazo passar sem conclusão, a tarefa será marcada automaticamente como atrasada.',
              style: tema.textTheme.bodyMedium?.copyWith(
                height: 1.4,
                color: tema.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
