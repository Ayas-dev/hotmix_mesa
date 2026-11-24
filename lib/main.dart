import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'data/database.dart';
import 'screens/inicio_screen.dart';
import 'screens/placeholder_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.db; // cria e popula o banco na 1ª execução
  runApp(const MesaApp());
}

class MesaApp extends StatelessWidget {
  const MesaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'mesa',
        debugShowCheckedModeBanner: false,
        theme: temaApp(),
        home: const Shell(),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _i, children: const [
        InicioScreen(),
        PlaceholderScreen('Caixa'),
        PlaceholderScreen('Vendas'),
        PlaceholderScreen('Estoque'),
        PlaceholderScreen('Mais'),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined),
              selectedIcon: Icon(Icons.point_of_sale),
              label: 'Caixa'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Vendas'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Estoque'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Mais'),
        ],
      ),
    );
  }
}
