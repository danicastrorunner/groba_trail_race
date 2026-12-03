import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/noticia.dart';

class NoticiaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> obtenerNoticiasPaginadas({
    int limite = 10,
    DocumentSnapshot? ultimoDocumento,
  }) async {
    Query query = _firestore
        .collection('noticias')
        .orderBy('fechaNoticia', descending: true)
        .limit(limite);

    if (ultimoDocumento != null) {
      query = query.startAfterDocument(ultimoDocumento);
    }

    final snapshot = await query.get();
    final noticias = snapshot.docs.map((doc) => Noticia.fromFirestore(doc)).toList();
    final nuevoUltimoDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

    return {
      'noticias': noticias,
      'ultimoDocumento': nuevoUltimoDoc,
    };
  }

  Future<Noticia?> obtenerUltimaNoticia() async {
    final snapshot = await _firestore
        .collection('noticias')
        .orderBy('fechaNoticia', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return Noticia.fromFirestore(snapshot.docs.first);
    }
    return null;
  }

  Future<void> guardarNoticia(Noticia noticia) async {
    await _firestore.collection('noticias').add(noticia.toFirestore());
  }

  // --- NUEVAS FUNCIONES ---
  Future<void> actualizarNoticia(Noticia noticia) async {
    await _firestore
        .collection('noticias')
        .doc(noticia.id)
        .update(noticia.toFirestore());
  }

  Future<void> eliminarNoticia(String id) async {
    await _firestore.collection('noticias').doc(id).delete();
  }
}