
import 'package:flutter/material.dart';

import '../config/colores.dart';
import '../models/pedido.dart';
import '../services/tienda_service.dart';
import '../utils/extensions.dart';

class PantallaPedidosDeportista extends StatelessWidget {
  final String deportistaId;

  const PantallaPedidosDeportista({super.key, required this.deportistaId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final TiendaService _tiendaService = TiendaService();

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
                      context.l10n.comprasDelDeportista,
                      style: TextStyle(
                        color: colorTexto,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: StreamBuilder<List<Pedido>>(
                  stream: _tiendaService.obtenerPedidosUsuario(deportistaId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(color: colorTexto),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Text(
                          context.l10n.esteDeportistaNoHaComprado,
                          style: TextStyle(color: colorTexto, fontSize: 16),
                        ),
                      );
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
                          child: ExpansionTile(
                            title: Text(
                              context.l10n.pedidoNumero(
                                pedido.id.substring(0, 6),
                              ),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              "${pedido.fecha.day}/${pedido.fecha.month}/${pedido.fecha.year} · ${pedido.total.toStringAsFixed(2)} € · ${context.l10n.estadoPedidoTraducido(pedido.estado)}",
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                            children: [
                              ...pedido.items.map(
                                (item) => ListTile(
                                  dense: true,
                                  title: Text(
                                    item.nombre,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                  ),
                                  subtitle: Text(
                                    context.l10n.tallaLabel(
                                      item.talla ?? context.l10n.tallaUnica,
                                      item.cantidad,
                                      item.precio.toStringAsFixed(2),
                                    ),
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.l10n.total,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "${pedido.total.toStringAsFixed(2)} €",
                                      style: TextStyle(
                                        color: Colores.principal,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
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
