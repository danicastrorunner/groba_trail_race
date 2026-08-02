import '../models/usuario.dart';

class UsuarioService {
  final List<Usuario> _usuarios = [
    Usuario(
      id: "1",
      nombre: "Iván",
      apellidos: "Fernández",
      email: "ivan@grobatrailrace.com",
      localidad: "Vigo",
      foto: "",
      administrador: true,
      superAdministrador: true,
      activo: true,
    ),
    Usuario(
      id: "2",
      nombre: "María",
      apellidos: "Rodríguez",
      email: "maria@grobatrailrace.com",
      localidad: "Pontevedra",
      foto: "",
      administrador: false,
      superAdministrador: false,
      activo: true,
    ),
    Usuario(
      id: "3",
      nombre: "Carlos",
      apellidos: "Álvarez",
      email: "carlos@grobatrailrace.com",
      localidad: "Baiona",
      foto: "",
      administrador: false,
      superAdministrador: false,
      activo: true,
    ),
  ];

  List<Usuario> obtenerTodos() {
    return _usuarios;
  }

  Usuario? obtenerPorId(String id) {
    try {
      return _usuarios.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }
}