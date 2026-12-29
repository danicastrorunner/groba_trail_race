// lib/widgets/carrera/ficha_carrera_modal.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';   // ✅ NUEVO

import '../../config/colores.dart';
import '../../models/carrera.dart';
import '../../services/inscripcion_service.dart';
import '../../utils/color_provincia.dart';
import '../../utils/extensions.dart';
import '../../enums/estado_inscripcion.dart';
import 'circuitos_carrera.dart';

/// Muestra la ficha resumida de una carrera en un bottom sheet modal.
/// Devuelve `true` si el usuario pulsó "Ver detalle completo".
Future<bool> mostrarFichaCarreraModal(
  BuildContext context, {
  required Carrera carrera,
  required InscripcionService inscripcionService,
}) async {
  final resultado = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _FichaCarreraModal(
      carrera: carrera,
      inscripcionService: inscripcionService,
    ),
  );
  return resultado ?? false;
}

class _FichaCarreraModal extends StatelessWidget {
  final Carrera carrera;
  final InscripcionService inscripcionService;

  const _FichaCarreraModal({
    required this.carrera,
    required this.inscripcionService,
  });

  @override
  Widget build(BuildContext context) {
    final colorSuperficie = Theme.of(context).colorScheme.surface;
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final colorProvincia =
        ColorProvincia.obtenerColor(carrera.provincia, carrera.pais);

    // ✅ Altura fija: 75% de la pantalla. Evita que el modal colapse a 0 px.
    return FractionallySizedBox(
      heightFactor: 0.75,
      child: Container(
        decoration: BoxDecoration(
          color: colorSuperficie,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Asa para arrastrar visualmente
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorTexto.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Banner
            if (carrera.bannerUrl != null && carrera.bannerUrl!.isNotEmpty)
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colorProvincia, width: 6),
                    ),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: carrera.bannerUrl!,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: (_, __, ___) => const Center(
                      child: Icon(Icons.broken_image, size: 48),
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: colorProvincia,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                ),
              ),
            // Contenido scrollable — Expanded funciona porque hay altura fija
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            carrera.nombre,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: colorTexto),
                          onPressed: () => Navigator.pop(context, false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year} · ${carrera.localidad} (${carrera.provincia})",
                      style: TextStyle(
                        fontSize: 14,
                        color: colorTexto.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CircuitosCarrera(carrera: carrera),
                    const SizedBox(height: 20),
                    _seccionApuntados(context, colorTexto, inscripcionService),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colores.principal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                        icon: const Icon(Icons.info_outline),
                        label: Text(context.l10n.verDetalleCompleto),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seccionApuntados(
    BuildContext context,
    Color colorTexto,
    InscripcionService inscripcionService,
  ) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: inscripcionService.obtenerNombresInscritos(carrera.id),
      builder: (context, snapshot) {
        final companeros = snapshot.data ?? <Map<String, dynamic>>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.apuntados,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: colorTexto,
              ),
            ),
            const SizedBox(height: 8),
            if (companeros.isEmpty)
              Text(
                context.l10n.nadieApuntado,
                style: TextStyle(
                  color: colorTexto.withValues(alpha: 0.7),
                ),
              )
            else
              ...companeros.map((c) {
                final estadoComp = c['estado'];
                final esInscrito =
                    estadoComp == EstadoInscripcion.inscrito ||
                        estadoComp == 'inscrito';
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Icon(
                        esInscrito ? Icons.check_circle : Icons.star,
                        color: esInscrito ? Colors.green : Colors.amber,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        (c['nombre'] ?? '').toString(),
                        style: TextStyle(
                          color: esInscrito
                              ? Colors.green[800]
                              : Colors.amber[800],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}