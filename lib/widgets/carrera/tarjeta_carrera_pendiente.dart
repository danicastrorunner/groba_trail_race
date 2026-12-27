import 'package:flutter/material.dart';
import '../../models/carrera.dart';
import '../../config/colores.dart';

/// Botón con efecto visual de pulsación (encogimiento) sin interferir
/// con el onPressed del hijo.
class _BotonPulsable extends StatefulWidget {
  final Widget child;
  const _BotonPulsable({required this.child});

  @override
  State<_BotonPulsable> createState() => _BotonPulsableState();
}

class _BotonPulsableState extends State<_BotonPulsable> {
  bool _pulsado = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pulsado = true),
      onPointerUp: (_) => setState(() => _pulsado = false),
      onPointerCancel: (_) => setState(() => _pulsado = false),
      child: AnimatedScale(
        scale: _pulsado ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: widget.child,
      ),
    );
  }
}

class TarjetaCarreraPendiente extends StatelessWidget {
  final Carrera carrera;
  final VoidCallback onAprobar;
  final VoidCallback onRechazar;

  const TarjetaCarreraPendiente({
    super.key,
    required this.carrera,
    required this.onAprobar,
    required this.onRechazar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Colors.amber, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Colors.amber, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    carrera.nombre,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              "${carrera.localidad} · ${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year}",
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // ✅ Botón Rechazar con efecto visual
                _BotonPulsable(
                  child: OutlinedButton.icon(
                    onPressed: onRechazar,
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text("Rechazar",
                        style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // ✅ Botón Aprobar con efecto visual
                _BotonPulsable(
                  child: ElevatedButton.icon(
                    onPressed: onAprobar,
                    icon: const Icon(Icons.check),
                    label: const Text("Aprobar"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}