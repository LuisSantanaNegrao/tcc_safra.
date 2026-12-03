import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instancia = DatabaseHelper._();

  Database? _db;

  static const int _versaoBanco = 8;
  static const String _nomeBanco = 'safra_plus.db';

  static const String _fonteCulturas = 'Sisteminha Embrapa - Tabela de plantio';

  Future<Database> get banco async {
    if (_db != null) {
      return _db!;
    }

    _db = await _abrirBanco();

    return _db!;
  }

  // ============================================================
  // ABERTURA DO BANCO
  // ============================================================

  Future<Database> _abrirBanco() async {
    final caminho = join(await getDatabasesPath(), _nomeBanco);

    return openDatabase(
      caminho,
      version: _versaoBanco,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _criarBanco,
      onUpgrade: _atualizarBanco,
      onOpen: (db) async {
        await _removerCulturaAlfaceInvalida(db);
      },
    );
  }

  // ============================================================
  // CRIAÇÃO DO BANCO
  // ============================================================

  Future<void> _criarBanco(Database db, int versao) async {
    await _criarTabelaUsuarios(db);

    await _criarTabelaCulturas(db);

    await _criarTabelaPlantacoes(db);

    await _criarTabelaTarefas(db);

    await _criarTabelaFinancas(db);

    await _migrarVersao7(db);

    await _migrarVersao8(db);

    await _criarTabelaNotificacoes(db);

    await _criarIndices(db);

    await _inserirCatalogoCulturas(db);
  }

  // ============================================================
  // USUÁRIOS
  // ============================================================

  Future<void> _criarTabelaUsuarios(Database db) async {
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        senha TEXT NOT NULL,
        telefone TEXT,
        cidade TEXT,
        estado TEXT,
        data_criacao TEXT NOT NULL
      )
    ''');
  }

  // ============================================================
  // CULTURAS
  // ============================================================

  Future<void> _criarTabelaCulturas(Database db) async {
    await db.execute('''
      CREATE TABLE culturas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL UNIQUE,
        ciclo_minimo_dias INTEGER NOT NULL,
        ciclo_maximo_dias INTEGER NOT NULL,
        fonte TEXT
      )
    ''');
  }

  // ============================================================
  // PLANTAÇÕES
  // ============================================================

  Future<void> _criarTabelaPlantacoes(Database db) async {
    await db.execute('''
      CREATE TABLE plantacoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        usuario_id INTEGER NOT NULL,

        cultura_id INTEGER NOT NULL,

        nome_plantacao TEXT NOT NULL,

        area_plantada REAL,

        quantidade_plantada INTEGER,

        data_plantio TEXT NOT NULL,

        previsao_colheita_inicio TEXT,

        previsao_colheita_fim TEXT,

        status TEXT NOT NULL DEFAULT 'Plantado',

        observacoes TEXT,

        data_criacao TEXT NOT NULL,

        FOREIGN KEY (usuario_id)
          REFERENCES usuarios(id)
          ON DELETE CASCADE,

        FOREIGN KEY (cultura_id)
          REFERENCES culturas(id)
      )
    ''');
  }

  // ============================================================
  // TAREFAS
  // ============================================================

  Future<void> _criarTabelaTarefas(Database db) async {
    await db.execute('''
      CREATE TABLE tarefas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        usuario_id INTEGER NOT NULL,

        plantacao_id INTEGER,

        titulo TEXT NOT NULL,

        descricao TEXT,

        data_tarefa TEXT NOT NULL,

        status TEXT NOT NULL DEFAULT 'Pendente',

        prioridade TEXT NOT NULL DEFAULT 'Media',

        data_criacao TEXT NOT NULL,

        FOREIGN KEY (usuario_id)
          REFERENCES usuarios(id)
          ON DELETE CASCADE,

        FOREIGN KEY (plantacao_id)
          REFERENCES plantacoes(id)
          ON DELETE SET NULL
      )
    ''');
  }

  // ============================================================
  // FINANÇAS
  // ============================================================

  Future<void> _criarTabelaFinancas(Database db) async {
    await db.execute('''
      CREATE TABLE financas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        usuario_id INTEGER NOT NULL,

        plantacao_id INTEGER,

        tipo TEXT NOT NULL,

        categoria TEXT NOT NULL DEFAULT 'Outros',

        descricao TEXT NOT NULL,

        valor REAL NOT NULL,

        data_lancamento TEXT NOT NULL,

        data_criacao TEXT NOT NULL,

        FOREIGN KEY (usuario_id)
          REFERENCES usuarios(id)
          ON DELETE CASCADE,

        FOREIGN KEY (plantacao_id)
          REFERENCES plantacoes(id)
          ON DELETE SET NULL
      )
    ''');
  }

  // ============================================================
  // NOTIFICAÇÕES
  // ============================================================

  Future<void> _criarTabelaNotificacoes(Database db) async {
    await db.execute('''
      CREATE TABLE notificacoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        usuario_id INTEGER NOT NULL,

        titulo TEXT NOT NULL,

        mensagem TEXT NOT NULL,

        tipo TEXT NOT NULL,

        referencia_id INTEGER,

        chave_unica TEXT,

        lida INTEGER NOT NULL DEFAULT 0,

        data_criacao TEXT NOT NULL,

        data_leitura TEXT,

        FOREIGN KEY (usuario_id)
          REFERENCES usuarios(id)
          ON DELETE CASCADE
      )
    ''');
  }

  // ============================================================
  // MIGRAÇÕES
  // ============================================================

  Future<void> _atualizarBanco(
    Database db,
    int versaoAntiga,
    int versaoNova,
  ) async {
    if (versaoAntiga < 2) {
      await _migrarVersao2(db);
    }

    if (versaoAntiga < 3) {
      await _migrarVersao3(db);
    }

    if (versaoAntiga < 4) {
      await _migrarVersao4(db);
    }

    if (versaoAntiga < 5) {
      await _migrarVersao5(db);
    }

    if (versaoAntiga < 6) {
      await _migrarVersao6(db);
    }

    if (versaoAntiga < 7) {
      await _migrarVersao7(db);
    }

    if (versaoAntiga < 8) {
      await _migrarVersao8(db);
    }

    await _criarIndices(db);
  }

  // ============================================================
  // VERSÃO 2
  // ============================================================

  Future<void> _migrarVersao2(Database db) async {
    final colunas = await _obterNomesColunas(db, 'culturas');

    if (!colunas.contains('ciclo_minimo_dias')) {
      await db.execute(
        'ALTER TABLE culturas '
        'ADD COLUMN ciclo_minimo_dias INTEGER',
      );
    }

    if (!colunas.contains('ciclo_maximo_dias')) {
      await db.execute(
        'ALTER TABLE culturas '
        'ADD COLUMN ciclo_maximo_dias INTEGER',
      );
    }

    if (!colunas.contains('fonte')) {
      await db.execute(
        'ALTER TABLE culturas '
        'ADD COLUMN fonte TEXT',
      );
    }
  }

  // ============================================================
  // VERSÃO 3
  // ============================================================

  Future<void> _migrarVersao3(Database db) async {
    await _atualizarCatalogoCulturas(db);
  }

  // ============================================================
  // VERSÃO 4
  // ============================================================

  Future<void> _migrarVersao4(Database db) async {
    final colunas = await _obterNomesColunas(db, 'plantacoes');

    if (!colunas.contains('previsao_colheita_inicio')) {
      await db.execute(
        'ALTER TABLE plantacoes '
        'ADD COLUMN previsao_colheita_inicio TEXT',
      );
    }

    if (!colunas.contains('previsao_colheita_fim')) {
      await db.execute(
        'ALTER TABLE plantacoes '
        'ADD COLUMN previsao_colheita_fim TEXT',
      );
    }

    await _recalcularJanelasColheita(db);
  }

  // ============================================================
  // VERSÃO 5
  // ============================================================

  Future<void> _migrarVersao5(Database db) async {
    final colunas = await _obterNomesColunas(db, 'notificacoes');

    if (!colunas.contains('referencia_id')) {
      await db.execute(
        'ALTER TABLE notificacoes '
        'ADD COLUMN referencia_id INTEGER',
      );
    }

    if (!colunas.contains('chave_unica')) {
      await db.execute(
        'ALTER TABLE notificacoes '
        'ADD COLUMN chave_unica TEXT',
      );
    }

    if (!colunas.contains('data_leitura')) {
      await db.execute(
        'ALTER TABLE notificacoes '
        'ADD COLUMN data_leitura TEXT',
      );
    }
  }

  // ============================================================
  // VERSÃO 6
  // FINANÇAS POR CATEGORIA E PLANTAÇÃO
  // ============================================================

  Future<void> _migrarVersao6(Database db) async {
    final colunas = await _obterNomesColunas(db, 'financas');

    if (!colunas.contains('plantacao_id')) {
      await db.execute(
        'ALTER TABLE financas '
        'ADD COLUMN plantacao_id INTEGER '
        'REFERENCES plantacoes(id) '
        'ON DELETE SET NULL',
      );
    }

    if (!colunas.contains('categoria')) {
      await db.execute(
        "ALTER TABLE financas "
        "ADD COLUMN categoria TEXT "
        "NOT NULL DEFAULT 'Outros'",
      );
    }
  }

  // ============================================================
  // VERSÃO 7
  // SAFRAS + PREVISTO/REALIZADO NAS FINANÇAS
  // ============================================================

  Future<void> _migrarVersao7(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS safras (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id INTEGER NOT NULL,
        nome TEXT NOT NULL,
        data_inicio TEXT,
        data_fim TEXT,
        data_criacao TEXT NOT NULL,
        FOREIGN KEY (usuario_id)
          REFERENCES usuarios(id)
          ON DELETE CASCADE
      )
    ''');

    final colunas = await _obterNomesColunas(db, 'financas');

    if (!colunas.contains('safra_id')) {
      await db.execute(
        'ALTER TABLE financas '
        'ADD COLUMN safra_id INTEGER '
        'REFERENCES safras(id) ON DELETE SET NULL',
      );
    }

    if (!colunas.contains('status')) {
      await db.execute(
        "ALTER TABLE financas "
        "ADD COLUMN status TEXT NOT NULL DEFAULT 'realizado'",
      );
    }

    if (!colunas.contains('data_realizada')) {
      await db.execute('ALTER TABLE financas ADD COLUMN data_realizada TEXT');
    }

    // Lançamentos antigos são realizados na própria data de lançamento.
    await db.execute('''
      UPDATE financas
      SET data_realizada = data_lancamento
      WHERE data_realizada IS NULL AND status = 'realizado'
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_financa_status ON financas(status)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_financa_safra ON financas(safra_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_safra_usuario ON safras(usuario_id)',
    );
  }

  // ============================================================
  // VERSÃO 8
  // INSUMOS (fertilizantes, defensivos, sementes etc.)
  // ============================================================

  Future<void> _migrarVersao8(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS insumos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        usuario_id INTEGER NOT NULL,

        plantacao_id INTEGER,

        safra_id INTEGER,

        tipo TEXT NOT NULL,

        produto TEXT NOT NULL,

        quantidade REAL,

        unidade TEXT,

        data_aplicacao TEXT NOT NULL,

        observacoes TEXT,

        data_criacao TEXT NOT NULL,

        FOREIGN KEY (usuario_id)
          REFERENCES usuarios(id)
          ON DELETE CASCADE,

        FOREIGN KEY (plantacao_id)
          REFERENCES plantacoes(id)
          ON DELETE SET NULL,

        FOREIGN KEY (safra_id)
          REFERENCES safras(id)
          ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_insumo_usuario ON insumos(usuario_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_insumo_plantacao ON insumos(plantacao_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_insumo_safra ON insumos(safra_id)',
    );
  }

  // ============================================================
  // REMOÇÃO DO REGISTRO ANTIGO "ALFACE"
  // ============================================================

  Future<void> _removerCulturaAlfaceInvalida(Database db) async {
    await db.delete(
      'culturas',
      where: '''
        LOWER(TRIM(nome)) = ?
        AND COALESCE(ciclo_minimo_dias, 0) = 0
        AND COALESCE(ciclo_maximo_dias, 0) = 0
      ''',
      whereArgs: ['alface'],
    );
  }

  // ============================================================
  // ÍNDICES
  // ============================================================

  Future<void> _criarIndices(Database db) async {
    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_usuario_email
      ON usuarios(email)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_plantacao_usuario
      ON plantacoes(usuario_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_plantacao_status
      ON plantacoes(status)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_tarefa_usuario
      ON tarefas(usuario_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_tarefa_prazo
      ON tarefas(data_tarefa)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_tarefa_status
      ON tarefas(status)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_financa_usuario
      ON financas(usuario_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_financa_plantacao
      ON financas(plantacao_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_financa_categoria
      ON financas(categoria)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_financa_data
      ON financas(data_lancamento)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_notificacao_usuario
      ON notificacoes(usuario_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS
      idx_notificacao_lida
      ON notificacoes(lida)
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX IF NOT EXISTS
      idx_notificacao_chave
      ON notificacoes(
        usuario_id,
        chave_unica
      )
    ''');
  }

  // ============================================================
  // UTILIDADES DE MIGRAÇÃO
  // ============================================================

  Future<Set<String>> _obterNomesColunas(Database db, String tabela) async {
    final resultado = await db.rawQuery('PRAGMA table_info($tabela)');

    return resultado.map((coluna) => coluna['name'] as String).toSet();
  }

  // ============================================================
  // ATUALIZAÇÃO DO CATÁLOGO
  // ============================================================

  Future<void> _atualizarCatalogoCulturas(Database db) async {
    for (final cultura in _catalogoCulturas()) {
      final nome = cultura['nome'] as String;

      final minimo = cultura['minimo'] as int;

      final maximo = cultura['maximo'] as int;

      final atualizados = await db.update(
        'culturas',
        {
          'ciclo_minimo_dias': minimo,
          'ciclo_maximo_dias': maximo,
          'fonte': _fonteCulturas,
        },
        where: 'LOWER(nome) = ?',
        whereArgs: [nome.toLowerCase()],
      );

      if (atualizados == 0) {
        await db.insert('culturas', {
          'nome': nome,
          'ciclo_minimo_dias': minimo,
          'ciclo_maximo_dias': maximo,
          'fonte': _fonteCulturas,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
  }

  // ============================================================
  // RECÁLCULO DAS JANELAS
  // ============================================================

  Future<void> _recalcularJanelasColheita(Database db) async {
    final plantacoes = await db.rawQuery('''
      SELECT
        p.id,
        p.data_plantio,
        c.ciclo_minimo_dias,
        c.ciclo_maximo_dias
      FROM plantacoes p
      INNER JOIN culturas c
        ON c.id = p.cultura_id
    ''');

    for (final registro in plantacoes) {
      final id = (registro['id'] as num).toInt();

      final dataPlantio = registro['data_plantio'] as String?;

      final minimo = (registro['ciclo_minimo_dias'] as num?)?.toInt();

      final maximo = (registro['ciclo_maximo_dias'] as num?)?.toInt();

      if (dataPlantio == null ||
          minimo == null ||
          maximo == null ||
          minimo <= 0 ||
          maximo < minimo) {
        continue;
      }

      final plantio = DateTime.parse(dataPlantio);

      final inicio = plantio.add(Duration(days: minimo));

      final fim = plantio.add(Duration(days: maximo));

      await db.update(
        'plantacoes',
        {
          'previsao_colheita_inicio': _formatarDataBanco(inicio),
          'previsao_colheita_fim': _formatarDataBanco(fim),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  // ============================================================
  // INSERÇÃO DO CATÁLOGO
  // ============================================================

  Future<void> _inserirCatalogoCulturas(Database db) async {
    final batch = db.batch();

    for (final cultura in _catalogoCulturas()) {
      batch.insert('culturas', {
        'nome': cultura['nome'],
        'ciclo_minimo_dias': cultura['minimo'],
        'ciclo_maximo_dias': cultura['maximo'],
        'fonte': _fonteCulturas,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    await batch.commit(noResult: true);
  }

  // ============================================================
  // CATÁLOGO OFICIAL DO SAFRA+
  // ============================================================

  List<Map<String, Object>> _catalogoCulturas() {
    return [
      {'nome': 'Abóbora', 'minimo': 90, 'maximo': 120},
      {'nome': 'Abobrinha', 'minimo': 45, 'maximo': 60},
      {'nome': 'Acelga', 'minimo': 60, 'maximo': 70},
      {'nome': 'Agrião', 'minimo': 60, 'maximo': 70},
      {'nome': 'Alface de inverno', 'minimo': 60, 'maximo': 80},
      {'nome': 'Alface de verão', 'minimo': 50, 'maximo': 70},
      {'nome': 'Alho', 'minimo': 150, 'maximo': 180},
      {'nome': 'Almeirão', 'minimo': 60, 'maximo': 70},
      {'nome': 'Batata', 'minimo': 90, 'maximo': 120},
      {'nome': 'Batata-doce', 'minimo': 120, 'maximo': 150},
      {'nome': 'Berinjela', 'minimo': 100, 'maximo': 120},
      {'nome': 'Beterraba', 'minimo': 60, 'maximo': 70},
      {'nome': 'Brócolis de inverno', 'minimo': 90, 'maximo': 100},
      {'nome': 'Brócolis de verão', 'minimo': 80, 'maximo': 100},
      {'nome': 'Cebola', 'minimo': 120, 'maximo': 180},
      {'nome': 'Cebolinha', 'minimo': 80, 'maximo': 100},
      {'nome': 'Cenoura de inverno', 'minimo': 90, 'maximo': 110},
      {'nome': 'Cenoura de verão', 'minimo': 85, 'maximo': 100},
      {'nome': 'Chicória', 'minimo': 60, 'maximo': 70},
      {'nome': 'Chuchu', 'minimo': 100, 'maximo': 120},
      {'nome': 'Coentro', 'minimo': 50, 'maximo': 60},
      {'nome': 'Couve', 'minimo': 80, 'maximo': 90},
      {'nome': 'Couve-flor de inverno', 'minimo': 100, 'maximo': 110},
      {'nome': 'Couve-flor de verão', 'minimo': 90, 'maximo': 100},
    ];
  }

  // ============================================================
  // UTILIDADES
  // ============================================================

  static String _formatarDataBanco(DateTime data) {
    return data.toIso8601String().split('T').first;
  }

  Future<void> fecharBanco() async {
    if (_db == null) {
      return;
    }

    await _db!.close();

    _db = null;
  }
}
