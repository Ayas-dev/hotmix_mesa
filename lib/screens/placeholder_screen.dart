import 'package:flutter/material.dart';

/// Tela provisória das abas ainda não implementadas.
class PlaceholderScreen extends StatelessWidget {
  final String titulo;
  const PlaceholderScreen(this.titulo, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(titulo,
                style: const TextStyle(fontWeight: FontWeight.w800))),
        body: Center(child: Text('$titulo — em desenvolvimento')),
      );
}
