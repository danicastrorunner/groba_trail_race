import 'package:cloud_firestore/cloud_firestore.dart';

class Favorito {
  final String id;           // "{uid}_{carreraId}"
  final String usuarioId;
  final String carreraId;
  final DateTime fecha;

  const Favorito({
    required this.id,
    required this.usuarioId,
    required this.carreraId,
    required this.fecha,
  });

  factory Favorito.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Favorito(
      id: doc.id,
      usuarioId: (data['usuarioId'] ?? '').toString(),
      carreraId: (data['carreraId'] ?? '').toString(),
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'usuarioId': usuarioId,
      'carreraId': carreraId,
      'fecha': Timestamp.fromDate(fecha),
    };
  }

  /// Genera el ID del documento a partir del UID y el ID de la carrera.
  static String generarId(String usuarioId, String carreraId) =>
      '${usuarioId}_$carreraId';
}