import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../enums/categoria_trail.dart';
import '../enums/rol_usuario.dart';
import '../models/carrera.dart';
import '../models/deportista.dart';
import '../models/pedido.dart';
import '../utils/extensions.dart';
import '../utils/traducciones_enums.dart';
import 'auditoria_service.dart';   // ✅ NUEVO

class DeportistaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<Deportista?> obtenerPorId(String id) async {
    if (id.trim().isEmpty) return null;
    final doc = await _firestore.collection('usuarios').doc(id).get();
    if (!doc.exists) return null;
    return Deportista.fromFirestore(doc);
  }

  Future<Deportista?> obtenerActual() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return obtenerPorId(uid);
  }

  /// ✅ NUEVO: Crea el documento en Firestore `usuarios/{uid}`
  /// tras el registro en Firebase Auth. Si ya existe, no lo pisa.
  Future<void> crearDeportista({
    required String uid,
    required String nombre,
    required String apellidos,
    required String email,
    RolUsuario rol = RolUsuario.usuario,
  }) async {
    final ref = _firestore.collection('usuarios').doc(uid);
    final doc = await ref.get();

    if (doc.exists) return;

    await ref.set({
      'nombre': nombre.trim(),
      'apellidos': apellidos.trim(),
      'email': email.trim(),
      'localidad': '',
      'foto': '',
      'rol': rol.name,
      'activo': true,
      'totalParticipaciones': 0,
      'fechaNacimiento': null,
      'deportes': <String>[],
      'categoriaFavorita': null,
      'comparteCoche': false,
      'comparteAlojamiento': false,
      'stravaUrl': null,
      'instagramUrl': null,
      'utmbUrl': null,
      'fechaRegistro': FieldValue.serverTimestamp(),
      'ultimaSesion': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> esSuperAdminActual() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return false;
    final deportista = await obtenerPorId(uid);
    return deportista?.rol == RolUsuario.superAdministrador;
  }

  Future<bool> esDesarrolladorActual() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return false;
    final deportista = await obtenerPorId(uid);
    return deportista?.rol == RolUsuario.desarrollador;
  }

  Future<List<Deportista>> obtenerTodos({bool soloActivos = false}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('usuarios');
    if (soloActivos) {
      query = query.where('activo', isEqualTo: true);
    }
    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Deportista.fromFirestore(doc)).toList();
  }

  Stream<List<Deportista>> streamTodos({bool soloActivos = false}) {
    Query<Map<String, dynamic>> query = _firestore.collection('usuarios');
    if (soloActivos) {
      query = query.where('activo', isEqualTo: true);
    }
    return query.snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => Deportista.fromFirestore(doc)).toList(),
        );
  }

  Future<Map<String, dynamic>> obtenerDeportistasPaginados({
    int limite = 15,
    DocumentSnapshot? ultimoDocumento,
  }) async {
    Query<Map<String, dynamic>> query =
        _firestore.collection('usuarios').orderBy('nombre').limit(limite);
    if (ultimoDocumento != null) {
      query = query.startAfterDocument(ultimoDocumento);
    }
    final snapshot = await query.get();
    final deportistas =
        snapshot.docs.map((doc) => Deportista.fromFirestore(doc)).toList();
    return {
      'deportistas': deportistas,
      'ultimoDocumento': snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
      'hayMas': snapshot.docs.length == limite,
    };
  }

  Future<Map<String, List<Map<String, dynamic>>>> obtenerObjetivosFuturos(
    String deportistaId,
  ) async {
    if (deportistaId.trim().isEmpty) {
      return {
        'inscritas': [],
        'interesadas': [],
      };
    }

    final ahora = DateTime.now();
    final finHoy = DateTime(ahora.year, ahora.month, ahora.day, 23, 59, 59);

    final snap = await _firestore
        .collection('inscripciones')
        .where('usuarioId', isEqualTo: deportistaId)
        .get();

    final inscritas = <Map<String, dynamic>>[];
    final interesadas = <Map<String, dynamic>>[];
    final cacheCarreras = <String, Carrera>{};

    for (final doc in snap.docs) {
      final data = doc.data();
      final carreraId = (data['carreraId'] ?? '').toString().trim();
      if (carreraId.isEmpty) continue;

      final estado = (data['estado'] ?? '').toString().trim().toLowerCase();
      final modalidadId =
          (data['modalidadId'] ?? data['idModalidad'] ?? '').toString().trim();

      Carrera? carrera = cacheCarreras[carreraId];
      if (carrera == null) {
        final carreraDoc =
            await _firestore.collection('carreras').doc(carreraId).get();
        if (carreraDoc.exists) {
          carrera = Carrera.fromFirestore(carreraDoc);
          cacheCarreras[carreraId] = carrera;
        }
      }

      if (carrera == null || !carrera.fecha.isAfter(finHoy)) continue;

      String nombreModalidad = '';
      if (modalidadId.isNotEmpty) {
        for (final mod in carrera.modalidades) {
          if (mod.id == modalidadId) {
            nombreModalidad =
                mod.nombre.isNotEmpty ? mod.nombre : "${mod.kilometros} km";
            break;
          }
        }
      }

      final entrada = <String, dynamic>{
        'carrera': carrera,
        'estado': estado,
        'modalidad': nombreModalidad,
      };

      if (estado == 'interesado') {
        interesadas.add(entrada);
      } else {
        inscritas.add(entrada);
      }
    }

    inscritas.sort((a, b) => (a['carrera'] as Carrera)
        .fecha
        .compareTo((b['carrera'] as Carrera).fecha));
    interesadas.sort((a, b) => (a['carrera'] as Carrera)
        .fecha
        .compareTo((b['carrera'] as Carrera).fecha));

    return {
      'inscritas': inscritas,
      'interesadas': interesadas,
    };
  }

  Future<void> actualizarPerfil({
    required String deportistaId,
    required String nombre,
    required String apellidos,
    required String localidad,
    required DateTime fechaNacimiento,
    required String categoriaFavorita,
    String? foto,
    required List<String> deportes,
    String? stravaUrl,
    String? instagramUrl,
    String? utmbUrl,
    required bool comparteCoche,
    required bool comparteAlojamiento,
  }) async {
    await _firestore.collection('usuarios').doc(deportistaId).update({
      'nombre': nombre.trim(),
      'apellidos': apellidos.trim(),
      'localidad': localidad.trim(),
      'fechaNacimiento': Timestamp.fromDate(fechaNacimiento),
      'categoriaFavorita': categoriaFavorita,
      'foto': foto,
      'deportes': deportes,
      'stravaUrl': (stravaUrl == null || stravaUrl.trim().isEmpty)
          ? null
          : stravaUrl.trim(),
      'instagramUrl': (instagramUrl == null || instagramUrl.trim().isEmpty)
          ? null
          : instagramUrl.trim(),
      'utmbUrl': (utmbUrl == null || utmbUrl.trim().isEmpty)
          ? null
          : utmbUrl.trim(),
      'comparteCoche': comparteCoche,
      'comparteAlojamiento': comparteAlojamiento,
    });
  }

  // ✅ AUDITORÍA: cambio de rol
  Future<void> actualizarRol(String deportistaId, RolUsuario nuevoRol) async {
    final anterior = await obtenerPorId(deportistaId);
    final rolAnterior = anterior?.rol.name ?? 'desconocido';

    await _firestore.collection('usuarios').doc(deportistaId).update({
      'rol': nuevoRol.name,
    });

    await AuditoriaService().registrar(
      accion: 'rol_cambiado',
      entidad: 'usuario',
      entidadId: deportistaId,
      detalles: {
        'antes': rolAnterior,
        'despues': nuevoRol.name,
      },
    );
  }

  Future<Deportista?> cambiarRolYRecargar(
    String deportistaId,
    RolUsuario nuevoRol,
  ) async {
    await actualizarRol(deportistaId, nuevoRol);
    return obtenerPorId(deportistaId);
  }

  bool tienePermisosAdmin(Deportista? deportista) {
    if (deportista == null) return false;
    return deportista.rol == RolUsuario.administrador ||
        deportista.rol == RolUsuario.superAdministrador ||
        deportista.rol == RolUsuario.desarrollador;
  }

  String normalizarClaveCategoria(dynamic valor) {
    if (valor == null) return '';
    if (valor is CategoriaTrail) return valor.name;
    final texto = valor.toString();
    return texto.contains('.') ? texto.split('.').last : texto;
  }

  String traducirCategoriaFavorita(BuildContext context, dynamic valor) {
    if (valor is CategoriaTrail) return valor.nombreTraducido(context);

    final clave = normalizarClaveCategoria(valor);
    for (final cat in CategoriaTrail.values) {
      if (cat.name == clave) return cat.nombreTraducido(context);
    }

    switch (clave) {
      case 'kilometroVertical':
        return context.l10n.filtroKilometroVertical;
      case 'trailCorto':
        return context.l10n.filtroTrailCorto;
      case 'trailMedio':
        return context.l10n.filtroTrailMedio;
      case 'maratonMontana':
        return context.l10n.filtroMaratonMontana;
      case 'trailLargo':
        return context.l10n.filtroTrailLargo;
      case 'ultraMedium':
        return context.l10n.filtroUltraMedium;
      case 'ultraLong':
        return context.l10n.filtroUltraLong;
      case 'ultraXL':
        return context.l10n.filtroUltraXL;
      default:
        return clave;
    }
  }

  // ============================================
  // GESTIÓN DE USUARIOS (desarrollador / superAdmin)
  // ============================================

  // ✅ AUDITORÍA: desactivar
  Future<void> desactivarDeportista(String deportistaId) async {
    await _firestore.collection('usuarios').doc(deportistaId).update({
      'activo': false,
    });
    await AuditoriaService().registrar(
      accion: 'usuario_desactivado',
      entidad: 'usuario',
      entidadId: deportistaId,
    );
  }

  // ✅ AUDITORÍA: activar
  Future<void> activarDeportista(String deportistaId) async {
    await _firestore.collection('usuarios').doc(deportistaId).update({
      'activo': true,
    });
    await AuditoriaService().registrar(
      accion: 'usuario_activado',
      entidad: 'usuario',
      entidadId: deportistaId,
    );
  }

  bool puedeGestionarUsuarios(Deportista? deportista) {
    if (deportista == null) return false;
    return deportista.rol == RolUsuario.desarrollador ||
        deportista.rol == RolUsuario.superAdministrador;
  }

  bool puedeGestionarA(Deportista? actual, Deportista? otro) {
    if (actual == null || otro == null) return false;
    if (puedeGestionarUsuarios(actual)) return true;
    return actual.id == otro.id;
  }

  String? obtenerActualId() => _auth.currentUser?.uid;

  // ============================================
  // HISTORIAL DE ACTIVIDAD
  // ============================================

  Future<void> actualizarUltimaSesion() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;
    try {
      await _firestore.collection('usuarios').doc(uid).update({
        'ultimaSesion': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error actualizando ultimaSesion: $e');
    }
  }

  Future<Map<String, dynamic>> obtenerHistorial(String deportistaId) async {
    final deportista = await obtenerPorId(deportistaId);
    if (deportista == null) {
      return {
        'fechaRegistro': null,
        'ultimaSesion': null,
        'carrerasInscritas': <Map<String, dynamic>>[],
        'pedidos': <Pedido>[],
      };
    }

    final inscripciones = await _firestore
        .collection('inscripciones')
        .where('usuarioId', isEqualTo: deportistaId)
        .get();

    final carrerasInscritas = <Map<String, dynamic>>[];
    final cacheCarreras = <String, Carrera>{};

    for (final doc in inscripciones.docs) {
      final data = doc.data();
      final carreraId = (data['carreraId'] ?? '').toString().trim();
      if (carreraId.isEmpty) continue;

      final estado = (data['estado'] ?? '').toString().trim().toLowerCase();
      final modalidadId =
          (data['modalidadId'] ?? data['idModalidad'] ?? '').toString().trim();

      if (estado != 'inscrito') continue;

      Carrera? carrera = cacheCarreras[carreraId];
      if (carrera == null) {
        final carreraDoc =
            await _firestore.collection('carreras').doc(carreraId).get();
        if (carreraDoc.exists) {
          carrera = Carrera.fromFirestore(carreraDoc);
          cacheCarreras[carreraId] = carrera;
        }
      }
      if (carrera == null) continue;

      String nombreModalidad = '';
      if (modalidadId.isNotEmpty) {
        for (final mod in carrera.modalidades) {
          if (mod.id == modalidadId) {
            nombreModalidad =
                mod.nombre.isNotEmpty ? mod.nombre : "${mod.kilometros} km";
            break;
          }
        }
      }

      carrerasInscritas.add({
        'carrera': carrera,
        'modalidad': nombreModalidad,
        'estado': estado,
      });
    }

    carrerasInscritas.sort((a, b) => (b['carrera'] as Carrera)
        .fecha
        .compareTo((a['carrera'] as Carrera).fecha));

    final pedidosSnap = await _firestore
        .collection('pedidos')
        .where('usuarioId', isEqualTo: deportistaId)
        .get();

    final pedidos = pedidosSnap.docs
        .map((doc) => Pedido.fromFirestore(doc))
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    return {
      'fechaRegistro': deportista.fechaRegistro,
      'ultimaSesion': deportista.ultimaSesion,
      'carrerasInscritas': carrerasInscritas,
      'pedidos': pedidos,
    };
  }
}