import 'package:flutter/material.dart';

import 'menu_lateral.dart';
import 'barra_inferior.dart';

import '../../screens/pantalla_principal.dart';
import '../../screens/pantalla_carreras.dart';
import '../../screens/pantalla_deportistas.dart';
import '../../screens/pantalla_noticias.dart';
import '../../screens/pantalla_tienda.dart'; // <-- NUEVO IMPORT
import '../../screens/pantalla_ajustes.dart';

class EsqueletoApp extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const EsqueletoApp({
    super.key, 
    required this.child, 
    required this.currentIndex
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const MenuLateral(),
      body: child,
      bottomNavigationBar: BarraInferior(
        currentIndex: currentIndex,
        onTap: (index) {
          if (index == currentIndex) return;

          Widget destino;
          switch (index) {
            case 0: destino = const PantallaPrincipal(); break;
            case 1: destino = PantallaCarreras(); break;
            case 2: destino = const PantallaDeportistas(); break;
            case 3: destino = const PantallaNoticias(); break;
            case 4: destino = const PantallaTienda(); break; // <-- NUEVO
            case 5: destino = const PantallaAjustes(); break; // <-- MOVIDO AL 5
            default: return;
          }

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => destino),
          );
        },
      ),
    );
  }
}