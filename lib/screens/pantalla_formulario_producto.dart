
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../models/producto.dart';
import '../services/tienda_service.dart';
import '../utils/extensions.dart';

class PantallaFormularioProducto extends StatefulWidget {
  final Producto? productoAEditar;

  const PantallaFormularioProducto({super.key, this.productoAEditar});

  @override
  State<PantallaFormularioProducto> createState() =>
      _PantallaFormularioProductoState();
}

class _PantallaFormularioProductoState
    extends State<PantallaFormularioProducto> {
  final _formKey = GlobalKey<FormState>();
  final TiendaService _tiendaService = TiendaService();

  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _precioController;
  late TextEditingController _stockController;
  late TextEditingController _imagenUrlController;
  late TextEditingController _tallasController;

  List<String> _publicoSeleccionado = [];
  List<String> _tipoSeleccionado = [];
  bool _activo = true;
  bool _isLoading = false;

  final List<String> _opcionesPublico = [
    'hombre',
    'mujer',
    'niños',
    'unisex'
  ];

  final List<String> _opcionesTipo = [
    'camisetas',
    'pantalones',
    'accesorios'
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.productoAEditar;
    _nombreController = TextEditingController(text: p?.nombre ?? '');
    _descripcionController =
        TextEditingController(text: p?.descripcion ?? '');
    _precioController =
        TextEditingController(text: p?.precio.toString() ?? '');
    _stockController =
        TextEditingController(text: p?.stock.toString() ?? '');
    _imagenUrlController =
        TextEditingController(text: p?.imagenUrl ?? '');
    _tallasController =
        TextEditingController(text: p?.tallas.join(', ') ?? '');

    // --- SI EL PRODUCTO YA ES UNISEX, MARCAMOS "unisex" ---
    if (p != null &&
        p.publico.contains('hombre') &&
        p.publico.contains('mujer') &&
        p.publico.contains('niños')) {
      _publicoSeleccionado = ['unisex'];
    } else {
      _publicoSeleccionado = List.from(p?.publico ?? []);
    }

    _tipoSeleccionado = List.from(p?.tipo ?? []);
    _activo = p?.activo ?? true;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _imagenUrlController.dispose();
    _tallasController.dispose();
    super.dispose();
  }

  // Traduce únicamente el texto visible.
  // Los valores originales se conservan para Firebase.
  String _traducirPublico(String publico) {
    switch (publico) {
      case 'hombre':
        return context.l10n.publicoHombre;
      case 'mujer':
        return context.l10n.publicoMujer;
      case 'niños':
        return context.l10n.publicoNinos;
      case 'unisex':
        return context.l10n.publicoUnisex;
      default:
        return publico;
    }
  }

  // Traduce únicamente el texto visible.
  // Los valores originales se conservan para Firebase.
  String _traducirTipo(String tipo) {
    switch (tipo) {
      case 'camisetas':
        return context.l10n.tipoCamisetas;
      case 'pantalones':
        return context.l10n.tipoPantalones;
      case 'accesorios':
        return context.l10n.tipoAccesorios;
      default:
        return tipo;
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_publicoSeleccionado.isEmpty || _tipoSeleccionado.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.seleccionaPublicoTipo)),
      );
      return;
    }

    setState(() => _isLoading = true);

    final tallas = _tallasController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // --- EXPANDIR UNISEX A LOS TRES PÚBLICOS ---
    List<String> publicoFinal = [];
    if (_publicoSeleccionado.contains('unisex')) {
      publicoFinal = ['hombre', 'mujer', 'niños'];
    } else {
      publicoFinal = _publicoSeleccionado;
    }

    final producto = Producto(
      id: widget.productoAEditar?.id ?? '',
      nombre: _nombreController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      precio: double.tryParse(_precioController.text) ?? 0.0,
      stock: int.tryParse(_stockController.text) ?? 0,
      tallas: tallas,
      imagenUrl: _imagenUrlController.text.trim(),
      publico: publicoFinal,
      tipo: _tipoSeleccionado,
      activo: _activo,
    );

    try {
      if (widget.productoAEditar == null) {
        await _tiendaService.agregarProducto(producto);
      } else {
        await _tiendaService.editarProducto(producto);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${context.l10n.errorGuardarProducto}$e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final esEdicion = widget.productoAEditar != null;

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      esEdicion
                          ? context.l10n.editarProducto
                          : context.l10n.anadirProducto,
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _crearCampo(
                          context.l10n.nombreProducto,
                          _nombreController,
                          colorTexto,
                        ),
                        const SizedBox(height: 15),
                        _crearCampo(
                          context.l10n.descripcionProducto,
                          _descripcionController,
                          colorTexto,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 15),
                        _crearCampo(
                          context.l10n.precioProducto,
                          _precioController,
                          colorTexto,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 15),
                        _crearCampo(
                          context.l10n.stockProducto,
                          _stockController,
                          colorTexto,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 15),
                        _crearCampo(
                          context.l10n.imagenUrlProducto,
                          _imagenUrlController,
                          colorTexto,
                          obligatorio: false,
                        ),
                        const SizedBox(height: 15),
                        _crearCampo(
                          context.l10n.tallasProducto,
                          _tallasController,
                          colorTexto,
                          obligatorio: false,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          context.l10n.publicoProducto,
                          style: TextStyle(
                            color: colorTexto,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 8,
                          children: _opcionesPublico.map((op) {
                            final seleccionado =
                                _publicoSeleccionado.contains(op);
                            return OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  if (seleccionado) {
                                    _publicoSeleccionado.remove(op);
                                  } else {
                                    _publicoSeleccionado.add(op);
                                  }
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: seleccionado
                                    ? Colores.principal
                                    : Colors.transparent,
                                foregroundColor:
                                    seleccionado ? Colors.white : colorTexto,
                                side: BorderSide(
                                  color: seleccionado
                                      ? Colores.principal
                                      : colorTexto,
                                ),
                              ),
                              child: Text(_traducirPublico(op)),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          context.l10n.tipoProducto,
                          style: TextStyle(
                            color: colorTexto,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 8,
                          children: _opcionesTipo.map((op) {
                            final seleccionado =
                                _tipoSeleccionado.contains(op);
                            return OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  if (seleccionado) {
                                    _tipoSeleccionado.remove(op);
                                  } else {
                                    _tipoSeleccionado.add(op);
                                  }
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: seleccionado
                                    ? Colores.principal
                                    : Colors.transparent,
                                foregroundColor:
                                    seleccionado ? Colors.white : colorTexto,
                                side: BorderSide(
                                  color: seleccionado
                                      ? Colores.principal
                                      : colorTexto,
                                ),
                              ),
                              child: Text(_traducirTipo(op)),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        SwitchListTile(
                          title: Text(
                            context.l10n.activoProducto,
                            style: TextStyle(color: colorTexto),
                          ),
                          value: _activo,
                          onChanged: (val) =>
                              setState(() => _activo = val),
                          activeColor:
                              isDark ? Colors.white : Colores.principal,
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _guardar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? Colors.white : Colores.fondo,
                              foregroundColor:
                                  isDark ? Colors.black : Colores.principal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: _isLoading
                                ? CircularProgressIndicator(
                                    color: isDark
                                        ? Colors.black
                                        : Colores.principal,
                                  )
                                : Text(
                                    esEdicion
                                        ? context.l10n.guardarCambios
                                        : context.l10n.anadirProducto,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _crearCampo(
    String label,
    TextEditingController controller,
    Color colorTexto, {
    TextInputType? keyboardType,
    int maxLines = 1,
    bool obligatorio = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: colorTexto),
      decoration: InputDecoration(
        labelText: label +
            (obligatorio ? "" : " (${context.l10n.opcional})"),
        labelStyle: TextStyle(
          color: colorTexto.withValues(alpha: 0.8),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: colorTexto.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: colorTexto, width: 2),
        ),
      ),
      validator: obligatorio
          ? (value) => value == null || value.trim().isEmpty
              ? context.l10n.campoObligatorio
              : null
          : null,
    );
  }
}
