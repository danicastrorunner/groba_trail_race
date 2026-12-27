import 'package:flutter/material.dart';

class Responsive {
  static bool esMovil(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool esTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= 600 && w < 900;
  }

  static bool esEscritorio(BuildContext context) =>
      MediaQuery.of(context).size.width >= 900;

  /// Número de columnas según el ancho de pantalla.
  static int columnas(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 900) return 3;
    if (w >= 600) return 2;
    return 1;
  }

  /// Ancho máximo para centrar contenido en pantallas grandes.
  static const double anchoMaximoContenido = 800;
}