import '../enums/rol_usuario.dart';

class Usuario {

  final String id;
  final String nombre;
  final String apellidos;
  final String email;
  final String localidad;
  final String foto;

  final RolUsuario rol;

  final bool activo;

  Usuario({
    required this.id,
    required this.nombre,
    required this.apellidos,
    required this.email,
    required this.localidad,
    required this.foto,
    required this.rol,
    required this.activo,
  });

}