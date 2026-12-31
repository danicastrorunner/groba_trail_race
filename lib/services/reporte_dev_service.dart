import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../models/reporte_dev.dart';

class ReporteDevService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Crea un nuevo reporte. Si se pasa `imagen`, la sube a Storage y guarda
  /// la URL en el reporte. (Móvil)
  Future<void> crearReporte(ReporteDev reporte, {File? imagen}) async {
    String? imagenUrl;

    if (imagen != null) {
      try {
        final extension = imagen.path.split('.').last;
        final nombreArchivo =
            'reporte_${DateTime.now().millisecondsSinceEpoch}.$extension';
        final ref = _storage.ref().child('reportes_dev/$nombreArchivo');
        await ref.putFile(imagen);
        imagenUrl = await ref.getDownloadURL();
      } catch (e) {
        debugPrint('Error subiendo imagen: $e');
        // No bloqueamos el reporte si falla la imagen
      }
    }

    final reporteConImagen = reporte.copyWith(imagenUrl: imagenUrl);
    await _db.collection('reportes_dev').add(reporteConImagen.toFirestore());
  }

  /// ✅ NUEVO: Crea un reporte desde bytes (para web).
  Future<void> crearReporteBytes(
    ReporteDev reporte, {
    Uint8List? bytes,
  }) async {
    String? imagenUrl;

    if (bytes != null) {
      try {
        final ref = _storage.ref().child(
              'reportes_dev/reporte_${DateTime.now().millisecondsSinceEpoch}.jpg',
            );
        await ref.putData(bytes);
        imagenUrl = await ref.getDownloadURL();
      } catch (e) {
        debugPrint('Error subiendo imagen (bytes): $e');
      }
    }

    final reporteConImagen = reporte.copyWith(imagenUrl: imagenUrl);
    await _db.collection('reportes_dev').add(reporteConImagen.toFirestore());
  }

  /// Stream de todos los reportes, ordenados por fecha descendente.
  Stream<List<ReporteDev>> streamTodos() {
    return _db
        .collection('reportes_dev')
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReporteDev.fromFirestore(doc)).toList());
  }

  /// Stream de los reportes de un usuario concreto, ordenados por fecha descendente.
  Stream<List<ReporteDev>> streamMisReportes(String usuarioId) {
    return _db
        .collection('reportes_dev')
        .where('usuarioId', isEqualTo: usuarioId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReporteDev.fromFirestore(doc)).toList());
  }

  /// Cambia el estado de un reporte.
  Future<void> cambiarEstado(
    String id,
    String estado, {
    String? respuesta,
  }) async {
    final data = <String, dynamic>{'estado': estado};
    if (respuesta != null) data['respuesta'] = respuesta;
    await _db.collection('reportes_dev').doc(id).update(data);
  }

  /// Elimina un reporte (y su imagen si la tiene).
  Future<void> eliminar(String id) async {
    final doc = await _db.collection('reportes_dev').doc(id).get();
    if (doc.exists) {
      final data = doc.data();
      final imagenUrl = data?['imagenUrl'] as String?;
      if (imagenUrl != null && imagenUrl.isNotEmpty) {
        try {
          await _storage.refFromURL(imagenUrl).delete();
        } catch (e) {
          debugPrint('Error eliminando imagen: $e');
        }
      }
      await _db.collection('reportes_dev').doc(id).delete();
    }
  }
}