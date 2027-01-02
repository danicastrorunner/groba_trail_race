import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';                         // ✅ NUEVO: kIsWeb
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';

import '../config/colores.dart';
import '../models/producto.dart';
import '../services/tienda_service.dart';
import '../utils/responsive.dart';
import '../widgets/comunes/esqueleto_app.dart';
import '../utils/extensions.dart';
import 'pantalla_detalle_producto.dart';
import 'pantalla_carrito.dart';
import 'pantalla_admin_tienda.dart';

class PantallaTienda extends StatefulWidget {
  const PantallaTienda({super.key});

  @override
  State<PantallaTienda> createState() => _PantallaTiendaState();
}

class _PantallaTiendaState extends State<PantallaTienda> {
  final TiendaService _tiendaService = TiendaService();
  int _tabSeleccionado = 0; // 0: Hombre, 1: Mujer, 2: Niños

  String _tipoSeleccionado = "todos";

  String _getPublicoActual() {
    switch (_tabSeleccionado) {
      case 0: return 'hombre';
      case 1: return 'mujer';
      case 2: return 'niños';
      default: return 'hombre';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return EsqueletoApp(
      currentIndex: 4,
      child: Container(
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
              // --- CABECERA CON BOTÓN DE CARRITO Y ADMIN ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) {
                        return IconButton(
                          icon: Icon(Icons.menu, color: colorTexto, size: 32),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        );
                      },
                    ),
                    Text(context.l10n.tienda, style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    // --- BOTÓN DE ADMINISTRACIÓN ---
                    IconButton(
                      icon: Icon(Icons.admin_panel_settings, color: colorTexto, size: 28),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PantallaAdminTienda()),
                        );
                      },
                    ),
                    // --- BOTÓN DEL CARRITO ---
                    IconButton(
                      icon: Icon(Icons.shopping_cart, color: colorTexto, size: 28),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PantallaCarrito()),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // --- TABS PERSONALIZADOS (HOMBRE/MUJER/NIÑOS) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildTab(context.l10n.publicoHombre, 0),
                    const SizedBox(width: 8),
                    _buildTab(context.l10n.publicoMujer, 1),
                    const SizedBox(width: 8),
                    _buildTab(context.l10n.publicoNinos, 2),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // --- FILTRO POR TIPO ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _buildFiltroTipo(context.l10n.todosLosTipos, "todos"),
                    _buildFiltroTipo(context.l10n.tipoCamisetas, "camisetas"),
                    _buildFiltroTipo(context.l10n.tipoPantalones, "pantalones"),
                    _buildFiltroTipo(context.l10n.tipoAccesorios, "accesorios"),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // --- LISTA DE PRODUCTOS ---
              Expanded(
                child: StreamBuilder<List<Producto>>(
                  stream: _tiendaService.obtenerProductos(
                    publico: _getPublicoActual(),
                    tipo: _tipoSeleccionado == 'todos' ? null : _tipoSeleccionado,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator(color: colorTexto));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            context.l10n.noHayProductosCategoria,
                            style: TextStyle(color: colorTexto, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    final productos = snapshot.data!;

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        // ✅ En web forzamos 1 columna (se ve como en móvil con 2 productos)
                        final columnas = kIsWeb ? 1 : Responsive.columnas(context);
                        // Móvil: 2 | Tablet: 3 | Escritorio: 4
                        final crossAxisCount =
                            columnas == 1 ? 2 : columnas + 1;
                        final childAspectRatio = columnas >= 3 ? 0.70 : 0.75;

                        return GridView.builder(
                          padding: const EdgeInsets.all(20),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: childAspectRatio,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                          ),
                          itemCount: productos.length,
                          itemBuilder: (context, index) {
                            final producto = productos[index];
                            return _TarjetaProducto(producto: producto);
                          },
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

  Widget _buildTab(String texto, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final seleccionado = _tabSeleccionado == index;

    final colorTextoTab = seleccionado
        ? Colors.white
        : (isDark ? Colors.white : Colors.black);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tabSeleccionado = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: seleccionado
                ? Colores.principal
                : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: seleccionado
                  ? Colores.principal
                  : (isDark ? Colors.white30 : Colors.grey.shade300),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              texto,
              style: TextStyle(
                color: colorTextoTab,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFiltroTipo(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final seleccionado = _tipoSeleccionado == value;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return OutlinedButton(
      onPressed: () {
        setState(() {
          _tipoSeleccionado = value;
        });
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: seleccionado ? Colores.principal : Colors.transparent,
        foregroundColor: seleccionado ? Colors.white : colorTexto,
        side: BorderSide(color: seleccionado ? Colores.principal : colorTexto),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

// ==========================================
// WIDGET DE TARJETA DE PRODUCTO
// ==========================================
class _TarjetaProducto extends StatelessWidget {
  final Producto producto;

  const _TarjetaProducto({required this.producto});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    PantallaDetalleProducto(producto: producto)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.1),
                child: producto.imagenUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: producto.imagenUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        errorWidget: (_, __, ___) => Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.3),
                          ),
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.image,
                          size: 50,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.3),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${producto.precio.toStringAsFixed(2)} €",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colores.principal,
                    ),
                  ),
                  if (producto.stock <= 0)
                    Text(
                      context.l10n.agotado,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}