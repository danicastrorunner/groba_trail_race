import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/carrera.dart';
import '../../config/colores.dart';
import '../../screens/pantalla_detalle_carrera.dart';
import '../../screens/pantalla_principal.dart'; //

class FilaCarrera extends StatelessWidget {
  final Carrera carrera;
  final String textoEstado; 
  final Color colorEstado;

  const FilaCarrera({
    super.key,
    required this.carrera,
    required this.textoEstado,
    required this.colorEstado,
  });

  @override
  Widget build(BuildContext context) {
    final fecha = DateFormat('dd MMM').format(carrera.fecha);

    return InkWell(
      onTap: () async {
        // 1. Navegamos y esperamos a que el usuario vuelva atrás
        final resultado = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PantallaDetalleCarrera(carrera: carrera),
          ),
        );

        // 2. Si el resultado es 'true' (hubo cambios), forzamos la recarga
        if (resultado == true && context.mounted) {
          // Buscamos el estado de la pantalla principal y recargamos
          // Como la pantalla principal está debajo en la pila, podemos acceder a ella así:
          final principalState = context.findAncestorStateOfType<PantallaPrincipalState>();
          principalState?.recargarDatos(); 
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 60,
              alignment: Alignment.center,
              child: Text(
                fecha,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colores.principal,
                  fontSize: 16,
                ),
              ),
            ),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: colorEstado,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    carrera.nombre,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${carrera.localidad} (${carrera.provincia})",
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    textoEstado,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}