import 'package:flutter/material.dart';
import '../../config/colores.dart';
import '../../models/carrera.dart';
import '../../screens/pantalla_carreras.dart'; 
import 'fila_carrera.dart'; 
import '../../utils/extensions.dart';

class TarjetaListaCarreras extends StatelessWidget {
  final String titulo;
  final List<Carrera> carreras;
  final Map<String, int> mapaInscritos;
  final Map<String, int> mapaInteresados;

  const TarjetaListaCarreras({
    super.key,
    required this.titulo,
    required this.carreras,
    required this.mapaInscritos,
    required this.mapaInteresados,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo, 
              style: TextStyle(
                fontSize: 22, 
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 15),

            if (carreras.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  context.l10n.sinCompanerosInscritos,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                ),
              ),

            ...carreras.map((carrera) {
              final inscritos = mapaInscritos[carrera.id] ?? 0;
              
              return FilaCarrera(
                carrera: carrera,
                textoEstado: "$inscritos ${context.l10n.inscritosLabel}",
                colorEstado: Colors.green,
              );
            }),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PantallaCarreras(),
                    ),
                  );
                },
                child: Text(context.l10n.verTodas, style: TextStyle(color: Colores.principal)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}