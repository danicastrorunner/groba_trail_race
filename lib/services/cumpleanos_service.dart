import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class CumpleanosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _claveUltimoCumple = "ultimo_cumple_mostrado";

  /// Devuelve el nombre del primer usuario que cumple años hoy,
  /// o `null` si no hay cumpleaños o si ya se mostró el aviso hoy.
  Future<String?> obtenerCumpleaneroHoy() async {
    final hoy = DateTime.now();
    final fechaFormateada = DateFormat('yyyy-MM-dd').format(hoy);

    // 1. Comprobar si ya se mostró hoy
    final prefs = await SharedPreferences.getInstance();
    final ultimoMostrado = prefs.getString(_claveUltimoCumple);
    if (ultimoMostrado == fechaFormateada) {
      print("DEBUG CUMPLE: Ya se mostró hoy ($fechaFormateada)");
      return null;
    }

    // 2. Consultar usuarios
    try {
      final snapshot = await _db.collection('usuarios').get();
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final fechaNacimiento = (data['fechaNacimiento'] as Timestamp?)?.toDate();
        if (fechaNacimiento != null) {
          if (fechaNacimiento.day == hoy.day && fechaNacimiento.month == hoy.month) {
            // Es su cumpleaños
            final nombre = "${data['nombre'] ?? ''} ${data['apellidos'] ?? ''}".trim();
            
            // Guardar en SharedPreferences para no volver a mostrarlo hoy
            await prefs.setString(_claveUltimoCumple, fechaFormateada);
            
            print("DEBUG CUMPLE: Cumpleañero encontrado: $nombre");
            return nombre;
          }
        }
      }
    } catch (e) {
      print("DEBUG CUMPLE: Error al consultar usuarios: $e");
    }

    // 3. Si no hay cumpleaños, guardamos la fecha para no volver a comprobar hoy
    await prefs.setString(_claveUltimoCumple, fechaFormateada);
    print("DEBUG CUMPLE: No hay cumpleaños hoy ($fechaFormateada)");
    return null;
  }

  /// Reinicia el aviso (útil para probar en desarrollo).
  Future<void> reiniciarAviso() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_claveUltimoCumple);
    print("DEBUG CUMPLE: Aviso reiniciado");
  }
}