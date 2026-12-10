import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../utils/extensions.dart';

import '../models/deportista.dart';
import '../models/carrera.dart';
import '../enums/estado_inscripcion.dart';
import '../services/carrera_service.dart';
import '../services/deportista_service.dart';
import '../services/inscripcion_service.dart';
import '../utils/color_provincia.dart';
import '../widgets/comunes/esqueleto_app.dart';
import '../widgets/comunes/leyenda_colores.dart';
import '../widgets/carrera/tarjeta_carrera_pendiente.dart';
import '../widgets/carrera/circuitos_carrera.dart';

import 'pantalla_nueva_carrera.dart';
import 'pantalla_detalle_carrera.dart';

class PantallaCarreras extends StatefulWidget {
  const PantallaCarreras({super.key});

  @override
  State<PantallaCarreras> createState() => _PantallaCarrerasState();
}

class _PantallaCarrerasState extends State<PantallaCarreras> {
  static const int _limitePagina = 10;

  final CarreraService _carreraService = CarreraService();
  final DeportistaService _deportistaService = DeportistaService();
  final InscripcionService _inscripcionService = InscripcionService();

  late Future<Map<String, dynamic>> _datosAdminFuture;

  final List<Carrera> _carrerasCargadas = [];
  DocumentSnapshot? _ultimoDocumento;
  bool _cargandoMas = false;
  bool _hayMasCarreras = true;

  String _filtroCompeticion = "";
  String _filtroGeografia = "";
  String _filtroDistancia = "";

  String _filtroBusqueda = "";

  @override
  void initState() {
    super.initState();
    _cargarDatosAdmin();
    _cargarPrimerasCarreras();
  }

