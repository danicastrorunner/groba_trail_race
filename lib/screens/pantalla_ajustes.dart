import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

// --- NUEVOS IMPORTS PARA IDIOMAS ---
import 'package:flutter_localizations/flutter_localizations.dart';
import '../utils/extensions.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
// -----------------------------------

import '../config/colores.dart';
import '../enums/rol_usuario.dart';
import '../models/inscripcion.dart';
import '../models/carrera.dart';
import '../services/deportista_service.dart';
import '../services/inscripcion_service.dart';
import '../services/notificacion_service.dart';
import '../services/sonido_service.dart';
import '../widgets/comunes/esqueleto_app.dart';
import 'pantalla_editar_perfil.dart';
import 'pantalla_bienvenida.dart';
import 'pantalla_mis_pedidos.dart';
import 'pantalla_reportar_dev.dart';
import 'pantalla_panel_reportes_dev.dart';
import 'pantalla_gestion_usuarios.dart';
import 'pantalla_log_auditoria.dart';   // ✅ NUEVO
import 'pantalla_mis_reportes.dart';     // ✅ NUEVO

class PantallaAjustes extends StatefulWidget {
  const PantallaAjustes({super.key});

  @override
  State<PantallaAjustes> createState() => _PantallaAjustesState();
}

class _PantallaAjustesState extends State<PantallaAjustes> {
  bool _notificacionesActivadas = false;
  bool _cargandoNotificaciones = false;
  bool _esDesarrollador = false;
  bool _puedeGestionarUsuarios = false;

  final DeportistaService _deportistaService = DeportistaService();
  final NotificacionService _notificacionService = NotificacionService();

  final ValueNotifier<bool> _sonidosNotifier =
      ValueNotifier<bool>(SonidoService().habilitado);

  @override
  void initState() {
    super.initState();
    _cargarPreferenciaNotificaciones();
    _cargarEsDesarrollador();
    _cargarPuedeGestionarUsuarios();
  }

