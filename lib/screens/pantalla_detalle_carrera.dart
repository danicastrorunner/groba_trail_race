import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';   // ✅ NUEVO

import '../config/colores.dart';
import '../models/carrera.dart';
import '../models/deportista.dart';
import '../models/inscripcion.dart';
import '../enums/estado_inscripcion.dart';
import '../services/deportista_service.dart';
import '../services/inscripcion_service.dart';
import '../services/compartir_service.dart';
import '../utils/extensions.dart';
import '../utils/responsive.dart';
import '../widgets/carrera/tablon_anuncios.dart';
import '../widgets/comunes/boton_favorito.dart';
import 'pantalla_nueva_carrera.dart';

class PantallaDetalleCarrera extends StatefulWidget {
  final Carrera carrera;

  /// ✅ Si es true, no se muestran los botones de inscripción.
  /// Útil cuando se abre desde la ficha de otro deportista.
  final bool soloLectura;

  const PantallaDetalleCarrera({
    super.key,
    required this.carrera,
    this.soloLectura = false,
  });

  @override
  State<PantallaDetalleCarrera> createState() => _PantallaDetalleCarreraState();
}

class _PantallaDetalleCarreraState extends State<PantallaDetalleCarrera> {
  final DeportistaService _deportistaService = DeportistaService();
  final InscripcionService _inscripcionService = InscripcionService();
  final usuario = FirebaseAuth.instance.currentUser;

  late Carrera _carreraActual;
  Inscripcion? _miInscripcion;
  bool _cargando = true;
  bool _esAdmin = false;
  String? _modalidadSeleccionadaId;
  bool _haHabidoCambios = false;

  final List<Map<String, dynamic>> _listaCompaneros = [];

  @override
  void initState() {
    super.initState();
    _carreraActual = widget.carrera;
    _comprobarEstadoYRol();
    _cargarCompaneros();
  }

  Future<void> _cargarCompaneros() async {
    final lista =
        await _inscripcionService.obtenerNombresInscritos(_carreraActual.id);
    if (!mounted) return;
    setState(() {
      _listaCompaneros
        ..clear()
        ..addAll(lista);
    });
  }

  Future<void> _comprobarEstadoYRol() async {
    if (usuario == null) {
      setState(() => _cargando = false);
      return;
    }

    bool esAdmin = false;
    try {
      final deportista = await _deportistaService.obtenerPorId(usuario!.uid);
      esAdmin = _deportistaService.tienePermisosAdmin(deportista);
    } catch (_) {}

    Inscripcion? inscripcion;
    if (!widget.soloLectura) {
      inscripcion = await _inscripcionService.comprobarInscripcion(
          usuario!.uid, _carreraActual.id);
    }

    if (!mounted) return;
    setState(() {
      _esAdmin = esAdmin;
      _miInscripcion = inscripcion;
      _cargando = false;
      if (inscripcion != null) {
        _modalidadSeleccionadaId = inscripcion.idModalidad;
      } else if (_carreraActual.modalidades.isNotEmpty) {
        _modalidadSeleccionadaId = _carreraActual.modalidades.first.id;
      }
    });
  }

  Future<void> _editarCarrera() async {
    final resultado = await Navigator.push<Carrera>(
      context,
      MaterialPageRoute(
        builder: (_) => PantallaNuevaCarrera(carreraEditar: _carreraActual),
      ),
    );

    if (resultado != null && mounted) {
      setState(() {
        _carreraActual = resultado;
        _haHabidoCambios = true;
        if (_carreraActual.modalidades.isNotEmpty &&
            !_carreraActual.modalidades
                .any((m) => m.id == _modalidadSeleccionadaId)) {
          _modalidadSeleccionadaId = _carreraActual.modalidades.first.id;
        }
      });
    }
  }

