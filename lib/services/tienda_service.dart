import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';
import '../models/item_carrito.dart';
import '../models/pedido.dart';

class TiendaService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==========================================
  // PRODUCTOS
  // ==========================================

  /// Stream de productos activos (opcionalmente filtrados por público y tipo).
  Stream<List<Producto>> obtenerProductos({String? publico, String? tipo}) {
    // Traemos todos los productos activos de Firestore
    return _db.collection('productos').where('activo', isEqualTo: true).snapshots().map((snapshot) {
      // Convertimos a lista de Producto
      var productos = snapshot.docs.map((doc) => Producto.fromFirestore(doc)).toList();

      // Filtramos por público (incluyendo unisex)
      if (publico != null && publico != 'todos') {
        productos = productos.where((p) => 
          p.publico.contains(publico) || p.publico.contains('unisex')
        ).toList();
      }

      // Filtramos por tipo
      if (tipo != null && tipo != 'todos') {
        productos = productos.where((p) => p.tipo.contains(tipo)).toList();
      }

      return productos;
    });
  }

  /// Stream de todos los productos (para el panel de admin).
  Stream<List<Producto>> obtenerTodosLosProductos() {
    return _db.collection('productos').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Producto.fromFirestore(doc)).toList());
  }

  /// Añadir un producto nuevo.
  Future<void> agregarProducto(Producto producto) async {
    await _db.collection('productos').add(producto.toFirestore());
  }

  /// Editar un producto existente.
  Future<void> editarProducto(Producto producto) async {
    await _db.collection('productos').doc(producto.id).update(producto.toFirestore());
  }

  /// Eliminar (o desactivar) un producto.
  Future<void> eliminarProducto(String productoId) async {
    await _db.collection('productos').doc(productoId).update({'activo': false});
  }

  // ==========================================
  // CARRITO
  // ==========================================

  /// Obtener el carrito de un usuario.
  Stream<List<ItemCarrito>> obtenerCarrito(String usuarioId) {
    return _db
        .collection('carritos')
        .doc(usuarioId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return [];
      final data = snapshot.data() as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((item) => ItemCarrito.fromFirestore(item as Map<String, dynamic>))
          .toList();
    });
  }

  /// Añadir un item al carrito (o sumar cantidad si ya existe).
  Future<void> agregarAlCarrito(String usuarioId, ItemCarrito nuevoItem) async {
    final docRef = _db.collection('carritos').doc(usuarioId);
    final doc = await docRef.get();

    List<Map<String, dynamic>> items = [];
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      items = List<Map<String, dynamic>>.from(data['items'] ?? []);
    }

    // Buscar si ya existe el mismo producto + talla
    final index = items.indexWhere((item) =>
        item['productoId'] == nuevoItem.productoId && item['talla'] == nuevoItem.talla);

    if (index != -1) {
      items[index]['cantidad'] = (items[index]['cantidad'] ?? 1) + nuevoItem.cantidad;
    } else {
      items.add(nuevoItem.toFirestore());
    }

    await docRef.set({'items': items}, SetOptions(merge: true));
  }

  /// Quitar un item del carrito.
  Future<void> quitarDelCarrito(String usuarioId, String productoId, String? talla) async {
    final docRef = _db.collection('carritos').doc(usuarioId);
    final doc = await docRef.get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final items = List<Map<String, dynamic>>.from(data['items'] ?? []);
      items.removeWhere((item) => item['productoId'] == productoId && item['talla'] == talla);
      await docRef.update({'items': items});
    }
  }

  /// Vaciar el carrito.
  Future<void> vaciarCarrito(String usuarioId) async {
    await _db.collection('carritos').doc(usuarioId).delete();
  }

  // ==========================================
  // PEDIDOS
  // ==========================================

  /// Crear un pedido y vaciar el carrito.
  Future<void> crearPedido(Pedido pedido) async {
    await _db.collection('pedidos').add(pedido.toFirestore());
    await vaciarCarrito(pedido.usuarioId);
  }

  /// Obtener los pedidos de un usuario (historial).
  Stream<List<Pedido>> obtenerPedidosUsuario(String usuarioId) {
    return _db
        .collection('pedidos')
        .where('usuarioId', isEqualTo: usuarioId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Pedido.fromFirestore(doc)).toList());
  }

  /// Obtener todos los pedidos (para el panel de admin).
  Stream<List<Pedido>> obtenerTodosLosPedidos() {
    return _db
        .collection('pedidos')
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Pedido.fromFirestore(doc)).toList());
  }

  /// Cambiar el estado de un pedido.
  Future<void> cambiarEstadoPedido(String pedidoId, String nuevoEstado) async {
    await _db.collection('pedidos').doc(pedidoId).update({'estado': nuevoEstado});
  }

  /// Reducir el stock de los productos de un pedido (al marcarlo como pagado).
  Future<void> reducirStockPedido(Pedido pedido) async {
    for (final item in pedido.items) {
      final productoRef = _db.collection('productos').doc(item.productoId);
      final productoDoc = await productoRef.get();
      if (productoDoc.exists) {
        final stockActual = (productoDoc.data()?['stock'] ?? 0) as int;
        final nuevoStock = (stockActual - item.cantidad).clamp(0, 9999);
        await productoRef.update({'stock': nuevoStock});
      }
    }
  }
}