  Future<void> _cargarPreferenciaNotificaciones() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();
      if (doc.exists && mounted) {
        setState(() {
          _notificacionesActivadas =
              doc.data()?['notificacionesActivas'] ?? false;
        });
      }
    }
  }

  Future<void> _cargarEsDesarrollador() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final deportista = await _deportistaService.obtenerPorId(user.uid);
      if (mounted) {
        setState(() {
          _esDesarrollador = deportista?.rol == RolUsuario.desarrollador;
        });
      }
    } catch (_) {}
  }

  Future<void> _cargarPuedeGestionarUsuarios() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final deportista = await _deportistaService.obtenerPorId(user.uid);
      if (mounted) {
        setState(() {
          _puedeGestionarUsuarios =
              _deportistaService.puedeGestionarUsuarios(deportista);
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleNotificaciones(bool activar) async {
    setState(() => _cargandoNotificaciones = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      if (activar) {
        await _notificacionService.inicializar();
        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(user.uid)
            .update({
          'notificacionesActivas': true,
        });
      } else {
        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(user.uid)
            .update({
          'fcmToken': FieldValue.delete(),
          'notificacionesActivas': false,
        });
      }

      setState(() => _notificacionesActivadas = activar);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(activar
                ? AppLocalizations.of(context)!.notificacionesActivadas
                : AppLocalizations.of(context)!.notificacionesDesactivadas),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("${AppLocalizations.of(context)!.error}: $e"),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _cargandoNotificaciones = false);
    }
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    await SonidoService().reproducir(SonidoApp.salida);
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const PantallaBienvenida()),
        (route) => false,
      );
    }
  }

  Future<void> _irAEditarPerfil(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final deportista = await _deportistaService.obtenerPorId(user.uid);
      if (deportista != null && context.mounted) {
        Navigator.pop(context);

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PantallaEditarPerfil(deportista: deportista),
          ),
        );
      } else if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text("${AppLocalizations.of(context)!.errorCargarPerfil}$e"),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _cambiarContrasena(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: user.email!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(AppLocalizations.of(context)!.correoRestablecimiento),
                backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text("${AppLocalizations.of(context)!.error}: $e"),
                backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _contactarClub() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'groba.trail.team@gmail.com',
      queryParameters: {
        'subject': AppLocalizations.of(context)!.asuntoContactoApp,
      },
    );

    if (!await launchUrl(emailLaunchUri)) {
      throw Exception('No se pudo abrir el correo');
    }
  }

  Future<void> _enviarFeedback() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'groba.trail.team@gmail.com',
      queryParameters: {
        'subject': AppLocalizations.of(context)!.feedbackAsunto,
        'body': AppLocalizations.of(context)!.feedbackCuerpo,
      },
    );

    if (!await launchUrl(emailLaunchUri)) {
      throw Exception('No se pudo abrir el correo');
    }
  }

  Future<void> _exportarDatos(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final inscripcionService = InscripcionService();
      final List<Inscripcion> inscripciones =
          await inscripcionService.obtenerPorDeportista(user.uid);

      if (inscripciones.isEmpty) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(AppLocalizations.of(context)!.noCarrerasExportar)),
          );
        }
        return;
      }

      List<List<dynamic>> rows = [];
      rows.add([
        AppLocalizations.of(context)!.csvNombreCarrera,
        AppLocalizations.of(context)!.csvFecha,
        AppLocalizations.of(context)!.csvLocalidad,
        AppLocalizations.of(context)!.csvEstado,
      ]);

      for (final ins in inscripciones) {
        final doc = await FirebaseFirestore.instance
            .collection('carreras')
            .doc(ins.carreraId)
            .get();
        if (doc.exists) {
          final carrera = Carrera.fromFirestore(doc);
          final fechaUtc = carrera.fecha.toUtc();
          final fechaStr =
              "${fechaUtc.day}/${fechaUtc.month}/${fechaUtc.year}";
          final estadoStr = ins.estado.name;

          rows.add([carrera.nombre, fechaStr, carrera.localidad, estadoStr]);
        }
      }

      String csvData = csv.encode(rows);

      final directory = await getTemporaryDirectory();
      final path = "${directory.path}/mis_carreras.csv";
      final file = File(path);
      await file.writeAsString(csvData);

      if (context.mounted) {
        Navigator.pop(context);
        await Share.shareXFiles([XFile(path)],
            text: AppLocalizations.of(context)!.textoCompartirCarreras);
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text("${AppLocalizations.of(context)!.errorExportar}$e"),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return EsqueletoApp(
      currentIndex: 5,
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
                    Text(l10n.ajustes,
                        style: TextStyle(
                            color: colorTexto,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // ========================================
                    // MI CUENTA
                    // ========================================
                    _crearCaja(
                      context: context,
                      titulo: l10n.miCuenta,
                      icono: Icons.person,
                      hijos: [
                        _crearBoton(
                          context: context,
                          icono: Icons.edit,
                          titulo: l10n.editarPerfil,
                          subtitulo: l10n.editarPerfilSubtitulo,
                          onTap: () => _irAEditarPerfil(context),
                        ),
                        const Divider(),
                        _crearBoton(
                          context: context,
                          icono: Icons.lock,
                          titulo: l10n.cambiarContrasena,
                          subtitulo: l10n.cambiarContrasenaSubtitulo,
                          onTap: () => _cambiarContrasena(context),
                        ),
                        const Divider(),
                        _crearBoton(
                          context: context,
                          icono: Icons.logout,
                          titulo: l10n.cerrarSesion,
                          subtitulo: l10n.cerrarSesionSubtitulo,
                          onTap: () => _cerrarSesion(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // ========================================
                    // PREFERENCIAS
                    // ========================================
                    _crearCaja(
                      context: context,
                      titulo: l10n.preferencias,
                      icono: Icons.settings,
                      hijos: [
                        ValueListenableBuilder<bool>(
                          valueListenable: AppSettings.darkModeNotifier,
                          builder: (context, isDark, _) {
                            return SwitchListTile(
                              title: Text(l10n.modoOscuro,
                                  style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colores.fondo)),
                              subtitle: Text(l10n.modoOscuroSubtitulo,
                                  style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : Colores.fondo
                                              .withValues(alpha: 0.7))),
                              value: isDark,
                              onChanged: (valor) {
                                AppSettings.setDarkMode(valor);
                              },
                              activeColor:
                                  isDark ? Colors.white : Colores.fondo,
                              activeTrackColor: isDark ? Colors.white24 : null,
                            );
                          },
                        ),
                        const Divider(),
                        SwitchListTile(
                          title: Text(l10n.notificaciones,
                              style: TextStyle(
                                  color:
                                      isDark ? Colors.white : Colores.fondo)),
                          subtitle: Text(l10n.notificacionesSubtitulo,
                              style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colores.fondo
                                          .withValues(alpha: 0.7))),
                          value: _notificacionesActivadas,
                          onChanged: _cargandoNotificaciones
                              ? null
                              : _toggleNotificaciones,
                          activeColor: isDark ? Colors.white : Colores.fondo,
                          activeTrackColor: isDark ? Colors.white24 : null,
                        ),
                        const Divider(),
                        ValueListenableBuilder<bool>(
                          valueListenable: _sonidosNotifier,
                          builder: (context, sonidosOn, _) {
                            return SwitchListTile(
                              title: Text(l10n.sonidos,
                                  style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colores.fondo)),
                              subtitle: Text(l10n.sonidosSubtitulo,
                                  style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : Colores.fondo
                                              .withValues(alpha: 0.7))),
                              value: sonidosOn,
                              onChanged: (valor) async {
                                await SonidoService().setHabilitado(valor);
                                _sonidosNotifier.value = valor;
                              },
                              activeColor:
                                  isDark ? Colors.white : Colores.fondo,
                              activeTrackColor: isDark ? Colors.white24 : null,
                            );
                          },
                        ),
                        const Divider(),
                        _crearBoton(
                          context: context,
                          icono: Icons.language,
                          titulo: l10n.idioma,
                          subtitulo: l10n.idiomaSubtitulo,
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20)),
                              ),
                              builder: (context) {
                                return SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        title: const Text('Español'),
                                        trailing:
                                            l10n.idiomaSubtitulo == 'Español'
                                                ? const Icon(Icons.check,
                                                    color: Colors.blue)
                                                : null,
                                        onTap: () {
                                          AppSettings.setLocale('es');
                                          Navigator.pop(context);
                                        },
                                      ),
                                      ListTile(
                                        title: const Text('Galego'),
                                        trailing:
                                            l10n.idiomaSubtitulo == 'Galego'
                                                ? const Icon(Icons.check,
                                                    color: Colors.blue)
                                                : null,
                                        onTap: () {
                                          AppSettings.setLocale('gl');
                                          Navigator.pop(context);
                                        },
                                      ),
                                      ListTile(
                                        title: const Text('Português'),
                                        trailing:
                                            l10n.idiomaSubtitulo == 'Português'
                                                ? const Icon(Icons.check,
                                                    color: Colors.blue)
                                                : null,
                                        onTap: () {
                                          AppSettings.setLocale('pt');
                                          Navigator.pop(context);
                                        },
                                      ),
                                      ListTile(
                                        title: const Text('English'),
                                        trailing:
                                            l10n.idiomaSubtitulo == 'English'
                                                ? const Icon(Icons.check,
                                                    color: Colors.blue)
                                                : null,
                                        onTap: () {
                                          AppSettings.setLocale('en');
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // ========================================
                    // DATOS Y SOPORTE
                    // ========================================
                    _crearCaja(
                      context: context,
                      titulo: l10n.datosSoporte,
                      icono: Icons.storage,
                      hijos: [
                        _crearBoton(
                          context: context,
                          icono: Icons.shopping_bag,
                          titulo: l10n.misPedidos,
                          subtitulo: l10n.verHistorialCompras,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      PantallaMisPedidos()),
                            );
                          },
                        ),
                        const Divider(),
                        _crearBoton(
                          context: context,
                          icono: Icons.file_download,
                          titulo: l10n.exportarDatos,
                          subtitulo: l10n.exportarDatosSubtitulo,
                          onTap: () => _exportarDatos(context),
                        ),
                        const Divider(),
                        _crearBoton(
                          context: context,
                          icono: Icons.bug_report,
                          titulo: l10n.reportarBugMejora,
                          subtitulo: l10n.ayudanosMejorarApp,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PantallaReportarDev()),
                            );
                          },
                        ),
                        // ✅ NUEVO: Mis reportes
                        const Divider(),
                        _crearBoton(
                          context: context,
                          icono: Icons.list_alt,
                          titulo: l10n.misReportes,
                          subtitulo: l10n.verMisReportes,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const PantallaMisReportes()),
                            );
                          },
                        ),
                        const Divider(),
                        _crearBoton(
                          context: context,
                          icono: Icons.contact_mail,
                          titulo: l10n.contacto,
                          subtitulo: l10n.contactoSubtitulo,
                          onTap: _contactarClub,
                        ),
                        if (_esDesarrollador) ...[
                          const Divider(),
                          _crearBoton(
                            context: context,
                            icono: Icons.admin_panel_settings,
                            titulo: l10n.panelReportes,
                            subtitulo: l10n.verReportesBugsMejoras,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const PantallaPanelReportesDev()),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),
                    // ========================================
                    // ADMINISTRACIÓN (solo desarrollador / superAdmin)
                    // ========================================
                    if (_puedeGestionarUsuarios) ...[
                      _crearCaja(
                        context: context,
                        titulo: l10n.administracion,
                        icono: Icons.admin_panel_settings,
                        hijos: [
                          _crearBoton(
                            context: context,
                            icono: Icons.people,
                            titulo: l10n.gestionUsuarios,
                            subtitulo: l10n.descripcionGestionUsuarios,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const PantallaGestionUsuarios()),
                              );
                            },
                          ),
                          const Divider(),
                          // ✅ NUEVO: Log de auditoría
                          _crearBoton(
                            context: context,
                            icono: Icons.history,
                            titulo: l10n.logAuditoria,
                            subtitulo: l10n.descripcionLogAuditoria,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const PantallaLogAuditoria()),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                    // ========================================
                    // SOBRE LA APP
                    // ========================================
                    _crearCaja(
                      context: context,
                      titulo: l10n.sobreApp,
                      icono: Icons.info,
                      hijos: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.nombreApp,
                                style: TextStyle(
                                    color: colorTexto,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16),
                              ),
                              Text(
                                l10n.versionApp,
                                style: TextStyle(
                                    color: isDark
                                        ? Colors.white70
                                        : Colores.fondo
                                            .withValues(alpha: 0.7),
                                    fontSize: 12),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.appDescripcion,
                                style: TextStyle(
                                    color: isDark
                                        ? Colors.white70
                                        : Colores.fondo
                                            .withValues(alpha: 0.9),
                                    fontSize: 13,
                                    height: 1.4),
                                textAlign: TextAlign.justify,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _crearCaja({
    required BuildContext context,
    required String titulo,
    required IconData icono,
    required List<Widget> hijos,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color:
                isDark ? Colors.white24 : Colores.fondo.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Icon(icono, color: colorTexto, size: 24),
                const SizedBox(width: 10),
                Text(titulo,
                    style: TextStyle(
                        color: colorTexto,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ...hijos,
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _crearBoton({
    required BuildContext context,
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return ListTile(
      leading: Icon(icono, color: colorTexto),
      title: Text(titulo,
          style: TextStyle(color: colorTexto, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitulo,
          style: TextStyle(
              color:
                  isDark ? Colors.white70 : Colores.fondo.withValues(alpha: 0.7),
              fontSize: 12)),
      trailing: Icon(Icons.chevron_right,
          color: isDark
              ? Colors.white54
              : Colores.fondo.withValues(alpha: 0.5)),
      onTap: onTap,
    );
  }
}