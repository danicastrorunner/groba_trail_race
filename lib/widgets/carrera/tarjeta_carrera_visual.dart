import 'package:flutter/material.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';   // ✅ NUEVO

import '../../config/colores.dart';
import '../../models/carrera.dart';
import '../../services/inscripcion_service.dart';
import '../../services/compartir_service.dart';
import '../../utils/color_provincia.dart';
import '../../utils/extensions.dart';
import '../../enums/estado_inscripcion.dart';
import '../../screens/pantalla_detalle_carrera.dart';
import '../comunes/tarjeta_pulsable.dart';
import '../comunes/boton_favorito.dart';
import 'circuitos_carrera.dart';

class TarjetaCarreraVisual extends StatelessWidget {
  final Carrera carrera;
  final InscripcionService inscripcionService;
  final Future<void> Function()? onRefrescar;

  const TarjetaCarreraVisual({
    super.key,
    required this.carrera,
    required this.inscripcionService,
    this.onRefrescar,
  });

  Future<void> _abrirDetalle(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => PantallaDetalleCarrera(carrera: carrera)),
    );
    if (onRefrescar != null) await onRefrescar!();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: inscripcionService.obtenerNombresInscritos(carrera.id),
      builder: (context, companerosSnapshot) {
        final companeros =
            companerosSnapshot.data ?? <Map<String, dynamic>>[];

        return Card(
          color: Theme.of(context).colorScheme.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          clipBehavior: Clip.antiAlias,
          child: TarjetaPulsable(
            onTap: () => _abrirDetalle(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.08),
                        border: Border(
                          top: BorderSide(
                            color: ColorProvincia.obtenerColor(
                                carrera.provincia, carrera.pais),
                            width: 8,
                          ),
                        ),
                      ),
                      child: carrera.bannerUrl != null &&
                              carrera.bannerUrl!.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(6),
                              child: Hero(
                                tag: 'banner_${carrera.id}',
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
                          : Center(
                              child: Icon(Icons.terrain,
                                  size: 50,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.5))),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Material(
                        color: Colors.black45,
                        shape: const CircleBorder(),
                        child: BotonFavorito(
                          carreraId: carrera.id,
                          size: 18,
                          colorActivo: Colors.amber,
                          colorInactivo: Colors.white,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Material(
                        color: Colors.black45,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: const Icon(Icons.share,
                              color: Colors.white, size: 18),
                          tooltip: context.l10n.compartirCarreraTooltip,
                          onPressed: () => CompartirService()
                              .compartirCarrera(carrera),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        carrera.nombre,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year} · ${carrera.localidad}",
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.7),
                            fontSize: 14),
                      ),
                      CircuitosCarrera(carrera: carrera),
                      const SizedBox(height: 15),
                      Text(context.l10n.apuntados,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 5),
                      if (companeros.isEmpty)
                        Text(context.l10n.nadieApuntado,
                            style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.7))),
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}