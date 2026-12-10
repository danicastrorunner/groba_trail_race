import 'package:flutter/material.dart';

import '../config/colores.dart';
import '../config/imagenes.dart';

import 'pantalla_login.dart';
import 'pantalla_registro.dart';
import '../utils/extensions.dart';

class PantallaBienvenida extends StatelessWidget {
  const PantallaBienvenida({super.key});

  @override
  Widget build(BuildContext context) {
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
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- MARCO FINO Y PEGADO PARA EL LOGO ---
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.surface, 
                        width: 2.0, 
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        Imagenes.logo, 
                        height: 120, 
                        fit: BoxFit.cover, 
                      ),
                    ),
                  ),
                  // ------------------------------------

                  const SizedBox(height: 30),

                  // NOMBRE DEL CLUB
                  Text(
                    context.l10n.nombreApp,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colores.fondo, 
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 15),

                  // LEMA
                  Text(
                    context.l10n.lema, 
                    style: TextStyle(
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                      color: Colores.fondo.withOpacity(0.9), 
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 50),

                  // BOTÓN INICIAR SESIÓN
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colores.fondo,
                        foregroundColor: Colores.principal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PantallaInicioSesion(),
                          ),
                        );
                      },
                      child: Text(
                        context.l10n.iniciarSesion,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // BOTÓN REGISTRARSE
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colores.fondo,
                        side: BorderSide(color: Colores.fondo, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PantallaRegistro(),
                          ),
                        );
                      },
                      child: Text(
                        context.l10n.crearCuenta,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  // FOOTER
                  Text(
                    context.l10n.poweredBy, // <-- CAMBIADO
                    style: TextStyle(
                      fontSize: 12,
                      color: Colores.fondo.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}