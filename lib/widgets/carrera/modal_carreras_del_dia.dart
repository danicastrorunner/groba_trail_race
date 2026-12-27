import 'package:flutter/material.dart';

import '../../models/carrera.dart';
import '../../screens/pantalla_detalle_carrera.dart';
import '../../utils/extensions.dart';

/// Muestra un modal con una o varias carreras del día seleccionado.
/// Devuelve el `Set<String>` con los IDs de las carreras que el usuario
/// ha visto, o `null` si cerró sin ver ninguna.
Future<Set<String>?> mostrarCarrerasDelDia(
  BuildContext context, {
  required DateTime dia,
  required List<Carrera> carreras,
  bool soloLectura = false,
}) async {
  return await showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ModalCarrerasDelDia(
      dia: dia,
      carreras: carreras,
      soloLectura: soloLectura,
    ),
  );
}

class _ModalCarrerasDelDia extends StatefulWidget {
  final DateTime dia;
  final List<Carrera> carreras;
  final bool soloLectura;

  const _ModalCarrerasDelDia({
    required this.dia,
    required this.carreras,
    required this.soloLectura,
  });

  @override
  State<_ModalCarrerasDelDia> createState() => _ModalCarrerasDelDiaState();
}

class _ModalCarrerasDelDiaState extends State<_ModalCarrerasDelDia> {
  final PageController _pageController = PageController();
  final Set<String> _vistas = <String>{};

  @override
  void initState() {
    super.initState();
    _marcarVista(0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _marcarVista(int index) {
    if (index >= 0 && index < widget.carreras.length) {
      _vistas.add(widget.carreras[index].id);
    }
  }

  void _cerrar() {
    Navigator.pop(context, _vistas.isEmpty ? null : _vistas);
  }

  @override
  Widget build(BuildContext context) {
    final colorSuperficie = Theme.of(context).colorScheme.surface;
    final colorTexto = Theme.of(context).colorScheme.onSurface;

    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Container(
        decoration: BoxDecoration(
          color: colorSuperficie,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorTexto.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.dia.day}/${widget.dia.month}/${widget.dia.year}'
                      '${widget.carreras.length > 1 ? " · ${context.l10n.cantidadCarreras(widget.carreras.length)}" : ""}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorTexto,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: colorTexto),
                    onPressed: _cerrar,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: widget.carreras.length == 1
                  ? PantallaDetalleCarrera(
                      carrera: widget.carreras.first,
                      soloLectura: widget.soloLectura,
                    )
                  : PageView.builder(
                      controller: _pageController,
                      itemCount: widget.carreras.length,
                      onPageChanged: _marcarVista,
                      itemBuilder: (context, index) => PantallaDetalleCarrera(
                        carrera: widget.carreras[index],
                        soloLectura: widget.soloLectura,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}