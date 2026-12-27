import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/log_auditoria.dart';

class AuditoriaService {
  static final AuditoriaService _instance = AuditoriaService._();
  factory AuditoriaService() => _instance;
  AuditoriaService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Registra una acción en el log.
  /// Obtiene automáticamente el usuario actual y su nombre.
  Future<void> registrar({
    required String accion,
    required String entidad,
    required String entidadId,
    Map<String, dynamic> detalles = const {},
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Obtener el nombre del usuario actual
      String usuarioNombre = user.email ?? 'Usuario';
      try {
        final doc =
            await _db.collection('usuarios').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data();
          usuarioNombre =
              '${data?['nombre'] ?? ''} ${data?['apellidos'] ?? ''}'.trim();
          if (usuarioNombre.isEmpty) {
            usuarioNombre = user.email ?? 'Usuario';
          }
        }
      } catch (_) {}

      final log = LogAuditoria(
        id: '',
        fecha: DateTime.now(),
        usuarioId: user.uid,
        usuarioNombre: usuarioNombre,
        accion: accion,
        entidad: entidad,
        entidadId: entidadId,
        detalles: detalles,
      );

      await _db.collection('auditoria').add(log.toFirestore());
    } catch (e) {
      debugPrint('Error registrando auditoría: $e');
    }
  }

  /// Stream de todos los logs, ordenados por fecha descendente.
  Stream<List<LogAuditoria>> streamLogs({int limite = 100}) {
    return _db
        .collection('auditoria')
        .orderBy('fecha', descending: true)
        .limit(limite)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => LogAuditoria.fromFirestore(doc)).toList());
  }

  /// Elimina logs con más de X días de antigüedad.
  Future<void> limpiarLogs({int diasAntiguedad = 90}) async {
    try {
      final fechaLimite =
          DateTime.now().subtract(Duration(days: diasAntiguedad));
      final snapshot = await _db
          .collection('auditoria')
          .where('fecha', isLessThan: Timestamp.fromDate(fechaLimite))
          .get();

      final batch = _db.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error limpiando logs: $e');
    }
  }
}