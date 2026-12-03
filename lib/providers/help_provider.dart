import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/help/help_navegacao.dart';
import '../core/help/help_topics.dart';

class HelpProvider extends ChangeNotifier {
  static const _kConcluido = 'help_tutorial_concluido';
  static const _kVisto = 'help_tutorial_visto';

  final Map<String, GlobalKey> _chaves = {};

  bool _concluido = false;
  bool _visto = true; // true até carregar, para não piscar a oferta
  bool _carregando = true;

  HelpTopic? _topico;
  int _indice = 0;

  /// Última tela para a qual a ajuda navegou (evita reabrir a mesma).
  String? _telaAtual;

  bool get concluido => _concluido;
  bool get ativo => _topico != null;
  HelpTopic? get topico => _topico;
  int get indice => _indice;
  int get total => _topico?.passos.length ?? 0;
  bool get ehUltimo => _indice >= total - 1;
  HelpStepData? get passoAtual => _topico?.passos[_indice];

  /// Mostra a oferta do tour apenas na primeira utilização.
  bool get deveOferecer => !_carregando && !_visto && !ativo;

  GlobalKey chave(String id) =>
      _chaves.putIfAbsent(id, () => GlobalKey(debugLabel: 'help:$id'));

  Future<void> restaurar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _concluido = prefs.getBool(_kConcluido) ?? false;
      _visto = prefs.getBool(_kVisto) ?? false;
    } catch (_) {
      _visto = true;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> _salvar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kConcluido, _concluido);
      await prefs.setBool(_kVisto, _visto);
    } catch (_) {}
  }

  /// Leva o usuário à tela do passo atual.
  void _navegar({bool forcar = false}) {
    final tela = passoAtual?.tela;
    if (tela == null) return;
    if (!forcar && tela == _telaAtual) return;
    _telaAtual = tela;
    HelpNavegacao.ir(tela);
  }

  /// Usado pelo link "Ir para a tela" do cartão.
  void irParaTelaDoPasso() => _navegar(forcar: true);

  void iniciar(HelpTopic topico) {
    _topico = topico;
    _indice = 0;
    _telaAtual = null;

    if (topico.id == HelpTopics.inicial.id && passoAtual?.tela == null) {
      // O tour completo sempre começa no Início.
      _telaAtual = 'inicio';
      HelpNavegacao.ir('inicio');
    } else {
      _navegar();
    }
    notifyListeners();
  }

  void proximo() {
    if (!ativo) return;
    if (ehUltimo) {
      encerrar(concluir: true);
      return;
    }
    _indice++;
    _navegar();
    notifyListeners();
  }

  void anterior() {
    if (!ativo || _indice == 0) return;
    _indice--;
    _navegar();
    notifyListeners();
  }

  void encerrar({bool concluir = false}) {
    final eraTourCompleto = _topico?.id == HelpTopics.inicial.id;

    if (eraTourCompleto) {
      _visto = true;
      if (concluir) _concluido = true;
      _salvar();
      if (_telaAtual != null) HelpNavegacao.ir('inicio');
    }

    _topico = null;
    _indice = 0;
    _telaAtual = null;
    notifyListeners();
  }

  /// "Agora não" na oferta inicial. O tour continua disponível depois.
  void dispensarOferta() {
    _visto = true;
    _salvar();
    notifyListeners();
  }
}
