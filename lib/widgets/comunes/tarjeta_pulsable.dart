import 'package:flutter/material.dart';

/// Envuelve cualquier widget para darle un efecto visual al pulsar:
/// se encoge ligeramente (scale 0.97) durante 100ms.
/// Sin vibración. Solo feedback visual.
class TarjetaPulsable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool habilitado;

  const TarjetaPulsable({
    super.key,
    required this.child,
    this.onTap,
    this.habilitado = true,
  });

  @override
  State<TarjetaPulsable> createState() => _TarjetaPulsableState();
}

class _TarjetaPulsableState extends State<TarjetaPulsable> {
  bool _pulsado = false;

  void _setPulsado(bool valor) {
    if (!widget.habilitado) return;
    if (_pulsado != valor) setState(() => _pulsado = valor);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPulsado(true),
      onTapUp: (_) => _setPulsado(false),
      onTapCancel: () => _setPulsado(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pulsado ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: widget.child,
      ),
    );
  }
}