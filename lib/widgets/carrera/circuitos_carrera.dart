import 'package:flutter/material.dart';
import '../../models/carrera.dart';

class CircuitosCarrera extends StatelessWidget {
  final Carrera carrera;

  const CircuitosCarrera({super.key, required this.carrera});

  @override
  Widget build(BuildContext context) {
    if (!carrera.itra && 
        !carrera.utmb && 
        !carrera.campeonatoGalicia && 
        !carrera.campeonatoEspana &&
        !carrera.campeonatoGaliciaMontana &&
        !carrera.campeonatoEspanaMontana) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          if (carrera.itra)
            _imagenCircuito('assets/logos/logo_itra.png'),
          if (carrera.utmb)
            _imagenCircuito('assets/logos/logo_utmb.png'),
          if (carrera.campeonatoGalicia)
            _imagenCircuito('assets/logos/logo_fga.png'),
          if (carrera.campeonatoEspana)
            _imagenCircuito('assets/logos/logo_rfea.png'),
          if (carrera.campeonatoGaliciaMontana)
            _imagenCircuito('assets/logos/logo_fgm.png'),
          if (carrera.campeonatoEspanaMontana)
            _imagenCircuito('assets/logos/logo_fedme.png'),
        ],
      ),
    );
  }

  Widget _imagenCircuito(String rutaImagen) {
    return Image.asset(
      rutaImagen,
      height: 24, 
      fit: BoxFit.contain,
    );
  }
}