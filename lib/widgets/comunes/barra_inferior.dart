import 'package:flutter/material.dart';
import '../../utils/extensions.dart';

class BarraInferior extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap; 

  const BarraInferior({
    super.key, 
    required this.currentIndex,
    required this.onTap, 
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: onTap, 
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home), label: context.l10n.inicio),
        BottomNavigationBarItem(icon: const Icon(Icons.terrain), label: context.l10n.carreras),
        BottomNavigationBarItem(icon: const Icon(Icons.people), label: context.l10n.deportistas),
        BottomNavigationBarItem(icon: const Icon(Icons.article), label: context.l10n.noticias),
        BottomNavigationBarItem(icon: const Icon(Icons.shopping_bag), label: context.l10n.tienda), // <-- NUEVO
        BottomNavigationBarItem(icon: const Icon(Icons.settings), label: context.l10n.ajustes),
      ],
    );
  }
}