import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/carrera.dart';

class CarreraService {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Carrera>> obtenerTodas() async {

    final snapshot = await _firestore
      .collection('carreras')
      .where(
        'fecha',
        isGreaterThanOrEqualTo: Timestamp.now(),
      )
      .orderBy('fecha')
      .get();

    return snapshot.docs.map((doc) {

      return Carrera.fromFirestore(doc);

    }).toList();

  }

}
