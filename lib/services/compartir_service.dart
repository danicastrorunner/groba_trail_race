
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/carrera.dart';
import '../utils/extensions.dart';

class CompartirService {
  static final CompartirService _instance = CompartirService._();
  factory CompartirService() => _instance;
  CompartirService._();

  /// Comparte una carrera con un texto pre-formateado.
  Future<void> compartirCarrera(Carrera carrera, {BuildContext? context}) async {
    final fecha =
        '${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year}';
    final ubicacion = [
      if (carrera.localidad.trim().isNotEmpty) carrera.localidad.trim(),
      if (carrera.provincia.trim().isNotEmpty) carrera.provincia.trim(),
      if (carrera.pais.trim().isNotEmpty) carrera.pais.trim(),
    ].join(', ');

    final textoCompartido = context != null
        ? context.l10n.compartidoDesdeGrobaTrail
        : 'Compartido desde Groba Trail Team';

    final asunto = context != null
        ? context.l10n.asuntoCompartirCarrera(carrera.nombre)
        : 'Carrera: ${carrera.nombre}';

    final buffer = StringBuffer()
      ..writeln('🏃 ${carrera.nombre}')
      ..writeln('📅 $fecha')
      ..writeln('📍 $ubicacion');

    if (carrera.webOficial.trim().isNotEmpty) {
      buffer.writeln('🌐 ${carrera.webOficial.trim()}');
    }

    buffer.writeln();
    buffer.writeln(textoCompartido);

    await Share.share(
      buffer.toString(),
      subject: asunto,
    );
  }

  /// Comparte texto libre (para debugging o usos futuros).
  Future<void> compartirTexto(String texto, {String? subject}) async {
    await Share.share(texto, subject: subject);
  }
}
