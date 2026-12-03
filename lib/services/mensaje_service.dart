import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mensaje.dart';

class MensajeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Obtener mensajes de una carrera (ordenados del más reciente al más antiguo)
  Stream<List<Mensaje>> obtenerMensajes(String carreraId) {
    return _db
        .collection('carreras')
        .doc(carreraId)
        .collection('mensajes')
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Mensaje.fromFirestore(doc)).toList());
  }

  // Enviar un mensaje
  Future<void> enviarMensaje(String carreraId, Mensaje mensaje) async {
    await _db
        .collection('carreras')
        .doc(carreraId)
        .collection('mensajes')
        .add(mensaje.toFirestore());
  }

  // Borrar un mensaje
  Future<void> borrarMensaje(String carreraId, String mensajeId) async {
    await _db
        .collection('carreras')
        .doc(carreraId)
        .collection('mensajes')
        .doc(mensajeId)
        .delete();
  }
}