import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/colores.dart';
import '../models/item_carrito.dart';
import '../services/tienda_service.dart';
import '../utils/extensions.dart';
import 'pantalla_checkout.dart';

class PantallaCarrito extends StatefulWidget {
  const PantallaCarrito({super.key});

  @override
  State<PantallaCarrito> createState() => _PantallaCarritoState();
}

class _PantallaCarritoState extends State<PantallaCarrito> {
  final TiendaService _tiendaService = TiendaService();
  final user = FirebaseAuth.instance.currentUser;

  Future<void> _quitarItem(String productoId, String? talla) async {
    if (user == null) return;
    await _tiendaService.quitarDelCarrito(user!.uid, productoId, talla);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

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
                      context.l10n.miCarrito,
                      style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: StreamBuilder<List<ItemCarrito>>(
                  stream: _tiendaService.obtenerCarrito(user?.uid ?? ''),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator(color: colorTexto));
                    }

                    final items = snapshot.data ?? [];

                    if (items.isEmpty) {
                      return Center(
                        child: Text(
                          context.l10n.carritoVacio,
                          style: TextStyle(color: colorTexto, fontSize: 16),
                        ),
                      );
                    }

                    double total = 0;
                    for (final item in items) {
                      total += item.precio * item.cantidad;
                    }

                    return Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(20),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return Card(
                                color: Theme.of(context).colorScheme.surface,
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  title: Text(item.nombre, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                  subtitle: Text(
                                    context.l10n.tallaLabel(
                                      item.talla ?? context.l10n.tallaUnica,
                                      item.cantidad,
                                      item.precio.toStringAsFixed(2),
                                    ),
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7)),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _quitarItem(item.productoId, item.talla),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(20),
                          color: Theme.of(context).colorScheme.surface,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(context.l10n.total, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).colorScheme.onSurface)),
                                  Text("${total.toStringAsFixed(2)} €", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colores.principal)),
                                ],
                              ),
                              const SizedBox(height: 15),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PantallaCheckout(items: items, total: total),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colores.principal,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(context.l10n.tramitarPedido, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}