import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';                         // ✅ NUEVO: kIsWeb
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';

import '../models/carrera.dart';
import '../enums/estado_inscripcion.dart';
import '../services/carrera_service.dart';
import '../services/inscripcion_service.dart';
import '../services/compartir_service.dart';
import '../config/colores.dart';
import '../utils/color_provincia.dart';
import '../utils/responsive.dart';
import '../widgets/comunes/leyenda_colores.dart';
import '../widgets/comunes/calendario_eventos.dart';
import '../widgets/comunes/tarjeta_pulsable.dart';
import '../widgets/comunes/esqueleto_lista.dart';
import '../widgets/comunes/boton_favorito.dart';
import '../widgets/carrera/circuitos_carrera.dart';
import '../widgets/carrera/modal_carreras_del_dia.dart';
import '../widgets/comunes/esqueleto_app.dart';
import 'pantalla_detalle_carrera.dart';
import '../utils/extensions.dart';

class PantallaInscritos extends StatefulWidget {
  const PantallaInscritos({super.key});

  @override
  State<PantallaInscritos> createState() => _PantallaInscritosState();
}

class _PantallaInscritosState extends State<PantallaInscritos> {
  final InscripcionService _inscripcionService = InscripcionService();
  final CarreraService _carreraService = CarreraService();

  final List<Map<String, dynamic>> _inscripcionesCargadas = [];
  DocumentSnapshot? _ultimoDocumento;
  bool _cargandoMas = false;
  bool _hayMasInscripciones = true;
  bool _modoCalendario = false;

  String? _filtroCompeticion;
  String? _filtroGeografia;
  String? _filtroDistancia;

  String _filtroBusqueda = "";

  @override
  void initState() {
    super.initState();
    _cargarPrimerasInscripciones();
  }

