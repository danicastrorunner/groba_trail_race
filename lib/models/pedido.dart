import 'package:cloud_firestore/cloud_firestore.dart';
import 'item_carrito.dart';

class Pedido {
  final String id;
  final String deportistaId;
  final DateTime fecha;
  final double total;
  final String estado; // pendiente, pagado, enviado, entregado, cancelado
  final String metodoPago; // bizum, tarjeta, etc.
  final Map<String, String> direccionEnvio; // nombre, direccion, localidad, cp, telefono
  final List<ItemCarrito> items;

  Pedido({
    required this.id,
    required this.deportistaId,
    required this.fecha,
    required this.total,
    required this.estado,
    required this.metodoPago,
    required this.direccionEnvio,
    required this.items,
  });

  factory Pedido.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Pedido(
      id: doc.id,
      deportistaId: data['usuarioId'] ?? '',
      fecha: (data['fecha'] as Timestamp).toDate(),
      total: (data['total'] ?? 0).toDouble(),
      estado: data['estado'] ?? 'pendiente',
      metodoPago: data['metodoPago'] ?? 'bizum',
      direccionEnvio: Map<String, String>.from(data['direccionEnvio'] ?? {}),
      items: (data['items'] as List<dynamic>? ?? [])
          .map((item) => ItemCarrito.fromFirestore(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'usuarioId': deportistaId,
      'fecha': Timestamp.fromDate(fecha),
      'total': total,
      'estado': estado,
      'metodoPago': metodoPago,
      'direccionEnvio': direccionEnvio,
      'items': items.map((item) => item.toFirestore()).toList(),
    };
  }
}