import 'package:cloud_firestore/cloud_firestore.dart';

class ModalidadCarrera {
  final String id;
  final String nombre;
  final double distanciaKm;
  final int desnivelPositivo;

  ModalidadCarrera({
    required this.id,
    required this.nombre,
    required this.distanciaKm,
    required this.desnivelPositivo,
  });

  double get kilometros => distanciaKm;

  factory ModalidadCarrera.fromMap(Map<String, dynamic> map) {
    final kmRaw = map['distanciaKm'] ?? map['kilometros'] ?? map['distancia'];
    final kmVal = kmRaw is num
        ? kmRaw.toDouble()
        : double.tryParse(kmRaw?.toString() ?? '') ?? 0.0;

    final desnivelRaw = map['desnivelPositivo'] ?? map['desnivel'];
    final desnivelVal = desnivelRaw is num
        ? desnivelRaw.toInt()
        : int.tryParse(desnivelRaw?.toString() ?? '') ?? 0;

    return ModalidadCarrera(
      id: (map['id'] ?? '').toString(),
      nombre: (map['nombre'] ?? '').toString(),
      distanciaKm: kmVal,
      desnivelPositivo: desnivelVal,
    );
  }
}

class Carrera {
  final String id;
  final String nombre;
  final DateTime fecha;
  final String lugar;
  final String localidad;
  final String provincia;
  final String pais;
  final String organizador;
  final String webOficial;
  final String? bannerUrl;
  final String descripcion;
  final String estado;
  final bool validada;
  final bool itra;
  final bool utmb;
  final bool campeonatoGalicia;
  final bool campeonatoGaliciaMontana;
  final bool campeonatoEspana;
  final bool campeonatoEspanaMontana;
  final List<ModalidadCarrera> modalidades;
  final String creadaPor;
  final DateTime fechaCreacion;
  final DateTime ultimaActualizacion;

  Carrera({
    required this.id,
    required this.nombre,
    required this.fecha,
    required this.lugar,
    required this.localidad,
    required this.provincia,
    required this.pais,
    required this.organizador,
    required this.webOficial,
    this.bannerUrl,
    required this.descripcion,
    required this.estado,
    required this.validada,
    this.itra = false,
    this.utmb = false,
    this.campeonatoGalicia = false,
    this.campeonatoGaliciaMontana = false,
    this.campeonatoEspana = false,
    this.campeonatoEspanaMontana = false,
    this.modalidades = const [],
    required this.creadaPor,
    required this.fechaCreacion,
    required this.ultimaActualizacion,
  });

  factory Carrera.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawModalidades = data['modalidades'];
    final modalidadesList = <ModalidadCarrera>[];

    if (rawModalidades is List) {
      for (final item in rawModalidades) {
        if (item is Map) {
          modalidadesList.add(
            ModalidadCarrera.fromMap(Map<String, dynamic>.from(item)),
          );
        } else if (item != null) {
          modalidadesList.add(
            ModalidadCarrera(
              id: item.toString(),
              nombre: item.toString(),
              distanciaKm: 0.0,
              desnivelPositivo: 0,
            ),
          );
        }
      }
    }

    final banner = data['bannerUrl'] as String?;

    return Carrera(
      id: doc.id,
      nombre: (data['nombre'] ?? '').toString(),
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lugar: (data['lugar'] ?? '').toString(),
      localidad: (data['localidad'] ?? data['lugar'] ?? '').toString(),
      provincia: (data['provincia'] ?? '').toString(),
      pais: (data['pais'] ?? '').toString(),
      organizador: (data['organizador'] ?? '').toString(),
      webOficial: (data['webOficial'] ?? '').toString(),
      bannerUrl: (banner != null && banner.isNotEmpty) ? banner : null,
      descripcion: (data['descripcion'] ?? '').toString(),
      estado: (data['estado'] ?? '').toString(),
      validada: data['validada'] ?? false,
      itra: data['itra'] ?? false,
      utmb: data['utmb'] ?? false,
      campeonatoGalicia: data['campeonatoGalicia'] ?? false,
      campeonatoGaliciaMontana: data['campeonatoGaliciaMontana'] ?? false,
      campeonatoEspana: data['campeonatoEspana'] ?? false,
      campeonatoEspanaMontana: data['campeonatoEspanaMontana'] ?? false,
      modalidades: modalidadesList,
      creadaPor: (data['creadaPor'] ?? '').toString(),
      fechaCreacion:
          (data['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
      ultimaActualizacion:
          (data['ultimaActualizacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}