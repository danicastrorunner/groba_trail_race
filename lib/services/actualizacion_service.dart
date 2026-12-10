import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ActualizacionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<DocumentSnapshot> escucharConfiguracionApp() {
    return _firestore.collection('configuracion').doc('app').snapshots();
  }

  Future<String> obtenerVersionInstalada() async {
    final info = await PackageInfo.fromPlatform();
    return info.version.trim();
  }

  List<int> _parsearPartesVersion(String version) {
    final sinBuild = version.split('+').first.trim();
    final trozos = sinBuild.split('.');
    final numeros = <int>[];

    for (final trozo in trozos) {
      final limpio = trozo.replaceAll(RegExp(r'[^0-9]'), '');
      numeros.add(int.tryParse(limpio) ?? 0);
    }

    while (numeros.length < 3) {
      numeros.add(0);
    }
    return numeros;
  }

  /// Devuelve:
  /// - `1` si `versionRemota` es mayor que `versionLocal`
  /// - `0` si son iguales
  /// - `-1` si `versionRemota` es menor que `versionLocal`
  int compararVersiones(String versionLocal, String versionRemota) {
    final local = _parsearPartesVersion(versionLocal);
    final remota = _parsearPartesVersion(versionRemota);

    for (var i = 0; i < 3; i++) {
      final nLocal = local[i];
      final nRemota = remota[i];
      if (nRemota > nLocal) return 1;
      if (nRemota < nLocal) return -1;
    }
    return 0;
  }
}