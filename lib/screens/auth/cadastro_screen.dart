import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../services/cep_service.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();

  final _emailController = TextEditingController();

  final _telefoneController = TextEditingController();

  final _cepController = TextEditingController();

  final _cidadeController = TextEditingController();

  final _senhaController = TextEditingController();

  final _confirmarSenhaController = TextEditingController();

  final CepService _cepService = CepService();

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
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _telefoneController.dispose();
    _cepController.dispose();
    _cidadeController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();

    super.dispose();
  }

  Future<void> _buscarCep() async {
    final cep = CepService.somenteNumeros(_cepController.text);

    if (cep.length != 8) {
      setState(() {
        _cepEncontrado = false;
        _erroCep = 'Informe um CEP com 8 números.';
      });

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _consultandoCep = true;
      _erroCep = null;
      _cepEncontrado = false;
    });

    try {
      final endereco = await _cepService.buscar(cep);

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

  Future<void> _criarConta() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();

    final sucesso = await auth.cadastrar(
      nome: _nomeController.text.trim(),
      email: _emailController.text.trim(),
      senha: _senhaController.text,
      telefone: _telefoneController.text.trim().isEmpty
          ? null
          : _telefoneController.text.trim(),
      cidade: _cidadeController.text.trim().isEmpty
          ? null
          : _cidadeController.text.trim(),
      estado: _estado,
    );

    if (!mounted) {
      return;
    }

    if (!sucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.erro ?? 'Não foi possível criar sua conta.'),
        ),
      );

      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Conta criada com sucesso.')));

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final tema = Theme.of(context);

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Criar conta')),
      body: SafeArea(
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
                Text('Crie sua conta', style: tema.textTheme.headlineSmall),

                const SizedBox(height: 4),

                Text(
                  'Organize sua produção em poucos minutos.',
                  style: tema.textTheme.bodyMedium,
                ),

                const SizedBox(height: AppSpacing.xxl),

                TextFormField(
                  controller: _nomeController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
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
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: Validators.email,
                ),

                const SizedBox(height: AppSpacing.lg),

                TextFormField(
                  controller: _telefoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [_mascaraTelefone],
                  decoration: const InputDecoration(
                    labelText: 'Telefone (opcional)',
                    hintText: '(11) 99999-9999',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: _validarTelefone,
                ),

                const SizedBox(height: AppSpacing.xxl),

                _TituloSecaoCadastro(
                  titulo: 'Localização',
                  subtitulo:
                      'O CEP pode preencher os dados automaticamente, '
                      'mas cidade e estado continuam editáveis.',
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
                  _LocalizacaoEncontrada(
                    cidade: _cidadeController.text,
                    estado: _estado ?? '',
                  ),
                ],

                if (_erroCep != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const _AvisoLocalizacaoManual(),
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
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Selecione o estado';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                TextFormField(
                  controller: _cidadeController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Cidade',
                    hintText: 'Digite sua cidade',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  validator: (valor) {
                    return Validators.obrigatorio(valor, campo: 'Cidade');
                  },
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
                        'Mesmo após consultar o CEP, você pode corrigir '
                        'a cidade ou o estado manualmente.',
                        style: tema.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xxl),

                _TituloSecaoCadastro(
                  titulo: 'Segurança',
                  subtitulo: 'Crie uma senha para acessar sua conta.',
                ),

                const SizedBox(height: AppSpacing.md),

                TextFormField(
                  controller: _senhaController,
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: Validators.senha,
                ),

                const SizedBox(height: AppSpacing.lg),

                TextFormField(
                  controller: _confirmarSenhaController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar senha',
                    prefixIcon: Icon(Icons.lock_reset_outlined),
                  ),
                  validator: (valor) {
                    final erroSenha = Validators.senha(valor);

                    if (erroSenha != null) {
                      return erroSenha;
                    }

                    if (valor != _senhaController.text) {
                      return 'As senhas não são iguais';
                    }

                    return null;
                  },
                  onFieldSubmitted: (_) {
                    if (!auth.carregando) {
                      _criarConta();
                    }
                  },
                ),

                const SizedBox(height: AppSpacing.xxl),

                ElevatedButton.icon(
                  onPressed: auth.carregando ? null : _criarConta,
                  icon: auth.carregando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.person_add_outlined),
                  label: Text(
                    auth.carregando ? 'Criando conta...' : 'Criar conta',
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

class _TituloSecaoCadastro extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const _TituloSecaoCadastro({required this.titulo, required this.subtitulo});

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

class _LocalizacaoEncontrada extends StatelessWidget {
  final String cidade;
  final String estado;

  const _LocalizacaoEncontrada({required this.cidade, required this.estado});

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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: esquema.primary.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, color: esquema.primary),
          ),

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

class _AvisoLocalizacaoManual extends StatelessWidget {
  const _AvisoLocalizacaoManual();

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
            'Você pode continuar o cadastro informando '
            'cidade e estado manualmente.',
            style: tema.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
