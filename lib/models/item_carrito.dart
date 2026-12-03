class ItemCarrito {
  final String productoId;
  final String nombre;
  final double precio;
  final String? talla;
  int cantidad;

  ItemCarrito({
    required this.productoId,
    required this.nombre,
    required this.precio,
    this.talla,
    this.cantidad = 1,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'productoId': productoId,
      'nombre': nombre,
      'precio': precio,
      'talla': talla,
      'cantidad': cantidad,
    };
  }

  factory ItemCarrito.fromFirestore(Map<String, dynamic> data) {
    return ItemCarrito(
      productoId: data['productoId'] ?? '',
      nombre: data['nombre'] ?? '',
      precio: (data['precio'] ?? 0).toDouble(),
      talla: data['talla'],
      cantidad: data['cantidad'] ?? 1,
    );
  }
}