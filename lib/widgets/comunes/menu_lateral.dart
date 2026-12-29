import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';   // ✅ NUEVO

import '../../config/colores.dart';
import '../../models/deportista.dart';
import '../../services/deportista_service.dart';
import '../../services/sonido_service.dart';
import '../../utils/extensions.dart';

import '../../screens/pantalla_principal.dart';
import '../../screens/pantalla_carreras.dart';
import '../../screens/pantalla_inscritos.dart';
import '../../screens/pantalla_deportistas.dart';
import '../../screens/pantalla_noticias.dart';
import '../../screens/pantalla_tienda.dart';
import '../../screens/pantalla_ajustes.dart';
import '../../screens/pantalla_ficha_deportista.dart';
import '../../screens/pantalla_bienvenida.dart';

class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final deportistaService = DeportistaService();

    return Drawer(
      child: uid == null
          ? Center(child: Text(context.l10n.errorCargarPerfil))
          : FutureBuilder<Deportista?>(
              future: deportistaService.obtenerPorId(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return Center(
                      child: Text(context.l10n.errorCargarPerfil));
                }

                final deportista = snapshot.data!;

                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  PantallaFichaDeportista(
                                      deportista: deportista)),
                        );
                      },
                      child: UserAccountsDrawerHeader(
                        accountName: Text(
                          deportista.nombreCompleto,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        accountEmail: Text(deportista.email),
                        currentAccountPicture: CircleAvatar(
                          backgroundColor: Colores.fondo,
                          backgroundImage: deportista.foto != null &&
                                  deportista.foto!.isNotEmpty
                              ? CachedNetworkImageProvider(deportista.foto!)
                              : null,
                          child: deportista.foto == null ||
                                  deportista.foto!.isEmpty
                              ? Icon(Icons.person,
                                  color: Colores.principal, size: 40)
                              : null,
                        ),
                        decoration: BoxDecoration(
                          color: Colores.menu,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.home),
                      title: Text(context.l10n.inicio),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const PantallaPrincipal()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.terrain),
                      title: Text(context.l10n.carreras),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PantallaCarreras()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.flag),
                      title: Text(context.l10n.inscritos),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const PantallaInscritos()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.people),
                      title: Text(context.l10n.deportistas),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const PantallaDeportistas()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.article),
                      title: Text(context.l10n.noticias),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const PantallaNoticias()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.shopping_bag),
                      title: Text(context.l10n.tienda),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const PantallaTienda()));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: Text(context.l10n.ajustes),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const PantallaAjustes()));
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: Text(context.l10n.cerrarSesion),
                      onTap: () async {
                        await SonidoService().reproducir(SonidoApp.salida);
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) {
                          Navigator.pop(context); // cierra el drawer
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PantallaBienvenida()),
                            (route) => false,
                          );
                        }
                      },
                    ),
                  ],
                );
              },
            ),
    );
  }
}