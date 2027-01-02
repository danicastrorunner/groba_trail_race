import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';                         // ✅ NUEVO: kIsWeb
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../utils/extensions.dart';
import '../utils/responsive.dart';

import '../models/deportista.dart';
import '../models/carrera.dart';
import '../services/carrera_service.dart';
import '../services/deportista_service.dart';
import '../services/inscripcion_service.dart';
import '../services/auditoria_service.dart';
import '../services/favorito_service.dart';
import '../utils/color_provincia.dart';
import '../widgets/comunes/esqueleto_app.dart';
import '../widgets/comunes/esqueleto_lista.dart';
import '../widgets/comunes/leyenda_colores.dart';
import '../widgets/comunes/calendario_eventos.dart';
import '../widgets/carrera/tarjeta_carrera_pendiente.dart';
import '../widgets/carrera/tarjeta_carrera_visual.dart';
import '../widgets/carrera/modal_carreras_del_dia.dart';

import 'pantalla_nueva_carrera.dart';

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
  bool _modoCalendario = false;

  bool _soloFavoritas = false;
  Set<String> _favoritos = {};

  String? _filtroCompeticion;
  String? _filtroGeografia;
  String? _filtroDistancia;

  String _filtroBusqueda = "";

  @override
  void initState() {
    super.initState();
    _cargarDatosAdmin();
    _cargarPrimerasCarreras();
    _cargarFavoritos();
  }

  void _cargarFavoritos() {
    FavoritoService().streamFavoritos().listen((favs) {
      if (mounted) setState(() => _favoritos = favs);
    });
  }

  DateTime _inicioDiaActual() {
    final ahora = DateTime.now().toUtc();
    return DateTime.utc(ahora.year, ahora.month, ahora.day);
  }

  void _cargarDatosAdmin({bool notificar = false}) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final nuevoFuture = Future.wait<dynamic>([
      uid != null
          ? _deportistaService.obtenerPorId(uid)
          : Future<Deportista?>.value(null),
      _carreraService.obtenerCarrerasPendientes(),
    ]).then((values) {
      return <String, dynamic>{
        'deportista': values[0] as Deportista?,
        'pendientes': (values[1] as List?)?.cast<Carrera>() ?? <Carrera>[],
      };
    });

    if (notificar && mounted) {
      setState(() => _datosAdminFuture = nuevoFuture);
    } else {
      _datosAdminFuture = nuevoFuture;
    }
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

      final resMap = resultado as Map<String, dynamic>?;
      final nuevasCarreras =
          ((resMap?['carreras'] as List?) ?? []).cast<Carrera>();
      final nuevoUltimoDoc = resMap?['ultimoDocumento'] as DocumentSnapshot?;
      final hayMas = (resMap?['hayMas'] as bool?) ??
          (nuevasCarreras.length == _limitePagina);

      final idsExistentes = _carrerasCargadas.map((item) => item.id).toSet();
      final inicioHoy = _inicioDiaActual();

      final sinDuplicar = nuevasCarreras.where((carrera) {
        return !carrera.fecha.isBefore(inicioHoy) &&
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

  Future<void> _refrescarCarrerasPorId(Set<String> ids) async {
    if (ids.isEmpty) return;
    final actualizadas = <String, Carrera>{};
    for (final id in ids) {
      final carrera = await _carreraService.obtenerCarreraPorId(id);
      if (carrera != null) actualizadas[id] = carrera;
    }
    if (!mounted || actualizadas.isEmpty) return;
    setState(() {
      for (int i = 0; i < _carrerasCargadas.length; i++) {
        final actualizada = actualizadas[_carrerasCargadas[i].id];
        if (actualizada != null) {
          _carrerasCargadas[i] = actualizada;
        }
      }
    });
  }

  Future<void> _aprobarCarrera(Carrera carrera) async {
    await _carreraService.validarCarrera(carrera.id);
    _cargarDatosAdmin(notificar: true);
    _cargarPrimerasCarreras();
  }

  Future<void> _rechazarCarrera(Carrera carrera) async {
    final l10n = context.l10n;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.rechazarCarrera),
        content: Text(l10n.confirmarEliminarCarrera(carrera.nombre)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.eliminar),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    await AuditoriaService().registrar(
      accion: 'carrera_rechazada',
      entidad: 'carrera',
      entidadId: carrera.id,
      detalles: {'nombre': carrera.nombre},
    );

    await FirebaseFirestore.instance
        .collection('carreras')
        .doc(carrera.id)
        .delete();
    _cargarDatosAdmin(notificar: true);
    _cargarPrimerasCarreras();
  }

  Widget _desplegableFiltro(
    String label,
    String? valorActual,
    List<String> opciones,
    ValueChanged<String?> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorLabel = isDark ? Colors.pinkAccent : Colores.principal;
    final valorSeguro =
        (valorActual != null && opciones.contains(valorActual))
            ? valorActual
            : opciones.first;

    final estaActivo = valorSeguro != opciones.first;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: estaActivo
            ? Colores.principal.withValues(alpha: 0.1)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: estaActivo
              ? Colores.principal.withValues(alpha: 0.8)
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: DropdownButtonFormField<String>(
        value: valorSeguro,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: colorLabel,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        icon: Icon(Icons.arrow_drop_down, color: colorLabel),
        dropdownColor: Theme.of(context).colorScheme.surface,
        items: opciones.map((texto) {
          return DropdownMenuItem<String>(
            value: texto,
            child: Text(
              texto,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  bool _esTodas(String? filtro, String todas) =>
      filtro == null || filtro == todas;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final inicioHoy = _inicioDiaActual();

    final l10n = context.l10n;
    final todas = l10n.filtroTodas;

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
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
                      l10n.carreras,
                      style: TextStyle(
                        color: colorTexto,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _modoCalendario
                            ? Colores.principal.withValues(alpha: 0.25)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _modoCalendario
                              ? Colores.principal.withValues(alpha: 0.6)
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: IconButton(
                        tooltip: _modoCalendario
                            ? l10n.vistaLista
                            : l10n.vistaCalendario,
                        icon: AnimatedScale(
                          scale: _modoCalendario ? 1.15 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            _modoCalendario
                                ? Icons.view_list
                                : Icons.calendar_month,
                            color: _modoCalendario
                                ? Colores.principal
                                : colorTexto,
                            size: 28,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _modoCalendario = !_modoCalendario;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 5,
                ),
                child: TextField(
                  style: TextStyle(color: colorTexto),
                  decoration: InputDecoration(
                    hintText: l10n.buscarCarrera,
                    hintStyle:
                        TextStyle(color: colorTexto.withValues(alpha: 0.6)),
                    prefixIcon: Icon(Icons.search, color: colorTexto),
                    enabledBorder: UnderlineInputBorder(
                      borderSide:
                          BorderSide(color: colorTexto.withValues(alpha: 0.5)),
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
                      return const EsqueletoLista(cantidad: 3);
                    }

                    final datosMap = adminSnapshot.data;
                    final deportista = datosMap?['deportista'] as Deportista?;
                    final pendientes =
                        ((datosMap?['pendientes'] as List?) ?? [])
                            .cast<Carrera>();

                    final bool esAdmin =
                        _deportistaService.tienePermisosAdmin(deportista);

                    final carrerasFiltradas =
                        _carrerasCargadas.where((carrera) {
                      if (_soloFavoritas &&
                          !_favoritos.contains(carrera.id)) {
                        return false;
                      }

                      if (carrera.fecha.isBefore(inicioHoy)) return false;

                      final nombre = carrera.nombre.toLowerCase();
                      final localidad = carrera.localidad.toLowerCase();
                      final provincia = carrera.provincia.toLowerCase();
                      final coincideTexto = nombre.contains(_filtroBusqueda) ||
                          localidad.contains(_filtroBusqueda) ||
                          provincia.contains(_filtroBusqueda);

                      if (!coincideTexto) return false;

                      bool cumpleCompeticion = true;
                      if (_filtroCompeticion == l10n.filtroItra) {
                        cumpleCompeticion = carrera.itra;
                      }
                      if (_filtroCompeticion == l10n.filtroUtmb) {
                        cumpleCompeticion = carrera.utmb;
                      }
                      if (_filtroCompeticion == l10n.filtroGallegaTrail) {
                        cumpleCompeticion = carrera.campeonatoGalicia;
                      }
                      if (_filtroCompeticion == l10n.filtroGallegaMontana) {
                        cumpleCompeticion = carrera.campeonatoGaliciaMontana;
                      }
                      if (_filtroCompeticion == l10n.filtroEspanaTrail) {
                        cumpleCompeticion = carrera.campeonatoEspana;
                      }
                      if (_filtroCompeticion == l10n.filtroEspanaMontana) {
                        cumpleCompeticion = carrera.campeonatoEspanaMontana;
                      }

                      bool cumpleGeografia = true;
                      if (_filtroGeografia == l10n.filtroPontevedra) {
                        cumpleGeografia = carrera.provincia == 'Pontevedra';
                      }
                      if (_filtroGeografia == l10n.filtroACoruna) {
                        cumpleGeografia = carrera.provincia == 'A Coruña';
                      }
                      if (_filtroGeografia == l10n.filtroOurense) {
                        cumpleGeografia = carrera.provincia == 'Ourense';
                      }
                      if (_filtroGeografia == l10n.filtroLugo) {
                        cumpleGeografia = carrera.provincia == 'Lugo';
                      }
                      if (_filtroGeografia == l10n.filtroRestoEspana) {
                        cumpleGeografia = carrera.pais == 'España' &&
                            carrera.provincia != 'Pontevedra' &&
                            carrera.provincia != 'A Coruña' &&
                            carrera.provincia != 'Ourense' &&
                            carrera.provincia != 'Lugo';
                      }
                      if (_filtroGeografia == l10n.filtroPortugal) {
                        cumpleGeografia = carrera.pais == 'Portugal';
                      }
                      if (_filtroGeografia == l10n.filtroExtranjero) {
                        cumpleGeografia = carrera.pais != 'España' &&
                            carrera.pais != 'Portugal';
                      }

                      bool cumpleDistancia = true;
                      if (!_esTodas(_filtroDistancia, todas) &&
                          carrera.modalidades.isNotEmpty) {
                        cumpleDistancia = carrera.modalidades.any((mod) {
                          if (_filtroDistancia ==
                              l10n.filtroKilometroVertical) {
                            return mod.kilometros <= 6;
                          }
                          if (_filtroDistancia == l10n.filtroTrailCorto) {
                            return mod.kilometros >= 8 && mod.kilometros <= 20;
                          }
                          if (_filtroDistancia == l10n.filtroTrailMedio) {
                            return mod.kilometros >= 21 && mod.kilometros <= 30;
                          }
                          if (_filtroDistancia ==
                              l10n.filtroMaratonMontana) {
                            return mod.kilometros >= 36 && mod.kilometros <= 45;
                          }
                          if (_filtroDistancia == l10n.filtroTrailLargo) {
                            return mod.kilometros >= 45 && mod.kilometros <= 70;
                          }
                          if (_filtroDistancia == l10n.filtroUltraMedium) {
                            return mod.kilometros >= 42 && mod.kilometros <= 69;
                          }
                          if (_filtroDistancia == l10n.filtroUltraLong) {
                            return mod.kilometros >= 70 && mod.kilometros <= 99;
                          }
                          if (_filtroDistancia == l10n.filtroUltraXL) {
                            return mod.kilometros >= 100;
                          }
                          return true;
                        });
                      } else if (!_esTodas(_filtroDistancia, todas) &&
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
                              Text(
                                l10n.pendientesAprobacion,
                                style: TextStyle(
                                  color: colorTexto,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...pendientes.map((carreraPend) {
                                return TarjetaCarreraPendiente(
                                  carrera: carreraPend,
                                  onAprobar: () =>
                                      _aprobarCarrera(carreraPend),
                                  onRechazar: () =>
                                      _rechazarCarrera(carreraPend),
                                );
                              }),
                              const SizedBox(height: 20),
                              Divider(
                                color: colorTexto.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Text(
                              l10n.calendarioOficial,
                              style: TextStyle(
                                color: colorTexto,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const LeyendaColores(),
                            const SizedBox(height: 15),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _desplegableFiltro(
                                        l10n.filtroCompeticion,
                                        _filtroCompeticion,
                                        [
                                          l10n.filtroTodas,
                                          l10n.filtroItra,
                                          l10n.filtroUtmb,
                                          l10n.filtroGallegaTrail,
                                          l10n.filtroGallegaMontana,
                                          l10n.filtroEspanaTrail,
                                          l10n.filtroEspanaMontana,
                                        ],
                                        (valor) => setState(
                                          () => _filtroCompeticion = valor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _desplegableFiltro(
                                        l10n.filtroGeografia,
                                        _filtroGeografia,
                                        [
                                          l10n.filtroTodas,
                                          l10n.filtroPontevedra,
                                          l10n.filtroACoruna,
                                          l10n.filtroOurense,
                                          l10n.filtroLugo,
                                          l10n.filtroRestoEspana,
                                          l10n.filtroPortugal,
                                          l10n.filtroExtranjero,
                                        ],
                                        (valor) => setState(
                                          () => _filtroGeografia = valor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                _desplegableFiltro(
                                  l10n.filtroDistancia,
                                  _filtroDistancia,
                                  [
                                    l10n.filtroTodas,
                                    l10n.filtroKilometroVertical,
                                    l10n.filtroTrailCorto,
                                    l10n.filtroTrailMedio,
                                    l10n.filtroMaratonMontana,
                                    l10n.filtroTrailLargo,
                                    l10n.filtroUltraMedium,
                                    l10n.filtroUltraLong,
                                    l10n.filtroUltraXL,
                                  ],
                                  (valor) => setState(
                                    () => _filtroDistancia = valor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: ChoiceChip(
                                label: Text(l10n.soloFavoritas),
                                avatar: Icon(
                                  Icons.star,
                                  size: 16,
                                  color: _soloFavoritas
                                      ? Colors.amber
                                      : colorTexto,
                                ),
                                selected: _soloFavoritas,
                                onSelected: (selected) {
                                  setState(() => _soloFavoritas = selected);
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (_modoCalendario)
                              CalendarioEventos<Carrera>(
                                elementos: carrerasFiltradas,
                                obtenerFecha: (carrera) => carrera.fecha,
                                obtenerColorMarcador: (carrera) =>
                                    ColorProvincia.obtenerColor(
                                  carrera.provincia,
                                  carrera.pais,
                                ),
                                onDiaPulsado: (context, carrerasDelDia) async {
                                  final idsVistos = await mostrarCarrerasDelDia(
                                    context,
                                    dia: carrerasDelDia.first.fecha,
                                    carreras: carrerasDelDia,
                                  );
                                  if (idsVistos != null &&
                                      idsVistos.isNotEmpty) {
                                    await _refrescarCarrerasPorId(idsVistos);
                                  }
                                },
                              )
                            else ...[
                              if (carrerasFiltradas.isEmpty && !_cargandoMas)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Text(
                                      l10n.noCarrerasFiltros,
                                      style: TextStyle(color: colorTexto),
                                    ),
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    // ✅ En web forzamos 1 columna para que se vea como el APK
                                    final columnas = kIsWeb
                                        ? 1
                                        : Responsive.columnas(context);
                                    const spacing = 15.0;
                                    final ancho = (constraints.maxWidth -
                                            spacing * (columnas - 1)) /
                                        columnas;
                                    return Wrap(
                                      spacing: spacing,
                                      runSpacing: spacing,
                                      children: carrerasFiltradas.map((carrera) {
                                        return SizedBox(
                                          width: ancho,
                                          child: TarjetaCarreraVisual(
                                            carrera: carrera,
                                            inscripcionService:
                                                _inscripcionService,
                                            onRefrescar:
                                                _cargarPrimerasCarreras,
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                            ],
                            if (_cargandoMas)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    color: colorTexto,
                                  ),
                                ),
                              )
                            else if (_hayMasCarreras &&
                                carrerasFiltradas.isNotEmpty)
                              Center(
                                child: TextButton(
                                  onPressed: _cargarMasCarreras,
                                  child: Text(
                                    l10n.cargarMasCarreras,
                                    style: TextStyle(
                                      color: colorTexto,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              )
                            else if (!_hayMasCarreras &&
                                carrerasFiltradas.isNotEmpty)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    l10n.noHayMasCarreras,
                                    style: TextStyle(
                                      color:
                                          colorTexto.withValues(alpha: 0.7),
                                      fontSize: 14,
                                    ),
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
                                        const PantallaNuevaCarrera(),
                                  ),
                                );
                                _cargarDatosAdmin(notificar: true);
                                _cargarPrimerasCarreras();
                              },
                              icon: Icon(
                                Icons.add,
                                color: isDark
                                    ? Colors.black
                                    : Colores.principal,
                              ),
                              label: Text(
                                l10n.anadirCarrera,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.black
                                      : Colores.principal,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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