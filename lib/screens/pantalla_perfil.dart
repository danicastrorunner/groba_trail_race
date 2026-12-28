import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/deportista.dart';
import '../services/deportista_service.dart';
import '../config/colores.dart';
import 'pantalla_editar_perfil.dart';
import '../utils/extensions.dart';
import '../utils/traducciones_enums.dart';
import '../enums/categoria_trail.dart';   // ✅ NUEVO

class PantallaPerfil extends StatefulWidget {
  const PantallaPerfil({super.key});

  @override
  State<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends State<PantallaPerfil> {
  final DeportistaService _deportistaService = DeportistaService();
  final usuarioAuth = FirebaseAuth.instance.currentUser;
  Key _refreshKey = UniqueKey();

  String _traducirRol(BuildContext context, String rol) {
    switch (rol.toLowerCase()) {
      case 'usuario':
        return context.l10n.usuarioLabel;
      case 'administrador':
        return context.l10n.administradorLabel;
      case 'superadministrador':
      case 'super_admin':
        return context.l10n.superAdministradorLabel;
      case 'desarrollador':
        return context.l10n.desarrolladorLabel;
      default:
        return rol.toUpperCase();
    }
  }

  String _traducirDeporte(BuildContext context, String deporte) {
    final nombre = deporte.split('.').last.toLowerCase();

    switch (nombre) {
      case 'trailrunning':
      case 'trail_running':
        return context.l10n.deporteTrailRunning;
      case 'triatlon':
      case 'triatlón':
        return context.l10n.deporteTriatlon;
      case 'natacion':
      case 'natación':
        return context.l10n.deporteNatacion;
      case 'ciclismo':
        return context.l10n.deporteCiclismo;
      case 'btt':
        return context.l10n.deporteBtt;
      case 'atletismo':
        return context.l10n.deporteAtletismo;
      default:
        return deporte.split('.').last;
    }
  }

  /// ✅ NUEVO: traduce la categoría favorita tanto si llega como enum
  /// como si llega como String (Firestore guarda "maratonMontana", etc.)
  String _traducirCategoriaFavorita(BuildContext context, dynamic valor) {
    if (valor == null) return '';
    if (valor is CategoriaTrail) {
      return valor.nombreTraducido(context);
    }
    final clave = valor.toString().split('.').last;
    for (final cat in CategoriaTrail.values) {
      if (cat.name == clave) {
        return cat.nombreTraducido(context);
      }
    }
    return clave;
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

    if (diferencia == 0) {
      return context.l10n.hoyEsSuCumple;
    } else {
      return context.l10n.faltanDiasCumple(diferencia);
    }
  }

  bool _esCumpleHoy(DateTime fechaNacimiento) {
    final hoy = DateTime.now();
    return hoy.day == fechaNacimiento.day &&
        hoy.month == fechaNacimiento.month;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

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
          child: FutureBuilder<Deportista?>(
            key: _refreshKey,
            future: usuarioAuth != null
                ? _deportistaService.obtenerPorId(usuarioAuth!.uid)
                : _deportistaService.obtenerActual(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: colorTexto),
                );
              }

              final deportista = snapshot.data;
              if (!snapshot.hasData || deportista == null) {
                return Center(
                  child: Text(
                    context.l10n.noDatosPerfil,
                    style: TextStyle(color: colorTexto),
                  ),
                );
              }

              final esSuperAdmin = deportista.esSuperAdmin;

              final fechaOriginal = deportista.fechaNacimiento;
              final fechaUtc =
                  fechaOriginal?.toUtc() ?? DateTime.now().toUtc();
              final fechaCorregida =
                  DateTime.utc(fechaUtc.year, fechaUtc.month, fechaUtc.day);
              final fechaFormateada =
                  "${fechaCorregida.day}/${fechaCorregida.month}/${fechaCorregida.year}";

              final textoCumple = _calcularDiasParaCumple(fechaCorregida);

              final textoFechaCompleta = "$fechaFormateada - $textoCumple";

              final esCumpleHoy = _esCumpleHoy(fechaCorregida);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: colorTexto),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          context.l10n.miPerfil,
                          style: TextStyle(
                            color: colorTexto,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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
                            backgroundImage: deportista.foto.isNotEmpty
                                ? NetworkImage(deportista.foto)
                                : null,
                            child: deportista.foto.isEmpty
                                ? Icon(Icons.person,
                                    color: Colores.principal, size: 80)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: Text(
                            deportista.nombreCompleto,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Center(
                          child: Text(
                            deportista.email,
                            style: TextStyle(
                              fontSize: 16,
                              color: colorTexto.withValues(alpha: 0.8),
                            ),
                          ),
                        ),

                        // --- BANNER DE CUMPLEAÑOS ---
                        if (esCumpleHoy) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.pink.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.pink, width: 2),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.cake,
                                    color: Colors.pink, size: 40),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.l10n.felizCumpleanos(
                                            deportista.nombre),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: colorTexto,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        context.l10n.mensajeCumpleanos,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color:
                                              colorTexto.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 30),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _filaDato(
                                context,
                                Icons.location_on,
                                context.l10n.localidadDeportista,
                                deportista.localidad,
                              ),
                              const Divider(),
                              _filaDato(
                                context,
                                Icons.cake,
                                context.l10n.fechaNacimientoPerfil,
                                textoFechaCompleta,
                              ),
                              if (esSuperAdmin) ...[
                                const Divider(),
                                _filaDato(
                                  context,
                                  Icons.badge,
                                  context.l10n.rolClub,
                                  _traducirRol(
                                      context, deportista.rol.name),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.sports,
                                      color: Colores.principal),
                                  const SizedBox(width: 10),
                                  Text(
                                    context.l10n.deportes,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colores.principal,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                context.l10n.modalidadesDeportista,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: deportista.deportes.map((deporte) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colores.principal
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Text(
                                      _traducirDeporte(
                                          context, deporte.toString()),
                                      style: TextStyle(
                                        color: Colores.principal,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 15),
                              Text(
                                context.l10n.categoriaFavoritaLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 5),
                              // ✅ ANTES: deportista.categoriaFavorita!.nombreTraducido(context)
                              // ✅ AHORA: función que maneja enum o String
                              Text(
                                _traducirCategoriaFavorita(
                                    context, deportista.categoriaFavorita),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        if (deportista.comparteCoche ||
                            deportista.comparteAlojamiento)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.directions_car,
                                        color: Colores.principal),
                                    const SizedBox(width: 10),
                                    Text(
                                      context.l10n.logisticaCarreras,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colores.principal,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (deportista.comparteCoche)
                                  _filaDato(
                                    context,
                                    Icons.check_circle,
                                    context.l10n.comparteCoche,
                                    context.l10n.disponible,
                                  ),
                                if (deportista.comparteAlojamiento)
                                  _filaDato(
                                    context,
                                    Icons.check_circle,
                                    context.l10n.comparteAlojamiento,
                                    context.l10n.disponible,
                                  ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 20),

                        if ((deportista.stravaUrl != null &&
                                deportista.stravaUrl!.isNotEmpty) ||
                            (deportista.instagramUrl != null &&
                                deportista.instagramUrl!.isNotEmpty) ||
                            (deportista.utmbUrl != null &&
                                deportista.utmbUrl!.isNotEmpty))
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.link,
                                        color: Colores.principal),
                                    const SizedBox(width: 10),
                                    Text(
                                      context.l10n.misRedes,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colores.principal,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      if (deportista.stravaUrl != null &&
                                          deportista.stravaUrl!.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.orange.shade800,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () =>
                                              _abrirUrl(deportista.stravaUrl!),
                                          icon: const Icon(
                                              Icons.directions_run),
                                          label: Text(context.l10n.strava),
                                        ),
                                      if (deportista.instagramUrl != null &&
                                          deportista.instagramUrl!.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.pink.shade400,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => _abrirUrl(
                                              deportista.instagramUrl!),
                                          icon: const Icon(Icons.camera_alt),
                                          label:
                                              Text(context.l10n.instagram),
                                        ),
                                      if (deportista.utmbUrl != null &&
                                          deportista.utmbUrl!.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.blue.shade800,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () =>
                                              _abrirUrl(deportista.utmbUrl!),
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

                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isDark ? Colors.white : Colores.fondo,
                            foregroundColor:
                                isDark ? Colors.black : Colores.principal,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            final resultado = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PantallaEditarPerfil(
                                  deportista: deportista,
                                ),
                              ),
                            );

                            if (resultado == true) {
                              setState(() {
                                _refreshKey = UniqueKey();
                              });
                            }
                          },
                          icon: const Icon(Icons.edit),
                          label: Text(
                            context.l10n.editarPerfil,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _filaDato(
    BuildContext context,
    IconData icono,
    String titulo,
    String valor,
  ) {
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
                Text(
                  titulo,
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
                Text(
                  valor,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}