import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/colores.dart';
import '../models/reporte_dev.dart';
import '../services/reporte_dev_service.dart';
import '../utils/extensions.dart';
import '../utils/responsive.dart';

class PantallaMisReportes extends StatelessWidget {
  const PantallaMisReportes({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final user = FirebaseAuth.instance.currentUser;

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
                      context.l10n.misReportes,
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
                child: user == null
                    ? Center(
                        child: Text(
                          context.l10n.error,
                          style: TextStyle(color: colorTexto),
                        ),
                      )
                    : StreamBuilder<List<ReporteDev>>(
                        stream: ReporteDevService()
                            .streamMisReportes(user.uid),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(
                              child: CircularProgressIndicator(
                                  color: colorTexto),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  '${context.l10n.error}: ${snapshot.error}',
                                  style: TextStyle(color: colorTexto),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }
                          final reportes = snapshot.data ?? [];
                          if (reportes.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  context.l10n.noTienesReportes,
                                  style: TextStyle(
                                      color: colorTexto, fontSize: 16),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: Responsive.anchoMaximoContenido,
                              ),
                              child: ListView.builder(
                                padding: const EdgeInsets.all(20),
                                itemCount: reportes.length,
                                itemBuilder: (context, index) {
                                  return _TarjetaReporte(
                                      reporte: reportes[index]);
                                },
                              ),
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

class _TarjetaReporte extends StatelessWidget {
  final ReporteDev reporte;

  const _TarjetaReporte({required this.reporte});

  Color _colorEstado(BuildContext context) {
    switch (reporte.estado) {
      case 'resuelto':
        return Colors.green;
      case 'en_proceso':
        return Colors.amber.shade800;
      default:
        return Colors.blue;
    }
  }

  String _textoEstado(BuildContext context) {
    switch (reporte.estado) {
      case 'resuelto':
        return context.l10n.estadoResuelto;
      case 'en_proceso':
        return context.l10n.estadoEnProceso;
      default:
        return context.l10n.estadoPendiente;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorOnSurface = Theme.of(context).colorScheme.onSurface;
    final colorEstado = _colorEstado(context);

    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  reporte.tipo == 'bug'
                      ? Icons.bug_report
                      : Icons.lightbulb,
                  color: Colores.principal,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reporte.tipo == 'bug'
                        ? context.l10n.opcionBugReporte
                        : context.l10n.opcionMejoraReporte,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorOnSurface,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorEstado.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _textoEstado(context),
                    style: TextStyle(
                      color: colorEstado,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "${reporte.fecha.day}/${reporte.fecha.month}/${reporte.fecha.year}",
              style: TextStyle(
                fontSize: 12,
                color: colorOnSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              reporte.descripcion,
              style: TextStyle(color: colorOnSurface, fontSize: 14),
            ),
            if (reporte.respuesta != null &&
                reporte.respuesta!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.reply,
                            size: 16, color: Colors.green.shade700),
                        const SizedBox(width: 6),
                        Text(
                          context.l10n.respuestaDelDesarrollador,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reporte.respuesta!,
                      style: TextStyle(
                        color: colorOnSurface,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}