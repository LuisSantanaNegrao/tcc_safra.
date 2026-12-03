import 'package:flutter/material.dart';

class HelpStepData {
  /// Id registrado com `HelpTarget`. Se nulo (ou não visível), o passo
  /// aparece como cartão centralizado.
  final String? alvo;

  /// Tela onde o alvo está ('plantacoes', 'tarefas', 'financas',
  /// 'nova_financa', 'safras'). Se informada, a ajuda navega até ela.
  final String? tela;
  final String titulo;
  final String texto;

  const HelpStepData({
    this.alvo,
    this.tela,
    required this.titulo,
    required this.texto,
  });
}

class HelpTopic {
  final String id;
  final String titulo;
  final String descricao;
  final IconData icone;
  final List<HelpStepData> passos;

  const HelpTopic({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.passos,
  });
}

/// Todo o conteúdo fica no aplicativo (100% offline).
class HelpTopics {
  static const inicial = HelpTopic(
    id: 'inicial',
    titulo: 'Tour do aplicativo',
    descricao: 'Visão geral de tudo que o Safra+ oferece.',
    icone: Icons.route_outlined,
    passos: [
      HelpStepData(
        titulo: 'Bem-vindo ao Safra+',
        texto:
            'Aqui você organiza plantações, tarefas e finanças em um só lugar. '
            'Tudo funciona sem internet.',
      ),
      HelpStepData(
        titulo: 'Como o app é organizado',
        texto:
            'Use o menu para ir entre as áreas principais. '
            'Em cada tela, o botão ? explica o que fazer ali.',
      ),
      HelpStepData(
        tela: 'plantacoes',
        alvo: 'plantacoes.nova',
        titulo: 'Cadastrar plantações',
        texto:
            'Na área de Plantações, toque em Nova, escolha a cultura e informe '
            'a data de plantio. O app calcula a previsão de colheita.',
      ),
      HelpStepData(
        tela: 'tarefas',
        alvo: 'tarefas.nova',
        titulo: 'Registrar tarefas',
        texto:
            'Na área de Tarefas, crie lembretes como adubar ou irrigar, '
            'com data e prioridade. Marque como feita ao concluir.',
      ),
      HelpStepData(
        titulo: 'Acompanhar a produção',
        texto:
            'Veja cada plantação, seu status e a janela de colheita. '
            'Assim você sabe o que está perto de colher.',
      ),
      HelpStepData(
        tela: 'financas',
        alvo: 'financas.novo',
        titulo: 'Finanças',
        texto:
            'Registre receitas e despesas. Use "Previsto" para o que ainda vai '
            'acontecer e "Realizado" para o que já aconteceu. '
            'Os dois valores nunca se misturam.',
      ),
      HelpStepData(
        tela: 'safras',
        alvo: 'safras.nova',
        titulo: 'Safras',
        texto:
            'Crie safras para agrupar os lançamentos de um ciclo de produção '
            'e comparar os resultados entre elas.',
      ),
      HelpStepData(
        tela: 'perfil',
        alvo: 'perfil.relatorio',
        titulo: 'Relatório e currículo',
        texto:
            'No Perfil, gere o Relatório financeiro (PDF ou Excel) de um '
            'período, com lucro ou prejuízo, e o Currículo agrícola para '
            'apresentar a compradores e parceiros.',
      ),
      HelpStepData(
        titulo: 'Ajuda sempre à mão',
        texto:
            'Toque no ? para explicar a tela atual, refazer este tour ou abrir '
            'a Central de ajuda.',
      ),
    ],
  );

  static const plantacoes = HelpTopic(
    id: 'plantacoes',
    titulo: 'Plantações',
    descricao: 'Cadastro e consulta das suas plantações.',
    icone: Icons.eco_outlined,
    passos: [
      HelpStepData(
        titulo: 'Para que serve esta tela',
        texto:
            'Aqui ficam todas as suas plantações, com cultura, status e '
            'previsão de colheita.',
      ),
      HelpStepData(
        alvo: 'plantacoes.nova',
        titulo: 'Nova plantação',
        texto:
            'Toque aqui para cadastrar. Informe nome, cultura e data de '
            'plantio. Área e quantidade são opcionais.',
      ),
      HelpStepData(
        alvo: 'plantacoes.lista',
        titulo: 'Consultar e editar',
        texto:
            'Toque em uma plantação para ver os detalhes. '
            'No menu do cartão você pode editar ou excluir.',
      ),
    ],
  );

  static const tarefas = HelpTopic(
    id: 'tarefas',
    titulo: 'Tarefas',
    descricao: 'Lembretes e atividades do campo.',
    icone: Icons.task_alt_outlined,
    passos: [
      HelpStepData(
        titulo: 'Para que serve esta tela',
        texto:
            'Organize o que precisa ser feito, como adubar, irrigar ou '
            'colher, e acompanhe os prazos.',
      ),
      HelpStepData(
        alvo: 'tarefas.nova',
        titulo: 'Nova tarefa',
        texto:
            'Toque aqui, escreva o título, escolha a data e a prioridade. '
            'Você pode ligar a tarefa a uma plantação.',
      ),
      HelpStepData(
        alvo: 'tarefas.lista',
        titulo: 'Concluir tarefas',
        texto:
            'Marque a tarefa como feita quando terminar. '
            'As atrasadas aparecem em destaque.',
      ),
    ],
  );

