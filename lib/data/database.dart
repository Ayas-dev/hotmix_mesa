import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Banco SQLite local. Valores monetários em REAL (reais).
/// Datas em ISO-8601 (texto).
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get db async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final caminho = join(await getDatabasesPath(), 'hotmix.db');
    return openDatabase(
      caminho,
      version: 1,
      onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: _criar,
    );
  }

  Future<void> _criar(Database d, int versao) async {
    const tabelas = [
      '''CREATE TABLE usuarios(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        cargo TEXT NOT NULL,
        em_expediente INTEGER NOT NULL DEFAULT 0,
        entrada_hoje TEXT)''',
      '''CREATE TABLE produtos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        categoria TEXT NOT NULL,
        preco REAL NOT NULL,
        emoji TEXT,
        ativo INTEGER NOT NULL DEFAULT 1)''',
      '''CREATE TABLE estoque(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        quantidade REAL NOT NULL,
        minimo REAL NOT NULL,
        unidade TEXT NOT NULL)''',
      '''CREATE TABLE movimentos_estoque(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        estoque_id INTEGER NOT NULL REFERENCES estoque(id),
        tipo TEXT NOT NULL CHECK(tipo IN ('entrada','saida')),
        quantidade REAL NOT NULL,
        criado_em TEXT NOT NULL)''',
      '''CREATE TABLE mesas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero INTEGER NOT NULL UNIQUE,
        status TEXT NOT NULL DEFAULT 'livre'
          CHECK(status IN ('livre','ocupada','reserva')))''',
      '''CREATE TABLE caixas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        operador_id INTEGER NOT NULL REFERENCES usuarios(id),
        fundo REAL NOT NULL DEFAULT 0,
        aberto_em TEXT NOT NULL,
        fechado_em TEXT,
        esperado REAL,
        contado REAL,
        justificativa TEXT)''',
      '''CREATE TABLE comandas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mesa_id INTEGER REFERENCES mesas(id),
        garcom_id INTEGER REFERENCES usuarios(id),
        pessoas INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL DEFAULT 'aberta',
        aberta_em TEXT NOT NULL)''',
      '''CREATE TABLE itens_comanda(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        comanda_id INTEGER NOT NULL REFERENCES comandas(id) ON DELETE CASCADE,
        produto_id INTEGER NOT NULL REFERENCES produtos(id),
        quantidade INTEGER NOT NULL,
        preco_unit REAL NOT NULL)''',
      '''CREATE TABLE vendas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        comanda_id INTEGER REFERENCES comandas(id),
        caixa_id INTEGER REFERENCES caixas(id),
        total REAL NOT NULL,
        forma_pagamento TEXT NOT NULL
          CHECK(forma_pagamento IN ('dinheiro','pix','debito','credito')),
        criado_em TEXT NOT NULL)''',
      '''CREATE TABLE movimentos_caixa(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        caixa_id INTEGER NOT NULL REFERENCES caixas(id),
        tipo TEXT NOT NULL CHECK(tipo IN ('entrada','saida','sangria')),
        valor REAL NOT NULL,
        descricao TEXT,
        criado_em TEXT NOT NULL)''',
    ];
    for (final sql in tabelas) {
      await d.execute(sql);
    }
    await _semear(d);
  }

  /// Dados iniciais baseados no protótipo.
  Future<void> _semear(Database d) async {
    final b = d.batch();
    for (final u in [
      ['Marina Lima', 'Gerente', 1, '07:00'],
      ['Ana Souza', 'Caixa', 1, '08:00'],
      ['João Santos', 'Estoquista', 1, '08:00'],
      ['Pedro Alves', 'Caixa', 0, null],
      ['Carla Dias', 'Garçonete', 1, '11:00'],
      ['Roberto Lima', 'Garçom', 1, '10:00'],
      ['Amanda Souza', 'Garçonete', 1, '10:00'],
    ]) {
      b.insert('usuarios', {
        'nome': u[0],
        'cargo': u[1],
        'em_expediente': u[2],
        'entrada_hoje': u[3],
      });
    }
    for (final p in [
      ['Hambúrguer', 'Lanches', 28.0, '🍔'],
      ['Pizza', 'Pratos', 48.0, '🍕'],
      ['Refrigerante', 'Bebidas', 6.0, '🥤'],
      ['Prato executivo', 'Pratos', 25.0, '🍽️'],
      ['Filé à Parmegiana', 'Pratos', 59.0, '🥩'],
      ['Suco Natural 500ml', 'Bebidas', 12.0, '🧃'],
      ['Cerveja Artesanal', 'Bebidas', 19.0, '🍺'],
      ['X-Burguer', 'Lanches', 22.0, '🍔'],
      ['Batata Frita', 'Lanches', 15.0, '🍟'],
      ['Água Mineral', 'Bebidas', 5.0, '💧'],
    ]) {
      b.insert('produtos', {
        'nome': p[0],
        'categoria': p[1],
        'preco': p[2],
        'emoji': p[3],
      });
    }
    for (final e in [
      ['Arroz', 4.0, 5.0, 'kg'],
      ['Queijo', 2.0, 3.0, 'kg'],
      ['Farinha', 18.0, 5.0, 'kg'],
      ['Refrigerante', 48.0, 12.0, 'un'],
      ['Carne bovina', 8.0, 10.0, 'kg'],
      ['Tomate', 3.0, 5.0, 'kg'],
    ]) {
      b.insert('estoque', {
        'nome': e[0],
        'quantidade': e[1],
        'minimo': e[2],
        'unidade': e[3],
      });
    }
    const status = {2: 'ocupada', 5: 'ocupada', 7: 'ocupada', 4: 'reserva'};
    for (var n = 1; n <= 9; n++) {
      b.insert('mesas', {'numero': n, 'status': status[n] ?? 'livre'});
    }
    await b.commit(noResult: true);
  }
}
