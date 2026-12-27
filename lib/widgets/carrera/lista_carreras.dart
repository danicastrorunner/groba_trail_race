import 'package:flutter/material.dart';

import '../../config/colores.dart';
import '../../models/carrera.dart';
import '../../services/carrera_service.dart';
import 'fila_carrera.dart';
import '../../utils/extensions.dart';

class ListaCarreras extends StatefulWidget {
  const ListaCarreras({super.key});

  @override
  State<ListaCarreras> createState() => _ListaCarrerasState();
}

class _ListaCarrerasState extends State<ListaCarreras> {
  final CarreraService _carreraService = CarreraService();
  late Future<List<Carrera>> _carrerasFuture;

  @override
  void initState() {
    super.initState();
    _cargarCarreras();
  }

  void _cargarCarreras() {
    _carrerasFuture = _carreraService.obtenerCalendarioCompleto();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Carrera>>(
      future: _carrerasFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('${context.l10n.errorCargarCarreras}: ${snapshot.error}', 
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          );
        }

        final carreras = snapshot.data ?? [];

        if (carreras.isEmpty) {
          return Center(
            child: Text(context.l10n.noHayCarrerasDisponibles, 
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          
          itemCount: carreras.length,
          itemBuilder: (context, index) {
            final carrera = carreras[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: FilaCarrera(
                  carrera: carrera,
                  textoEstado: context.l10n.verInformacion, 
                  colorEstado: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), 
                ),
              ),
            );
          },
        );
      },
    );
  }
}