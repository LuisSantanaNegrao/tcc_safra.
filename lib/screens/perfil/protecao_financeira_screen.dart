import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/financial_security_provider.dart';

class ProtecaoFinanceiraScreen extends StatefulWidget {
  const ProtecaoFinanceiraScreen({super.key});

  @override
  State<ProtecaoFinanceiraScreen> createState() =>
      _ProtecaoFinanceiraScreenState();
}

class _ProtecaoFinanceiraScreenState extends State<ProtecaoFinanceiraScreen> {
  final _pinController = TextEditingController();

  final _confirmarPinController = TextEditingController();

  final _pinAtualController = TextEditingController();

  bool _processando = false;

  bool _ocultarPin = true;

  String? _erro;

  @override
  void dispose() {
    _pinController.dispose();

    _confirmarPinController.dispose();

    _pinAtualController.dispose();

    super.dispose();
  }

  Future<void> _ativar() async {
    final pin = _pinController.text.trim();

    final confirmar = _confirmarPinController.text.trim();

    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      setState(() {
        _erro = 'O PIN deve ter entre 4 e 6 números.';
      });

      return;
    }

    if (pin != confirmar) {
      setState(() {
        _erro = 'Os PINs não são iguais.';
      });

      return;
    }

    setState(() {
      _processando = true;
      _erro = null;
    });

