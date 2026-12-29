import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';   // ✅ NUEVO

import '../config/colores.dart';
import '../models/producto.dart';
import '../models/item_carrito.dart';
import '../services/tienda_service.dart';
import '../utils/extensions.dart';

class PantallaDetalleProducto extends StatefulWidget {
  final Producto producto;

  const PantallaDetalleProducto({super.key, required this.producto});

  @override
  State<PantallaDetalleProducto> createState() => _PantallaDetalleProductoState();
}

class _PantallaDetalleProductoState extends State<PantallaDetalleProducto> {
  final TiendaService _tiendaService = TiendaService();
  String? _tallaSeleccionada;

  @override
  void initState() {
    super.initState();
    if (widget.producto.tallas.isNotEmpty) {
      _tallaSeleccionada = widget.producto.tallas.first;
    }
  }

  Future<void> _agregarAlCarrito() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (widget.producto.tallas.isNotEmpty && _tallaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.seleccionaTalla)),
      );
      return;
    }

    final item = ItemCarrito(
      productoId: widget.producto.id,
      nombre: widget.producto.nombre,
      precio: widget.producto.precio,
      talla: _tallaSeleccionada,
    );

    await _tiendaService.agregarAlCarrito(user.uid, item);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.productoAnadido(widget.producto.nombre))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final p = widget.producto;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colores.fondo1, Colores.fondo2, Colores.fondo3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      context.l10n.detalleProducto,
                      style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // --- IMAGEN ---
                    Container(
                      height: 250,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: p.imagenUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: CachedNetworkImage(
                                imageUrl: p.imagenUrl,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (_, __, ___) => Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 80,
                                    color: colorTexto.withValues(alpha: 0.3),
                                  ),
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(Icons.image, size: 80, color: colorTexto.withValues(alpha: 0.3)),
                            ),
                    ),
                    const SizedBox(height: 20),

                    // --- NOMBRE Y PRECIO ---
                    Text(
                      p.nombre,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorTexto),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "${p.precio.toStringAsFixed(2)} €",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colores.principal),
                    ),
                    const SizedBox(height: 20),

                    // --- DESCRIPCIÓN ---
                    Text(
                      p.descripcion,
                      style: TextStyle(fontSize: 16, color: colorTexto.withValues(alpha: 0.8), height: 1.5),
                    ),
                    const SizedBox(height: 20),

                    // --- TALLAS ---
                    if (p.tallas.isNotEmpty) ...[
                      Text(context.l10n.tallasDisponibles, style: TextStyle(fontWeight: FontWeight.bold, color: colorTexto)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: p.tallas.map((talla) {
                          final seleccionada = _tallaSeleccionada == talla;
                          return OutlinedButton(
                            onPressed: () => setState(() => _tallaSeleccionada = talla),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: seleccionada ? Colores.principal : Colors.transparent,
                              foregroundColor: seleccionada ? Colors.white : colorTexto,
                              side: BorderSide(color: seleccionada ? Colores.principal : colorTexto),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            child: Text(talla),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // --- STOCK ---
                    Text(
                      context.l10n.stockUnidades(p.stock),
                      style: TextStyle(
                        fontSize: 14,
                        color: p.stock > 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // --- BOTÓN AÑADIR AL CARRITO ---
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: p.stock > 0 ? _agregarAlCarrito : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? Colors.white : Colores.fondo,
                          foregroundColor: isDark ? Colors.black : Colores.principal,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.shopping_cart),
                        label: Text(
                          p.stock > 0 ? context.l10n.anadirAlCarrito : context.l10n.agotado,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}