import 'package:flutter/material.dart';

import '../core/utils/enums.dart';
import '../models/notificacao.dart';
import '../models/plantacao.dart';
import '../models/tarefa.dart';
import '../repositories/notificacao_repository.dart';
import '../repositories/plantacao_repository.dart';
import '../repositories/tarefa_repository.dart';

class NotificacaoProvider extends ChangeNotifier {
  final NotificacaoRepository _notificacaoRepository = NotificacaoRepository();

  final PlantacaoRepository _plantacaoRepository = PlantacaoRepository();

  final TarefaRepository _tarefaRepository = TarefaRepository();

  List<Notificacao> _notificacoes = [];

  bool _carregando = false;

  List<Notificacao> get notificacoes {
    return _notificacoes;
  }

  bool get carregando {
    return _carregando;
  }

  int get quantidadeNaoLidas {
    return _notificacoes.where((notificacao) {
      return !notificacao.lida;
    }).length;
  }

  bool get possuiNaoLidas {
    return quantidadeNaoLidas > 0;
  }

  Future<void> carregar(int usuarioId) async {
    _carregando = true;
    notifyListeners();

    try {
      await gerarNotificacoesAutomaticas(usuarioId);

      _notificacoes = await _notificacaoRepository.listarPorUsuario(usuarioId);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> gerarNotificacoesAutomaticas(int usuarioId) async {
    final plantacoes = await _plantacaoRepository.listar(usuarioId);

    final tarefas = await _tarefaRepository.listar(usuarioId);

    await _verificarPlantacoes(usuarioId, plantacoes);

    await _verificarTarefas(usuarioId, tarefas);
  }

  // ==========================================================
  // PLANTAÇÕES
  // ==========================================================

  Future<void> _verificarPlantacoes(
    int usuarioId,
    List<Plantacao> plantacoes,
  ) async {
    for (final plantacao in plantacoes) {
      if (plantacao.id == null) {
        continue;
      }

      if (plantacao.status == StatusPlantacao.finalizado) {
        continue;
      }

      if (plantacao.passouDaJanelaColheita) {
        await _criarSeNaoExistir(
          Notificacao(
            usuarioId: usuarioId,
            titulo: 'Verifique a colheita',
            mensagem:
                'A janela estimada de colheita da plantação '
                '"${plantacao.nome}" já terminou. '
                'Verifique a situação da cultura.',
            tipo: 'colheita_atrasada',
            referenciaId: plantacao.id,
            chaveUnica: 'colheita_atrasada_${plantacao.id}',
          ),
        );

        continue;
      }

      if (plantacao.entrouNaJanelaColheita) {
        await _criarSeNaoExistir(
          Notificacao(
            usuarioId: usuarioId,
            titulo: 'Período de colheita',
            mensagem:
                'A plantação "${plantacao.nome}" entrou '
                'na janela estimada de colheita. '
                'Verifique as condições da cultura.',
            tipo: 'colheita_iniciada',
            referenciaId: plantacao.id,
            chaveUnica: 'colheita_iniciada_${plantacao.id}',
          ),
        );

        continue;
      }

      if (plantacao.colheitaProxima) {
        final dias = plantacao.diasParaInicioColheita;

        String mensagem;

        if (dias == 0) {
          mensagem =
              'A janela estimada de colheita da plantação '
              '"${plantacao.nome}" começa hoje.';
        } else if (dias == 1) {
          mensagem =
              'A janela estimada de colheita da plantação '
              '"${plantacao.nome}" começa amanhã.';
        } else {
          mensagem =
              'A janela estimada de colheita da plantação '
              '"${plantacao.nome}" começa em aproximadamente '
              '$dias dias.';
        }

        await _criarSeNaoExistir(
          Notificacao(
            usuarioId: usuarioId,
            titulo: 'Colheita se aproximando',
            mensagem: mensagem,
            tipo: 'colheita_proxima',
            referenciaId: plantacao.id,
            chaveUnica: 'colheita_proxima_${plantacao.id}',
          ),
        );
      }
    }
  }

  // ==========================================================
  // PRAZOS DAS TAREFAS
  // ==========================================================

  Future<void> _verificarTarefas(int usuarioId, List<Tarefa> tarefas) async {
    final hoje = _semHorario(DateTime.now());

    for (final tarefa in tarefas) {
      if (tarefa.id == null) {
        continue;
      }

      if (tarefa.status == StatusTarefa.concluida) {
        continue;
      }

      final prazo = _semHorario(tarefa.data);

      final dias = prazo.difference(hoje).inDays;

      /*
       * PRAZO VENCIDO
       */
      if (dias < 0 || tarefa.status == StatusTarefa.atrasada) {
        final atraso = dias.abs();

        String mensagem;

        if (atraso <= 1) {
          mensagem =
              'O prazo da tarefa "${tarefa.titulo}" venceu ontem e ela ainda não foi concluída.';
        } else {
          mensagem =
              'O prazo da tarefa "${tarefa.titulo}" venceu há $atraso dias e ela ainda não foi concluída.';
        }

        await _criarSeNaoExistir(
          Notificacao(
            usuarioId: usuarioId,
            titulo: 'Prazo vencido',
            mensagem: mensagem,
            tipo: 'tarefa_atrasada',
            referenciaId: tarefa.id,
            chaveUnica: 'tarefa_atrasada_${tarefa.id}',
          ),
        );

        continue;
      }

      /*
       * VENCE HOJE
       */
      if (dias == 0) {
        await _criarSeNaoExistir(
          Notificacao(
            usuarioId: usuarioId,
            titulo: 'Tarefa vence hoje',
            mensagem: 'A tarefa "${tarefa.titulo}" precisa ser concluída hoje.',
            tipo: 'tarefa_hoje',
            referenciaId: tarefa.id,
            chaveUnica: 'tarefa_hoje_${tarefa.id}',
          ),
        );

        continue;
      }

      /*
       * VENCE AMANHÃ
       *
       * Esse aviso antecipa um pouco a
       * organização do trabalho.
       */
      if (dias == 1) {
        await _criarSeNaoExistir(
          Notificacao(
            usuarioId: usuarioId,
            titulo: 'Tarefa vence amanhã',
            mensagem: 'A tarefa "${tarefa.titulo}" tem prazo para amanhã.',
            tipo: 'tarefa_amanha',
            referenciaId: tarefa.id,
            chaveUnica: 'tarefa_amanha_${tarefa.id}',
          ),
        );
      }
    }
  }

  // ==========================================================
  // CRIAR SEM DUPLICIDADE
  // ==========================================================

  Future<void> _criarSeNaoExistir(Notificacao notificacao) async {
    final chave = notificacao.chaveUnica;

    if (chave == null) {
      await _notificacaoRepository.inserir(notificacao);

      return;
    }

    final existe = await _notificacaoRepository.existePorChave(
      notificacao.usuarioId,
      chave,
    );

    if (existe) {
      return;
    }

    await _notificacaoRepository.inserir(notificacao);
  }

  // ==========================================================
  // LEITURA
  // ==========================================================

  Future<void> marcarComoLida(Notificacao notificacao) async {
    if (notificacao.id == null || notificacao.lida) {
      return;
    }

    await _notificacaoRepository.marcarComoLida(notificacao.id!);

    _notificacoes = _notificacoes.map((item) {
      if (item.id == notificacao.id) {
        return item.copyWith(lida: true, dataLeitura: DateTime.now());
      }

      return item;
    }).toList();

    notifyListeners();
  }

  Future<void> marcarTodasComoLidas(int usuarioId) async {
    await _notificacaoRepository.marcarTodasComoLidas(usuarioId);

    final agora = DateTime.now();

    _notificacoes = _notificacoes.map((notificacao) {
      return notificacao.copyWith(lida: true, dataLeitura: agora);
    }).toList();

    notifyListeners();
  }

  // ==========================================================
  // EXCLUSÃO
  // ==========================================================

  Future<void> excluir(Notificacao notificacao) async {
    if (notificacao.id == null) {
      return;
    }

    await _notificacaoRepository.excluir(notificacao.id!);

    _notificacoes.removeWhere((item) {
      return item.id == notificacao.id;
    });

    notifyListeners();
  }

  // ==========================================================
  // UTILIDADES
  // ==========================================================

  DateTime _semHorario(DateTime data) {
    return DateTime(data.year, data.month, data.day);
  }
}
