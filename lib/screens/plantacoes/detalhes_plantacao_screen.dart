import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/enums.dart';
import '../../core/utils/formatters.dart';
import '../../models/plantacao.dart';
import '../../providers/plantacao_provider.dart';
import 'nova_plantacao_screen.dart';

class DetalhesPlantacaoScreen extends StatelessWidget {
  final Plantacao p;

  const DetalhesPlantacaoScreen({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    final fase = _calcularFase(p);

    return Scaffold(
      appBar: AppBar(title: Text(p.nome)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _CardPrincipal(plantacao: p, fase: fase),

          const SizedBox(height: 20),

          _CardInformacoes(plantacao: p),

          const SizedBox(height: 24),

          if (_podeConfirmarColheita(p)) _BotaoConfirmarColheita(plantacao: p),

          if (_podeConfirmarColheita(p)) const SizedBox(height: 12),

          if (p.status == StatusPlantacao.finalizado)
            const _CardPlantacaoFinalizada(),

          if (p.status == StatusPlantacao.finalizado)
            const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NovaPlantacaoScreen(existente: p),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Editar plantação'),
          ),

          const SizedBox(height: 8),

          TextButton.icon(
            onPressed: () {
              _confirmarExclusao(context, p);
            },
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text(
              'Excluir plantação',
              style: TextStyle(color: Colors.red),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  bool _podeConfirmarColheita(Plantacao plantacao) {
    if (plantacao.status == StatusPlantacao.finalizado) {
      return false;
    }

    /*
     * O botão aparece quando:
     *
     * 1. faltam até 7 dias para a janela;
     * 2. a janela já começou;
     * 3. a janela já terminou.
     *
     * Assim não mostramos "Confirmar colheita"
     * logo depois do plantio.
     */
    return plantacao.colheitaProxima ||
        plantacao.entrouNaJanelaColheita ||
        plantacao.passouDaJanelaColheita;
  }

  Future<void> _confirmarExclusao(
    BuildContext context,
    Plantacao plantacao,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.red,
            size: 36,
          ),
          title: const Text('Excluir plantação?'),
          content: Text(
            'A plantação "${plantacao.nome}" será excluída permanentemente.\n\n'
            'Esta ação não poderá ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Excluir',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      return;
    }

    if (!context.mounted) {
      return;
    }

    await context.read<PlantacaoProvider>().excluir(plantacao);

    if (!context.mounted) {
      return;
    }

    Navigator.pop(context);
  }
}

// ============================================================
// CARD PRINCIPAL
// ============================================================

class _CardPrincipal extends StatelessWidget {
  final Plantacao plantacao;
  final _FasePlantacao fase;

  const _CardPrincipal({required this.plantacao, required this.fase});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.green.shade100,
                child: Icon(Icons.eco, color: Colors.green.shade700, size: 30),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plantacao.nome,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 2),

                    Text(plantacao.nomeCultura ?? 'Cultura'),
                  ],
                ),
              ),

              _FaseChip(fase: fase),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Progresso temporal estimado',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: plantacao.progressoTemporal,
              minHeight: 12,
              backgroundColor: Colors.green.shade100,
              color: _corProgresso(plantacao),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${plantacao.progressoPercentual}% do ciclo temporal estimado',
            style: TextStyle(
              color: Colors.green.shade800,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'O progresso indica apenas o tempo decorrido e não confirma a maturação da cultura.',
            style: TextStyle(fontSize: 13, height: 1.35),
          ),

          const SizedBox(height: 20),

          _AvisoDaFase(plantacao: plantacao, fase: fase),
        ],
      ),
    );
  }

  Color _corProgresso(Plantacao plantacao) {
    if (plantacao.status == StatusPlantacao.finalizado) {
      return Colors.grey;
    }

    if (plantacao.passouDaJanelaColheita) {
      return Colors.red.shade600;
    }

    if (plantacao.entrouNaJanelaColheita) {
      return Colors.green.shade700;
    }

    if (plantacao.colheitaProxima) {
      return Colors.orange;
    }

    return Colors.green.shade600;
  }
}

// ============================================================
// FASE AUTOMÁTICA
// ============================================================

enum _FasePlantacao {
  plantioRecente,
  desenvolvimento,
  colheitaProxima,
  periodoColheita,
  janelaUltrapassada,
  finalizada,
}

