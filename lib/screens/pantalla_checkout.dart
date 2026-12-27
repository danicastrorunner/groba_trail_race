import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/colores.dart';
import '../models/item_carrito.dart';
import '../models/pedido.dart';
import '../services/tienda_service.dart';
import '../utils/extensions.dart';

class PantallaCheckout extends StatefulWidget {
  final List<ItemCarrito> items;
  final double total;

  const PantallaCheckout({super.key, required this.items, required this.total});

  @override
  State<PantallaCheckout> createState() => _PantallaCheckoutState();
}

class _PantallaCheckoutState extends State<PantallaCheckout> {
  final _formKey = GlobalKey<FormState>();
  final TiendaService _tiendaService = TiendaService();

  final _nombreController = TextEditingController();
  final _direccionController = TextEditingController();
  final _localidadController = TextEditingController();
  final _cpController = TextEditingController();
  final _telefonoController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _direccionController.dispose();
    _localidadController.dispose();
    _cpController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _confirmarPedido() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      final pedido = Pedido(
        id: '',
        deportistaId: user.uid,
        fecha: DateTime.now(),
        total: widget.total,
        estado: 'pendiente',
        metodoPago: 'bizum',
        direccionEnvio: {
          'nombre': _nombreController.text.trim(),
          'direccion': _direccionController.text.trim(),
          'localidad': _localidadController.text.trim(),
          'codigoPostal': _cpController.text.trim(),
          'telefono': _telefonoController.text.trim(),
        },
        items: widget.items,
      );

      await _tiendaService.crearPedido(pedido);

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Text(context.l10n.pagoPorBizum),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.phone_android, size: 60, color: Colores.principal),
                const SizedBox(height: 15),
                Text(
                  context.l10n.hazUnBizumAlNumero,
                  style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface),
                ),
                const SizedBox(height: 10),
                Text(
                  "600 123 456",
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colores.principal),
                ),
                const SizedBox(height: 10),
                Text(
                  "${context.l10n.importe} ${widget.total.toStringAsFixed(2)} €",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface),
                ),
                const SizedBox(height: 15),
                Text(
                  context.l10n.instruccionesBizum,
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.7)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(context.l10n.yaHePagado),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("${context.l10n.errorCrearPedido}: $e"),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      context.l10n.checkout,
                      style: TextStyle(
                          color: colorTexto,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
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
                        Text(context.l10n.direccionEnvio,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colorTexto)),
                        const SizedBox(height: 15),
                        _crearCampo(context.l10n.nombreCompleto,
                            _nombreController, colorTexto),
                        const SizedBox(height: 15),
                        _crearCampo(context.l10n.direccion,
                            _direccionController, colorTexto),
                        const SizedBox(height: 15),
                        _crearCampo(context.l10n.localidadEnvio,
                            _localidadController, colorTexto),
                        const SizedBox(height: 15),
                        _crearCampo(context.l10n.codigoPostal, _cpController,
                            colorTexto,
                            keyboardType: TextInputType.number),
                        const SizedBox(height: 15),
                        _crearCampo(context.l10n.telefono, _telefonoController,
                            colorTexto,
                            keyboardType: TextInputType.phone),
                        const SizedBox(height: 30),
                        Text(context.l10n.metodoPago,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colorTexto)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: Colores.principal, width: 2),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.phone_android,
                                  color: Colores.principal, size: 30),
                              const SizedBox(width: 15),
                              Text(context.l10n.bizum,
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface)),
                              const Spacer(),
                              Icon(Icons.check_circle, color: Colores.principal),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(context.l10n.resumenPedido,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colorTexto)),
                        const SizedBox(height: 10),
                        ...widget.items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("${item.cantidad}x ${item.nombre}",
                                      style: TextStyle(color: colorTexto)),
                                  Text(
                                      "${(item.precio * item.cantidad).toStringAsFixed(2)} €",
                                      style: TextStyle(color: colorTexto)),
                                ],
                              ),
                            )),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.l10n.total,
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: colorTexto)),
                            Text("${widget.total.toStringAsFixed(2)} €",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colores.principal)),
                          ],
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _confirmarPedido,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? Colors.white : Colores.fondo,
                              foregroundColor:
                                  isDark ? Colors.black : Colores.principal,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: _isLoading
                                ? CircularProgressIndicator(
                                    color: isDark
                                        ? Colors.black
                                        : Colores.principal)
                                : Text(context.l10n.confirmarPedido,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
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

  Widget _crearCampo(String label, TextEditingController controller,
      Color colorTexto,
      {TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: colorTexto),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: colorTexto.withValues(alpha:0.8)),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: colorTexto.withValues(alpha: 0.5)),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: colorTexto, width: 2),
        ),
      ),
      validator: (value) => value == null || value.trim().isEmpty
          ? context.l10n.campoObligatorio
          : null,
    );
  }
}