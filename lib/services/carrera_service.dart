import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/carrera.dart';

class CarreraService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DateTime _finDiaActual() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day, 23, 59, 59);
  }

  Future<List<Carrera>> obtenerTodas() async {
    final snapshot = await _firestore
        .collection('carreras')
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('fecha')
        .get();
    return snapshot.docs.map((doc) => Carrera.fromFirestore(doc)).toList();
  }

  Future<List<Carrera>> obtenerCalendarioCompleto() async {
    final snapshot =
        await _firestore.collection('carreras').orderBy('fecha').get();
    return snapshot.docs.map((doc) => Carrera.fromFirestore(doc)).toList();
  }

  Future<List<Carrera>> obtenerCarrerasConCompaneros() async => obtenerTodas();

  Future<List<Carrera>> obtenerCarrerasPendientes() async {
    final snapshot = await _firestore
        .collection('carreras')
        .where('validada', isEqualTo: false)
        .get();
    return snapshot.docs.map((doc) => Carrera.fromFirestore(doc)).toList();
  }

  Future obtenerCarrerasPaginadas({
    int limite = 20,
    DocumentSnapshot? ultimoDocumento,
  }) async {
    var query = _firestore.collection('carreras').orderBy('fecha').limit(limite);
    if (ultimoDocumento != null) {
      query = query.startAfterDocument(ultimoDocumento);
    }
    final snapshot = await query.get();
    final finHoy = _finDiaActual();
    final carreras = snapshot.docs
        .map((doc) => Carrera.fromFirestore(doc))
        .where((c) => c.fecha.isAfter(finHoy))
        .toList();
    return {
      'carreras': carreras,
      'ultimoDocumento': snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
      'hayMas': snapshot.docs.length == limite,
    };
  }

  Future<void> guardarCarrera(Carrera carrera) async {
    final modalidadesMap = carrera.modalidades
        .map((m) => {
              'id': m.id,
              'nombre': m.nombre,
              'kilometros': m.kilometros,
              'desnivelPositivo': m.desnivelPositivo,
            })
        .toList();

    final data = {
      'nombre': carrera.nombre,
      'fecha': Timestamp.fromDate(carrera.fecha),
      'lugar': carrera.lugar,
      'localidad': carrera.localidad,
      'provincia': carrera.provincia,
      'pais': carrera.pais,
      'organizador': carrera.organizador,
      'webOficial': carrera.webOficial,
      'bannerUrl': carrera.bannerUrl,
      'descripcion': carrera.descripcion,
      'modalidades': modalidadesMap,
      'estado': carrera.estado,
      'validada': carrera.validada,
      'itra': carrera.itra,
      'utmb': carrera.utmb,
      'campeonatoGalicia': carrera.campeonatoGalicia,
      'campeonatoGaliciaMontana': carrera.campeonatoGaliciaMontana,
      'campeonatoEspana': carrera.campeonatoEspana,
      'campeonatoEspanaMontana': carrera.campeonatoEspanaMontana,
      'creadaPor': carrera.creadaPor,
      'fechaCreacion': Timestamp.fromDate(carrera.fechaCreacion),
      'ultimaActualizacion': Timestamp.now(),
    };
    if (carrera.id.isEmpty) {
      await _firestore.collection('carreras').add(data);
    } else {
      await _firestore
          .collection('carreras')
          .doc(carrera.id)
          .set(data, SetOptions(merge: true));
    }
  }

  Future<void> validarCarrera(String carreraId) async {
    await _firestore.collection('carreras').doc(carreraId).update({
      'validada': true,
      'ultimaActualizacion': Timestamp.now(),
    });
  }
}