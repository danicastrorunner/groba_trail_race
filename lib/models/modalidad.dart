class Modalidad {
  final String id;
  final String nombre;
  final double distanciaKm;
  final int desnivelPositivo;

  Modalidad({
    required this.id,
    required this.nombre,
    required this.distanciaKm,
    required this.desnivelPositivo,
  });

  double get kilometros => distanciaKm;

  factory Modalidad.fromMap(Map<String, dynamic> map) {
    final kmRaw = map['distanciaKm'] ?? map['kilometros'] ?? map['distancia'];
    final kmVal = kmRaw is num
        ? kmRaw.toDouble()
        : double.tryParse(kmRaw?.toString() ?? '') ?? 0.0;

    final desnivelRaw = map['desnivelPositivo'] ?? map['desnivel'];
    final desnivelVal = desnivelRaw is num
        ? desnivelRaw.toInt()
        : int.tryParse(desnivelRaw?.toString() ?? '') ?? 0;

    return Modalidad(
      id: (map['id'] ?? '').toString(),
      nombre: (map['nombre'] ?? '').toString(),
      distanciaKm: kmVal,
      desnivelPositivo: desnivelVal,
    );
  }
}