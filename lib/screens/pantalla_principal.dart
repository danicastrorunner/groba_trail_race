import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../utils/extensions.dart';

import '../services/carrera_service.dart';
import '../services/inscripcion_service.dart';
import '../services/noticia_service.dart';
import '../services/cumpleanos_service.dart';
import '../services/actualizacion_service.dart';

import '../widgets/carrera/tarjeta_lista_carreras.dart';
import '../widgets/carrera/fila_carrera.dart';
import '../widgets/comunes/benito.dart';
import '../widgets/comunes/esqueleto_app.dart';
import '../widgets/comunes/dialogo_actualizacion.dart';

import '../models/carrera.dart';
import '../models/noticia.dart';

import 'pantalla_carreras.dart';
import 'pantalla_noticias.dart';

Map<String, int> _aMapaEnteros(dynamic origen) {
  final resultado = <String, int>{};
  if (origen is Map) {
    origen.forEach((clave, valor) {
      if (clave != null) {
        int numero = 0;
        if (valor is int) {
          numero = valor;
        } else if (valor is num) {
          numero = valor.toInt();
        } else if (valor != null) {
          numero = int.tryParse(valor.toString()) ?? 0;
        }
        resultado[clave.toString()] = numero;
      }
    });
  }
  return resultado;
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => PantallaPrincipalState();
}

class PantallaPrincipalState extends State<PantallaPrincipal> {
  final CarreraService carreraService = CarreraService();
  final InscripcionService inscripcionService = InscripcionService();
  final NoticiaService noticiaService = NoticiaService();
  final ActualizacionService _actualizacionService = ActualizacionService();

  late Future<List<dynamic>> _datosFuture;
  late Stream<DocumentSnapshot<Object?>> _streamActualizacion;
  String? _versionInstalada;
  bool _mostrandoDialogoActualizacion = false;
  String? _ultimaVersionNotificada;

  @override
  void initState() {
    super.initState();
    recargarDatos();
    _comprobarCumpleanos();
    _streamActualizacion = _actualizacionService.escucharConfiguracionApp();
    _cargarVersionInstalada();
  }

  Future<void> _cargarVersionInstalada() async {
    final ver = await _actualizacionService.obtenerVersionInstalada();
    if (mounted) {
      setState(() {
        _versionInstalada = ver.toString();
      });
    }
  }

