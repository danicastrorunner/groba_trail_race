import 'package:cloud_firestore/cloud_firestore.dart';

class Producto {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;
  final List<String> tallas;
  final String imagenUrl;
  final List<String> publico;
  final List<String> tipo;
  final bool activo;

  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
    required this.tallas,
    required this.imagenUrl,
    required this.publico,
    required this.tipo,
    required this.activo,
  });

  factory Producto.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return Producto(
      id: doc.id,
      nombre: data['nombre']?.toString() ?? '',
      descripcion: data['descripcion']?.toString() ?? '',
      precio: (data['precio'] is num) ? (data['precio'] as num).toDouble() : 0.0,
      stock: (data['stock'] is num) ? (data['stock'] as num).toInt() : 0,
      tallas: data['tallas'] != null ? List<String>.from(data['tallas']) : [],
      imagenUrl: data['imagenUrl']?.toString() ?? '',
      publico: data['publico'] != null ? List<String>.from(data['publico']) : [],
      tipo: data['tipo'] != null ? List<String>.from(data['tipo']) : [],
      activo: data['activo'] == true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'tallas': tallas,
      'imagenUrl': imagenUrl,
      'publico': publico,
      'tipo': tipo,
      'activo': activo,
    };
  }
}