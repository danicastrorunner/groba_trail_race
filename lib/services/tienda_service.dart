import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';
import '../models/item_carrito.dart';
import '../models/pedido.dart';
import 'auditoria_service.dart';   // ✅ NUEVO

class TiendaService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------- PRODUCTOS ----------------

  Stream<List<Producto>> obtenerProductos({String? publico, String? tipo}) {
    return _db
        .collection('productos')
        .where('activo', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      var productos =
          snapshot.docs.map((doc) => Producto.fromFirestore(doc)).toList();

      if (publico != null && publico != 'todos') {
        productos = productos
            .where((p) =>
                p.publico.contains(publico) || p.publico.contains('unisex'))
            .toList();
      }

      if (tipo != null && tipo != 'todos') {
        productos = productos.where((p) => p.tipo.contains(tipo)).toList();
      }

      return productos;
    });
  }

  Stream<List<Producto>> obtenerTodosLosProductos() {
    return _db.collection('productos').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Producto.fromFirestore(doc)).toList());
  }

  Future<void> agregarProducto(Producto producto) async {
    await _db.collection('productos').add(producto.toFirestore());
  }

  Future<void> editarProducto(Producto producto) async {
    await _db
        .collection('productos')
        .doc(producto.id)
        .update(producto.toFirestore());
  }

  Future<void> eliminarProducto(String productoId) async {
    await _db.collection('productos').doc(productoId).update({'activo': false});
  }

  // ---------------- CARRITO ----------------

  Stream<List<ItemCarrito>> obtenerCarrito(String deportistaId) {
    return _db
        .collection('carritos')
        .doc(deportistaId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return <ItemCarrito>[];
      final data = snapshot.data() as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((item) =>
              ItemCarrito.fromFirestore(item as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> agregarAlCarrito(
      String deportistaId, ItemCarrito nuevoItem) async {
    final docRef = _db.collection('carritos').doc(deportistaId);
    final doc = await docRef.get();

    // ✅ Tipo correcto: List<Map<String, dynamic>>
    final List<Map<String, dynamic>> items = [];
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final rawItems = data['items'] as List<dynamic>? ?? [];
      items.addAll(
        rawItems.map((e) => Map<String, dynamic>.from(e as Map)),
      );
    }

    final index = items.indexWhere((item) =>
        item['productoId'] == nuevoItem.productoId &&
        item['talla'] == nuevoItem.talla);

    if (index != -1) {
      items[index]['cantidad'] =
          ((items[index]['cantidad'] ?? 1) as int) + nuevoItem.cantidad;
    } else {
      items.add(nuevoItem.toFirestore());
    }

    await docRef.set({'items': items}, SetOptions(merge: true));
  }

  Future<void> quitarDelCarrito(
      String deportistaId, String productoId, String? talla) async {
    final docRef = _db.collection('carritos').doc(deportistaId);
    final doc = await docRef.get();

    if (!doc.exists) return;

    final data = doc.data() as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    items.removeWhere(
        (item) => item['productoId'] == productoId && item['talla'] == talla);

    // ✅ set con merge evita error si el doc fue borrado mientras tanto
    await docRef.set({'items': items}, SetOptions(merge: true));
  }

  Future<void> vaciarCarrito(String deportistaId) async {
    await _db.collection('carritos').doc(deportistaId).delete();
  }

  // ---------------- PEDIDOS ----------------

  Future<void> crearPedido(Pedido pedido) async {
    // ✅ Transacción: leer stocks → crear pedido → reducir stock → vaciar carrito.
    // IMPORTANTE: TODAS las lecturas (transaction.get) van ANTES de cualquier
    // escritura (set/update/delete). Si se intercalan, Firestore lanza:
    // "Transactions require all reads to be executed before all writes".
    await _db.runTransaction((transaction) async {
      // 1️⃣ LECTURAS: leer todos los productos y guardar stock + cantidad
      final Map<DocumentReference, Map<String, int>> productosLeidos = {};
      for (final item in pedido.items) {
        final productoRef = _db.collection('productos').doc(item.productoId);
        final productoDoc = await transaction.get(productoRef);
        if (productoDoc.exists) {
          final stockActual =
              ((productoDoc.data()?['stock'] ?? 0) as num).toInt();
          productosLeidos[productoRef] = {
            'stock': stockActual,
            'cantidad': item.cantidad,
          };
        }
      }

      // 2️⃣ ESCRITURAS: ya no hay más lecturas a partir de aquí
      final pedidoRef = _db.collection('pedidos').doc();
      transaction.set(pedidoRef, pedido.toFirestore());

      for (final entry in productosLeidos.entries) {
        final stockActual = entry.value['stock']!;
        final cantidad = entry.value['cantidad']!;
        final nuevoStock = (stockActual - cantidad).clamp(0, 9999);
        transaction.update(entry.key, {'stock': nuevoStock});
      }

      final carritoRef =
          _db.collection('carritos').doc(pedido.deportistaId);
      transaction.delete(carritoRef);
    });
  }

  Stream<List<Pedido>> obtenerPedidosDeportista(String deportistaId) {
    return _db
        .collection('pedidos')
        .where('usuarioId', isEqualTo: deportistaId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Pedido.fromFirestore(doc)).toList());
  }

  Stream<List<Pedido>> obtenerPedidosUsuario(String deportistaId) =>
      obtenerPedidosDeportista(deportistaId);

  Stream<List<Pedido>> obtenerTodosLosPedidos() {
    return _db
        .collection('pedidos')
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Pedido.fromFirestore(doc)).toList());
  }

  Future<void> cambiarEstadoPedido(String pedidoId, String nuevoEstado) async {
    final pedidoRef = _db.collection('pedidos').doc(pedidoId);
    final pedidoDoc = await pedidoRef.get();
    final estadoAnterior =
        pedidoDoc.exists ? (pedidoDoc.data()?['estado'] ?? '').toString() : '';

    await pedidoRef.update({'estado': nuevoEstado});

    await AuditoriaService().registrar(
      accion: 'pedido_estado_cambiado',
      entidad: 'pedido',
      entidadId: pedidoId,
      detalles: {
        'antes': estadoAnterior,
        'despues': nuevoEstado,
      },
    );
  }

  Future<void> reducirStockPedido(Pedido pedido) async {
    final batch = _db.batch();
    for (final item in pedido.items) {
      final productoRef = _db.collection('productos').doc(item.productoId);
      final productoDoc = await productoRef.get();
      if (productoDoc.exists) {
        final stockActual =
            ((productoDoc.data()?['stock'] ?? 0) as num).toInt();
        final nuevoStock = (stockActual - item.cantidad).clamp(0, 9999);
        batch.update(productoRef, {'stock': nuevoStock});
      }
    }
    await batch.commit();
  }
}