_FasePlantacao _calcularFase(Plantacao plantacao) {
  if (plantacao.status == StatusPlantacao.finalizado) {
    return _FasePlantacao.finalizada;
  }

  if (plantacao.passouDaJanelaColheita) {
    return _FasePlantacao.janelaUltrapassada;
  }

  if (plantacao.entrouNaJanelaColheita) {
    return _FasePlantacao.periodoColheita;
  }

  if (plantacao.colheitaProxima) {
    return _FasePlantacao.colheitaProxima;
  }

  /*
   * Os primeiros 15% do ciclo temporal
   * aparecem como "Plantio recente".
   */
  if (plantacao.progressoTemporal <= 0.15) {
    return _FasePlantacao.plantioRecente;
  }

  return _FasePlantacao.desenvolvimento;
}

class _FaseChip extends StatelessWidget {
  final _FasePlantacao fase;

  const _FaseChip({required this.fase});

  @override
  Widget build(BuildContext context) {
    final config = _configuracaoFase(fase);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: config.cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icone, size: 15, color: config.cor),

          const SizedBox(width: 5),

          Text(
            config.texto,
            style: TextStyle(
              color: config.cor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfiguracaoFase {
  final String texto;
  final IconData icone;
  final Color cor;

  const _ConfiguracaoFase({
    required this.texto,
    required this.icone,
    required this.cor,
  });
}

_ConfiguracaoFase _configuracaoFase(_FasePlantacao fase) {
  switch (fase) {
    case _FasePlantacao.plantioRecente:
      return const _ConfiguracaoFase(
        texto: 'Plantio recente',
        icone: Icons.spa_outlined,
        cor: Colors.blue,
      );

    case _FasePlantacao.desenvolvimento:
      return const _ConfiguracaoFase(
        texto: 'Em desenvolvimento',
        icone: Icons.eco,
        cor: Colors.green,
      );

    case _FasePlantacao.colheitaProxima:
      return const _ConfiguracaoFase(
        texto: 'Colheita próxima',
        icone: Icons.schedule,
        cor: Colors.orange,
      );

    case _FasePlantacao.periodoColheita:
      return const _ConfiguracaoFase(
        texto: 'Período de colheita',
        icone: Icons.agriculture,
        cor: Colors.green,
      );

    case _FasePlantacao.janelaUltrapassada:
      return const _ConfiguracaoFase(
        texto: 'Verificar colheita',
        icone: Icons.warning_amber_rounded,
        cor: Colors.red,
      );

    case _FasePlantacao.finalizada:
      return const _ConfiguracaoFase(
        texto: 'Finalizada',
        icone: Icons.check_circle_outline,
        cor: Colors.grey,
      );
  }
}

// ============================================================
// AVISO AUTOMÁTICO
// ============================================================

class _AvisoDaFase extends StatelessWidget {
  final Plantacao plantacao;
  final _FasePlantacao fase;

  const _AvisoDaFase({required this.plantacao, required this.fase});

  @override
  Widget build(BuildContext context) {
    String texto;
    IconData icone;
    Color cor;

    switch (fase) {
      case _FasePlantacao.plantioRecente:
        texto = 'Plantio registrado recentemente. O Safra+ acompanhará o ciclo estimado desta cultura.';
        icone = Icons.spa_outlined;
        cor = Colors.blue;
        break;

      case _FasePlantacao.desenvolvimento:
        final dias = plantacao.diasParaInicioColheita;

        if (dias != null && dias > 0) {
          texto =
              'A cultura está em desenvolvimento. Faltam aproximadamente $dias dias para o início da janela estimada de colheita.';
        } else {
          texto = 'A cultura está em desenvolvimento.';
        }

        icone = Icons.eco;
        cor = Colors.green;
        break;

      case _FasePlantacao.colheitaProxima:
        final dias = plantacao.diasParaInicioColheita;

        if (dias == 0) {
          texto = 'A janela estimada de colheita começa hoje.';
        } else if (dias == 1) {
          texto = 'A janela estimada de colheita começa amanhã.';
        } else {
          texto =
              'A janela estimada de colheita começa em aproximadamente $dias dias.';
        }

        icone = Icons.notifications_active;
        cor = Colors.orange;
        break;

      case _FasePlantacao.periodoColheita:
        texto = 'Esta plantação está dentro da janela estimada de colheita. Verifique as condições da cultura antes de confirmar a colheita.';
        icone = Icons.agriculture;
        cor = Colors.green;
        break;

      case _FasePlantacao.janelaUltrapassada:
        texto = 'A janela estimada de colheita já terminou. Verifique a situação da cultura e confirme a colheita se ela já tiver sido realizada.';
        icone = Icons.warning_amber_rounded;
        cor = Colors.red;
        break;

      case _FasePlantacao.finalizada:
        texto = 'A colheita desta plantação foi confirmada e o ciclo está finalizado.';
        icone = Icons.check_circle_outline;
        cor = Colors.grey;
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              texto,
              style: TextStyle(
                color: cor,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CONFIRMAR COLHEITA
// ============================================================

class _BotaoConfirmarColheita extends StatelessWidget {
  final Plantacao plantacao;

  const _BotaoConfirmarColheita({required this.plantacao});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
      ),
      onPressed: () {
        _confirmarColheita(context);
      },
      icon: const Icon(Icons.agriculture),
      label: const Text('Confirmar colheita'),
    );
  }

  Future<void> _confirmarColheita(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.agriculture,
            size: 38,
            color: Colors.orange.shade700,
          ),
          title: const Text('Confirmar colheita?'),
          content: Text(
            'Confirme somente se a colheita da plantação '
            '"${plantacao.nome}" já foi realizada.\n\n'
            'Depois da confirmação, a plantação será marcada como finalizada.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),

            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.check),
              label: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      return;
    }

    if (!context.mounted) {
      return;
    }

    final plantacaoFinalizada = Plantacao(
      id: plantacao.id,
      usuarioId: plantacao.usuarioId,
      culturaId: plantacao.culturaId,
      nome: plantacao.nome,
      area: plantacao.area,
      quantidade: plantacao.quantidade,
      plantio: plantacao.plantio,
      colheitaInicio: plantacao.colheitaInicio,
      colheitaFim: plantacao.colheitaFim,
      status: StatusPlantacao.finalizado,
      observacoes: plantacao.observacoes,
      nomeCultura: plantacao.nomeCultura,
    );

    await context.read<PlantacaoProvider>().salvar(plantacaoFinalizada);

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Colheita confirmada. Plantação finalizada!'),
      ),
    );

    /*
     * Voltamos para a lista para evitar que a
     * tela continue mostrando o objeto antigo
     * com status anterior.
     */
    Navigator.pop(context);
  }
}

