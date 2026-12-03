import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/help/help_topics.dart';
import '../../providers/auth_provider.dart';
import '../../providers/help_provider.dart';
import '../../screens/ajuda/ajuda_screen.dart';

// ============================================================
// ALVO: marca um widget para ser destacado pela ajuda
// ============================================================

class HelpTarget extends StatelessWidget {
  final String id;
  final Widget child;

  const HelpTarget({super.key, required this.id, required this.child});

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: context.read<HelpProvider>().chave(id),
      child: child,
    );
  }
}

// ============================================================
// BOTÃO "?" PARA A APPBAR
// ============================================================

class HelpButton extends StatelessWidget {
  final HelpTopic topic;

  const HelpButton({super.key, required this.topic});

  void _abrir(BuildContext context) {
    final help = context.read<HelpProvider>();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(topic.icone),
                title: const Text('Explicar esta tela'),
                subtitle: Text(topic.titulo),
                onTap: () {
                  Navigator.pop(sheet);
                  help.iniciar(topic);
                },
              ),
              ListTile(
                leading: const Icon(Icons.route_outlined),
                title: const Text('Refazer o tour completo'),
                onTap: () {
                  Navigator.pop(sheet);
                  help.iniciar(HelpTopics.inicial);
                },
              ),
              ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: const Text('Central de ajuda'),
                onTap: () {
                  Navigator.pop(sheet);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AjudaScreen()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Ajuda',
      icon: const Icon(Icons.help_outline_rounded),
      onPressed: () => _abrir(context),
    );
  }
}

// ============================================================
// HOST: fica acima do Navigator (MaterialApp.builder)
// ============================================================

class HelpOverlayHost extends StatelessWidget {
  final Widget child;

  const HelpOverlayHost({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final help = context.watch<HelpProvider>();
    final logado = context.select<AuthProvider, bool>((a) => a.logado);

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (help.ativo)
          const _HelpOverlay()
        else if (logado && help.deveOferecer)
          const _OfertaTutorial(),
      ],
    );
  }
}

// ============================================================
// OFERTA NA PRIMEIRA UTILIZAÇÃO (não bloqueia a tela)
// ============================================================

