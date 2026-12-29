import 'package:flutter/material.dart';

/// Paleta "Original CHAMBA" (colección CHAMBA · Colores de Figma).
/// Para cambiar de paleta basta con editar los valores de este archivo.
abstract final class AppColors {
  // fondo/*
  static const screen = Color(0xFFF4F6F8);
  static const card = Color(0xFFFFFFFF);
  static const soft = Color(0xFFEEF1F5);
  static const map = Color(0xFFDCE3EC);

  // texto/* y borde/linea
  static const text = Color(0xFF0F1F3D);
  static const textSecondary = Color(0xFF5B6577);
  static const border = Color(0xFFE3E7EC);

  /// marca/naranja: el color de Chamba Pro (logo, botón principal, avisos).
  static const accent = Color(0xFFF0782C);
  static const accentSoft = Color(0xFFFFF4EC);
  static const onAccent = Color(0xFFFFFFFF);

  // marca/*
  static const brand = Color(0xFF0F1F3D);
  static const onBrand = Color(0xFFFFFFFF);

  /// Recuadros oscuros sobre el naranja. Fijo: no cambia con la paleta.
  static const dark = Color(0xFF23272E);
  static const onDark = Color(0xFFFFFFFF);
  static const onDarkSoft = Color(0xFFC9D2E3);
  static const lime = Color(0xFFD4F24B);

  // estado/*
  static const success = Color(0xFF1E8E5A);
  static const successSoft = Color(0xFFE4F3EA);
  static const warning = Color(0xFF8A5A00);
  static const warningSoft = Color(0xFFFFF1D6);
  static const error = Color(0xFFB3261E);
  static const errorSoft = Color(0xFFFBE7E5);
}
