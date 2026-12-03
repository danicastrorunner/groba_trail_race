import 'package:cloud_firestore/cloud_firestore.dart';

class Mensaje {
  final String id;
  final String autorId;
  final String autorNombre;
  final String texto;
  final DateTime fecha;

  Mensaje({
    required this.id,
    required this.autorId,
    required this.autorNombre,
    required this.texto,
    required this.fecha,
  });

  factory Mensaje.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Mensaje(
      id: doc.id,
      autorId: data['autorId'] ?? '',
      autorNombre: data['autorNombre'] ?? 'Anónimo',
      texto: data['texto'] ?? '',
      fecha: (data['fecha'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'autorId': autorId,
      'autorNombre': autorNombre,
      'texto': texto,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}