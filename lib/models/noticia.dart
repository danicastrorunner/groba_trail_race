import 'package:cloud_firestore/cloud_firestore.dart';

class Noticia {
  final String id;
  final String titulo;
  final String contenido;
  final DateTime fechaPublicacion;
  final String autor;

  Noticia({
    required this.id,
    required this.titulo,
    required this.contenido,
    required this.fechaPublicacion,
    required this.autor,
  });

  factory Noticia.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Noticia(
      id: doc.id,
      titulo: data['tituloNoticia'] ?? '',
      contenido: data['textoNoticia'] ?? '',
      fechaPublicacion: (data['fechaNoticia'] as Timestamp?)?.toDate() ?? DateTime.now(),
      autor: data['autorNoticia'] ?? 'Anónimo',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tituloNoticia': titulo,
      'textoNoticia': contenido,
      'fechaNoticia': Timestamp.fromDate(fechaPublicacion),
      'autorNoticia': autor,
    };
  }
}