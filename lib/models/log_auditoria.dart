import 'package:cloud_firestore/cloud_firestore.dart';

class LogAuditoria {
  final String id;
  final DateTime fecha;
  final String usuarioId;
  final String usuarioNombre;
  final String accion;
  final String entidad;
  final String entidadId;
  final Map<String, dynamic> detalles;

  const LogAuditoria({
    required this.id,
    required this.fecha,
    required this.usuarioId,
    required this.usuarioNombre,
    required this.accion,
    required this.entidad,
    required this.entidadId,
    this.detalles = const {},
  });

  factory LogAuditoria.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return LogAuditoria(
      id: doc.id,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      usuarioId: (data['usuarioId'] ?? '').toString(),
      usuarioNombre: (data['usuarioNombre'] ?? '').toString(),
      accion: (data['accion'] ?? '').toString(),
      entidad: (data['entidad'] ?? '').toString(),
      entidadId: (data['entidadId'] ?? '').toString(),
      detalles: Map<String, dynamic>.from(data['detalles'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fecha': Timestamp.fromDate(fecha),
      'usuarioId': usuarioId,
      'usuarioNombre': usuarioNombre,
      'accion': accion,
      'entidad': entidad,
      'entidadId': entidadId,
      'detalles': detalles,
    };
  }
}