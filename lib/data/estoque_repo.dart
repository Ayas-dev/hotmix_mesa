import 'database.dart';

/// 4.0 -> "4", 2.5 -> "2,50"
String fmtQtd(double q) =>
    q % 1 == 0 ? q.toInt().toString() : q.toStringAsFixed(2).replaceAll('.', ',');

class ItemEstoque {
  final int id;
  final String nome;
  final double quantidade;
  final double minimo;
  final String unidade;

  ItemEstoque({
    required this.id,
    required this.nome,
    required this.quantidade,
    required this.minimo,
    required this.unidade,
  });

  bool get baixo => quantidade < minimo;

  factory ItemEstoque.fromMap(Map<String, Object?> m) => ItemEstoque(
        id: m['id'] as int,
        nome: m['nome'] as String,
        quantidade: (m['quantidade'] as num).toDouble(),
        minimo: (m['minimo'] as num).toDouble(),
        unidade: m['unidade'] as String,
      );
}

class MovimentoEstoque {
  final int id;
  final String nomeItem;
  final String tipo; // entrada | saida
  final double quantidade;
  final String unidade;
  final DateTime criadoEm;

  MovimentoEstoque({
    required this.id,
    required this.nomeItem,
    required this.tipo,
    required this.quantidade,
    required this.unidade,
    required this.criadoEm,
  });
}

class EstoqueRepo {
  Future<List<ItemEstoque>> listar({
    String busca = '',
    bool apenasBaixo = false,
  }) async {
    final d = await AppDatabase.instance.db;
    final where = <String>[];
    final args = <Object>[];
    if (busca.trim().isNotEmpty) {
      where.add('nome LIKE ?');
      args.add('%${busca.trim()}%');
    }
    if (apenasBaixo) where.add('quantidade < minimo');
    final rows = await d.query(
      'estoque',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'nome COLLATE NOCASE',
    );
    return rows.map(ItemEstoque.fromMap).toList();
  }

  /// Entrada soma, saída subtrai. Tudo numa transação (ou grava tudo, ou nada).
  Future<void> registrarMovimento({
    required int estoqueId,
    required String tipo,
    required double quantidade,
  }) async {
    if (quantidade <= 0) {
      throw StateError('A quantidade deve ser maior que zero.');
    }
    final d = await AppDatabase.instance.db;
    await d.transaction((txn) async {
      final rows =
          await txn.query('estoque', where: 'id = ?', whereArgs: [estoqueId]);
      if (rows.isEmpty) throw StateError('Item não encontrado.');
      final atual = (rows.first['quantidade'] as num).toDouble();
      final novo = tipo == 'entrada' ? atual + quantidade : atual - quantidade;
      if (novo < 0) {
        throw StateError(
            'Saída maior que o disponível (${fmtQtd(atual)} em estoque).');
      }
      await txn.update('estoque', {'quantidade': novo},
          where: 'id = ?', whereArgs: [estoqueId]);
      await txn.insert('movimentos_estoque', {
        'estoque_id': estoqueId,
        'tipo': tipo,
        'quantidade': quantidade,
        'criado_em': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<void> criarItem({
    required String nome,
    required double quantidade,
    required double minimo,
    required String unidade,
  }) async {
    final d = await AppDatabase.instance.db;
    await d.insert('estoque', {
      'nome': nome.trim(),
      'quantidade': quantidade,
      'minimo': minimo,
      'unidade': unidade,
    });
  }

  Future<List<MovimentoEstoque>> historico({int limite = 100}) async {
    final d = await AppDatabase.instance.db;
    final rows = await d.rawQuery('''
      SELECT m.id, m.tipo, m.quantidade, m.criado_em, e.nome, e.unidade
      FROM movimentos_estoque m
      JOIN estoque e ON e.id = m.estoque_id
      ORDER BY m.criado_em DESC, m.id DESC
      LIMIT ?
    ''', [limite]);
    return rows
        .map((r) => MovimentoEstoque(
              id: r['id'] as int,
              nomeItem: r['nome'] as String,
              tipo: r['tipo'] as String,
              quantidade: (r['quantidade'] as num).toDouble(),
              unidade: r['unidade'] as String,
              criadoEm: DateTime.parse(r['criado_em'] as String),
            ))
        .toList();
  }
}
