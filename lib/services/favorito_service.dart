import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/favorito.dart';

class FavoritoService {
  static final FavoritoService _instance = FavoritoService._();
  factory FavoritoService() => _instance;
  FavoritoService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  /// Añade una carrera a favoritos.
  Future<void> agregar(String carreraId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;

    final id = Favorito.generarId(uid, carreraId);
    final fav = Favorito(
      id: id,
      usuarioId: uid,
      carreraId: carreraId,
      fecha: DateTime.now(),
    );
    await _db.collection('favoritos').doc(id).set(fav.toFirestore());
  }

  /// Quita una carrera de favoritos.
  Future<void> quitar(String carreraId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    final id = Favorito.generarId(uid, carreraId);
    await _db.collection('favoritos').doc(id).delete();
  }

  /// Comprueba si una carrera es favorita del usuario actual.
  Future<bool> esFavorita(String carreraId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;
    final id = Favorito.generarId(uid, carreraId);
    final doc = await _db.collection('favoritos').doc(id).get();
    return doc.exists;
  }

  /// Stream con el Set de IDs de carreras favoritas del usuario actual.
  Stream<Set<String>> streamFavoritos() {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return Stream.value(<String>{});
    return _db
        .collection('favoritos')
        .where('usuarioId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => (doc.data()['carreraId'] ?? '').toString())
            .where((id) => id.isNotEmpty)
            .toSet());
  }

  /// Lista de IDs de carreras favoritas del usuario actual.
  Future<List<String>> obtenerFavoritos() async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return [];
    final snap = await _db
        .collection('favoritos')
        .where('usuarioId', isEqualTo: uid)
        .get();
    return snap.docs
        .map((doc) => (doc.data()['carreraId'] ?? '').toString())
        .where((id) => id.isNotEmpty)
        .toList();
  }
}