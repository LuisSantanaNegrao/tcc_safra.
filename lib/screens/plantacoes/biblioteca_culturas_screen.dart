import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/cultura.dart';

class BibliotecaCulturasScreen extends StatefulWidget {
  final List<Cultura> culturas;
  final int? culturaSelecionadaId;

  const BibliotecaCulturasScreen({
    super.key,
    required this.culturas,
    this.culturaSelecionadaId,
  });

  @override
  State<BibliotecaCulturasScreen> createState() =>
      _BibliotecaCulturasScreenState();
}

class _BibliotecaCulturasScreenState extends State<BibliotecaCulturasScreen> {
  final TextEditingController _pesquisaController = TextEditingController();

  String _pesquisa = '';
  String _categoriaSelecionada = 'Todas';

  static const List<String> _categorias = [
    'Todas',
    'Folhosas',
    'Raízes e tubérculos',
    'Frutos e hortaliças',
    'Ervas e temperos',
    'Outras culturas',
  ];

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  List<Cultura> get _culturasFiltradas {
    final pesquisaNormalizada = _normalizar(_pesquisa);

    final resultado = widget.culturas.where((cultura) {
      // Não exibimos registros sem ciclo técnico válido.
      if (cultura.cicloMinimoDias <= 0 || cultura.cicloMaximoDias <= 0) {
        return false;
      }

      final categoria = _categoriaDaCultura(cultura.nome);

      final categoriaCorresponde =
          _categoriaSelecionada == 'Todas' ||
          categoria == _categoriaSelecionada;

      if (!categoriaCorresponde) {
        return false;
      }

      if (pesquisaNormalizada.isEmpty) {
        return true;
      }

      final conteudoNormalizado = _normalizar('${cultura.nome} $categoria');

      return conteudoNormalizado.contains(pesquisaNormalizada);
    }).toList();

    resultado.sort((primeira, segunda) {
      return primeira.nome.compareTo(segunda.nome);
    });

    return resultado;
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

  String _categoriaDaCultura(String nome) {
    final nomeNormalizado = _normalizar(nome);

    const folhosas = [
      'acelga',
      'agriao',
      'alface',
      'almeirao',
      'brocolis',
      'chicoria',
      'couve',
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

    if (folhosas.any(nomeNormalizado.contains)) {
      return 'Folhosas';
    }

    if (raizes.any(nomeNormalizado.contains)) {
      return 'Raízes e tubérculos';
    }

    if (frutos.any(nomeNormalizado.contains)) {
      return 'Frutos e hortaliças';
    }

    if (ervas.any(nomeNormalizado.contains)) {
      return 'Ervas e temperos';
    }

    return 'Outras culturas';
  }

  IconData _iconeDaCategoria(String categoria) {
    switch (categoria) {
      case 'Folhosas':
        return Icons.eco_rounded;

      case 'Raízes e tubérculos':
        return Icons.grass_rounded;

      case 'Frutos e hortaliças':
        return Icons.local_florist_rounded;

      case 'Ervas e temperos':
        return Icons.spa_rounded;

      default:
        return Icons.agriculture_rounded;
    }
  }

  Color _corDaCategoria(BuildContext context, String categoria) {
    final tema = Theme.of(context);

    final escuro = tema.brightness == Brightness.dark;

    switch (categoria) {
      case 'Folhosas':
        return tema.colorScheme.primary;

      case 'Raízes e tubérculos':
        return escuro ? AppColors.darkAccent : AppColors.accent;

      case 'Frutos e hortaliças':
        return escuro ? const Color(0xFFEE8B6B) : const Color(0xFFD86B47);

      case 'Ervas e temperos':
        return escuro ? const Color(0xFF8AC397) : const Color(0xFF5E8F6A);

      default:
        return escuro ? AppColors.darkInfo : AppColors.info;
    }
  }

  void _selecionarCategoria(String categoria) {
    setState(() {
      _categoriaSelecionada = categoria;
    });
  }

  void _limparPesquisa() {
    _pesquisaController.clear();

    setState(() {
      _pesquisa = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final culturas = _culturasFiltradas;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Biblioteca de culturas')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'O que você vai plantar?',
                    style: tema.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Encontre a cultura e veja o ciclo estimado antes de selecionar.',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _pesquisaController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Pesquisar cultura',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _pesquisa.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar pesquisa',
                              onPressed: _limparPesquisa,
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                    onChanged: (valor) {
                      setState(() {
                        _pesquisa = valor;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                scrollDirection: Axis.horizontal,
                itemCount: _categorias.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(width: 7);
                },
                itemBuilder: (context, index) {
                  final categoria = _categorias[index];

                  return _CategoriaChip(
                    texto: categoria,
                    selecionada: _categoriaSelecionada == categoria,
                    onTap: () {
                      _selecionarCategoria(categoria);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            Expanded(
              child: culturas.isEmpty
                  ? const _BibliotecaVazia()
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        32,
                      ),
                      itemCount: culturas.length,
                      separatorBuilder: (context, index) {
                        return const SizedBox(height: AppSpacing.sm);
                      },
                      itemBuilder: (context, index) {
                        final cultura = culturas[index];

                        final categoria = _categoriaDaCultura(cultura.nome);

                        return _CulturaCard(
                          cultura: cultura,
                          categoria: categoria,
                          icone: _iconeDaCategoria(categoria),
                          cor: _corDaCategoria(context, categoria),
                          selecionada:
                              cultura.id == widget.culturaSelecionadaId,
                          onTap: () {
                            Navigator.pop(context, cultura);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriaChip extends StatelessWidget {
  final String texto;
  final bool selecionada;
  final VoidCallback onTap;

  const _CategoriaChip({
    required this.texto,
    required this.selecionada,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Material(
      color: selecionada ? esquema.primary : esquema.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selecionada ? esquema.primary : esquema.outlineVariant,
            ),
          ),
          child: Text(
            texto,
            style: TextStyle(
              color: selecionada ? esquema.onPrimary : esquema.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _CulturaCard extends StatelessWidget {
  final Cultura cultura;
  final String categoria;
  final IconData icone;
  final Color cor;
  final bool selecionada;
  final VoidCallback onTap;

  const _CulturaCard({
    required this.cultura,
    required this.categoria,
    required this.icone,
    required this.cor,
    required this.selecionada,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: selecionada ? esquema.primaryContainer : esquema.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selecionada
                  ? esquema.primary.withValues(alpha: 0.55)
                  : esquema.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icone, color: cor, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cultura.nome, style: tema.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(categoria, style: tema.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.schedule_outlined, color: cor, size: 15),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Ciclo: '
                            '${cultura.cicloMinimoDias} a '
                            '${cultura.cicloMaximoDias} dias',
                            style: TextStyle(
                              color: cor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                selecionada
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                color: selecionada ? esquema.primary : esquema.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BibliotecaVazia extends StatelessWidget {
  const _BibliotecaVazia();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: esquema.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 36,
                color: esquema.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Nenhuma cultura encontrada',
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 5),
            Text(
              'Tente outro nome ou escolha outra categoria.',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
