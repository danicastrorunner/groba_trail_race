import 'package:flutter/material.dart';
import '../../models/carrera.dart';
import '../../utils/extensions.dart';

class TarjetaCarrera extends StatelessWidget {
  final Carrera carrera;

  final int inscritos;
  final int interesados;

  const TarjetaCarrera({
    super.key,
    required this.carrera,
    required this.inscritos,
    required this.interesados,
  });

  Color _colorEstado() {
    if (inscritos > 0) {
      return Colors.green;
    }

    if (interesados > 0) {
      return Colors.orange;
    }

    return Colors.red;
  }

  String _textoEstado(BuildContext context) {
    if (inscritos > 0) {
      return context.l10n.cantidadInscritos(inscritos);
    }

    if (interesados > 0) {
      return context.l10n.cantidadInteresados(interesados);
    }

    return context.l10n.sinCompaneros;
  }

  String _fechaFormateada() {
    return "${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          radius: 10,
          backgroundColor: _colorEstado(),
        ),
        title: Text(
          carrera.nombre,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${carrera.lugar} (${carrera.provincia})"),
            Text(_fechaFormateada()),
            Text(
              _textoEstado(context),
              style: TextStyle(
                color: _colorEstado(),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}