  DateTime _finDiaActual() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day, 23, 59, 59);
  }

  void _cargarDatosAdmin() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    _datosAdminFuture = Future.wait<dynamic>([
      uid != null
          ? _deportistaService.obtenerPorId(uid)
          : Future<Deportista?>.value(null),
      _carreraService.obtenerCarrerasPendientes(),
    ]).then((values) {
      return <String, dynamic>{
        'deportista': values[0] as Deportista?,
        'pendientes': (values[1] as List?) ?? <Carrera>[],
      };
    });
  }

  Future<void> _cargarPrimerasCarreras() async {
    setState(() {
      _carrerasCargadas.clear();
      _ultimoDocumento = null;
      _hayMasCarreras = true;
    });
    await _cargarMasCarreras();
  }

  Future<void> _cargarMasCarreras() async {
    if (_cargandoMas || !_hayMasCarreras) return;

    setState(() => _cargandoMas = true);

    try {
      final resultado = await _carreraService.obtenerCarrerasPaginadas(
        limite: _limitePagina,
        ultimoDocumento: _ultimoDocumento,
      );

      final resMap = resultado as Map?;
      final nuevasCarreras =
          ((resMap?['carreras'] as List?) ?? []).cast<Carrera>();
      final nuevoUltimoDoc = resMap?['ultimoDocumento'] as DocumentSnapshot?;
      final hayMas = (resMap?['hayMas'] as bool?) ??
          (nuevasCarreras.length == _limitePagina);

      final idsExistentes = _carrerasCargadas.map((item) => item.id).toSet();

      final finHoy = _finDiaActual();

      final sinDuplicar = nuevasCarreras.where((carrera) {
        return carrera.fecha.isAfter(finHoy) &&
            !idsExistentes.contains(carrera.id);
      }).toList();

      if (!mounted) return;
      setState(() {
        _carrerasCargadas.addAll(sinDuplicar);
        if (nuevoUltimoDoc != null) {
          _ultimoDocumento = nuevoUltimoDoc;
        }
        _hayMasCarreras = hayMas;
        _cargandoMas = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hayMasCarreras = false;
        _cargandoMas = false;
      });
    }
  }

  Future<void> _aprobarCarrera(Carrera carrera) async {
    await _carreraService.validarCarrera(carrera.id);
    _cargarDatosAdmin();
    _cargarPrimerasCarreras();
  }

  Future<void> _rechazarCarrera(Carrera carrera) async {
    await FirebaseFirestore.instance
        .collection('carreras')
        .doc(carrera.id)
        .delete();
    _cargarDatosAdmin();
    _cargarPrimerasCarreras();
  }

  Widget _desplegableFiltro(
    String label,
    String valorActual,
    List<String> opciones,
    ValueChanged<String?> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorLabel = isDark ? Colors.pinkAccent : Colores.principal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: valorActual,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
              color: colorLabel, fontSize: 12, fontWeight: FontWeight.bold),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        icon: Icon(Icons.arrow_drop_down, color: colorLabel),
        dropdownColor: Theme.of(context).colorScheme.surface,
        items: opciones.map((texto) {
          return DropdownMenuItem<String>(
            value: texto,
            child: Text(texto,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13),
                overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final finHoy = _finDiaActual();

    if (_filtroCompeticion.isEmpty) {
      _filtroCompeticion = context.l10n.filtroTodas;
      _filtroGeografia = context.l10n.filtroTodas;
      _filtroDistancia = context.l10n.filtroTodas;
    }

    return EsqueletoApp(
      currentIndex: 1,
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
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                    Text(
                      context.l10n.carreras,
                      style: TextStyle(
                          color: colorTexto,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: TextField(
                  style: TextStyle(color: colorTexto),
                  decoration: InputDecoration(
                    hintText: context.l10n.buscarCarrera,
                    hintStyle: TextStyle(color: colorTexto.withOpacity(0.6)),
                    prefixIcon: Icon(Icons.search, color: colorTexto),
                    enabledBorder: UnderlineInputBorder(
                      borderSide:
                          BorderSide(color: colorTexto.withOpacity(0.5)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: colorTexto, width: 2),
                    ),
                  ),
                  onChanged: (valor) {
                    setState(() {
                      _filtroBusqueda = valor.toLowerCase();
                    });
                  },
                ),
              ),
              Expanded(
                child: FutureBuilder<Map<String, dynamic>>(
                  future: _datosAdminFuture,
                  builder: (context, adminSnapshot) {
                    if (adminSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return Center(
                          child: CircularProgressIndicator(color: colorTexto));
                    }

                    final datosMap = adminSnapshot.data;
                    final deportista = datosMap?['deportista'] as Deportista?;
                    final pendientes =
                        ((datosMap?['pendientes'] as List?) ?? []).cast<Carrera>();

                    final bool esAdmin =
                        _deportistaService.tienePermisosAdmin(deportista);

                    final carrerasFiltradas = _carrerasCargadas.where((carrera) {
                      if (!carrera.fecha.isAfter(finHoy)) return false;

                      final nombre = carrera.nombre.toLowerCase();
                      final localidad = carrera.localidad.toLowerCase();
                      final provincia = carrera.provincia.toLowerCase();
                      final coincideTexto = nombre.contains(_filtroBusqueda) ||
                          localidad.contains(_filtroBusqueda) ||
                          provincia.contains(_filtroBusqueda);

                      if (!coincideTexto) return false;

                      bool cumpleCompeticion = true;
                      if (_filtroCompeticion == context.l10n.filtroItra) {
                        cumpleCompeticion = carrera.itra;
                      }
                      if (_filtroCompeticion == context.l10n.filtroUtmb) {
                        cumpleCompeticion = carrera.utmb;
                      }
                      if (_filtroCompeticion == context.l10n.filtroGallegaTrail) {
                        cumpleCompeticion = carrera.campeonatoGalicia;
                      }
                      if (_filtroCompeticion ==
                          context.l10n.filtroGallegaMontana) {
                        cumpleCompeticion = carrera.campeonatoGaliciaMontana;
                      }
                      if (_filtroCompeticion == context.l10n.filtroEspanaTrail) {
                        cumpleCompeticion = carrera.campeonatoEspana;
                      }
                      if (_filtroCompeticion ==
                          context.l10n.filtroEspanaMontana) {
                        cumpleCompeticion = carrera.campeonatoEspanaMontana;
                      }

                      bool cumpleGeografia = true;
                      if (_filtroGeografia == context.l10n.filtroPontevedra) {
                        cumpleGeografia = carrera.provincia == 'Pontevedra';
                      }
                      if (_filtroGeografia == context.l10n.filtroACoruna) {
                        cumpleGeografia = carrera.provincia == 'A Coruña';
                      }
                      if (_filtroGeografia == context.l10n.filtroOurense) {
                        cumpleGeografia = carrera.provincia == 'Ourense';
                      }
                      if (_filtroGeografia == context.l10n.filtroLugo) {
                        cumpleGeografia = carrera.provincia == 'Lugo';
                      }
                      if (_filtroGeografia == context.l10n.filtroRestoEspana) {
                        cumpleGeografia = carrera.pais == 'España' &&
                            carrera.provincia != 'Pontevedra' &&
                            carrera.provincia != 'A Coruña' &&
                            carrera.provincia != 'Ourense' &&
                            carrera.provincia != 'Lugo';
                      }
                      if (_filtroGeografia == context.l10n.filtroPortugal) {
                        cumpleGeografia = carrera.pais == 'Portugal';
                      }
                      if (_filtroGeografia == context.l10n.filtroExtranjero) {
                        cumpleGeografia = carrera.pais != 'España' &&
                            carrera.pais != 'Portugal';
                      }

                      bool cumpleDistancia = true;
                      if (_filtroDistancia != context.l10n.filtroTodas &&
                          carrera.modalidades.isNotEmpty) {
                        cumpleDistancia = carrera.modalidades.any((mod) {
                          if (_filtroDistancia ==
                              context.l10n.filtroKilometroVertical) {
                            return mod.kilometros <= 6;
                          }
                          if (_filtroDistancia ==
                              context.l10n.filtroTrailCorto) {
                            return mod.kilometros >= 8 && mod.kilometros <= 20;
                          }
                          if (_filtroDistancia ==
                              context.l10n.filtroTrailMedio) {
                            return mod.kilometros >= 21 && mod.kilometros <= 30;
                          }
                          if (_filtroDistancia ==
                              context.l10n.filtroMaratonMontana) {
                            return mod.kilometros >= 36 && mod.kilometros <= 45;
                          }
                          if (_filtroDistancia ==
                              context.l10n.filtroTrailLargo) {
                            return mod.kilometros >= 45 && mod.kilometros <= 70;
                          }
                          if (_filtroDistancia ==
                              context.l10n.filtroUltraMedium) {
                            return mod.kilometros >= 42 && mod.kilometros <= 69;
                          }
                          if (_filtroDistancia ==
                              context.l10n.filtroUltraLong) {
                            return mod.kilometros >= 70 && mod.kilometros <= 99;
                          }
                          if (_filtroDistancia == context.l10n.filtroUltraXL) {
                            return mod.kilometros >= 100;
                          }
                          return true;
                        });
                      } else if (_filtroDistancia != context.l10n.filtroTodas &&
                          carrera.modalidades.isEmpty) {
                        cumpleDistancia = false;
                      }

                      return cumpleCompeticion &&
                          cumpleGeografia &&
                          cumpleDistancia;
                    }).toList();

                    return Stack(
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            if (esAdmin && pendientes.isNotEmpty) ...[
                              Text(context.l10n.pendientesAprobacion,
                                  style: TextStyle(
                                      color: colorTexto,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              ...pendientes.map((carreraPend) {
                                return TarjetaCarreraPendiente(
                                  carrera: carreraPend,
                                  onAprobar: () => _aprobarCarrera(carreraPend),
                                  onRechazar: () =>
                                      _rechazarCarrera(carreraPend),
                                );
                              }),
                              const SizedBox(height: 20),
                              Divider(color: colorTexto.withOpacity(0.3)),
                              const SizedBox(height: 10),
                            ],
                            Text(context.l10n.calendarioOficial,
                                style: TextStyle(
                                    color: colorTexto,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            const LeyendaColores(),
                            const SizedBox(height: 15),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _desplegableFiltro(
                                          context.l10n.filtroCompeticion,
                                          _filtroCompeticion,
                                          [
                                            context.l10n.filtroTodas,
                                            context.l10n.filtroItra,
                                            context.l10n.filtroUtmb,
                                            context.l10n.filtroGallegaTrail,
                                            context.l10n.filtroGallegaMontana,
                                            context.l10n.filtroEspanaTrail,
                                            context.l10n.filtroEspanaMontana
                                          ],
                                          (valor) => setState(() =>
                                              _filtroCompeticion =
                                                  (valor ?? '').toString())),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _desplegableFiltro(
                                          context.l10n.filtroGeografia,
                                          _filtroGeografia,
                                          [
                                            context.l10n.filtroTodas,
                                            context.l10n.filtroPontevedra,
                                            context.l10n.filtroACoruna,
                                            context.l10n.filtroOurense,
                                            context.l10n.filtroLugo,
                                            context.l10n.filtroRestoEspana,
                                            context.l10n.filtroPortugal,
                                            context.l10n.filtroExtranjero
                                          ],
                                          (valor) => setState(() =>
                                              _filtroGeografia =
                                                  (valor ?? '').toString())),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                _desplegableFiltro(
                                    context.l10n.filtroDistancia,
                                    _filtroDistancia,
                                    [
                                      context.l10n.filtroTodas,
                                      context.l10n.filtroKilometroVertical,
                                      context.l10n.filtroTrailCorto,
                                      context.l10n.filtroTrailMedio,
                                      context.l10n.filtroMaratonMontana,
                                      context.l10n.filtroTrailLargo,
                                      context.l10n.filtroUltraMedium,
                                      context.l10n.filtroUltraLong,
                                      context.l10n.filtroUltraXL
                                    ],
                                    (valor) => setState(() => _filtroDistancia =
                                        (valor ?? '').toString())),
                              ],
                            ),
                            const SizedBox(height: 20),
                            if (carrerasFiltradas.isEmpty && !_cargandoMas)
                              Center(
                                  child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  context.l10n.noCarrerasFiltros,
                                  style: TextStyle(color: colorTexto),
                                ),
                              )),
                            ...carrerasFiltradas.map((carrera) =>
                                TarjetaCarreraVisual(
                                  carrera: carrera,
                                  inscripcionService: _inscripcionService,
                                )),
                            if (_cargandoMas)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                      color: colorTexto),
                                ),
                              )
                            else if (_hayMasCarreras &&
                                carrerasFiltradas.isNotEmpty)
                              Center(
                                child: TextButton(
                                  onPressed: _cargarMasCarreras,
                                  child: Text(
                                    context.l10n.cargarMasCarreras,
                                    style: TextStyle(
                                        color: colorTexto,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              )
                            else if (!_hayMasCarreras &&
                                carrerasFiltradas.isNotEmpty)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    context.l10n.noHayMasCarreras,
                                    style: TextStyle(
                                        color: colorTexto.withOpacity(0.7),
                                        fontSize: 14),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 80),
                          ],
                        ),
                        if (esAdmin)
                          Positioned(
                            bottom: 20,
                            right: 20,
                            child: FloatingActionButton.extended(
                              backgroundColor:
                                  isDark ? Colors.white : Colores.fondo,
                              foregroundColor:
                                  isDark ? Colors.black : Colores.principal,
                              onPressed: () async {
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const PantallaNuevaCarrera()));
                                _cargarDatosAdmin();
                                _cargarPrimerasCarreras();
                              },
                              icon: Icon(Icons.add,
                                  color: isDark
                                      ? Colors.black
                                      : Colores.principal),
                              label: Text(context.l10n.anadirCarrera,
                                  style: TextStyle(
                                      color: isDark
                                          ? Colors.black
                                          : Colores.principal,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                      ],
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

class TarjetaCarreraVisual extends StatelessWidget {
  final Carrera carrera;
  final InscripcionService inscripcionService;

  const TarjetaCarreraVisual({
    super.key,
    required this.carrera,
    required this.inscripcionService,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: inscripcionService.obtenerNombresInscritos(carrera.id),
      builder: (context, companerosSnapshot) {
        final companeros = companerosSnapshot.data ?? [];

        return Card(
          color: Theme.of(context).colorScheme.surface,
          margin: const EdgeInsets.only(bottom: 15),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        PantallaDetalleCarrera(carrera: carrera)),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.08),
                    border: Border(
                      top: BorderSide(
                        color: ColorProvincia.obtenerColor(
                            carrera.provincia, carrera.pais),
                        width: 8,
                      ),
                    ),
                  ),
                  child: carrera.bannerUrl != null &&
                          carrera.bannerUrl!.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(6),
                          child: Image.network(
                            carrera.bannerUrl!,
                            fit: BoxFit.contain,
                          ),
                        )
                      : Center(
                          child: Icon(Icons.terrain,
                              size: 50,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.5))),
                ),
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        carrera.nombre,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year} · ${carrera.localidad}",
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                            fontSize: 14),
                      ),
                      CircuitosCarrera(carrera: carrera),
                      const SizedBox(height: 15),
                      Text(context.l10n.apuntados,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 5),
                      if (companeros.isEmpty)
                        Text(context.l10n.nadieApuntado,
                            style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.7))),
                      ...companeros.map((c) {
                        final estadoComp = c['estado'];
                        final esInscrito =
                            estadoComp == EstadoInscripcion.inscrito ||
                                estadoComp == 'inscrito';
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Icon(
                                esInscrito ? Icons.check_circle : Icons.star,
                                color: esInscrito ? Colors.green : Colors.amber,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                (c['nombre'] ?? '').toString(),
                                style: TextStyle(
                                  color: esInscrito
                                      ? Colors.green[800]
                                      : Colors.amber[800],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}