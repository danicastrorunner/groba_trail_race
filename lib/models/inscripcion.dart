import '../enums/estado_inscripcion.dart';

class Inscripcion {

  final String id;

  final String idUsuario;

  final String idModalidad;

  final DateTime fechaInscripcion;

  final EstadoInscripcion estado;

  Inscripcion({
    required this.id,
    required this.idUsuario,
    required this.idModalidad,
    required this.fechaInscripcion,
    required this.estado,
  });

}