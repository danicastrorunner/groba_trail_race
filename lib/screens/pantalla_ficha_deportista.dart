import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/usuario.dart';
import '../models/inscripcion.dart';
import '../models/carrera.dart';
import '../enums/estado_inscripcion.dart';
import '../enums/rol_usuario.dart';
import '../config/colores.dart';
import '../services/inscripcion_service.dart';
import 'pantalla_detalle_carrera.dart';
import '../utils/extensions.dart';
import '../utils/traducciones_enums.dart';
import 'pantalla_pedidos_deportista.dart';

class PantallaFichaDeportista extends StatefulWidget {
  final Usuario deportista;

  const PantallaFichaDeportista({super.key, required this.deportista});

  @override
  State<PantallaFichaDeportista> createState() => _PantallaFichaDeportistaState();
}

class _PantallaFichaDeportistaState extends State<PantallaFichaDeportista> {
  final InscripcionService _inscripcionService = InscripcionService();
  
  late Future<List<Inscripcion>> _inscripcionesFuture;
  
  late Usuario _deportistaActual;
  bool _esSuperAdmin = false;
  bool _cargandoPermisos = true;

  @override
  void initState() {
    super.initState();
    _deportistaActual = widget.deportista;
    _inscripcionesFuture = _inscripcionService.obtenerPorUsuario(widget.deportista.id);
    _comprobarPermisos();
  }

