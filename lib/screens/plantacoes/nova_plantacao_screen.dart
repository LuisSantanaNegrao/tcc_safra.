import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../core/utils/formatters.dart';
import '../../models/cultura.dart';
import '../../models/plantacao.dart';
import '../../providers/auth_provider.dart';
import '../../providers/plantacao_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_selection_field.dart';
import 'biblioteca_culturas_screen.dart';

class NovaPlantacaoScreen extends StatefulWidget {
  final Plantacao? existente;

  const NovaPlantacaoScreen({super.key, this.existente});

  @override
  State<NovaPlantacaoScreen> createState() => _NovaPlantacaoScreenState();
}

class _NovaPlantacaoScreenState extends State<NovaPlantacaoScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();

  final _areaController = TextEditingController();

  final _quantidadeController = TextEditingController();

  final _observacoesController = TextEditingController();

  Cultura? _culturaSelecionada;

  DateTime _dataPlantio = DateTime.now();

  DateTime? _inicioEstimadoColheita;

  DateTime? _fimEstimadoColheita;

  bool _carregando = false;

  bool _carregandoDados = true;

  String? _erroCultura;

  bool get _editando {
    return widget.existente != null;
  }

  @override
  void initState() {
    super.initState();

    final plantacao = widget.existente;

    if (plantacao != null) {
      _nomeController.text = plantacao.nome;

      _areaController.text =
          plantacao.area?.toString().replaceAll('.', ',') ?? '';

      _quantidadeController.text = plantacao.quantidade?.toString() ?? '';

      _observacoesController.text = plantacao.observacoes ?? '';

      _dataPlantio = plantacao.plantio;

      _inicioEstimadoColheita = plantacao.colheitaInicio;

      _fimEstimadoColheita = plantacao.colheitaFim;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarDados();
    });
  }

  @override
  void dispose() {
    _nomeController.dispose();

    _areaController.dispose();

    _quantidadeController.dispose();

    _observacoesController.dispose();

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

    final provider = context.read<PlantacaoProvider>();

    await provider.carregar(usuario.id!);

    if (!mounted) {
      return;
    }

    if (_editando) {
      _culturaSelecionada = provider.buscarCulturaPorId(
        widget.existente!.culturaId,
      );

      _calcularPrevisao();
    }

    setState(() {
      _carregandoDados = false;
    });
  }

  Future<void> _abrirBiblioteca() async {
    final provider = context.read<PlantacaoProvider>();

    final cultura = await Navigator.push<Cultura>(
      context,
      MaterialPageRoute(
        builder: (_) {
          return BibliotecaCulturasScreen(
            culturas: provider.culturas,
            culturaSelecionadaId: _culturaSelecionada?.id,
          );
        },
      ),
    );

    if (cultura == null || !mounted) {
      return;
    }

    setState(() {
      _culturaSelecionada = cultura;

      _erroCultura = null;

      _calcularPrevisao();
    });
  }

  void _calcularPrevisao() {
    final cultura = _culturaSelecionada;

    if (cultura == null) {
      _inicioEstimadoColheita = null;

      _fimEstimadoColheita = null;

      return;
    }

    _inicioEstimadoColheita = cultura.calcularInicioColheita(_dataPlantio);

    _fimEstimadoColheita = cultura.calcularFimColheita(_dataPlantio);
  }

  String _categoriaDaCultura(String nome) {
    final normalizado = _normalizar(nome);

    const folhosas = [
      'acelga',
      'agriao',
      'alface',
      'almeirao',
      'chicoria',
      'couve',
      'brocolis',
      'couve-flor',
    ];

    const raizes = [
      'alho',
      'batata',
      'batata-doce',
      'beterraba',
      'cebola',
      'cenoura',
    ];

    const frutos = ['abobora', 'abobrinha', 'berinjela', 'chuchu'];

    const ervas = ['cebolinha', 'coentro'];

    if (folhosas.any(normalizado.contains)) {
      return 'Folhosas';
    }

    if (raizes.any(normalizado.contains)) {
      return 'Raízes e tubérculos';
    }

    if (frutos.any(normalizado.contains)) {
      return 'Frutos e hortaliças';
    }

    if (ervas.any(normalizado.contains)) {
      return 'Ervas e temperos';
    }

    return 'Outras culturas';
  }

  String _normalizar(String texto) {
    var resultado = texto.toLowerCase();

    const substituicoes = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'é': 'e',
      'ê': 'e',
      'í': 'i',
      'ó': 'o',
      'ô': 'o',
      'õ': 'o',
      'ú': 'u',
      'ç': 'c',
    };

    substituicoes.forEach((origem, destino) {
      resultado = resultado.replaceAll(origem, destino);
    });

    return resultado;
  }

  Future<void> _selecionarDataPlantio() async {
    final selecionada = await showDatePicker(
      context: context,
      initialDate: _dataPlantio,
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
      helpText: 'Selecione a data do plantio',
      cancelText: 'Cancelar',
      confirmText: 'Selecionar',
    );

    if (selecionada == null) {
      return;
    }

    setState(() {
      _dataPlantio = selecionada;

      _calcularPrevisao();
    });
  }

  Future<void> _salvar() async {
    final formularioValido = _formKey.currentState!.validate();

    if (_culturaSelecionada == null) {
      setState(() {
        _erroCultura = 'Escolha uma cultura';
      });
    }

    if (!formularioValido || _culturaSelecionada == null) {
      return;
    }

    final cultura = _culturaSelecionada!;

    if (cultura.id == null) {
      return;
    }

    final usuario = context.read<AuthProvider>().usuario;

    if (usuario == null || usuario.id == null) {
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      final areaTexto = _areaController.text.trim();

      final quantidadeTexto = _quantidadeController.text.trim();

      final plantacao = Plantacao(
        id: widget.existente?.id,
        usuarioId: usuario.id!,
        culturaId: cultura.id!,
        nome: _nomeController.text.trim(),
        area: areaTexto.isEmpty
            ? null
            : double.tryParse(areaTexto.replaceAll(',', '.')),
        quantidade: quantidadeTexto.isEmpty
            ? null
            : int.tryParse(quantidadeTexto),
        plantio: _dataPlantio,
        colheitaInicio: _inicioEstimadoColheita,
        colheitaFim: _fimEstimadoColheita,
        status: widget.existente?.status ?? StatusPlantacao.plantado,
        observacoes: _observacoesController.text.trim().isEmpty
            ? null
            : _observacoesController.text.trim(),
      );

      await context.read<PlantacaoProvider>().salvar(plantacao);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editando
                ? 'Plantação atualizada com sucesso.'
                : 'Plantação cadastrada com sucesso.',
          ),
        ),
      );

      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cultura = _culturaSelecionada;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar plantação' : 'Nova plantação'),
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

                  /*
                   * Espaço suficiente para
                   * o painel inferior flutuante
                   * não cobrir o botão.
                   */
                  130,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _editando
                            ? 'Atualize sua plantação'
                            : 'Cadastre sua plantação',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Escolha a cultura e informe o plantio. O Safra+ calcula a janela estimada automaticamente.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.textSecondary),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      TextFormField(
                        controller: _nomeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nome da plantação',
                          hintText: 'Ex.: Horta Norte',
                          prefixIcon: Icon(Icons.grass_rounded),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return 'Informe o nome da plantação';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      Text(
                        'Cultura',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Escolha uma cultura da biblioteca.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),

                      const SizedBox(height: AppSpacing.md),

                      AppSelectionField(
                        titulo: 'Cultura',
                        valor: cultura?.nome,
                        subtitulo: cultura == null
                            ? 'Abra a biblioteca de culturas'
                            : _categoriaDaCultura(cultura.nome),
                        auxiliar: cultura == null
                            ? null
                            : 'Ciclo: '
                                  '${cultura.cicloMinimoDias} a '
                                  '${cultura.cicloMaximoDias} dias',
                        icone: Icons.eco_rounded,
                        erro: _erroCultura,
                        onTap: _abrirBiblioteca,
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        onTap: _selecionarDataPlantio,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Data do plantio',
                            prefixIcon: Icon(Icons.calendar_month_outlined),
                            suffixIcon: Icon(Icons.chevron_right_rounded),
                          ),
                          child: Text(
                            Fmt.data(_dataPlantio),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      if (cultura != null &&
                          _inicioEstimadoColheita != null &&
                          _fimEstimadoColheita != null) ...[
                        const SizedBox(height: AppSpacing.xl),

                        _CardPrevisaoColheita(
                          cultura: cultura,
                          inicio: _inicioEstimadoColheita!,
                          fim: _fimEstimadoColheita!,
                        ),
                      ],

                      const SizedBox(height: AppSpacing.xl),

                      TextFormField(
                        controller: _areaController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Área plantada',
                          hintText: 'Ex.: 0,5',
                          suffixText: 'hectares',
                          prefixIcon: Icon(Icons.square_foot_outlined),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return null;
                          }

                          final numero = double.tryParse(
                            valor.replaceAll(',', '.'),
                          );

                          if (numero == null || numero <= 0) {
                            return 'Informe uma área válida';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      TextFormField(
                        controller: _quantidadeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantidade de mudas/sementes',
                          hintText: 'Ex.: 200',
                          helperText: 'Quantas mudas ou sementes você plantou. Opcional.',
                          helperMaxLines: 2,
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return null;
                          }

                          final numero = int.tryParse(valor.trim());

                          if (numero == null || numero <= 0) {
                            return 'Informe uma quantidade válida';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      TextFormField(
                        controller: _observacoesController,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Observações',
                          hintText: 'Opcional',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      ElevatedButton.icon(
                        onPressed: _carregando ? null : _salvar,
                        icon: _carregando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _carregando
                              ? 'Salvando...'
                              : _editando
                              ? 'Salvar alterações'
                              : 'Criar plantação',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _CardPrevisaoColheita extends StatelessWidget {
  final Cultura cultura;

  final DateTime inicio;

  final DateTime fim;

  const _CardPrevisaoColheita({
    required this.cultura,
    required this.inicio,
    required this.fim,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      corDeFundo: AppColors.primaryLight.withValues(alpha: 0.55),
      corDaBorda: AppColors.primary.withValues(alpha: 0.20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Previsão Safra+',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      'Colheita estimada',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          Text(
            '${Fmt.data(inicio)} a ${Fmt.data(fim)}',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Ciclo de referência: '
            '${cultura.cicloMinimoDias} a '
            '${cultura.cicloMaximoDias} dias',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (cultura.fonte != null) ...[
            const SizedBox(height: 5),

            Text(
              'Fonte: ${cultura.fonte}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          Text(
            'A previsão é uma estimativa. '
            'Clima, cultivar, solo e manejo podem alterar o período real.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
