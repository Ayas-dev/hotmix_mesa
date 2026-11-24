import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/resumo_repo.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});
  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  late Future<ResumoInicio> _futuro = ResumoRepo().carregar();

  void _recarregar() => setState(() => _futuro = ResumoRepo().carregar());

  static const _dias = [
    'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo'
  ];
  static const _meses = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez'
  ];

  @override
  Widget build(BuildContext context) {
    final h = DateTime.now();
    final data =
        '${_dias[h.weekday - 1]}-feira, ${h.day} de ${_meses[h.month - 1]}. de ${h.year}';
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async => _recarregar(),
        child: FutureBuilder<ResumoInicio>(
          future: _futuro,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Erro ao carregar: ${snap.error}'));
            }
            final r = snap.data!;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('Olá, Marina',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Cores.verde)),
                const SizedBox(height: 4),
                Text(data, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: Cores.verde,
                      borderRadius: BorderRadius.circular(20)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Vendas hoje',
                            style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(brl(r.vendasHoje),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w800)),
                      ]),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  _card('Caixa', r.caixaAberto ? 'Aberto' : 'Fechado'),
                  const SizedBox(width: 12),
                  _card('Estoque baixo', '${r.estoqueBaixo} itens',
                      cor: Cores.reserva),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  _card('Equipe ativa', '${r.equipeAtiva} pessoas'),
                  const SizedBox(width: 12),
                  _card('Mesas ocupadas', '${r.mesasOcupadas}'),
                ]),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    style:
                        FilledButton.styleFrom(backgroundColor: Cores.laranja),
                    onPressed: () {}, // Etapa 4: Nova venda
                    icon: const Icon(Icons.add),
                    label: const Text('Nova venda'),
                  ),
                ),
                if (r.alertaEstoque != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: Cores.reservaBg,
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Cores.reserva),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Atenção ao estoque',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Cores.reserva)),
                              Text(r.alertaEstoque!,
                                  style: const TextStyle(
                                      color: Cores.reserva, fontSize: 12)),
                            ]),
                      ),
                    ]),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _card(String titulo, String valor, {Color cor = Cores.verde}) =>
      Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo,
                  style: const TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 6),
              Text(valor,
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16, color: cor)),
            ]),
          ),
        ),
      );
}
