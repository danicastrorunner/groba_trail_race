import 'package:flutter/material.dart';

/// Muestra N esqueletos con la forma de las tarjetas de carreras.
/// Animación de pulso suave (fade in/out) para indicar carga.
class EsqueletoLista extends StatefulWidget {
  final int cantidad;

  const EsqueletoLista({super.key, this.cantidad = 3});

  @override
  State<EsqueletoLista> createState() => _EsqueletoListaState();
}

class _EsqueletoListaState extends State<EsqueletoLista>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorBase =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    final colorHighlight =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.cantidad,
      itemBuilder: (context, index) {
        return FadeTransition(
          opacity: Tween<double>(begin: 0.4, end: 1.0).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
          ),
          child: _EsqueletoTarjeta(
            colorBase: colorBase,
            colorHighlight: colorHighlight,
          ),
        );
      },
    );
  }
}

class _EsqueletoTarjeta extends StatelessWidget {
  final Color colorBase;
  final Color colorHighlight;

  const _EsqueletoTarjeta({
    required this.colorBase,
    required this.colorHighlight,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          Container(height: 160, color: colorBase),
          // Contenido
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 20,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colorHighlight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 14,
                  width: 200,
                  decoration: BoxDecoration(
                    color: colorBase,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 14,
                  width: 100,
                  decoration: BoxDecoration(
                    color: colorBase,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 12,
                  width: 150,
                  decoration: BoxDecoration(
                    color: colorBase,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}