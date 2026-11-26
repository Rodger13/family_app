import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // Constructor privado: evita instanciar esta clase

  // Fondos y superficies
  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color border = Color(0xFF334155);

  // Acentos
  static const Color primary = Color(0xFF38BDF8);
  static const Color aiAccent = Color(0xFF818CF8);

  // Textos
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textLabel = Color(0xFFCBD5E1);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textHint = Color(0xFF64748B);

  // Estado: En casa (Verde)
  static const Color statusInBorder = Color(0xFF22C55E);
  static const Color statusInBg = Color(0xFF14532D);
  static const Color statusInText = Color(0xFF4ADE80);

  // Estado: Fuera / Alerta puerta (Rojo)
  static const Color statusOutBorder = Color(0xFFEF4444);
  static const Color statusOutBg = Color(0xFF7F1D1D);
  static const Color statusOutText = Color(0xFFFCA5A5);
}