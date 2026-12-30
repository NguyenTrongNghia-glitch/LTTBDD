import 'package:flutter/material.dart';

const navy = Color(0xFF0F172A);
const surface = Color(0xFF1E293B);
const gold = Color(0xFFF59E0B);
const goldLight = Color(0xFFFDE68A);

final appTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark)
      .copyWith(primary: gold, onPrimary: navy, surface: surface),
  scaffoldBackgroundColor: navy,
  appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0B1120)),
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
);

String initials(String name) {
  final p = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (p.isEmpty) return 'SV';
  return (p.length == 1 ? p.first[0] : p.first[0] + p.last[0]).toUpperCase();
}
