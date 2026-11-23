import 'package:flutter/material.dart';

// Los mismos colores que las variables CSS de la página del gateway (index.html).
class Colores {
  static const pagina = Color(0xFFF4F4F5);
  static const fondo = Color(0xFFFFFFFF);
  static const seccion = Color(0xFFF7F7F8);
  static const texto = Color(0xFF171717);
  static const suave = Color(0xFF737373);
  static const borde = Color(0xFFE4E4E7);
  static const bordeFuerte = Color(0xFFD4D4D8);
  static const acento = Color(0xFF171717);
  static const ok = Color(0xFF15803D);
  static const okFondo = Color(0xFFF0FDF4);
  static const okBorde = Color(0xFFBBF7D0);
  static const aviso = Color(0xFF92400E);
  static const avisoFondo = Color(0xFFFFFBEB);
  static const avisoBorde = Color(0xFFFCD34D);
  static const error = Color(0xFFB91C1C);
  static const errorFondo = Color(0xFFFEF2F2);
  static const errorBorde = Color(0xFFFECACA);
}

ThemeData crearTema() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Colores.pagina,
    colorScheme: const ColorScheme.light(
      primary: Colores.acento,
      onPrimary: Colors.white,
      surface: Colores.fondo,
      onSurface: Colores.texto,
      error: Colores.error,
    ),
    textTheme: Typography.blackMountainView.apply(bodyColor: Colores.texto, displayColor: Colores.texto),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
