import 'package:cloud_firestore/cloud_firestore.dart';

class ReporteDev {
  final String id;
  final String tipo;           // 'bug' | 'mejora'
  final String descripcion;
  final String? email;
  final String? imagenUrl;     // captura subida a Firebase Storage
  final String? usuarioId;     // UID del que reporta
  final DateTime fecha;
  final String estado;         // 'pendiente' | 'en_proceso' | 'resuelto'
  final String? respuesta;     // respuesta del desarrollador
  final String? versionApp;    // versión de la app
  final String? plataforma;    // android / ios / web

  const ReporteDev({
    required this.id,
    required this.tipo,
    required this.descripcion,
    this.email,
    this.imagenUrl,
    this.usuarioId,
    required this.fecha,
    this.estado = 'pendiente',
    this.respuesta,
    this.versionApp,
    this.plataforma,
  });

  factory ReporteDev.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ReporteDev(
      id: doc.id,
      tipo: (data['tipo'] ?? 'bug').toString(),
      descripcion: (data['descripcion'] ?? '').toString(),
      email: data['email'] as String?,
      imagenUrl: data['imagenUrl'] as String?,
      usuarioId: data['usuarioId'] as String?,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estado: (data['estado'] ?? 'pendiente').toString(),
      respuesta: data['respuesta'] as String?,
      versionApp: data['versionApp'] as String?,
      plataforma: data['plataforma'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tipo': tipo,
      'descripcion': descripcion,
      'email': email,
      'imagenUrl': imagenUrl,
      'usuarioId': usuarioId,
      'fecha': Timestamp.fromDate(fecha),
      'estado': estado,
      'respuesta': respuesta,
      'versionApp': versionApp,
      'plataforma': plataforma,
    };
  }

  ReporteDev copyWith({
    String? id,
    String? tipo,
    String? descripcion,
    String? email,
    String? imagenUrl,
    String? usuarioId,
    DateTime? fecha,
    String? estado,
    String? respuesta,
    String? versionApp,
    String? plataforma,
  }) {
    return ReporteDev(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      descripcion: descripcion ?? this.descripcion,
      email: email ?? this.email,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      usuarioId: usuarioId ?? this.usuarioId,
      fecha: fecha ?? this.fecha,
      estado: estado ?? this.estado,
      respuesta: respuesta ?? this.respuesta,
      versionApp: versionApp ?? this.versionApp,
      plataforma: plataforma ?? this.plataforma,
    );
  }
}