  Future<void> _comprobarPermisos() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
      if (doc.exists) {
        final usuarioLogueado = Usuario.fromFirestore(doc);
        setState(() {
          _esSuperAdmin = usuarioLogueado.rol == RolUsuario.superAdministrador;
          _cargandoPermisos = false;
        });
      }
    }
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
    DateTime proximoCumple = DateTime(hoy.year, fechaNacimiento.month, fechaNacimiento.day);
    if (proximoCumple.isBefore(hoy)) {
      proximoCumple = DateTime(hoy.year + 1, fechaNacimiento.month, fechaNacimiento.day);
    }
    final diferencia = proximoCumple.difference(hoy).inDays;
    if (diferencia == 0) {
      return context.l10n.hoyEsSuCumple;
    } else {
      return context.l10n.faltanDiasCumple(diferencia);
    }
  }

  Future<void> _cambiarRol(RolUsuario nuevoRol) async {
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_deportistaActual.id)
          .update({'rol': nuevoRol.name});
      
      final docActualizado = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_deportistaActual.id)
          .get();

      if (!mounted) return;

      if (docActualizado.exists) {
        setState(() {
          _deportistaActual = Usuario.fromFirestore(docActualizado);
        });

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
        SnackBar(content: Text("${context.l10n.error}: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _mostrarDialogoRol() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.l10n.cambiarRol),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(context.l10n.usuarioLabel),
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final d = _deportistaActual;

    final fechaOriginal = d.fechaNacimiento;
    final fechaUtc = fechaOriginal.toUtc();
    final fechaCorregida = DateTime.utc(fechaUtc.year, fechaUtc.month, fechaUtc.day);
    final fechaFormateada = "${fechaCorregida.day}/${fechaCorregida.month}/${fechaCorregida.year}";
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      context.l10n.fichaDeportista,
                      style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    if (_esSuperAdmin) ...[
                      IconButton(
                        icon: Icon(Icons.shopping_bag, color: colorTexto),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PantallaPedidosDeportista(deportistaId: _deportistaActual.id),
                            ),
                          );
                        },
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
                    // --- AVATAR Y NOMBRE ---
                    Center(
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: colorTexto,
                        backgroundImage: d.foto != null && d.foto!.isNotEmpty
                            ? NetworkImage(d.foto!)
                            : null,
                        child: d.foto == null || d.foto!.isEmpty
                            ? Icon(Icons.person, color: Colores.principal, size: 80)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Center(
                      child: Text(
                        "${d.nombre} ${d.apellidos}",
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: colorTexto),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          d.rol.name.toUpperCase(),
                          style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 30),

                    // --- DATOS BÁSICOS ---
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          _filaDato(context, Icons.location_on, context.l10n.localidadDeportista, d.localidad),
                          const Divider(),
                          _filaDato(context, Icons.cake, context.l10n.cumpleanos, textoFechaCompleta),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- DEPORTES ---
                    if (d.deportes.isNotEmpty || d.categoriaFavorita != null)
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
                                Text(context.l10n.deportes, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colores.principal)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            
                            if (d.deportes.isNotEmpty) ...[
                              Text(context.l10n.modalidadesDeportista, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: d.deportes.map((deporte) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colores.principal.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Text(deporte, style: TextStyle(color: Colores.principal, fontWeight: FontWeight.bold, fontSize: 13)),
                                  );
                                }).toList(),
                              ),
                            ],
                            
                            if (d.deportes.isNotEmpty && d.categoriaFavorita != null)
                              const SizedBox(height: 15),
                            
                            if (d.categoriaFavorita != null) ...[
                              Text(context.l10n.categoriaFavoritaLabel, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                              const SizedBox(height: 5),
                              Text(
                                d.categoriaFavorita.nombreTraducido(context),
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface),
                              ),
                            ],
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    // --- LOGÍSTICA ---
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
                                Icon(Icons.directions_car, color: Colores.principal),
                                const SizedBox(width: 10),
                                Text(context.l10n.logisticaCarreras, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colores.principal)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (d.comparteCoche) 
                              _filaDato(context, Icons.check_circle, context.l10n.comparteCoche, context.l10n.disponible),
                            if (d.comparteAlojamiento) 
                              _filaDato(context, Icons.check_circle, context.l10n.comparteAlojamiento, context.l10n.disponible),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    // --- REDES ---
                    if ((d.stravaUrl != null && d.stravaUrl!.isNotEmpty) || 
                        (d.instagramUrl != null && d.instagramUrl!.isNotEmpty) || 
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
                                Text(context.l10n.misRedes, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colores.principal)),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  if (d.stravaUrl != null && d.stravaUrl!.isNotEmpty)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white),
                                      onPressed: () => _abrirUrl(d.stravaUrl!),
                                      icon: const Icon(Icons.directions_run),
                                      label: Text(context.l10n.strava),
                                    ),
                                  if (d.instagramUrl != null && d.instagramUrl!.isNotEmpty)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.pink.shade400, foregroundColor: Colors.white),
                                      onPressed: () => _abrirUrl(d.instagramUrl!),
                                      icon: const Icon(Icons.camera_alt),
                                      label: Text(context.l10n.instagram),
                                    ),
                                  if (d.utmbUrl != null && d.utmbUrl!.isNotEmpty)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, foregroundColor: Colors.white),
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

                    const SizedBox(height: 20),

                    // --- CARRERAS DEL DEPORTISTA (NUEVO) ---
                    FutureBuilder<List<Inscripcion>>(
                      future: _inscripcionesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const SizedBox.shrink();
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final inscripciones = snapshot.data!;

                        return Container(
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
                                  Icon(Icons.flag, color: Colores.principal),
                                  const SizedBox(width: 10),
                                  Text(
                                    "Carreras",
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colores.principal),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ...inscripciones.map((inscripcion) {
                                return FutureBuilder<DocumentSnapshot>(
                                  future: FirebaseFirestore.instance.collection('carreras').doc(inscripcion.carreraId).get(),
                                  builder: (context, carreraSnapshot) {
                                    if (!carreraSnapshot.hasData || !carreraSnapshot.data!.exists) {
                                      return const SizedBox.shrink();
                                    }
                                    final carrera = Carrera.fromFirestore(carreraSnapshot.data!);
                                    return ListTile(
                                      dense: true,
                                      title: Text(carrera.nombre, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                      subtitle: Text(
                                        inscripcion.estado == EstadoInscripcion.inscrito ? "Inscrito" : "Interesado",
                                        style: TextStyle(
                                          color: inscripcion.estado == EstadoInscripcion.inscrito 
                                            ? Colors.green 
                                            : Colors.amber,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      trailing: Icon(
                                        inscripcion.estado == EstadoInscripcion.inscrito 
                                          ? Icons.check_circle 
                                          : Icons.star,
                                        color: inscripcion.estado == EstadoInscripcion.inscrito 
                                          ? Colors.green 
                                          : Colors.amber,
                                        size: 18,
                                      ),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => PantallaDetalleCarrera(carrera: carrera),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              }),
                            ],
                          ),
                        );
                      },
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

  Widget _filaDato(BuildContext context, IconData icono, String titulo, String valor) {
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
                Text(titulo, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
                Text(valor, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}