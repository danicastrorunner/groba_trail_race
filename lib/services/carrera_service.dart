import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/carrera.dart';
import 'auditoria_service.dart';   // ✅ NUEVO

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
    // ✅ Filtramos por fecha en la propia query: solo futuras.
    // Usamos el inicio del día actual en UTC para que coincida con
    // `Timestamp.toDate()` (que devuelve UTC).
    final ahora = DateTime.now().toUtc();
    final inicioHoy = DateTime.utc(ahora.year, ahora.month, ahora.day);

    var query = _firestore
        .collection('carreras')
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(inicioHoy))
        .orderBy('fecha')
        .limit(limite);
    if (ultimoDocumento != null) {
      query = query.startAfterDocument(ultimoDocumento);
    }
    final snapshot = await query.get();
    final carreras =
        snapshot.docs.map((doc) => Carrera.fromFirestore(doc)).toList();
    return {
      'carreras': carreras,
      'ultimoDocumento': snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
      'hayMas': snapshot.docs.length == limite,
    };
  }

  Future<Carrera?> obtenerCarreraPorId(String id) async {
    final doc = await _firestore.collection('carreras').doc(id).get();
    if (!doc.exists) return null;
    return Carrera.fromFirestore(doc);
  }

  // ✅ AUDITORÍA: crear / editar carrera
  Future<void> guardarCarrera(Carrera carrera) async {
    final esNueva = carrera.id.isEmpty;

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

    String idFinal;
    if (esNueva) {
      final ref = await _firestore.collection('carreras').add(data);
      idFinal = ref.id;
    } else {
      await _firestore
          .collection('carreras')
          .doc(carrera.id)
          .set(data, SetOptions(merge: true));
      idFinal = carrera.id;
    }

    await AuditoriaService().registrar(
      accion: esNueva ? 'carrera_creada' : 'carrera_editada',
      entidad: 'carrera',
      entidadId: idFinal,
      detalles: {'nombre': carrera.nombre},
    );
  }

  // ✅ AUDITORÍA: aprobar carrera
  Future<void> validarCarrera(String carreraId) async {
    await _firestore.collection('carreras').doc(carreraId).update({
      'validada': true,
      'ultimaActualizacion': Timestamp.now(),
    });

    await AuditoriaService().registrar(
      accion: 'carrera_aprobada',
      entidad: 'carrera',
      entidadId: carreraId,
    );
  }
}