  static const financas = HelpTopic(
    id: 'financas',
    titulo: 'Finanças',
    descricao: 'Receitas, despesas e lucro da produção.',
    icone: Icons.payments_outlined,
    passos: [
      HelpStepData(
        alvo: 'financas.novo',
        titulo: 'Novo lançamento',
        texto:
            'Registre uma receita ou despesa. Você pode marcar como '
            'Previsto (ainda vai acontecer) ou Realizado.',
      ),
      HelpStepData(
        alvo: 'financas.filtros',
        titulo: 'Filtros',
        texto:
            'Filtre por período, status, plantação e safra. '
            'Os valores abaixo se ajustam ao filtro.',
      ),
      HelpStepData(
        alvo: 'financas.resumo',
        titulo: 'Resumo',
        texto:
            'O saldo realizado é receitas recebidas menos despesas pagas. '
            'O previsto aparece separado, em outro quadro.',
      ),
      HelpStepData(
        alvo: 'financas.grafico',
        titulo: 'Gráfico',
        texto: 'Compara receitas e despesas realizadas mês a mês.',
      ),
      HelpStepData(
        alvo: 'financas.relatorio',
        titulo: 'Relatório financeiro',
        texto:
            'Gera um PDF ou Excel detalhado do período escolhido, com '
            'resumo de lucro, plantação mais lucrativa e maiores despesas.',
      ),

      HelpStepData(
        alvo: 'financas.lista',
        titulo: 'Movimentações',
        texto:
            'Veja o histórico. Em lançamentos previstos, use o menu '
            '"Marcar como realizado" quando o valor entrar ou sair de fato.',
      ),
    ],
  );

  static const novaFinanca = HelpTopic(
    id: 'nova_financa',
    titulo: 'Novo lançamento',
    descricao: 'Como registrar uma receita ou despesa.',
    icone: Icons.add_card_outlined,
    passos: [
      HelpStepData(
        alvo: 'nova.tipo',
        titulo: 'Receita ou despesa',
        texto: 'Escolha se o dinheiro entrou (receita) ou saiu (despesa).',
      ),
      HelpStepData(
        alvo: 'nova.status',
        titulo: 'Previsto ou realizado',
        texto:
            'Realizado: já aconteceu. Previsto: ainda vai acontecer. '
            'Lançamentos realizados não aceitam data futura.',
      ),
      HelpStepData(
        titulo: 'Categoria, plantação e safra',
        texto:
            'A categoria é obrigatória. Plantação e safra são opcionais e '
            'servem para comparar resultados depois.',
      ),
      HelpStepData(
        titulo: 'Valor e data',
        texto:
            'Digite o valor em reais, como 150,00. Use Hoje, Ontem ou '
            'Escolher para a data.',
      ),
    ],
  );

  static const safras = HelpTopic(
    id: 'safras',
    titulo: 'Safras',
    descricao: 'Agrupe lançamentos por ciclo de produção.',
    icone: Icons.event_note_outlined,
    passos: [
      HelpStepData(
        alvo: 'safras.nova',
        titulo: 'Nova safra',
        texto:
            'Dê um nome, como "Safra 2026/2027". Início e fim são '
            'opcionais.',
      ),
      HelpStepData(
        titulo: 'Editar ou excluir',
        texto:
            'Toque na safra para editar. Ao excluir, os lançamentos '
            'continuam salvos, só ficam sem safra.',
      ),
    ],
  );

  static const perfil = HelpTopic(
    id: 'perfil',
    titulo: 'Perfil',
    descricao: 'Conta, preferências e ajuda do aplicativo.',
    icone: Icons.person_outline_rounded,
    passos: [
      HelpStepData(
        titulo: 'Para que serve esta tela',
        texto:
            'Edite seus dados, veja insumos, gere o currículo agrícola, '
            'mude a aparência e proteja as finanças.',
      ),
      HelpStepData(
        alvo: 'perfil.relatorio',
        titulo: 'Relatório financeiro',
        texto:
            'Gere um PDF ou Excel com todas as receitas e despesas de um '
            'período e veja se houve lucro.',
      ),
      HelpStepData(
        alvo: 'perfil.tour',
        titulo: 'Refazer o tour',
        texto:
            'Toque aqui para ver o guia completo do aplicativo de novo, '
            'quantas vezes quiser.',
      ),
      HelpStepData(
        alvo: 'perfil.ajuda',
        titulo: 'Central de ajuda',
        texto: 'Consulte a explicação de cada tela a qualquer momento.',
      ),
    ],
  );

  static const relatorio = HelpTopic(
    id: 'relatorio',
    titulo: 'Relatório financeiro',
    descricao: 'PDF ou Excel com receitas, despesas e lucro.',
    icone: Icons.assessment_outlined,
    passos: [
      HelpStepData(
        alvo: 'relatorio.periodo',
        titulo: 'Período',
        texto:
            'Escolha um atalho (mês atual, mês passado, trimestre, ano) '
            'ou defina datas personalizadas.',
      ),
      HelpStepData(
        alvo: 'relatorio.filtros',
        titulo: 'Filtros opcionais',
        texto:
            'Restrinja o relatório a uma plantação ou safra. '
            'Sem filtro, entram todos os lançamentos do período.',
      ),
      HelpStepData(
        alvo: 'relatorio.gerar',
        titulo: 'Gerar e compartilhar',
        texto:
            'Escolha PDF ou Excel. O lucro ou prejuízo usa só valores '
            'realizados; o previsto aparece em bloco separado. '
            'Depois, compartilhe por WhatsApp ou e-mail.',
      ),
    ],
  );

  static const telas = [
    plantacoes,
    tarefas,
    financas,
    novaFinanca,
    safras,
    relatorio,
    perfil,
  ];
}
