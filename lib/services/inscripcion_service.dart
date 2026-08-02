import '../models/inscripcion.dart';

class InscripcionService {
  final List<Inscripcion> _inscripciones = [
    Inscripcion(
      id: "1",
      idUsuario: "1",
      idModalidad: "1",
      fechaInscripcion: DateTime(2026, 7, 10),
      estado: "INSCRITO",
    ),
    Inscripcion(
      id: "2",
      idUsuario: "2",
      idModalidad: "1",
      fechaInscripcion: DateTime(2026, 7, 12),
      estado: "INTERESADO",
    ),
    Inscripcion(
      id: "3",
      idUsuario: "3",
      idModalidad: "2",
      fechaInscripcion: DateTime(2026, 7, 15),
      estado: "INSCRITO",
    ),
  ];

  List<Inscripcion> obtenerTodas() {
    return _inscripciones;
  }

  List<Inscripcion> obtenerPorUsuario(String idUsuario) {
    return _inscripciones
        .where((i) => i.idUsuario == idUsuario)
        .toList();
  }

  List<Inscripcion> obtenerPorModalidad(String idModalidad) {
    return _inscripciones
        .where((i) => i.idModalidad == idModalidad)
        .toList();
  }
}