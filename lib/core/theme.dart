import 'package:flutter/material.dart';

class Cores {
  static const verde = Color(0xFF1B3F36);
  static const laranja = Color(0xFFC8562C);
  static const fundo = Color(0xFFF6F4EE);
  static const livreBg = Color(0xFFE6F1EA);
  static const livre = Color(0xFF2A6B4F);
  static const ocupadaBg = Color(0xFFFDE8E6);
  static const ocupada = Color(0xFFB3261E);
  static const reservaBg = Color(0xFFFFF1CC);
  static const reserva = Color(0xFF8A5A00);
}

ThemeData temaApp() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Cores.fundo,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Cores.verde,
        primary: Cores.verde,
        secondary: Cores.laranja,
        surface: Cores.fundo,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Cores.fundo,
        foregroundColor: Cores.verde,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
    );

/// Formata valor em reais: 3650.0 -> "R$ 3.650,00"
String brl(num v) {
  final neg = v < 0;
  final s = v.abs().toStringAsFixed(2);
  final partes = s.split('.');
  final inteiro = partes[0]
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  return '${neg ? '- ' : ''}R\$ $inteiro,${partes[1]}';
}
