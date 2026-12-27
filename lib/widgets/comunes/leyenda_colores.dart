import 'package:flutter/material.dart';
import '../../config/colores.dart';
import '../../utils/extensions.dart';

class LeyendaColores extends StatelessWidget {
  const LeyendaColores({super.key});

  Widget _itemLeyenda(BuildContext context, String texto, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          texto,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _itemLeyenda(context, context.l10n.filtroPontevedra, Colors.red.shade600),
        _itemLeyenda(context, context.l10n.filtroACoruna, Colors.blue.shade600),
        _itemLeyenda(context, context.l10n.filtroOurense, Colors.amber.shade600),
        _itemLeyenda(context, context.l10n.filtroLugo, Colors.green.shade400),
        _itemLeyenda(context, context.l10n.espana, Colors.purple.shade600),
        _itemLeyenda(context, context.l10n.filtroPortugal, Colors.green.shade900),
        _itemLeyenda(context, context.l10n.filtroExtranjero, Colors.black),
      ],
    );
  }
}