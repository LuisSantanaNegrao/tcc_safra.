import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/financial_security_provider.dart';

class DesbloquearFinancasScreen extends StatefulWidget {
  const DesbloquearFinancasScreen({super.key});

  @override
  State<DesbloquearFinancasScreen> createState() =>
      _DesbloquearFinancasScreenState();
}

class _DesbloquearFinancasScreenState extends State<DesbloquearFinancasScreen> {
  final _pinController = TextEditingController();

  final _pinFocusNode = FocusNode();

  bool _validando = false;

  bool _ocultarPin = true;

  String? _erro;

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pinFocusNode.requestFocus();

      _atualizarBloqueio();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();

    _pinController.dispose();

    _pinFocusNode.dispose();

    super.dispose();
  }

  void _atualizarBloqueio() {
    final provider = context.read<FinancialSecurityProvider>();

    if (!provider.temporariamenteBloqueado) {
      return;
    }

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final security = context.read<FinancialSecurityProvider>();

      if (!security.temporariamenteBloqueado) {
        timer.cancel();

        setState(() {
          _erro = null;
        });

        _pinFocusNode.requestFocus();

        return;
      }

      setState(() {});
    });
  }

  Future<void> _desbloquear() async {
    final provider = context.read<FinancialSecurityProvider>();

    if (provider.temporariamenteBloqueado) {
      _atualizarBloqueio();

      return;
    }

    final pin = _pinController.text.trim();

    if (pin.length < 4 || pin.length > 6) {
      setState(() {
        _erro = 'Digite seu PIN de 4 a 6 números.';
      });

      return;
    }

    setState(() {
      _validando = true;
      _erro = null;
    });

    final valido = await provider.validarPin(pin);

    if (!mounted) {
      return;
    }

    if (valido) {
      Navigator.pop(context, true);

      return;
    }

    _pinController.clear();

    if (provider.temporariamenteBloqueado) {
      _atualizarBloqueio();

      setState(() {
        _validando = false;
        _erro = 'Muitas tentativas incorretas.';
      });

      return;
    }

    setState(() {
      _validando = false;
      _erro = 'PIN incorreto.';
    });

    _pinFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final provider = context.watch<FinancialSecurityProvider>();

    final temporariamenteBloqueado = provider.temporariamenteBloqueado;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Finanças protegidas')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xxl,
            AppSpacing.xl,
            AppSpacing.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: esquema.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_rounded,
                    color: esquema.primary,
                    size: 40,
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              Text(
                'Finanças protegidas',
                textAlign: TextAlign.center,
                style: tema.textTheme.headlineSmall,
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                'Digite seu PIN para visualizar '
                'receitas, despesas e resultados financeiros.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.textTheme.bodySmall?.color,
                ),
              ),

              const SizedBox(height: AppSpacing.xxxl),

              TextFormField(
                controller: _pinController,
                focusNode: _pinFocusNode,
                enabled: !temporariamenteBloqueado && !_validando,
                obscureText: _ocultarPin,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'PIN',
                  hintText: '••••',
                  counterText: '',
                  prefixIcon: const Icon(Icons.pin_outlined),
                  suffixIcon: IconButton(
                    tooltip: _ocultarPin ? 'Mostrar PIN' : 'Ocultar PIN',
                    onPressed: () {
                      setState(() {
                        _ocultarPin = !_ocultarPin;
                      });
                    },
                    icon: Icon(
                      _ocultarPin
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                  errorText: _erro,
                ),
                onFieldSubmitted: (_) {
                  if (!temporariamenteBloqueado && !_validando) {
                    _desbloquear();
                  }
                },
              ),

              if (temporariamenteBloqueado) ...[
                const SizedBox(height: AppSpacing.md),

                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: esquema.error.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: esquema.error.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.timer_outlined, color: esquema.error),

                      const SizedBox(width: AppSpacing.sm),

                      Expanded(
                        child: Text(
                          'Tente novamente em '
                          '${provider.segundosRestantes} '
                          'segundos.',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: esquema.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (provider.tentativasIncorretas > 0) ...[
                const SizedBox(height: AppSpacing.sm),

                Text(
                  '${provider.tentativasIncorretas} '
                  'de 5 tentativas incorretas.',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),

              ElevatedButton.icon(
                onPressed: temporariamenteBloqueado || _validando
                    ? null
                    : _desbloquear,
                icon: _validando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.lock_open_rounded),
                label: Text(_validando ? 'Verificando...' : 'Desbloquear'),
              ),

              const SizedBox(height: AppSpacing.lg),

              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: esquema.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: esquema.primary,
                      size: 20,
                    ),

                    const SizedBox(width: AppSpacing.sm),

                    Expanded(
                      child: Text(
                        'A proteção financeira funciona '
                        'localmente e não precisa de internet.',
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