  void _evaluarActualizacion(DocumentSnapshot? doc) {
    if (doc == null || !doc.exists) return;
    final actualLocal = _versionInstalada;
    if (actualLocal == null || actualLocal.isEmpty) return;
    if (_mostrandoDialogoActualizacion) return;

    final data = (doc.data() as Map?) ?? {};
    final activo = data['activo'] ?? true;
    if (activo == false) return;

    final remota = (data['ultimaVersion'] ?? '').toString().trim();
    final urlDescarga = (data['urlDescarga'] ?? '').toString().trim();
    final versionMinima = (data['versionMinima'] ?? '').toString().trim();
    final notas = (data['notas'] ?? '').toString();

    if (remota.isEmpty || urlDescarga.isEmpty) return;
    if (_ultimaVersionNotificada == remota) return;

    final comparacion =
        _actualizacionService.compararVersiones(actualLocal, remota);
    if (comparacion <= 0) return;

    final esObligatoria = versionMinima.isNotEmpty &&
        _actualizacionService.compararVersiones(actualLocal, versionMinima) > 0;

    _mostrandoDialogoActualizacion = true;
    _ultimaVersionNotificada = remota;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        _mostrandoDialogoActualizacion = false;
        return;
      }
      showDialog(
        context: context,
        barrierDismissible: !esObligatoria,
        builder: (dialogContext) {
          return DialogoActualizacion(
            versionActual: actualLocal,
            nuevaVersion: remota,
            urlDescarga: urlDescarga,
            notas: notas,
            obligatoria: esObligatoria,
          );
        },
      ).then((_) {
        _mostrandoDialogoActualizacion = false;
      });
    });
  }

  Future<void> _comprobarCumpleanos() async {
    final cumpleanero = await CumpleanosService().obtenerCumpleaneroHoy();
    if (cumpleanero != null && mounted) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(context.l10n.felizCumpleanosDialog),
            content: Text(context.l10n.mensajeCumpleanosDialog(cumpleanero)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.l10n.cerrar),
              ),
            ],
          );
        },
      );
    }
  }

  void recargarDatos() {
    setState(() {
      _datosFuture = Future.wait<dynamic>([
        carreraService.obtenerCarrerasConCompaneros(),
        carreraService.obtenerCalendarioCompleto(),
        inscripcionService.contarInscritosPorCarrera(),
        inscripcionService.contarInteresadosPorCarrera(),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return EsqueletoApp(
      currentIndex: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colores.fondo1, Colores.fondo2, Colores.fondo3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              StreamBuilder<DocumentSnapshot<Object?>>(
                stream: _streamActualizacion,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    _evaluarActualizacion(snapshot.data);
                  }
                  return const SizedBox.shrink();
                },
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) {
                        return IconButton(
                          icon: Icon(Icons.menu, color: colorTexto, size: 32),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: CabeceraBenito(),
                    ),
                    FutureBuilder<Noticia?>(
                      future: noticiaService.obtenerUltimaNoticia(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data == null) {
                          return const SizedBox.shrink();
                        }

                        final noticia = snapshot.data!;
                        final ahora = DateTime.now();
                        final diferencia =
                            ahora.difference(noticia.fechaPublicacion);

                        if (diferencia.inHours < 24) {
                          return IconButton(
                            icon: Icon(Icons.newspaper,
                                color: colorTexto, size: 28),
                            tooltip: context.l10n.avisoNoticia,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const PantallaNoticias()),
                              );
                            },
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<dynamic>>(
                  future: _datosFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                          child: CircularProgressIndicator(color: colorTexto));
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          "${context.l10n.error} ${snapshot.error}",
                          style: TextStyle(color: colorTexto),
                        ),
                      );
                    }

                    final listaDatos = snapshot.data ?? <dynamic>[];
                    final carrerasConCompanerosRaw = listaDatos.isNotEmpty
                        ? ((listaDatos[0] as List?) ?? [])
                            .map((item) => item as Carrera)
                            .toList()
                        : <Carrera>[];
                    final calendarioCompletoRaw = listaDatos.length > 1
                        ? ((listaDatos[1] as List?) ?? [])
                            .map((item) => item as Carrera)
                            .toList()
                        : <Carrera>[];

                    // ✅ Solo carreras de hoy o futuras (mismo criterio UTC que en pantalla_carreras)
                    final ahoraUtc = DateTime.now().toUtc();
                    final inicioHoyUtc = DateTime.utc(
                        ahoraUtc.year, ahoraUtc.month, ahoraUtc.day);

                    // ✅ Solo las 2 más cercanas en cada cajón
                    final calendarioCompleto = calendarioCompletoRaw
                        .where((c) => !c.fecha.isBefore(inicioHoyUtc))
                        .take(2)
                        .toList();

                    final mapaInscritos = listaDatos.length > 2
                        ? _aMapaEnteros(listaDatos[2])
                        : <String, int>{};
                    final mapaInteresados = listaDatos.length > 3
                        ? _aMapaEnteros(listaDatos[3])
                        : <String, int>{};

                    final carrerasConCompaneros = carrerasConCompanerosRaw
                        .where((carrera) {
                      final numInscritos = mapaInscritos[carrera.id] ?? 0;
                      final numInteresados = mapaInteresados[carrera.id] ?? 0;
                      return numInscritos > 0 || numInteresados > 0;
                    })
                        .take(2)   // ✅ solo las 2 más cercanas
                        .toList();

                    return RefreshIndicator(
                      onRefresh: () async {
                        recargarDatos();
                        await _datosFuture;
                      },
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          TarjetaListaCarreras(
                            titulo: context.l10n.proximasCarreras,
                            carreras: carrerasConCompaneros,
                            mapaInscritos: mapaInscritos,
                            mapaInteresados: mapaInteresados,
                          ),
                          const SizedBox(height: 20),
                          TarjetaResumen(
                            titulo: context.l10n.calendarioCarreras,
                            carreras: calendarioCompleto,
                            mapaInscritos: mapaInscritos,
                            mapaInteresados: mapaInteresados,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// WIDGET DE LA TARJETA DE ABAJO
// ==========================================
class TarjetaResumen extends StatelessWidget {
  final String titulo;
  final List<Carrera> carreras;
  final Map<String, int> mapaInscritos;
  final Map<String, int> mapaInteresados;

  const TarjetaResumen({
    super.key,
    required this.titulo,
    required this.carreras,
    required this.mapaInscritos,
    required this.mapaInteresados,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 15),
            if (carreras.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(context.l10n.noHayCarreras,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7))),
              ),
            ...carreras.map((carrera) {
              final inscritos = mapaInscritos[carrera.id] ?? 0;
              final interesados = mapaInteresados[carrera.id] ?? 0;

              String texto = context.l10n.sinInteresados;
              Color color = Colors.red;

              if (inscritos > 0) {
                color = Colors.green;
                texto = "$inscritos ${context.l10n.inscritosLabel}";
              } else if (interesados > 0) {
                color = Colors.amber;
                texto = "$interesados ${context.l10n.interesadosLabel}";
              }

              return FilaCarrera(
                carrera: carrera,
                textoEstado: texto,
                colorEstado: color,
              );
            }),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PantallaCarreras()),
                  );
                },
                child: Text(context.l10n.verTodas,
                    style: TextStyle(color: Colores.principal)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}