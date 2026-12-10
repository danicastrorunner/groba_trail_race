import 'package:cloud_firestore/cloud_firestore.dart';
import '../enums/estado_inscripcion.dart';

class Inscripcion {
  final String id;
  final String deportistaId;
  final String carreraId;
  final String idModalidad;
  final DateTime fechaInscripcion;
  final EstadoInscripcion estado;

  Inscripcion({
    required this.id,
    required this.deportistaId,
    required this.carreraId,
    required this.idModalidad,
    required this.fechaInscripcion,
    required this.estado,
  });

  String get modalidadId => idModalidad;

  Map<String, dynamic> toMap() {
    return {
      'usuarioId': deportistaId,
      'carreraId': carreraId,
      'modalidadId': idModalidad,
      'fechaInscripcion': Timestamp.fromDate(fechaInscripcion),
      'estado': estado.name,
    };
  }

  factory Inscripcion.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final estadoStr = (data['estado'] ?? 'interesado').toString().toLowerCase();
    final estadoParsed = estadoStr == 'inscrito'
        ? EstadoInscripcion.inscrito
        : EstadoInscripcion.interesado;

    return Inscripcion(
      id: doc.id,
      deportistaId: (data['usuarioId'] ?? '').toString(),
      carreraId: (data['carreraId'] ?? '').toString(),
      idModalidad: (data['modalidadId'] ?? '').toString(),
      fechaInscripcion:
          (data['fechaInscripcion'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estado: estadoParsed,
    );
  }
}