    try {
      await context.read<FinancialSecurityProvider>().ativar(pin);

      if (!mounted) {
        return;
      }

      _pinController.clear();

      _confirmarPinController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Proteção financeira ativada.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processando = false;
        });
      }
    }
  }

  Future<void> _desativar() async {
    final pin = _pinAtualController.text.trim();

    if (pin.isEmpty) {
      setState(() {
        _erro = 'Digite o PIN atual.';
      });

      return;
    }

    setState(() {
      _processando = true;
      _erro = null;
    });

    final sucesso = await context.read<FinancialSecurityProvider>().desativar(
      pin,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _processando = false;

      if (!sucesso) {
        _erro = 'PIN incorreto.';
      }
    });

    if (!sucesso) {
      return;
    }

    _pinAtualController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Proteção financeira desativada.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinancialSecurityProvider>();

    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Proteção financeira')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: esquema.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    provider.protecaoAtiva
                        ? Icons.lock_rounded
                        : Icons.lock_open_rounded,
                    color: esquema.primary,
                    size: 36,
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              Text(
                provider.protecaoAtiva
                    ? 'Finanças protegidas'
                    : 'Proteja suas Finanças',
                textAlign: TextAlign.center,
                style: tema.textTheme.headlineSmall,
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                provider.protecaoAtiva
                    ? 'Receitas, despesas e resultados '
                          'financeiros estão protegidos por PIN.'
                    : 'Se quiser, você pode exigir um PIN '
                          'antes de exibir informações financeiras.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.textTheme.bodySmall?.color,
                ),
              ),

              const SizedBox(height: AppSpacing.xxxl),

              if (!provider.protecaoAtiva)
                _FormularioAtivacao(
                  pinController: _pinController,
                  confirmarPinController: _confirmarPinController,
                  ocultarPin: _ocultarPin,
                  processando: _processando,
                  erro: _erro,
                  onAlternarVisibilidade: () {
                    setState(() {
                      _ocultarPin = !_ocultarPin;
                    });
                  },
                  onAtivar: _ativar,
                )
              else
                _FormularioDesativacao(
                  pinController: _pinAtualController,
                  ocultarPin: _ocultarPin,
                  processando: _processando,
                  erro: _erro,
                  onAlternarVisibilidade: () {
                    setState(() {
                      _ocultarPin = !_ocultarPin;
                    });
                  },
                  onDesativar: _desativar,
                  onBloquearAgora: () {
                    provider.bloquear();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Finanças bloqueadas.')),
                    );
                  },
                ),

              const SizedBox(height: AppSpacing.xxl),

              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: esquema.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: esquema.outlineVariant),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: esquema.primary,
                      size: 20,
                    ),

                    const SizedBox(width: AppSpacing.sm),

                    Expanded(
                      child: Text(
                        'A proteção é opcional. '
                        'Sem ela, o Safra+ continua funcionando '
                        'normalmente. O PIN é usado somente para '
                        'proteger as informações financeiras.',
                        style: tema.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormularioAtivacao extends StatelessWidget {
  final TextEditingController pinController;

  final TextEditingController confirmarPinController;

  final bool ocultarPin;

  final bool processando;

  final String? erro;

  final VoidCallback onAlternarVisibilidade;

  final VoidCallback onAtivar;

  const _FormularioAtivacao({
    required this.pinController,
    required this.confirmarPinController,
    required this.ocultarPin,
    required this.processando,
    required this.erro,
    required this.onAlternarVisibilidade,
    required this.onAtivar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: pinController,
          enabled: !processando,
          obscureText: ocultarPin,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Criar PIN',
            hintText: '4 a 6 números',
            counterText: '',
            prefixIcon: const Icon(Icons.pin_outlined),
            suffixIcon: IconButton(
              tooltip: ocultarPin ? 'Mostrar PIN' : 'Ocultar PIN',
              onPressed: onAlternarVisibilidade,
              icon: Icon(
                ocultarPin
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        TextFormField(
          controller: confirmarPinController,
          enabled: !processando,
          obscureText: ocultarPin,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Confirmar PIN',
            hintText: 'Digite novamente',
            counterText: '',
            prefixIcon: Icon(Icons.lock_outline_rounded),
          ),
        ),

        if (erro != null) ...[
          const SizedBox(height: AppSpacing.sm),

          Text(
            erro!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontSize: 13,
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.xl),

        ElevatedButton.icon(
          onPressed: processando ? null : onAtivar,
          icon: processando
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.lock_rounded),
          label: Text(processando ? 'Ativando...' : 'Ativar proteção'),
        ),
      ],
    );
  }
}

class _FormularioDesativacao extends StatelessWidget {
  final TextEditingController pinController;

  final bool ocultarPin;

  final bool processando;

  final String? erro;

  final VoidCallback onAlternarVisibilidade;

  final VoidCallback onDesativar;

  final VoidCallback onBloquearAgora;

  const _FormularioDesativacao({
    required this.pinController,
    required this.ocultarPin,
    required this.processando,
    required this.erro,
    required this.onAlternarVisibilidade,
    required this.onDesativar,
    required this.onBloquearAgora,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: tema.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: tema.colorScheme.primary,
              ),

              const SizedBox(width: AppSpacing.sm),

              const Expanded(
                child: Text(
                  'Proteção ativada',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        OutlinedButton.icon(
          onPressed: processando ? null : onBloquearAgora,
          icon: const Icon(Icons.lock_outline_rounded),
          label: const Text('Bloquear Finanças agora'),
        ),

        const SizedBox(height: AppSpacing.xxl),

        Text('Desativar proteção', style: tema.textTheme.titleMedium),

        const SizedBox(height: 4),

        Text(
          'Digite o PIN atual para remover a proteção.',
          style: tema.textTheme.bodySmall,
        ),

        const SizedBox(height: AppSpacing.md),

        TextFormField(
          controller: pinController,
          enabled: !processando,
          obscureText: ocultarPin,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'PIN atual',
            counterText: '',
            prefixIcon: const Icon(Icons.pin_outlined),
            suffixIcon: IconButton(
              tooltip: ocultarPin ? 'Mostrar PIN' : 'Ocultar PIN',
              onPressed: onAlternarVisibilidade,
              icon: Icon(
                ocultarPin
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),

        if (erro != null) ...[
          const SizedBox(height: AppSpacing.sm),

          Text(
            erro!,
            style: TextStyle(color: tema.colorScheme.error, fontSize: 13),
          ),
        ],

        const SizedBox(height: AppSpacing.lg),

        TextButton.icon(
          onPressed: processando ? null : onDesativar,
          style: TextButton.styleFrom(foregroundColor: tema.colorScheme.error),
          icon: const Icon(Icons.lock_open_rounded),
          label: Text(processando ? 'Desativando...' : 'Desativar proteção'),
        ),
      ],
    );
  }
}
