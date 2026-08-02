import 'package:cloud_firestore/cloud_firestore.dart';

class Carrera {
  final String id;

  final String nombre;

  final DateTime fecha;

  final String lugar;

  final String provincia;

  final String pais;

  final String organizador;

  final String webOficial;

  final String urlInscripcion;

  final String descripcion;

  final String estado;

  final bool validada;

  final String creadaPor;

  final DateTime fechaCreacion;

  final DateTime ultimaActualizacion;

  Carrera({
    required this.id,
    required this.nombre,
    required this.fecha,
    required this.lugar,
    required this.provincia,
    required this.pais,
    required this.organizador,
    required this.webOficial,
    required this.urlInscripcion,
    required this.descripcion,
    required this.estado,
    required this.validada,
    required this.creadaPor,
    required this.fechaCreacion,
    required this.ultimaActualizacion,
  });

  factory Carrera.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Carrera(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lugar: data['lugar'] ?? '',
      provincia: data['provincia'] ?? '',
      pais: data['pais'] ?? '',
      organizador: data['organizador'] ?? '',
      webOficial: data['webOficial'] ?? '',
      urlInscripcion: data['urlInscripcion'] ?? '',
      descripcion: data['descripcion'] ?? '',
      estado: data['estado'] ?? '',
      validada: data['validada'] ?? false,
      creadaPor: data['creadaPor'] ?? '',
      fechaCreacion: (data['fechaCreacion'] as Timestamp).toDate(),
      ultimaActualizacion: (data['ultimaActualizacion'] as Timestamp).toDate(),
    );
  }
}