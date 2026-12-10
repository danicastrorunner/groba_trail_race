import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/deportista.dart'; // <-- CAMBIADO
import '../models/carrera.dart';
import '../enums/rol_usuario.dart';
import '../services/deportista_service.dart'; // <-- CAMBIADO
import '../config/colores.dart';
import 'pantalla_pedidos_deportista.dart';
import 'pantalla_detalle_carrera.dart';
import '../utils/extensions.dart';

class PantallaFichaDeportista extends StatefulWidget {
  final Deportista deportista; // <-- CAMBIADO

  const PantallaFichaDeportista({super.key, required this.deportista});

  @override
  State<PantallaFichaDeportista> createState() =>
      _PantallaFichaDeportistaState();
}

class _PantallaFichaDeportistaState extends State<PantallaFichaDeportista> {
  final DeportistaService _deportistaService = DeportistaService(); // <-- CAMBIADO

  late Deportista _deportistaActual; // <-- CAMBIADO
  bool _esSuperAdmin = false;
  bool _cargandoPermisos = true;

  @override
  void initState() {
    super.initState();
    _deportistaActual = widget.deportista;
    _comprobarPermisos();
  }

  Future<void> _comprobarPermisos() async {
    final esSuper = await _deportistaService.esSuperAdminActual();
    if (!mounted) return;
    setState(() {
      _esSuperAdmin = esSuper;
      _cargandoPermisos = false;
    });
  }

