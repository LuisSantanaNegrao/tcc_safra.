import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../models/usuario.dart';
import '../../providers/auth_provider.dart';
import '../../services/cep_service.dart';

class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({super.key});

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();

  final CepService _cepService = CepService();

  late final TextEditingController _nomeController;

  late final TextEditingController _telefoneController;

  late final TextEditingController _cidadeController;

  final _cepController = TextEditingController();

  final _mascaraTelefone = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  final _mascaraCep = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {'#': RegExp(r'[0-9]')},
  );

  String? _estado;

  bool _consultandoCep = false;
  bool _cepEncontrado = false;
  bool _salvando = false;

  String? _erroCep;

  /// Telefone é opcional, mas se preenchido precisa estar completo.
  static String? _validarTelefone(String? valor) {
    final numeros = (valor ?? '').replaceAll(RegExp(r'\D'), '');

    if (numeros.isEmpty) {
      return null;
    }

    if (numeros.length != 11) {
      return 'Informe o telefone completo: DDD + 9 dígitos';
    }

    return null;
  }

  @override
  void initState() {
    super.initState();

    final usuario = context.read<AuthProvider>().usuario!;

    _nomeController = TextEditingController(text: usuario.nome);

    _telefoneController = TextEditingController(text: usuario.telefone);

    _cidadeController = TextEditingController(text: usuario.cidade);

    _estado = usuario.estado;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _cidadeController.dispose();
    _cepController.dispose();

    super.dispose();
  }

  Future<void> _buscarCep() async {
    final numeros = CepService.somenteNumeros(_cepController.text);

    if (numeros.length != 8) {
      setState(() {
        _cepEncontrado = false;
        _erroCep = 'Informe um CEP com 8 números.';
      });

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _consultandoCep = true;
      _cepEncontrado = false;
      _erroCep = null;
    });

    try {
      final endereco = await _cepService.buscar(numeros);

      if (!mounted) {
        return;
      }

      setState(() {
        _cidadeController.text = endereco.cidade;

        _estado = endereco.uf;

        _cepEncontrado = true;
        _erroCep = null;
      });
    } on CepException catch (erro) {
      if (!mounted) {
        return;
      }

      setState(() {
        _cepEncontrado = false;
        _erroCep = erro.mensagem;
      });
    } finally {
      if (mounted) {
        setState(() {
          _consultandoCep = false;
        });
      }
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();

    final usuario = auth.usuario;

    if (usuario == null) {
      return;
    }

    setState(() {
      _salvando = true;
    });

    try {
      final atualizado = Usuario(
        id: usuario.id,
        nome: _nomeController.text.trim(),
        email: usuario.email,
        senha: usuario.senha,
        telefone: _telefoneController.text.trim().isEmpty
            ? null
            : _telefoneController.text.trim(),
        cidade: _cidadeController.text.trim().isEmpty
            ? null
            : _cidadeController.text.trim(),
        estado: _estado,
      );

      await auth.atualizar(atualizado);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil atualizado com sucesso.')),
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
    final tema = Theme.of(context);

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Editar perfil')),
      body: SafeArea(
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
                Text('Dados pessoais', style: tema.textTheme.headlineSmall),

                const SizedBox(height: 5),

                Text(
                  'Atualize seus dados sempre que precisar.',
                  style: tema.textTheme.bodySmall,
                ),

                const SizedBox(height: AppSpacing.xl),

                TextFormField(
                  controller: _nomeController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (valor) {
                    return Validators.obrigatorio(valor, campo: 'Nome');
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                TextFormField(
                  controller: _telefoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [_mascaraTelefone],
                  decoration: const InputDecoration(
                    labelText: 'Telefone',
                    hintText: '(11) 99999-9999',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: _validarTelefone,
                ),

                const SizedBox(height: AppSpacing.xxl),

                const _TituloSecaoPerfil(
                  titulo: 'Localização',
                  subtitulo:
                      'Use o CEP se quiser preencher automaticamente. '
                      'Cidade e estado podem ser alterados manualmente.',
                ),

                const SizedBox(height: AppSpacing.md),

                TextFormField(
                  controller: _cepController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_mascaraCep],
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: 'CEP (opcional)',
                    hintText: '00000-000',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    suffixIcon: _consultandoCep
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            tooltip: 'Buscar CEP',
                            onPressed: _buscarCep,
                            icon: const Icon(Icons.search_rounded),
                          ),
                    errorText: _erroCep,
                  ),
                  onFieldSubmitted: (_) {
                    _buscarCep();
                  },
                  onChanged: (valor) {
                    final numeros = CepService.somenteNumeros(valor);

                    if (_cepEncontrado && numeros.length != 8) {
                      setState(() {
                        _cepEncontrado = false;
                      });
                    }

                    if (numeros.length == 8 && !_consultandoCep) {
                      _buscarCep();
                    }
                  },
                ),

                if (_cepEncontrado) ...[
                  const SizedBox(height: AppSpacing.md),
                  _LocalizacaoPerfilEncontrada(
                    cidade: _cidadeController.text,
                    estado: _estado ?? '',
                  ),
                ],

                if (_erroCep != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const _AvisoEdicaoManual(),
                ],

                const SizedBox(height: AppSpacing.lg),

                DropdownButtonFormField<String>(
                  initialValue: _estado,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                  items: AppConstants.estados.map((estado) {
                    return DropdownMenuItem<String>(
                      value: estado,
                      child: Text(estado),
                    );
                  }).toList(),
                  onChanged: (valor) {
                    setState(() {
                      _estado = valor;
                    });
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                TextFormField(
                  controller: _cidadeController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Cidade',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: tema.colorScheme.outline,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Os dados preenchidos pelo CEP não ficam bloqueados. '
                        'Você pode modificá-los antes de salvar.',
                        style: tema.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xxl),

                ElevatedButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  icon: _salvando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_salvando ? 'Salvando...' : 'Salvar alterações'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TituloSecaoPerfil extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const _TituloSecaoPerfil({required this.titulo, required this.subtitulo});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: tema.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(subtitulo, style: tema.textTheme.bodySmall),
      ],
    );
  }
}

class _LocalizacaoPerfilEncontrada extends StatelessWidget {
  final String cidade;
  final String estado;

  const _LocalizacaoPerfilEncontrada({
    required this.cidade,
    required this.estado,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: esquema.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: esquema.primary.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline_rounded, color: esquema.primary),

          const SizedBox(width: AppSpacing.md),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Localização encontrada',
                  style: tema.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text('$cidade - $estado', style: tema.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvisoEdicaoManual extends StatelessWidget {
  const _AvisoEdicaoManual();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.edit_location_alt_outlined,
          size: 17,
          color: tema.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'A consulta ao CEP falhou, mas você pode preencher '
            'cidade e estado normalmente.',
            style: tema.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
