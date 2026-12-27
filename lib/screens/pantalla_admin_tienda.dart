import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../models/producto.dart';
import '../models/pedido.dart';
import '../services/tienda_service.dart';
import '../utils/extensions.dart';
import 'pantalla_formulario_producto.dart';
import 'pantalla_detalle_pedido.dart';

class PantallaAdminTienda extends StatefulWidget {
  const PantallaAdminTienda({super.key});

  @override
  State<PantallaAdminTienda> createState() => _PantallaAdminTiendaState();
}

class _PantallaAdminTiendaState extends State<PantallaAdminTienda> with SingleTickerProviderStateMixin {
  final TiendaService _tiendaService = TiendaService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
              // --- CABECERA CON CONTADOR DE PEDIDOS PENDIENTES ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      context.l10n.administrarTienda,
                      style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    StreamBuilder<List<Pedido>>(
                      stream: _tiendaService.obtenerTodosLosPedidos(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        final pendientes = snapshot.data!.where((p) => p.estado == 'pendiente').length;
                        if (pendientes == 0) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.notifications, color: Colors.white, size: 16),
                              const SizedBox(width: 5),
                              Text(
                                context.l10n.pedidosPendientes(pendientes),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // --- TABS ---
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: Colores.principal,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: isDark ? Colors.white : Colors.black,
                  tabs: [
                    Tab(text: context.l10n.productos),
                    Tab(text: context.l10n.pedidos),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // --- CONTENIDO ---
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _ListaProductosAdmin(),
                    _ListaPedidosAdmin(),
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

// ==========================================
// PESTAÑA 1: GESTIÓN DE PRODUCTOS
// ==========================================
class _ListaProductosAdmin extends StatefulWidget {
  @override
  State<_ListaProductosAdmin> createState() => _ListaProductosAdminState();
}

class _ListaProductosAdminState extends State<_ListaProductosAdmin> {
  final TiendaService _tiendaService = TiendaService();
  Key _refreshKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Producto>>(
      key: _refreshKey,
      stream: _tiendaService.obtenerTodosLosProductos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(context.l10n.noHayProductos));
        }

        final productos = snapshot.data!;

        return Column(
          children: [
            // --- BOTÓN AÑADIR PRODUCTO ---
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: ElevatedButton.icon(
                onPressed: () async {
                  final resultado = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PantallaFormularioProducto()),
                  );
                  if (resultado == true) {
                    setState(() {
                      _refreshKey = UniqueKey();
                    });
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(context.l10n.anadirProducto),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colores.principal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),

            // --- LISTA DE PRODUCTOS ---
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: productos.length,
                itemBuilder: (context, index) {
                  final producto = productos[index];
                  return Card(
                    color: Theme.of(context).colorScheme.surface,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(producto.nombre, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                      subtitle: Text(
                        "${producto.precio.toStringAsFixed(2)} € · ${context.l10n.stock}: ${producto.stock}",
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7)),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              final resultado = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PantallaFormularioProducto(productoAEditar: producto),
                                ),
                              );
                              if (resultado == true) {
                                setState(() {
                                  _refreshKey = UniqueKey();
                                });
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              _tiendaService.eliminarProducto(producto.id).then((_) {
                                setState(() {
                                  _refreshKey = UniqueKey();
                                });
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ==========================================
// PESTAÑA 2: GESTIÓN DE PEDIDOS
// ==========================================
class _ListaPedidosAdmin extends StatelessWidget {
  final TiendaService _tiendaService = TiendaService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pedido>>(
      stream: _tiendaService.obtenerTodosLosPedidos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(context.l10n.noHayPedidos));
        }

        final pedidos = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: pedidos.length,
          itemBuilder: (context, index) {
            final pedido = pedidos[index];
            return Card(
              color: Theme.of(context).colorScheme.surface,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PantallaDetallePedido(pedido: pedido)),
                  );
                },
                title: Text(context.l10n.pedidoNumero(pedido.id.substring(0, 6)), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                subtitle: Text(
                  "${pedido.fecha.day}/${pedido.fecha.month}/${pedido.fecha.year} · ${pedido.total.toStringAsFixed(2)} € · ${pedido.estado}",
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                ),
                trailing: PopupMenuButton<String>(
                  color: Theme.of(context).colorScheme.surface,
                  onSelected: (value) {
                    _tiendaService.cambiarEstadoPedido(pedido.id, value);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'pendiente', child: Text(context.l10n.estadoPendiente, style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
                    PopupMenuItem(value: 'pagado', child: Text(context.l10n.estadoPagado, style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
                    PopupMenuItem(value: 'enviado', child: Text(context.l10n.estadoEnviado, style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
                    PopupMenuItem(value: 'entregado', child: Text(context.l10n.estadoEntregado, style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
                    PopupMenuItem(value: 'cancelado', child: Text(context.l10n.estadoCancelado, style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}