import 'package:cloud_firestore/cloud_firestore.dart';
import '../enums/estado_inscripcion.dart';
import '../models/carrera.dart';
import '../models/inscripcion.dart';
import 'deportista_service.dart';

class InscripcionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DeportistaService _deportistaService = DeportistaService();

  DateTime _finDiaActual() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day, 23, 59, 59);
  }

  Future<List<Inscripcion>> obtenerPorDeportista(String idDeportista) async {
    final snap = await _firestore
        .collection('inscripciones')
        .where('usuarioId', isEqualTo: idDeportista)
        .get();

    return snap.docs.map((doc) => Inscripcion.fromFirestore(doc)).toList();
  }

  Future<Map<String, int>> contarInscritosPorCarrera() async {
    final snapshot = await _firestore
        .collection('inscripciones')
        .where('estado', isEqualTo: EstadoInscripcion.inscrito.name)
        .get();

    final conteo = <String, int>{};
    for (final doc in snapshot.docs) {
      final carreraId = (doc.data()['carreraId'] ?? '').toString();
      if (carreraId.isNotEmpty) {
        conteo[carreraId] = (conteo[carreraId] ?? 0) + 1;
      }
    }
    return conteo;
  }

  Future<Map<String, int>> contarInteresadosPorCarrera() async {
    final snapshot = await _firestore
        .collection('inscripciones')
        .where('estado', isEqualTo: EstadoInscripcion.interesado.name)
        .get();

    final conteo = <String, int>{};
    for (final doc in snapshot.docs) {
      final carreraId = (doc.data()['carreraId'] ?? '').toString();
      if (carreraId.isNotEmpty) {
        conteo[carreraId] = (conteo[carreraId] ?? 0) + 1;
      }
    }
    return conteo;
  }

  Future<List<Map<String, dynamic>>> obtenerNombresInscritos(String carreraId) async {
    final snap = await _firestore
        .collection('inscripciones')
        .where('carreraId', isEqualTo: carreraId)
        .get();

    final lista = <Map<String, dynamic>>[];
    for (final doc in snap.docs) {
      final data = doc.data();
      final uid = (data['usuarioId'] ?? '').toString();
      if (uid.isEmpty) continue;

      final deportista = await _deportistaService.obtenerPorId(uid);
      final nombreCompleto = deportista?.nombreCompleto ?? '';

      lista.add({
        'id': uid,
        'deportistaId': uid,
        'nombre': nombreCompleto.isNotEmpty ? nombreCompleto : uid,
        'deportistaNombre': nombreCompleto.isNotEmpty ? nombreCompleto : uid,
        'estado': (data['estado'] ?? '').toString(),
        'modalidadId':
            (data['modalidadId'] ?? data['idModalidad'] ?? '').toString(),
      });
    }
    return lista;
  }

  Future<Map<String, dynamic>> obtenerInscritosPaginados({
    int limite = 20,
    DocumentSnapshot? ultimoDocumento,
  }) async {
    try {
      var query = _firestore
          .collection('inscripciones')
          .where(
            'estado',
            whereIn: [
              EstadoInscripcion.inscrito.name,
              EstadoInscripcion.interesado.name,
            ],
          )
          .limit(limite);

      if (ultimoDocumento != null) {
        query = query.startAfterDocument(ultimoDocumento);
      }

      final snapshot = await query.get();
      final items =
          snapshot.docs.map((doc) => Inscripcion.fromFirestore(doc)).toList();

      final finHoy = _finDiaActual();
      final cacheCarreras = <String, Carrera>{};
      final inscripcionesConCarrera = <Map<String, dynamic>>[];
      final carrerasEnPagina = <String>[];

      for (final ins in items) {
        final cid = ins.carreraId;
        if (cid.isEmpty || carrerasEnPagina.contains(cid)) continue;

        Carrera? carrera = cacheCarreras[cid];
        if (carrera == null) {
          final carreraDoc =
              await _firestore.collection('carreras').doc(cid).get();
          if (carreraDoc.exists) {
            carrera = Carrera.fromFirestore(carreraDoc);
            cacheCarreras[cid] = carrera;
          }
        }

        if (carrera != null && carrera.fecha.isAfter(finHoy)) {
          carrerasEnPagina.add(cid);
          inscripcionesConCarrera.add({
            'inscripcion': ins,
            'carrera': carrera,
          });
        }
      }

      inscripcionesConCarrera.sort((a, b) {
        final ca = a['carrera'] as Carrera;
        final cb = b['carrera'] as Carrera;
        return ca.fecha.compareTo(cb.fecha);
      });

      final nuevoUltimoDoc =
          snapshot.docs.isNotEmpty ? snapshot.docs.last : ultimoDocumento;
      final hayMas = snapshot.docs.length == limite;

      return {
        'inscripciones': items,
        'inscripcionesConCarrera': inscripcionesConCarrera,
        'ultimoDocumento': nuevoUltimoDoc,
        'hayMas': hayMas,
      };
    } catch (e) {
      return {
        'inscripciones': <Inscripcion>[],
        'inscripcionesConCarrera': <Map<String, dynamic>>[],
        'ultimoDocumento': ultimoDocumento,
        'hayMas': false,
        'error': e.toString(),
      };
    }
  }

  Future<Inscripcion?> comprobarInscripcion(
    String deportistaId,
    String carreraId,
  ) async {
    final snap = await _firestore
        .collection('inscripciones')
        .where('usuarioId', isEqualTo: deportistaId)
        .where('carreraId', isEqualTo: carreraId)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;
    return Inscripcion.fromFirestore(snap.docs.first);
  }

  Future<void> guardar(Inscripcion inscripcion) async {
    if (inscripcion.id.isEmpty) {
      await _firestore.collection('inscripciones').add(inscripcion.toMap());
    } else {
      await _firestore
          .collection('inscripciones')
          .doc(inscripcion.id)
          .set(inscripcion.toMap(), SetOptions(merge: true));
    }
  }

  Future<void> eliminar(String inscripcionId) async {
    await _firestore.collection('inscripciones').doc(inscripcionId).delete();
  }
}