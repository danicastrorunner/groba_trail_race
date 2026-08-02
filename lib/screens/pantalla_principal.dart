import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/app_config.dart';
import '../config/colores.dart';
import '../config/imagenes.dart';
import '../config/textos.dart';

import '../services/carrera_service.dart';

import '../widgets/carrera/tarjeta_carrera.dart';

class PantallaPrincipal extends StatelessWidget {
  const PantallaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {

    final carreraService = CarreraService();

    return Scaffold(

      drawer: Drawer(

        child: ListView(

          children: [

            DrawerHeader(

              decoration: BoxDecoration(
                color: Colores.menu,
              ),

              child: Center(

                child: Text(

                  configClub.nombreApp,

                  style: const TextStyle(
                    color: Colores.fondo,
                    fontSize: 24,
                  ),

                ),

              ),

            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text(Textos.inicio),
            ),

            ListTile(
              leading: const Icon(Icons.terrain),
              title: const Text(Textos.carreras),
            ),

            ListTile(
              leading: const Icon(Icons.flag),
              title: const Text(Textos.inscritos),
            ),

            ListTile(
              leading: const Icon(Icons.people),
              title: const Text(Textos.corredores),
            ),

            ListTile(
              leading: const Icon(Icons.article),
              title: const Text(Textos.noticias),
            ),

            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text(Textos.tienda),
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text(Textos.ajustes),
            ),

            ListTile(
              leading: const Icon(Icons.info),
              title: const Text(Textos.acercaDe),
            ),

          ],

        ),

      ),

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,

            colors: [

              Colores.principal,
              Colores.secundario,
              Colores.terciario,

            ],

          ),

        ),

        child: SafeArea(

          child: Column(

            children: [

              Padding(

                padding: const EdgeInsets.all(15),

                child: Row(

                  children: [

                    Builder(

                      builder: (context) {

                        return IconButton(

                          icon: const Icon(
                            Icons.menu,
                            color: Colores.fondo,
                            size: 32,
                          ),

                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },

                        );

                      },

                    ),

                    const SizedBox(width: 10),

                    Image.asset(
                      Imagenes.benitoFeliz,
                      height: 70,
                    ),

                    const SizedBox(width: 15),

                    const Expanded(

                      child: Text(

                        Textos.lema,

                        style: TextStyle(
                          color: Colores.fondo,
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                        ),

                      ),

                    ),

                  ],

                ),

              ),

              Expanded(

                child: ListView(

                  padding: const EdgeInsets.all(20),

                  children: [Card(
                      color: Colores.fondo,
                      elevation: 8,
                      shadowColor: Colors.black26,
                      margin: const EdgeInsets.only(bottom: 20),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(20),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [

                            const Text(
                              Textos.proximasCarreras,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 15),

                            FutureBuilder<List>(
                              future: carreraService.obtenerTodas(),

                              builder: (context, snapshot) {

                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {

                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );

                                }

                                if (snapshot.hasError) {

                                  return Text(
                                    "${Textos.error} ${snapshot.error}",
                                  );

                                }

                                final List carreras =
                                    snapshot.data ?? [];

                                return Column(

                                  children: carreras.map((carrera) {

                                    return TarjetaCarrera(
                                      carrera: carrera,
                                      inscritos: 0,
                                      interesados: 0,
                                    );

                                  }).toList(),

                                );

                              },

                            ),

                          ],

                        ),

                      ),

                    ),

                    const SizedBox(height: 20),

                    const TarjetaResumen(

                      titulo: Textos.carrerasSinCompaneros,

                      carreras: [

                        ["🔴", "0", "Trail Courel"],
                        ["🔴", "0", "Trail Trevinca"],
                        ["🔴", "0", "Trail Outes"],
                        ["🔴", "0", "Trail Picos"],

                      ],

                    ),

                  ],

                ),

              ),

            ],

          ),

        ),

      ),

      bottomNavigationBar: BottomNavigationBar(

        type: BottomNavigationBarType.fixed,

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: Textos.inicio,
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.terrain),
            label: Textos.carreras,
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: Textos.corredores,
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.article),
            label: Textos.noticias,
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: Textos.ajustes,
          ),

        ],

      ),

      floatingActionButton: FloatingActionButton(

        onPressed: () async {
          await FirebaseAuth.instance.signOut();
        },

        child: const Icon(Icons.logout),

      ),

    );

  }

}class TarjetaResumen extends StatelessWidget {

  final String titulo;
  final List<List<String>> carreras;

  const TarjetaResumen({
    super.key,
    required this.titulo,
    required this.carreras,
  });

  @override
  Widget build(BuildContext context) {

    return Card(

      color: Colores.fondo,
      elevation: 8,
      shadowColor: Colors.black26,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),

      child: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Text(
              titulo,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ...carreras.map((c) {

              return ListTile(

                contentPadding: EdgeInsets.zero,

                leading: Text(
                  c[0],
                  style: const TextStyle(
                    fontSize: 24,
                  ),
                ),

                title: Text(
                  c[2],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Text(
                  "${c[1]} ${Textos.corredores}",
                ),

                trailing: const Icon(
                  Icons.chevron_right,
                ),

              );

            }),

            Align(

              alignment: Alignment.centerRight,

              child: TextButton(

                onPressed: () {},

                child: const Text(
                  Textos.verTodas,
                ),

              ),

            ),

          ],

        ),

      ),

    );

  }

}