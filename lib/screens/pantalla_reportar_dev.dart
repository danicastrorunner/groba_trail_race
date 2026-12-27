
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/colores.dart';
import '../models/reporte_dev.dart';
import '../services/reporte_dev_service.dart';
import '../utils/extensions.dart';

class PantallaReportarDev extends StatefulWidget {
  const PantallaReportarDev({super.key});

  @override
  State<PantallaReportarDev> createState() => _PantallaReportarDevState();
}

class _PantallaReportarDevState extends State<PantallaReportarDev> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController descripcionController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final ReporteDevService _reporteService = ReporteDevService();
  final ImagePicker _picker = ImagePicker();

  String _tipo = 'bug';
  File? _imagen;
  bool _cargando = false;

  @override
  void dispose() {
    descripcionController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1280,
    );
    if (foto != null && mounted) {
      setState(() => _imagen = File(foto.path));
    }
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final packageInfo = await PackageInfo.fromPlatform();
      final plataforma = Platform.operatingSystem;

      final reporte = ReporteDev(
        id: '',
        tipo: _tipo,
        descripcion: descripcionController.text.trim(),
        email: emailController.text.trim().isEmpty
            ? null
            : emailController.text.trim(),
        usuarioId: user?.uid,
        fecha: DateTime.now(),
        versionApp: '${packageInfo.version}+${packageInfo.buildNumber}',
        plataforma: plataforma,
      );

      // 1. Guardar en Firestore
      await _reporteService.crearReporte(reporte, imagen: _imagen);

      // 2. Enviar email al desarrollador (mailto)
      await _enviarEmailAlDesarrollador(reporte);

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.graciasReporteEnviado),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${context.l10n.errorEnviarReporte}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  /// Envía un email al desarrollador con el reporte pre-rellenado.
  Future<void> _enviarEmailAlDesarrollador(ReporteDev reporte) async {
    final tipo = reporte.tipo == 'bug' ? 'Bug' : 'Mejora';
    final body = StringBuffer()
      ..writeln('Tipo: $tipo')
      ..writeln('Descripción:')
      ..writeln(reporte.descripcion)
      ..writeln()
      ..writeln('Email de contacto: ${reporte.email ?? "No proporcionado"}')
      ..writeln('Usuario: ${reporte.usuarioId ?? "Anónimo"}')
      ..writeln('Versión: ${reporte.versionApp}')
      ..writeln('Plataforma: ${reporte.plataforma}')
      ..writeln('Imagen: ${reporte.imagenUrl ?? "Sin imagen"}');

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'danicastrorunner@gmail.com',
      queryParameters: {
        'subject': '[Groba Trail] $tipo reportado',
        'body': body.toString(),
      },
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      }
    } catch (e) {
      debugPrint('Error abriendo email: $e');
    }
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
                      context.l10n.reportarBugMejoraTitulo,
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
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        context.l10n.tipoReporte,
                        style: TextStyle(
                          color: colorTexto,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: [
                          ButtonSegment(
                            value: 'bug',
                            label: Text(context.l10n.opcionBugReporte),
                            icon: const Icon(Icons.bug_report),
                          ),
                          ButtonSegment(
                            value: 'mejora',
                            label: Text(context.l10n.opcionMejoraReporte),
                            icon: const Icon(Icons.lightbulb),
                          ),
                        ],
                        selected: {_tipo},
                        onSelectionChanged: (Set<String> nuevos) {
                          setState(() => _tipo = nuevos.first);
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: descripcionController,
                        maxLines: 6,
                        style: TextStyle(color: colorTexto),
                        decoration: InputDecoration(
                          labelText: context.l10n.descripcionReporte,
                          labelStyle: TextStyle(color: colorTexto),
                          alignLabelWithHint: true,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: colorTexto.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: colorTexto, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return context.l10n.describeBugMejora;
                          }
                          if (valor.trim().length < 10) {
                            return context.l10n.descripcionReporteCorta;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: colorTexto),
                        decoration: InputDecoration(
                          labelText: context.l10n.emailReporteOpcional,
                          labelStyle: TextStyle(color: colorTexto),
                          helperText: context.l10n.podemosResponderte,
                          helperStyle: TextStyle(
                            color: colorTexto.withValues(alpha: 0.6),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: colorTexto.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: colorTexto, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        context.l10n.capturaPantallaOpcional,
                        style: TextStyle(
                          color: colorTexto,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_imagen != null)
                        Stack(
                          alignment: Alignment.topRight,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                _imagen!,
                                height: 200,
                                fit: BoxFit.cover,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close,
                                  color: Colors.white),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black54,
                              ),
                              onPressed: () => setState(() => _imagen = null),
                            ),
                          ],
                        ),
                      OutlinedButton.icon(
                        onPressed: _seleccionarImagen,
                        icon: const Icon(Icons.image),
                        label: Text(
                          _imagen == null
                              ? context.l10n.seleccionarImagenReporte
                              : context.l10n.cambiarImagenReporte,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorTexto,
                          side: BorderSide(color: colorTexto),
                        ),
                      ),
                      const SizedBox(height: 35),
                      ElevatedButton(
                        onPressed: _cargando ? null : _enviar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colores.principal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: _cargando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(context.l10n.enviarReporte),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
