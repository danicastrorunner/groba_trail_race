import 'package:flutter/material.dart';

import '../../services/favorito_service.dart';
import '../../utils/extensions.dart';

/// Botón de favorito (estrella) para una carrera.
/// Usa un StreamBuilder para reflejar el estado en tiempo real.
class BotonFavorito extends StatefulWidget {
  final String carreraId;
  final double size;
  final Color? colorActivo;
  final Color? colorInactivo;

  const BotonFavorito({
    super.key,
    required this.carreraId,
    this.size = 22,
    this.colorActivo,
    this.colorInactivo,
  });

  @override
  State<BotonFavorito> createState() => _BotonFavoritoState();
}

class _BotonFavoritoState extends State<BotonFavorito> {
  bool _procesando = false;

  Future<void> _toggle(bool esFavorita) async {
    if (_procesando) return;
    setState(() => _procesando = true);
    try {
      if (esFavorita) {
        await FavoritoService().quitar(widget.carreraId);
      } else {
        await FavoritoService().agregar(widget.carreraId);
      }
    } catch (e) {
      debugPrint('Error toggling favorito: $e');
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorActivo = widget.colorActivo ?? Colors.amber;
    final colorInactivo =
        widget.colorInactivo ?? Theme.of(context).colorScheme.onSurface;

    return StreamBuilder<Set<String>>(
      stream: FavoritoService().streamFavoritos(),
      builder: (context, snapshot) {
        final favoritos = snapshot.data ?? <String>{};
        final esFavorita = favoritos.contains(widget.carreraId);

        return IconButton(
          icon: Icon(
            esFavorita ? Icons.star : Icons.star_border,
            color: esFavorita ? colorActivo : colorInactivo,
            size: widget.size,
          ),
          tooltip: esFavorita
              ? context.l10n.quitarDeFavoritos
              : context.l10n.anadirAFavoritos,
          onPressed: _procesando ? null : () => _toggle(esFavorita),
        );
      },
    );
  }
}