  Future<void> _abrirEnlace(String url) async {
    final limpia = url.trim();
    if (limpia.isEmpty) return;
    final uri = Uri.tryParse(
      limpia.startsWith('http://') || limpia.startsWith('https://')
          ? limpia
          : 'https://$limpia',
    );
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${context.l10n.errorAbrirEnlace}$limpia")),
        );
      }
    }
  }

  void _verCartelCompleto(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image,
                        color: Colors.white54, size: 48),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _apuntarse(EstadoInscripcion estado) async {
    if (usuario == null || _modalidadSeleccionadaId == null) return;

    setState(() => _cargando = true);

    String aliasDeportista = "deportista";
    try {
      final Deportista? deportista =
          await _deportistaService.obtenerPorId(usuario!.uid);
      if (deportista != null) {
        final nombre = deportista.nombre.trim().toLowerCase();
        final apellidos = deportista.apellidos.trim().toLowerCase();

        final nombreLimpio =
            nombre.replaceAll(' ', '').replaceAll(RegExp(r'[^a-z]'), '');
        final apellidosLimpios =
            apellidos.replaceAll(' ', '').replaceAll(RegExp(r'[^a-z]'), '');

        final inicialesApellidos = apellidosLimpios.length >= 4
            ? apellidosLimpios.substring(0, 4)
            : apellidosLimpios;

        aliasDeportista = "$nombreLimpio$inicialesApellidos";
      }
    } catch (e) {
      debugPrint("${context.l10n.errorAlias}$e");
    }

    final String idInscripcion = "${aliasDeportista}_${_carreraActual.id}";

    final nuevaInscripcion = Inscripcion(
      id: idInscripcion,
      deportistaId: usuario!.uid,
      carreraId: _carreraActual.id,
      idModalidad: _modalidadSeleccionadaId!,
      fechaInscripcion: DateTime.now(),
      estado: estado,
    );

    await _inscripcionService.guardar(nuevaInscripcion);
    await _cargarCompaneros();

    if (!mounted) return;
    setState(() {
      _miInscripcion = nuevaInscripcion;
      _cargando = false;
      _haHabidoCambios = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(estado == EstadoInscripcion.inscrito
            ? context.l10n.teHasInscrito
            : context.l10n.marcadoComoInteresado),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _borrarInscripcion() async {
    if (_miInscripcion == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.cancelarInscripcion),
        content: Text(context.l10n.confirmarCancelarInscripcion),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.no)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.siCancelar)),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _cargando = true);
    await _inscripcionService.eliminar(_miInscripcion!.id);
    await _cargarCompaneros();

    if (!mounted) return;
    setState(() {
      _miInscripcion = null;
      _cargando = false;
      _haHabidoCambios = true;
      if (_carreraActual.modalidades.isNotEmpty) {
        _modalidadSeleccionadaId = _carreraActual.modalidades.first.id;
      }
    });
  }

  List<String> _obtenerEtiquetasCompeticion(BuildContext context, Carrera c) {
    final etiquetas = <String>[];
    if (c.itra) etiquetas.add(context.l10n.filtroItra);
    if (c.utmb) etiquetas.add(context.l10n.filtroUtmb);
    if (c.campeonatoGalicia) etiquetas.add(context.l10n.filtroGallegaTrail);
    if (c.campeonatoGaliciaMontana) {
      etiquetas.add(context.l10n.filtroGallegaMontana);
    }
    if (c.campeonatoEspana) etiquetas.add(context.l10n.filtroEspanaTrail);
    if (c.campeonatoEspanaMontana) {
      etiquetas.add(context.l10n.filtroEspanaMontana);
    }
    return etiquetas;
  }

  String _formatearUbicacion(Carrera c) {
    final partes = <String>[];
    final loc =
        c.localidad.trim().isNotEmpty ? c.localidad.trim() : c.lugar.trim();
    if (loc.isNotEmpty) partes.add(loc);
    if (c.provincia.trim().isNotEmpty) partes.add("(${c.provincia.trim()})");
    if (c.pais.trim().isNotEmpty) partes.add("· ${c.pais.trim()}");
    return partes.join(" ");
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final colorSuperficie = Theme.of(context).colorScheme.surface;
    final colorOnSurface = Theme.of(context).colorScheme.onSurface;
    final c = _carreraActual;
    final tieneBanner = c.bannerUrl != null && c.bannerUrl!.trim().isNotEmpty;
    final etiquetasCompeticion = _obtenerEtiquetasCompeticion(context, c);
    final ubicacionTexto = _formatearUbicacion(c);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.pop(context, _haHabidoCambios);
      },
      child: Scaffold(
        body: Container(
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
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: colorTexto),
                        onPressed: () =>
                            Navigator.pop(context, _haHabidoCambios),
                      ),
                      Expanded(
                        child: Text(
                          c.nombre,
                          style: TextStyle(
                            color: colorTexto,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      BotonFavorito(
                        carreraId: c.id,
                        size: 24,
                        colorActivo: Colors.amber,
                        colorInactivo: colorTexto,
                      ),
                      IconButton(
                        icon: Icon(Icons.share, color: colorTexto),
                        tooltip: 'Compartir carrera',
                        onPressed: () =>
                            CompartirService().compartirCarrera(c),
                      ),
                      if (_esAdmin && !widget.soloLectura)
                        IconButton(
                          icon: Icon(Icons.edit, color: colorTexto),
                          tooltip: "Editar carrera",
                          onPressed: _editarCarrera,
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: Responsive.anchoMaximoContenido,
                      ),
                      child: _cargando
                          ? Center(
                              child: CircularProgressIndicator(
                                  color: colorTexto))
                          : ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: colorSuperficie,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colorOnSurface
                                            .withValues(alpha: 0.1),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (tieneBanner) ...[
                                        GestureDetector(
                                          onTap: () => _verCartelCompleto(
                                              context, c.bannerUrl!.trim()),
                                          child: Container(
                                            height: 240,
                                            width: double.infinity,
                                            padding:
                                                const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: colorOnSurface
                                                  .withValues(alpha: 0.06),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: Hero(
                                              tag: 'banner_${c.id}',
                                              child: CachedNetworkImage(
                                                imageUrl: c.bannerUrl!.trim(),
                                                fit: BoxFit.contain,
                                                placeholder: (_, __) =>
                                                    const Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                                errorWidget: (_, __, ___) =>
                                                    const Center(
                                                  child: Icon(
                                                      Icons.broken_image,
                                                      size: 48),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                      Text(
                                        c.nombre,
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                          color: colorOnSurface,
                                        ),
                                      ),
                                      if (ubicacionTexto.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Icon(Icons.location_on,
                                                size: 18,
                                                color: Colores.principal),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                ubicacionTexto,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: colorOnSurface
                                                      .withValues(alpha: 0.75),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today,
                                              size: 18,
                                              color: Colores.principal),
                                          const SizedBox(width: 6),
                                          Text(
                                            "${context.l10n.fechaLabel} ${c.fecha.day}/${c.fecha.month}/${c.fecha.year}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: colorOnSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (c.organizador.trim().isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(Icons.groups,
                                                size: 18,
                                                color: Colores.principal),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                "${context.l10n.organizadorLabel}: ${c.organizador.trim()}",
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  color: colorOnSurface,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      if (c.descripcion.trim().isNotEmpty) ...[
                                        const SizedBox(height: 16),
                                        Text(
                                          context.l10n.descripcionCarreraLabel,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: colorOnSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          c.descripcion.trim(),
                                          style: TextStyle(
                                            fontSize: 15,
                                            height: 1.4,
                                            color: colorOnSurface
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                      if (etiquetasCompeticion
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 16),
                                        Text(
                                          context.l10n.filtroCompeticion,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: colorOnSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: etiquetasCompeticion
                                              .map((etiqueta) => Container(
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 10,
                                                            vertical: 5),
                                                    decoration: BoxDecoration(
                                                      color: Colores.principal
                                                          .withValues(
                                                              alpha: 0.12),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    child: Text(
                                                      etiqueta,
                                                      style: TextStyle(
                                                        color:
                                                            Colores.principal,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ))
                                              .toList(),
                                        ),
                                      ],
                                      const SizedBox(height: 16),
                                      Text(
                                        context.l10n.distanciasDesniveles,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: colorOnSurface,
                                        ),
                                      ),
                                      if (c.modalidades.isEmpty)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 5),
                                          child: Text(
                                            "-",
                                            style: TextStyle(
                                                color: colorOnSurface
                                                    .withValues(alpha: 0.7)),
                                          ),
                                        )
                                      else
                                        ...c.modalidades.map((m) {
                                          final etiquetaModalidad =
                                              m.nombre.trim().isEmpty
                                                  ? context.l10n.distanciaLabel
                                                  : m.nombre.trim();
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(top: 5),
                                            child: Text(
                                              "• $etiquetaModalidad : ${m.kilometros} km · ${m.desnivelPositivo} m+",
                                              style: TextStyle(
                                                  color: colorOnSurface),
                                            ),
                                          );
                                        }),
                                      if (c.webOficial.trim().isNotEmpty) ...[
                                        const SizedBox(height: 18),
                                        ElevatedButton.icon(
                                          onPressed: () =>
                                              _abrirEnlace(c.webOficial),
                                          icon: const Icon(Icons.language,
                                              size: 18),
                                          label: Text(context.l10n.webOficial),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colores.principal,
                                            foregroundColor: Colors.white,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 20),
                                      Text(
                                        context.l10n.companerosApuntados,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: colorOnSurface,
                                        ),
                                      ),
                                      if (_listaCompaneros.isEmpty)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 5),
                                          child: Text(
                                            context.l10n.nadieApuntado,
                                            style: TextStyle(
                                              color: colorOnSurface
                                                  .withValues(alpha: 0.7),
                                            ),
                                          ),
                                        ),
                                      ..._listaCompaneros.map((companero) {
                                        final estadoComp = companero['estado'];
                                        final esInscrito = estadoComp ==
                                                EstadoInscripcion.inscrito ||
                                            estadoComp == 'inscrito';
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(top: 5),
                                          child: Row(
                                            children: [
                                              Icon(
                                                esInscrito
                                                    ? Icons.check_circle
                                                    : Icons.star,
                                                color: esInscrito
                                                    ? Colors.green
                                                    : Colors.amber,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                (companero['nombre'] ?? '')
                                                    .toString(),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  color: esInscrito
                                                      ? Colors.green[800]
                                                      : Colors.amber[800],
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 30),
                                if (!widget.soloLectura) ...[
                                  if (_miInscripcion == null) ...[
                                    ElevatedButton.icon(
                                      onPressed: () => _apuntarse(
                                          EstadoInscripcion.inscrito),
                                      icon: const Icon(Icons.check_circle),
                                      label: Text(context
                                          .l10n.inscribirmeOficialmente),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colorSuperficie,
                                        foregroundColor: Colors.green,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 15),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        textStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    OutlinedButton.icon(
                                      onPressed: () => _apuntarse(
                                          EstadoInscripcion.interesado),
                                      icon: const Icon(Icons.star),
                                      label: Text(
                                          context.l10n.meInteresaNoOficial),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: colorTexto,
                                        side: BorderSide(
                                            color: colorTexto, width: 2),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 15),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        textStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ] else ...[
                                    Builder(builder: (context) {
                                      final inscripcion = _miInscripcion!;
                                      final esInscrito = inscripcion.estado ==
                                          EstadoInscripcion.inscrito;
                                      return Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(15),
                                            decoration: BoxDecoration(
                                              color: colorSuperficie,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  esInscrito
                                                      ? Icons.check_circle
                                                      : Icons.star,
                                                  color: esInscrito
                                                      ? Colors.green
                                                      : Colors.amber,
                                                  size: 30,
                                                ),
                                                const SizedBox(width: 15),
                                                Expanded(
                                                  child: Text(
                                                    esInscrito
                                                        ? context.l10n
                                                            .estasInscritoOficialmente
                                                        : context.l10n
                                                            .marcadoComoInteresado,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 16,
                                                        color: colorOnSurface),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 15),
                                          TextButton.icon(
                                            onPressed: _borrarInscripcion,
                                            icon: Icon(Icons.delete,
                                                color: isDark
                                                    ? Colors.white70
                                                    : Colors.red),
                                            label: Text(
                                                context.l10n
                                                    .cancelarInscripcionInteres,
                                                style: TextStyle(
                                                    color: isDark
                                                        ? Colors.white70
                                                        : Colors.red)),
                                          ),
                                        ],
                                      );
                                    }),
                                  ],
                                ],
                                const SizedBox(height: 30),
                                TablonAnuncios(carreraId: c.id),
                                const SizedBox(height: 30),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}