import 'database.dart';

class ResumoInicio {
  final double vendasHoje;
  final int estoqueBaixo;
  final int equipeAtiva;
  final int mesasOcupadas;
  final bool caixaAberto;
  final String? alertaEstoque;
  ResumoInicio({
    required this.vendasHoje,
    required this.estoqueBaixo,
    required this.equipeAtiva,
    required this.mesasOcupadas,
    required this.caixaAberto,
    this.alertaEstoque,
  });
}

class ResumoRepo {
  Future<ResumoInicio> carregar() async {
    final d = await AppDatabase.instance.db;
    final agora = DateTime.now();
    final inicioDia =
        DateTime(agora.year, agora.month, agora.day).toIso8601String();

    final v = await d.rawQuery(
        'SELECT COALESCE(SUM(total),0) AS t FROM vendas WHERE criado_em >= ?',
        [inicioDia]);
    final baixo = await d.rawQuery(
        'SELECT nome, quantidade, unidade FROM estoque WHERE quantidade < minimo ORDER BY quantidade');
    final eq = await d
        .rawQuery('SELECT COUNT(*) AS c FROM usuarios WHERE em_expediente = 1');
    final mesas = await d
        .rawQuery("SELECT COUNT(*) AS c FROM mesas WHERE status = 'ocupada'");
    final cx = await d
        .rawQuery('SELECT COUNT(*) AS c FROM caixas WHERE fechado_em IS NULL');

    String? alerta;
    if (baixo.isNotEmpty) {
      final i = baixo.first;
      final q = (i['quantidade'] as num);
      alerta =
          '${i['nome']} • ${q % 1 == 0 ? q.toInt() : q} ${i['unidade']} disponíveis';
    }
    return ResumoInicio(
      vendasHoje: (v.first['t'] as num).toDouble(),
      estoqueBaixo: baixo.length,
      equipeAtiva: eq.first['c'] as int,
      mesasOcupadas: mesas.first['c'] as int,
      caixaAberto: (cx.first['c'] as int) > 0,
      alertaEstoque: alerta,
    );
  }
}