// ============================================================
// CARD DE FINALIZAÇÃO
// ============================================================

class _CardPlantacaoFinalizada extends StatelessWidget {
  const _CardPlantacaoFinalizada();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Row(
        children: [
          CircleAvatar(child: Icon(Icons.check)),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Colheita finalizada',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 3),
                Text('Esta plantação não será mais contabilizada como ativa.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// INFORMAÇÕES
// ============================================================

class _CardInformacoes extends StatelessWidget {
  final Plantacao plantacao;

  const _CardInformacoes({required this.plantacao});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            _linha('Cultura', plantacao.nomeCultura ?? 'Não informada'),

            _linha(
              'Área',
              plantacao.area == null
                  ? 'Não informada'
                  : '${_numero(plantacao.area!)} hectares',
            ),

            _linha(
              'Quantidade',
              plantacao.quantidade?.toString() ?? 'Não informada',
            ),

            _linha('Data do plantio', Fmt.data(plantacao.plantio)),

            _linha(
              'Início da colheita',
              plantacao.colheitaInicio == null
                  ? 'Sem previsão'
                  : Fmt.data(plantacao.colheitaInicio!),
            ),

            _linha(
              'Fim da colheita',
              plantacao.colheitaFim == null
                  ? 'Sem previsão'
                  : Fmt.data(plantacao.colheitaFim!),
            ),

            _linha(
              'Dias desde o plantio',
              '${plantacao.diasDesdePlantio} dias',
            ),

            _linha(
              'Observações',
              plantacao.observacoes ?? 'Nenhuma observação.',
              ultima: true,
            ),
          ],
        ),
      ),
    );
  }

  String _numero(double valor) {
    if (valor == valor.roundToDouble()) {
      return valor.toInt().toString();
    }

    return valor.toStringAsFixed(2).replaceAll('.', ',');
  }

  Widget _linha(String titulo, String valor, {bool ultima = false}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 130,
                child: Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),

              Expanded(child: Text(valor)),
            ],
          ),
        ),

        if (!ultima) const Divider(height: 1),
      ],
    );
  }
}