  Future<void> _abrirUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${context.l10n.errorAbrirEnlace}$url")),
        );
      }
    }
  }

  String _calcularDiasParaCumple(DateTime fechaNacimiento) {
    final hoy = DateTime.now();
    DateTime proximoCumple =
        DateTime(hoy.year, fechaNacimiento.month, fechaNacimiento.day);
    if (proximoCumple.isBefore(hoy)) {
      proximoCumple =
          DateTime(hoy.year + 1, fechaNacimiento.month, fechaNacimiento.day);
    }
    final diferencia = proximoCumple.difference(hoy).inDays;
    return diferencia == 0
        ? context.l10n.hoyEsSuCumple
        : context.l10n.faltanDiasCumple(diferencia);
  }

  Future<void> _cambiarRol(RolUsuario nuevoRol) async {
    try {
      final actualizado = await _deportistaService.cambiarRolYRecargar(
        _deportistaActual.id,
        nuevoRol,
      );

      if (!mounted) return;
      if (actualizado != null) {
        setState(() => _deportistaActual = actualizado);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${context.l10n.rolCambiadoA}${nuevoRol.name}"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("${context.l10n.error}: $e"),
            backgroundColor: Colors.red),
      );
    }
  }

  void _mostrarDialogoRol() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.cambiarRol),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(context.l10n.usuarioLabel), // <-- CAMBIADO
              onTap: () {
                Navigator.pop(context);
                _cambiarRol(RolUsuario.usuario);
              },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: Text(context.l10n.administradorLabel),
              onTap: () {
                Navigator.pop(context);
                _cambiarRol(RolUsuario.administrador);
              },
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: Text(context.l10n.superAdministradorLabel),
              onTap: () {
                Navigator.pop(context);
                _cambiarRol(RolUsuario.superAdministrador);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _bloqueEstadoCarreras(
    BuildContext context, {
    required String titulo,
    required List<Map<String, dynamic>> items, // <-- CAMBIADO
    required Color colorEstado,
    required IconData iconoEstado,
    required String etiquetaEstado,
  }) {
    final colorOnSurface = Theme.of(context).colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(iconoEstado, color: colorEstado, size: 20),
            const SizedBox(width: 8),
            Text(
              "$titulo (${items.length})",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: colorOnSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text("-",
                style: TextStyle(color: colorOnSurface.withValues(alpha: 0.6))),
          )
        else
          ...items.map((mapItem) {
            final carrera = mapItem['carrera'] as Carrera;
            final modalidad = (mapItem['modalidad'] ?? '').toString();
            final fechaTexto =
                "${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year}";
            final subtitulo = modalidad.isNotEmpty
                ? "$fechaTexto · ${carrera.localidad} · $modalidad"
                : "$fechaTexto · ${carrera.localidad}";

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: colorEstado.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorEstado.withValues(alpha: 0.3)),
              ),
              child: ListTile(
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                leading: Icon(iconoEstado, color: colorEstado, size: 22),
                title: Text(
                  carrera.nombre,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: colorOnSurface),
                ),
                subtitle: Text(
                  subtitulo,
                  style: TextStyle(
                      fontSize: 12,
                      color: colorOnSurface.withValues(alpha: 0.75)),
                ),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorEstado.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    etiquetaEstado,
                    style: TextStyle(
                        color: colorEstado,
                        fontWeight: FontWeight.bold,
                        fontSize: 11),
                  ),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => PantallaDetalleCarrera(carrera: carrera)),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _tarjetaCarrerasDeportista(
      BuildContext context, String deportistaId) {
    final colorOnSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: FutureBuilder<Map<String, List<Map<String, dynamic>>>>( // <-- CAMBIADO
        future: _deportistaService.obtenerObjetivosFuturos(deportistaId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: CircularProgressIndicator(color: Colores.principal),
              ),
            );
          }

          final mapa = snapshot.data ?? <String, List<Map<String, dynamic>>>{}; // <-- CAMBIADO
          final inscritas = mapa['inscritas'] ?? [];
          final interesadas = mapa['interesadas'] ?? [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.directions_run, color: Colores.principal),
                  const SizedBox(width: 10),
                  Text(
                    "Objetivos",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colores.principal),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _bloqueEstadoCarreras(
                context,
                titulo: "Inscrito",
                items: inscritas,
                colorEstado: Colors.green.shade700,
                iconoEstado: Icons.check_circle,
                etiquetaEstado: "Inscrito",
              ),
              const SizedBox(height: 12),
              _bloqueEstadoCarreras(
                context,
                titulo: "Interesado",
                items: interesadas,
                colorEstado: Colors.amber.shade800,
                iconoEstado: Icons.star,
                etiquetaEstado: "Interesado",
              ),
              if (inscritas.isEmpty && interesadas.isEmpty)
                Text(
                  context.l10n.nadieApuntado,
                  style: TextStyle(
                      fontSize: 13,
                      color: colorOnSurface.withValues(alpha: 0.7)),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final d = _deportistaActual;

    final fechaOriginal = d.fechaNacimiento;
    final fechaUtc = fechaOriginal?.toUtc() ?? DateTime.now().toUtc();
    final fechaCorregida =
        DateTime.utc(fechaUtc.year, fechaUtc.month, fechaUtc.day);
    final fechaFormateada =
        "${fechaCorregida.day}/${fechaCorregida.month}/${fechaCorregida.year}";
    final textoCumple = _calcularDiasParaCumple(fechaCorregida);
    final textoFechaCompleta = "$fechaFormateada - $textoCumple";

    if (_cargandoPermisos) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colores.fondo1, Colores.fondo2, Colores.fondo3],
            ),
          ),
          child: Center(child: CircularProgressIndicator(color: colorTexto)),
        ),
      );
    }

    final claveCategoria =
        _deportistaService.normalizarClaveCategoria(d.categoriaFavorita);
    final tieneCategoria = claveCategoria.isNotEmpty;
    final textoCategoriaFavorita = _deportistaService.traducirCategoriaFavorita(
        context, d.categoriaFavorita);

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
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      context.l10n.fichaDeportista,
                      style: TextStyle(
                          color: colorTexto,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    if (_esSuperAdmin) ...[
                      IconButton(
                        icon: Icon(Icons.shopping_bag, color: colorTexto),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PantallaPedidosDeportista(
                                deportistaId: _deportistaActual.id),
                          ),
                        ),
                        tooltip: "Ver compras",
                      ),
                      IconButton(
                        icon: Icon(Icons.security, color: colorTexto),
                        onPressed: _mostrarDialogoRol,
                        tooltip: context.l10n.gestionarRol,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: colorTexto,
                        backgroundImage: d.foto != null && d.foto!.isNotEmpty
                            ? NetworkImage(d.foto!)
                            : null,
                        child: d.foto == null || d.foto!.isEmpty
                            ? Icon(Icons.person,
                                color: Colores.principal, size: 80)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        d.nombreCompleto,
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: colorTexto),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surface
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          d.rol.name.toUpperCase(),
                          style: TextStyle(
                              color: colorTexto,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          _filaDato(context, Icons.location_on,
                              context.l10n.localidadDeportista, d.localidad),
                          const Divider(),
                          _filaDato(context, Icons.cake,
                              context.l10n.cumpleanos, textoFechaCompleta),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (d.deportes.isNotEmpty || tieneCategoria)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.sports, color: Colores.principal),
                                const SizedBox(width: 10),
                                Text(context.l10n.deportes,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: Colores.principal)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (d.deportes.isNotEmpty) ...[
                              Text(context.l10n.modalidadesDeportista,
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.7))),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: d.deportes.map((itemDeporte) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colores.principal
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Text(itemDeporte.toString(),
                                        style: TextStyle(
                                            color: Colores.principal,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                  );
                                }).toList(),
                              ),
                            ],
                            if (d.deportes.isNotEmpty && tieneCategoria)
                              const SizedBox(height: 15),
                            if (tieneCategoria) ...[
                              Text(context.l10n.categoriaFavoritaLabel,
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.7))),
                              const SizedBox(height: 5),
                              Text(
                                textoCategoriaFavorita,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface),
                              ),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    _tarjetaCarrerasDeportista(context, d.id),
                    const SizedBox(height: 20),
                    if (d.comparteCoche || d.comparteAlojamiento)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.directions_car,
                                    color: Colores.principal),
                                const SizedBox(width: 10),
                                Text(context.l10n.logisticaCarreras,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colores.principal)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (d.comparteCoche)
                              _filaDato(context, Icons.check_circle,
                                  context.l10n.comparteCoche,
                                  context.l10n.disponible),
                            if (d.comparteAlojamiento)
                              _filaDato(context, Icons.check_circle,
                                  context.l10n.comparteAlojamiento,
                                  context.l10n.disponible),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    if ((d.stravaUrl != null && d.stravaUrl!.isNotEmpty) ||
                        (d.instagramUrl != null &&
                            d.instagramUrl!.isNotEmpty) ||
                        (d.utmbUrl != null && d.utmbUrl!.isNotEmpty))
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.link, color: Colores.principal),
                                const SizedBox(width: 10),
                                Text(context.l10n.misRedes,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colores.principal)),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  if (d.stravaUrl != null &&
                                      d.stravaUrl!.isNotEmpty)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              Colors.orange.shade800,
                                          foregroundColor: Colors.white),
                                      onPressed: () => _abrirUrl(d.stravaUrl!),
                                      icon: const Icon(Icons.directions_run),
                                      label: Text(context.l10n.strava),
                                    ),
                                  if (d.instagramUrl != null &&
                                      d.instagramUrl!.isNotEmpty)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.pink.shade400,
                                          foregroundColor: Colors.white),
                                      onPressed: () =>
                                          _abrirUrl(d.instagramUrl!),
                                      icon: const Icon(Icons.camera_alt),
                                      label: Text(context.l10n.instagram),
                                    ),
                                  if (d.utmbUrl != null &&
                                      d.utmbUrl!.isNotEmpty)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue.shade800,
                                          foregroundColor: Colors.white),
                                      onPressed: () => _abrirUrl(d.utmbUrl!),
                                      icon: const Icon(Icons.terrain),
                                      label: Text(context.l10n.utmb),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filaDato(
      BuildContext context, IconData icono, String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icono, color: Colores.principal),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontSize: 12)),
                Text(valor,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurface)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}