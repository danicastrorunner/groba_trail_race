import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../models/pedido.dart';
import '../models/item_carrito.dart';
import '../services/tienda_service.dart';
import '../utils/extensions.dart';

class PantallaDetallePedido extends StatefulWidget {
  final Pedido pedido;

  const PantallaDetallePedido({super.key, required this.pedido});

  @override
  State<PantallaDetallePedido> createState() => _PantallaDetallePedidoState();
}

class _PantallaDetallePedidoState extends State<PantallaDetallePedido> {
  final TiendaService _tiendaService = TiendaService();
  late String _estadoActual;

  @override
  void initState() {
    super.initState();
    _estadoActual = widget.pedido.estado;
  }

  Future<void> _cambiarEstado(String nuevoEstado) async {
    setState(() => _estadoActual = nuevoEstado);
    await _tiendaService.cambiarEstadoPedido(widget.pedido.id, nuevoEstado);

    // Si se marca como pagado, reducir stock
    if (nuevoEstado == 'pagado') {
      await _tiendaService.reducirStockPedido(widget.pedido);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.estadoCambiadoA(nuevoEstado)), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final pedido = widget.pedido;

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
                      context.l10n.detallePedido, // Usamos detalleProducto o creamos una clave si quieres "Detalle del Pedido"
                      style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // --- DATOS DEL PEDIDO ---
                    _crearTarjeta(
                      context,
                      titulo: context.l10n.informacionPedido,
                      hijos: [
                        Text(context.l10n.pedidoNumero(pedido.id.substring(0, 6)), style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text("${context.l10n.fechaPedido} ${pedido.fecha.day}/${pedido.fecha.month}/${pedido.fecha.year}", style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7))),
                        const SizedBox(height: 5),
                        Text("${context.l10n.metodoPagoLabel} ${pedido.metodoPago.toUpperCase()}", style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text("${context.l10n.estadoPedido} ", style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _colorEstado(_estadoActual).withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _estadoActual.toUpperCase(),
                                style: TextStyle(color: _colorEstado(_estadoActual), fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // --- DIRECCIÓN DE ENVÍO ---
                    _crearTarjeta(
                      context,
                      titulo: context.l10n.direccionEnvio,
                      hijos: [
                        Text(pedido.direccionEnvio['nombre'] ?? '', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(pedido.direccionEnvio['direccion'] ?? '', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7))),
                        Text("${pedido.direccionEnvio['codigoPostal'] ?? ''} ${pedido.direccionEnvio['localidad'] ?? ''}", style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7))),
                        const SizedBox(height: 5),
                        Text("${context.l10n.telefono}: ${pedido.direccionEnvio['telefono'] ?? ''}", style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7))),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // --- ITEMS ---
                    _crearTarjeta(
                      context,
                      titulo: context.l10n.productosLabel,
                      hijos: [
                        ...pedido.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.nombre, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                    Text(
                                      context.l10n.tallaLabel(
                                        item.talla ?? context.l10n.tallaUnica,
                                        item.cantidad,
                                        item.precio.toStringAsFixed(2),
                                      ),
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7), fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                "${(item.precio * item.cantidad).toStringAsFixed(2)} €",
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        )),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.l10n.total, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 18)),
                            Text("${pedido.total.toStringAsFixed(2)} €", style: TextStyle(color: Colores.principal, fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // --- BOTONES DE ESTADO ---
                    Text(context.l10n.cambiarEstadoPedido, style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ['pendiente', 'pagado', 'enviado', 'entregado', 'cancelado'].map((estado) {
                        final seleccionado = _estadoActual == estado;
                        return OutlinedButton(
                          onPressed: () => _cambiarEstado(estado),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: seleccionado ? _colorEstado(estado) : Colors.transparent,
                            foregroundColor: seleccionado ? Colors.white : colorTexto,
                            side: BorderSide(color: seleccionado ? _colorEstado(estado) : colorTexto),
                          ),
                          child: Text(context.l10n.estadoPedidoTraducido(estado)),
                        );
                      }).toList(),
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

  Widget _crearTarjeta(BuildContext context, {required String titulo, required List<Widget> hijos}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...hijos,
        ],
      ),
    );
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'pendiente': return Colors.orange;
      case 'pagado': return Colors.green;
      case 'enviado': return Colors.blue;
      case 'entregado': return Colors.teal;
      case 'cancelado': return Colors.red;
      default: return Colors.grey;
    }
  }
}