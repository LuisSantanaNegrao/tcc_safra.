import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class AppSelectionOption<T> {
  final T valor;

  final String titulo;
  final String? subtitulo;
  final String? auxiliar;

  final IconData icone;
  final Color? cor;

  final String? categoria;

  const AppSelectionOption({
    required this.valor,
    required this.titulo,
    required this.icone,
    this.subtitulo,
    this.auxiliar,
    this.cor,
    this.categoria,
  });
}

Future<T?> mostrarAppSelectionSheet<T>(
  BuildContext context, {
  required String titulo,
  String? subtitulo,
  required List<AppSelectionOption<T>> opcoes,
  T? selecionado,
  bool permitirPesquisa = true,
  String dicaPesquisa = 'Pesquisar',
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _SelectionSheet<T>(
        titulo: titulo,
        subtitulo: subtitulo,
        opcoes: opcoes,
        selecionado: selecionado,
        permitirPesquisa: permitirPesquisa,
        dicaPesquisa: dicaPesquisa,
      );
    },
  );
}

class _SelectionSheet<T> extends StatefulWidget {
  final String titulo;

  final String? subtitulo;

  final List<AppSelectionOption<T>> opcoes;

  final T? selecionado;

  final bool permitirPesquisa;

  final String dicaPesquisa;

  const _SelectionSheet({
    required this.titulo,
    required this.opcoes,
    required this.selecionado,
    required this.permitirPesquisa,
    required this.dicaPesquisa,
    this.subtitulo,
  });

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  final _pesquisaController = TextEditingController();

  String _pesquisa = '';

  String? _categoriaSelecionada;

  @override
  void dispose() {
    _pesquisaController.dispose();

    super.dispose();
  }

  List<String> get _categorias {
    final categorias = widget.opcoes
        .map((opcao) => opcao.categoria)
        .whereType<String>()
        .where((categoria) => categoria.trim().isNotEmpty)
        .toSet()
        .toList();

    categorias.sort();

    return categorias;
  }

  List<AppSelectionOption<T>> get _opcoesFiltradas {
    final pesquisa = _normalizar(_pesquisa);

    return widget.opcoes.where((opcao) {
      if (_categoriaSelecionada != null &&
          opcao.categoria != _categoriaSelecionada) {
        return false;
      }

      if (pesquisa.isEmpty) {
        return true;
      }

      final conteudo = _normalizar(
        [
          opcao.titulo,
          opcao.subtitulo ?? '',
          opcao.auxiliar ?? '',
          opcao.categoria ?? '',
        ].join(' '),
      );

      return conteudo.contains(pesquisa);
    }).toList();
  }

  String _normalizar(String texto) {
    var resultado = texto.toLowerCase();

    const substituicoes = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
    };

    substituicoes.forEach((origem, destino) {
      resultado = resultado.replaceAll(origem, destino);
    });

    return resultado.trim();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final altura = MediaQuery.sizeOf(context).height;

    return Container(
      constraints: BoxConstraints(maxHeight: altura * 0.88),
      decoration: BoxDecoration(
        color: esquema.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),

          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: esquema.outlineVariant,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.titulo, style: tema.textTheme.titleLarge),
                      if (widget.subtitulo != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitulo!,
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),

                IconButton(
                  tooltip: 'Fechar',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          if (widget.permitirPesquisa)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: TextField(
                controller: _pesquisaController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: widget.dicaPesquisa,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _pesquisa.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar pesquisa',
                          onPressed: () {
                            _pesquisaController.clear();

                            setState(() {
                              _pesquisa = '';
                            });
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
                onChanged: (valor) {
                  setState(() {
                    _pesquisa = valor;
                  });
                },
              ),
            ),

          if (_categorias.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),

            SizedBox(
              height: 38,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                scrollDirection: Axis.horizontal,
                children: [
                  _FiltroCategoria(
                    texto: 'Todas',
                    selecionado: _categoriaSelecionada == null,
                    onTap: () {
                      setState(() {
                        _categoriaSelecionada = null;
                      });
                    },
                  ),

                  const SizedBox(width: 7),

                  ..._categorias.map((categoria) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: _FiltroCategoria(
                        texto: categoria,
                        selecionado: _categoriaSelecionada == categoria,
                        onTap: () {
                          setState(() {
                            _categoriaSelecionada = categoria;
                          });
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          const Divider(),

          Expanded(
            child: _opcoesFiltradas.isEmpty
                ? const _EstadoPesquisaVazia()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      32,
                    ),
                    itemCount: _opcoesFiltradas.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: AppSpacing.sm);
                    },
                    itemBuilder: (context, index) {
                      final opcao = _opcoesFiltradas[index];

                      return _OpcaoSelecao<T>(
                        opcao: opcao,
                        selecionado: opcao.valor == widget.selecionado,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FiltroCategoria extends StatelessWidget {
  final String texto;

  final bool selecionado;

  final VoidCallback onTap;

  const _FiltroCategoria({
    required this.texto,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Material(
      color: selecionado ? esquema.primary : esquema.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            texto,
            style: TextStyle(
              color: selecionado ? esquema.onPrimary : esquema.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _OpcaoSelecao<T> extends StatelessWidget {
  final AppSelectionOption<T> opcao;

  final bool selecionado;

  const _OpcaoSelecao({required this.opcao, required this.selecionado});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    final esquema = tema.colorScheme;

    final cor = opcao.cor ?? esquema.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          Navigator.pop(context, opcao.valor);
        },
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: selecionado
                ? esquema.primaryContainer
                : esquema.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selecionado ? esquema.primary : esquema.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(opcao.icone, color: cor, size: 22),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(opcao.titulo, style: tema.textTheme.titleMedium),
                    if (opcao.subtitulo != null) ...[
                      const SizedBox(height: 2),
                      Text(opcao.subtitulo!, style: tema.textTheme.bodySmall),
                    ],
                    if (opcao.auxiliar != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        opcao.auxiliar!,
                        style: TextStyle(
                          color: cor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              Icon(
                selecionado
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                color: selecionado ? esquema.primary : esquema.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoPesquisaVazia extends StatelessWidget {
  const _EstadoPesquisaVazia();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 42,
              color: tema.colorScheme.outline,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Nenhuma opção encontrada', style: tema.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Tente pesquisar usando outro termo.',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