  DateTime _finDiaActual() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day, 23, 59, 59);
  }

  Future<void> _cargarPrimerasInscripciones() async {
    setState(() {
      _inscripcionesCargadas.clear();
      _ultimoDocumento = null;
      _hayMasInscripciones = true;
    });
    await _cargarMasInscripciones();
  }

  Future<void> _cargarMasInscripciones() async {
    if (_cargandoMas || !_hayMasInscripciones) return;

    setState(() => _cargandoMas = true);

    try {
      final resultado = await _inscripcionService.obtenerInscritosPaginados(
        limite: 10,
        ultimoDocumento: _ultimoDocumento,
      );

      final resMap = resultado as Map<String, dynamic>?;
      final nuevasInscripciones =
          (resMap?['inscripcionesConCarrera'] as List?) ?? [];
      final nuevoUltimoDoc = resMap?['ultimoDocumento'] as DocumentSnapshot?;
      final hayMas = (resMap?['hayMas'] as bool?) ?? false;

      final idsExistentes = _inscripcionesCargadas
          .map((e) => (e['carrera'] as Carrera).id)
          .toSet();

      final finHoy = _finDiaActual();

      final sinDuplicar = nuevasInscripciones.where((raw) {
        final mapa = Map<String, dynamic>.from(raw as Map);
        final carrera = mapa['carrera'] as Carrera;
        return carrera.fecha.isAfter(finHoy) &&
            !idsExistentes.contains(carrera.id);
      }).map((raw) => Map<String, dynamic>.from(raw as Map)).toList();

      if (!mounted) return;
      setState(() {
        _inscripcionesCargadas.addAll(sinDuplicar);
        if (nuevoUltimoDoc != null) {
          _ultimoDocumento = nuevoUltimoDoc;
        }
        _hayMasInscripciones = hayMas;
        _cargandoMas = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hayMasInscripciones = false;
        _cargandoMas = false;
      });
    }
  }

  Future<void> _refrescarInscripcionesPorId(Set<String> ids) async {
    if (ids.isEmpty) return;
    final actualizadas = <String, Carrera>{};
    for (final id in ids) {
      final carrera = await _carreraService.obtenerCarreraPorId(id);
      if (carrera != null) actualizadas[id] = carrera;
    }
    if (!mounted || actualizadas.isEmpty) return;
    setState(() {
      for (int i = 0; i < _inscripcionesCargadas.length; i++) {
        final item = _inscripcionesCargadas[i];
        final carreraId = (item['carrera'] as Carrera).id;
        final actualizada = actualizadas[carreraId];
        if (actualizada != null) {
          _inscripcionesCargadas[i] = {...item, 'carrera': actualizada};
        }
      }
    });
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
              color: colorLabel, fontSize: 12, fontWeight: FontWeight.bold),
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

  Carrera _carreraDe(Map<String, dynamic> item) =>
      item['carrera'] as Carrera;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final finHoy = _finDiaActual();

    final l10n = context.l10n;
    final todas = l10n.filtroTodas;

    final inscripcionesFiltradas = _inscripcionesCargadas.where((item) {
      final carrera = _carreraDe(item);

      if (!carrera.fecha.isAfter(finHoy)) return false;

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
        cumpleGeografia =
            carrera.pais != 'España' && carrera.pais != 'Portugal';
      }

      bool cumpleDistancia = true;
      if (!_esTodas(_filtroDistancia, todas) &&
          carrera.modalidades.isNotEmpty) {
        cumpleDistancia = carrera.modalidades.any((mod) {
          if (_filtroDistancia == l10n.filtroKilometroVertical) {
            return mod.kilometros <= 6;
          }
          if (_filtroDistancia == l10n.filtroTrailCorto) {
            return mod.kilometros >= 8 && mod.kilometros <= 20;
          }
          if (_filtroDistancia == l10n.filtroTrailMedio) {
            return mod.kilometros >= 21 && mod.kilometros <= 30;
          }
          if (_filtroDistancia == l10n.filtroMaratonMontana) {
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

      return cumpleCompeticion && cumpleGeografia && cumpleDistancia;
    }).toList();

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
                      l10n.carrerasInscritos,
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: LeyendaColores(),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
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
                              l10n.filtroEspanaMontana
                            ],
                            (valor) =>
                                setState(() => _filtroCompeticion = valor),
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
                              l10n.filtroExtranjero
                            ],
                            (valor) =>
                                setState(() => _filtroGeografia = valor),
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
                        l10n.filtroUltraXL
                      ],
                      (valor) => setState(() => _filtroDistancia = valor),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: _construirCuerpo(
                  context: context,
                  colorTexto: colorTexto,
                  inscripcionesFiltradas: inscripcionesFiltradas,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirCuerpo({
    required BuildContext context,
    required Color colorTexto,
    required List<Map<String, dynamic>> inscripcionesFiltradas,
  }) {
    final l10n = context.l10n;

    if (_inscripcionesCargadas.isEmpty && _cargandoMas) {
      return const EsqueletoLista(cantidad: 3);
    }

    if (inscripcionesFiltradas.isEmpty && !_cargandoMas) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            l10n.noCarrerasFiltros,
            style: TextStyle(color: colorTexto, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_modoCalendario) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          CalendarioEventos<Map<String, dynamic>>(
            elementos: inscripcionesFiltradas,
            obtenerFecha: (item) => _carreraDe(item).fecha,
            obtenerColorMarcador: (item) {
              final carrera = _carreraDe(item);
              return ColorProvincia.obtenerColor(
                  carrera.provincia, carrera.pais);
            },
            onDiaPulsado: (context, itemsDelDia) async {
              final carrerasDelDia =
                  itemsDelDia.map(_carreraDe).toList();
              final idsVistos = await mostrarCarrerasDelDia(
                context,
                dia: carrerasDelDia.first.fecha,
                carreras: carrerasDelDia,
              );
              if (idsVistos != null && idsVistos.isNotEmpty) {
                await _refrescarInscripcionesPorId(idsVistos);
              }
            },
          ),
          if (_cargandoMas)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: CircularProgressIndicator(color: colorTexto),
              ),
            )
          else if (_hayMasInscripciones && inscripcionesFiltradas.isNotEmpty)
            Center(
              child: TextButton(
                onPressed: _cargarMasInscripciones,
                child: Text(
                  l10n.cargarMasCarreras,
                  style: TextStyle(
                    color: colorTexto,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 40),
        ],
      );
    }

    // Responsive: LayoutBuilder + Wrap
    return LayoutBuilder(
      builder: (context, constraints) {
        // ✅ En web forzamos 1 columna para que se vea como el APK
        final columnas = kIsWeb ? 1 : Responsive.columnas(context);
        const spacing = 15.0;
        final ancho =
            (constraints.maxWidth - spacing * (columnas - 1)) / columnas;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: inscripcionesFiltradas.map((item) {
                  return SizedBox(
                    width: ancho,
                    child: _TarjetaInscrito(
                      carrera: _carreraDe(item),
                      inscripcionService: _inscripcionService,
                      onRefrescar: _cargarPrimerasInscripciones,
                    ),
                  );
                }).toList(),
              ),
              if (_cargandoMas)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(color: colorTexto),
                  ),
                )
              else if (_hayMasInscripciones)
                Center(
                  child: TextButton(
                    onPressed: _cargarMasInscripciones,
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
              else if (_inscripcionesCargadas.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      l10n.noHayMasCarreras,
                      style: TextStyle(
                        color: colorTexto.withValues(alpha: 0.75),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TarjetaInscrito extends StatelessWidget {
  final Carrera carrera;
  final InscripcionService inscripcionService;
  final Future<void> Function()? onRefrescar;

  const _TarjetaInscrito({
    required this.carrera,
    required this.inscripcionService,
    this.onRefrescar,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: inscripcionService.obtenerNombresInscritos(carrera.id),
      builder: (context, companerosSnapshot) {
        final companeros =
            companerosSnapshot.data ?? <Map<String, dynamic>>[];

        return Card(
          color: Theme.of(context).colorScheme.surface,
          margin: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          clipBehavior: Clip.antiAlias,
          child: TarjetaPulsable(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PantallaDetalleCarrera(carrera: carrera),
                ),
              );
              if (onRefrescar != null) await onRefrescar!();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner con botones de favorito y compartir
                Stack(
                  children: [
                    Container(
                      height: 160,
                      width: double.infinity,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.06),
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
                          ? Hero(
                              tag: 'banner_${carrera.id}',
                              child: CachedNetworkImage(
                                imageUrl: carrera.bannerUrl!,
                                fit: BoxFit.contain,
                                placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (_, __, ___) => const Center(
                                  child: Icon(Icons.broken_image, size: 48),
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(
                                Icons.terrain,
                                size: 50,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                    ),
                    // Botón favorito
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Material(
                        color: Colors.black45,
                        shape: const CircleBorder(),
                        child: BotonFavorito(
                          carreraId: carrera.id,
                          size: 18,
                          colorActivo: Colors.amber,
                          colorInactivo: Colors.white,
                        ),
                      ),
                    ),
                    // Botón compartir
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Material(
                        color: Colors.black45,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: const Icon(
                            Icons.share,
                            color: Colors.white,
                            size: 18,
                          ),
                          tooltip: context.l10n.compartirCarreraTooltip,
                          onPressed: () =>
                              CompartirService().compartirCarrera(carrera),
                        ),
                      ),
                    ),
                  ],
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
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year} · ${carrera.localidad}",
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                      CircuitosCarrera(carrera: carrera),
                      const SizedBox(height: 15),
                      Text(
                        context.l10n.apuntados,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 5),
                      if (companeros.isEmpty)
                        Text(
                          context.l10n.nadieApuntado,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.7),
                          ),
                        ),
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