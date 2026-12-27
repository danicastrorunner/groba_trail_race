import 'package:cloud_firestore/cloud_firestore.dart';
import '../enums/rol_usuario.dart';

class Deportista {
  final String id;
  final String nombre;
  final String apellidos;
  final String email;
  final String localidad;
  final String foto;
  final RolUsuario rol;
  final bool activo;
  final int totalParticipaciones;
  final DateTime? fechaNacimiento;
  final List<dynamic> deportes;
  final dynamic categoriaFavorita;
  final bool comparteCoche;
  final bool comparteAlojamiento;
  final String? stravaUrl;
  final String? instagramUrl;
  final String? utmbUrl;
  final DateTime? ultimaSesion;       // ✅ NUEVO
  final DateTime? fechaRegistro;      // ✅ NUEVO

  Deportista({
    required this.id,
    required this.nombre,
    required this.apellidos,
    required this.email,
    required this.localidad,
    required this.foto,
    required this.rol,
    required this.activo,
    this.totalParticipaciones = 0,
    this.fechaNacimiento,
    this.deportes = const [],
    this.categoriaFavorita,
    this.comparteCoche = false,
    this.comparteAlojamiento = false,
    this.stravaUrl,
    this.instagramUrl,
    this.utmbUrl,
    this.ultimaSesion,       // ✅ NUEVO
    this.fechaRegistro,      // ✅ NUEVO
  });

  String get nombreCompleto => "$nombre $apellidos".trim();

  bool get esAdmin =>
      rol == RolUsuario.administrador || rol == RolUsuario.superAdministrador;

  bool get esSuperAdmin => rol == RolUsuario.superAdministrador;

  bool get esDesarrollador => rol == RolUsuario.desarrollador;

  bool get puedeGestionarUsuarios => esDesarrollador || esSuperAdmin;

  static RolUsuario _parseRol(dynamic rolRaw) {
    if (rolRaw is String) {
      final normalizado = rolRaw.toLowerCase();
      return RolUsuario.values.firstWhere(
        (r) => r.name.toLowerCase() == normalizado,
        orElse: () => RolUsuario.usuario,
      );
    }
    return RolUsuario.usuario;
  }

  factory Deportista.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final strava = data['stravaUrl'] as String?;
    final instagram = data['instagramUrl'] as String?;
    final utmb = data['utmbUrl'] as String?;

    return Deportista(
      id: doc.id,
      nombre: (data['nombre'] ?? '').toString(),
      apellidos: (data['apellidos'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      localidad: (data['localidad'] ?? '').toString(),
      foto: (data['foto'] ?? '').toString(),
      rol: _parseRol(data['rol']),
      activo: data['activo'] ?? true,
      totalParticipaciones: (data['totalParticipaciones'] as num?)?.toInt() ?? 0,
      fechaNacimiento: (data['fechaNacimiento'] as Timestamp?)?.toDate(),
      deportes:
          data['deportes'] is List ? List.from(data['deportes']) : const [],
      categoriaFavorita: data['categoriaFavorita'],
      comparteCoche: data['comparteCoche'] ?? false,
      comparteAlojamiento: data['comparteAlojamiento'] ?? false,
      stravaUrl: (strava != null && strava.isNotEmpty) ? strava : null,
      instagramUrl:
          (instagram != null && instagram.isNotEmpty) ? instagram : null,
      utmbUrl: (utmb != null && utmb.isNotEmpty) ? utmb : null,
      ultimaSesion: (data['ultimaSesion'] as Timestamp?)?.toDate(),       // ✅ NUEVO
      fechaRegistro: (data['fechaRegistro'] as Timestamp?)?.toDate(),     // ✅ NUEVO
    );
  }
}