class _OfertaTutorial extends StatelessWidget {
  const _OfertaTutorial();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final help = context.read<HelpProvider>();

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.paddingOf(context).bottom + 96,
        ),
        child: Material(
          elevation: 8,
          color: tema.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.waving_hand_outlined,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Primeira vez por aqui?',
                        style: tema.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Faça um tour rápido pelo aplicativo. Você pode pular ou '
                  'refazer quando quiser.',
                  style: tema.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: help.dispensarOferta,
                      child: const Text('Agora não'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => help.iniciar(HelpTopics.inicial),
                      child: const Text('Começar tour'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SOBREPOSIÇÃO DO GUIA
// ============================================================

enum _Lado { centro, abaixo, acima, rodape }

class _HelpOverlay extends StatefulWidget {
  const _HelpOverlay();

  @override
  State<_HelpOverlay> createState() => _HelpOverlayState();
}

class _HelpOverlayState extends State<_HelpOverlay>
    with WidgetsBindingObserver {
  Rect? _alvo;

  /// Id do alvo ao qual `_alvo` pertence (evita usar o retângulo do
  /// passo anterior).
  String? _idMedido;

  /// Id do alvo para o qual já rolamos a tela.
  String? _idFocado;

  String? _ultimoLog;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Reacompanha o alvo durante a transição de tela, rolagem e mudanças
    // de tamanho. Também espera o alvo aparecer após a navegação.
    _timer = Timer.periodic(
      const Duration(milliseconds: 80),
      (_) => _atualizar(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _atualizar();

  /// Contexto do alvo, somente se ele estiver realmente visível:
  /// montado, na aba ativa e na rota do topo.
  BuildContext? _contextoVisivel(HelpProvider help, String id) {
    final ctx = help.chave(id).currentContext;
    if (ctx == null || !ctx.mounted) return null;

    try {
      // Aba escondida pelo IndexedStack.
      if (!TickerMode.of(ctx)) return null;
      // Tela coberta por outra rota (ex.: Finanças aberta por cima).
      final rota = ModalRoute.of(ctx);
      if (rota != null && !rota.isCurrent) return null;
    } catch (_) {
      return null;
    }
    return ctx;
  }

  Rect? _medir(BuildContext ctx) {
    if (!ctx.mounted) return null;
    final ro = ctx.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return null;
    return ro.localToGlobal(Offset.zero) & ro.size;
  }

  void _aplicar(Rect? r, String? id) {
    if (!mounted) return;
    if (r != _alvo || id != _idMedido) {
      setState(() {
        _alvo = r;
        _idMedido = id;
      });
    }
  }

  void _logar(HelpProvider help, String? id, bool achou) {
    if (!kDebugMode) return;
    final chave = '${help.topico?.id}:${help.indice}:$id:$achou';
    if (chave == _ultimoLog) return;
    _ultimoLog = chave;
    debugPrint(
      '[Ajuda] topico=${help.topico?.id} passo=${help.indice} '
      'alvo=$id achou=$achou',
    );
  }

  void _atualizar() {
    if (!mounted) return;

    final help = context.read<HelpProvider>();
    final id = help.passoAtual?.alvo;

    if (id == null) {
      _idFocado = null;
      _aplicar(null, null);
      return;
    }

    final ctx = _contextoVisivel(help, id);
    _logar(help, id, ctx != null);

    if (ctx == null) {
      // Ainda não apareceu (ou está escondido): cartão centralizado.
      _idFocado = null;
      _aplicar(null, id);
      return;
    }

    if (id != _idFocado) {
      // O alvo acabou de aparecer: rola até ele.
      _focar(id, ctx);
      return;
    }

    _aplicar(_medir(ctx), id);
  }

  Future<void> _focar(String id, BuildContext ctx) async {
    _idFocado = id;

    try {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        alignment: 0.3,
        curve: Curves.easeOut,
      );
    } catch (_) {
      // Sem Scrollable acima do alvo: segue sem rolar.
    }

    if (!mounted) return;
    final help = context.read<HelpProvider>();
    if (help.passoAtual?.alvo != id) return;

    final novo = _contextoVisivel(help, id);
    _aplicar(novo == null ? null : _medir(novo), id);
  }

  @override
  Widget build(BuildContext context) {
    final help = context.watch<HelpProvider>();
    final passo = help.passoAtual;

    if (passo == null) return const SizedBox.shrink();

    final tema = Theme.of(context);
    final tela = MediaQuery.sizeOf(context);
    final seguro = MediaQuery.paddingOf(context);

    final alvo = (passo.alvo != null && _idMedido == passo.alvo)
        ? _alvo?.inflate(6)
        : null;

    const alturaCard = 260.0;
    var lado = _Lado.centro;

    if (alvo != null) {
      if (tela.height - alvo.bottom - seguro.bottom >= alturaCard) {
        lado = _Lado.abaixo;
      } else if (alvo.top - seguro.top >= alturaCard) {
        lado = _Lado.acima;
      } else {
        lado = _Lado.rodape;
      }
    }

    final card = _CartaoAjuda(help: help, passo: passo);

    Widget seta(bool paraCima) {
      final dx = ((alvo?.center.dx ?? 0) - 32)
          .clamp(0.0, tela.width - 64)
          .toDouble();
      return Padding(
        padding: EdgeInsets.only(left: dx),
        child: Icon(
          paraCima
              ? Icons.arrow_drop_up_rounded
              : Icons.arrow_drop_down_rounded,
          size: 32,
          color: tema.colorScheme.surface,
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Não bloqueia toques: o usuário continua usando o app.
        IgnorePointer(
          child: CustomPaint(
            size: Size.infinite,
            painter: _SpotPainter(
              alvo: alvo,
              scrim: Colors.black.withValues(alpha: 0.45),
              borda: tema.colorScheme.primary,
            ),
          ),
        ),
        switch (lado) {
          _Lado.centro => Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: card,
            ),
          ),
          _Lado.abaixo => Positioned(
            left: 16,
            right: 16,
            top: alvo!.bottom + 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [seta(true), card],
            ),
          ),
          _Lado.acima => Positioned(
            left: 16,
            right: 16,
            bottom: tela.height - alvo!.top + 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [card, seta(false)],
            ),
          ),
          _Lado.rodape => Positioned(
            left: 16,
            right: 16,
            bottom: seguro.bottom + 16,
            child: card,
          ),
        },
      ],
    );
  }
}

class _CartaoAjuda extends StatelessWidget {
  final HelpProvider help;
  final HelpStepData passo;

  const _CartaoAjuda({required this.help, required this.passo});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final maxAltura = MediaQuery.sizeOf(context).height * 0.5;

    return Material(
      elevation: 10,
      color: esquema.surface,
      borderRadius: BorderRadius.circular(20),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxAltura),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Etapa ${help.indice + 1} de ${help.total}',
                      style: tema.textTheme.labelMedium?.copyWith(
                        color: esquema.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Sem tooltip: este host fica acima do Navigator e não
                  // tem Overlay, o que faria o Tooltip falhar.
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: help.encerrar,
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(right: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(passo.titulo, style: tema.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(passo.texto, style: tema.textTheme.bodyMedium),
                      if (passo.tela != null) ...[
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: help.irParaTelaDoPasso,
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Ir para a tela'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (help.indice + 1) / help.total,
                    minHeight: 4,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    if (help.indice > 0)
                      TextButton(
                        onPressed: help.anterior,
                        child: const Text('Voltar'),
                      ),
                    const Spacer(),
                    if (!help.ehUltimo)
                      TextButton(
                        onPressed: help.encerrar,
                        child: const Text('Pular'),
                      ),
                    const SizedBox(width: 4),
                    FilledButton(
                      onPressed: help.proximo,
                      child: Text(help.ehUltimo ? 'Concluir' : 'Próximo'),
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

class _SpotPainter extends CustomPainter {
  final Rect? alvo;
  final Color scrim;
  final Color borda;

  _SpotPainter({required this.alvo, required this.scrim, required this.borda});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);

    RRect? furo;
    if (alvo != null) {
      furo = RRect.fromRectAndRadius(alvo!, const Radius.circular(14));
      path.addRRect(furo);
    }

    canvas.drawPath(path, Paint()..color = scrim);

    if (furo != null) {
      canvas.drawRRect(
        furo,
        Paint()
          ..color = borda
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_SpotPainter old) =>
      old.alvo != alvo || old.scrim != scrim || old.borda != borda;
}
