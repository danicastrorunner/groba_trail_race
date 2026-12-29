import 'package:flutter/material.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';   // ✅ NUEVO

import '../config/colores.dart';
import '../utils/extensions.dart';
import '../models/reporte_dev.dart';
import '../services/reporte_dev_service.dart';

class PantallaPanelReportesDev extends StatefulWidget {
  const PantallaPanelReportesDev({super.key});

  @override
  State<PantallaPanelReportesDev> createState() =>
      _PantallaPanelReportesDevState();
}

class _PantallaPanelReportesDevState extends State<PantallaPanelReportesDev> {
  final ReporteDevService _reporteService = ReporteDevService();
  String _filtroEstado = 'todos';

  String _textoEstado(BuildContext context, String estado) {
    switch (estado) {
      case 'todos':
        return context.l10n.filtroTodosReportes;
      case 'pendiente':
        return context.l10n.estadoPendienteReporte;
      case 'en_proceso':
        return context.l10n.estadoEnProcesoReporte;
      case 'resuelto':
        return context.l10n.estadoResueltoReporte;
      default:
        return estado;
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
                      context.l10n.panelReportesTitulo,
                      style: TextStyle(
                        color: colorTexto,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: ['todos', 'pendiente', 'en_proceso', 'resuelto']
                      .map((estado) {
                    final activo = _filtroEstado == estado;
                    return ChoiceChip(
                      label: Text(_textoEstado(context, estado)),
                      selected: activo,
                      onSelected: (_) =>
                          setState(() => _filtroEstado = estado),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<ReporteDev>>(
                  stream: _reporteService.streamTodos(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final todos = snapshot.data ?? [];
                    final filtrados = _filtroEstado == 'todos'
                        ? todos
                        : todos
                            .where((r) => r.estado == _filtroEstado)
                            .toList();

                    if (filtrados.isEmpty) {
                      return Center(
                        child: Text(
                          context.l10n.noHayReportes,
                          style: TextStyle(color: colorTexto),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtrados.length,
                      itemBuilder: (context, index) {
                        return _TarjetaReporte(
                          reporte: filtrados[index],
                          onCambiarEstado: (nuevoEstado) async {
                            await _reporteService.cambiarEstado(
                              filtrados[index].id,
                              nuevoEstado,
                            );
                          },
                          onEliminar: () async {
                            final confirmar = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(
                                  context.l10n.eliminarReporteTitulo,
                                ),
                                content: Text(
                                  context.l10n.confirmarEliminarReporte,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: Text(context.l10n.cancelar),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: Text(context.l10n.eliminar),
                                  ),
                                ],
                              ),
                            );
                            if (confirmar == true) {
                              await _reporteService.eliminar(filtrados[index].id);
                            }
                          },
                        );
                      },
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
  final Future<void> Function(String nuevoEstado) onCambiarEstado;
  final VoidCallback onEliminar;

  const _TarjetaReporte({
    required this.reporte,
    required this.onCambiarEstado,
    required this.onEliminar,
  });

  Color get _colorEstado {
    switch (reporte.estado) {
      case 'pendiente':
        return Colors.orange;
      case 'en_proceso':
        return Colors.blue;
      case 'resuelto':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _textoEstado(BuildContext context) {
    switch (reporte.estado) {
      case 'pendiente':
        return context.l10n.estadoPendienteReporte;
      case 'en_proceso':
        return context.l10n.estadoEnProcesoReporte;
      case 'resuelto':
        return context.l10n.estadoResueltoReporte;
      default:
        return reporte.estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  reporte.tipo == 'bug' ? Icons.bug_report : Icons.lightbulb,
                  color: reporte.tipo == 'bug' ? Colors.red : Colors.amber,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reporte.tipo == 'bug'
                        ? context.l10n.tipoBugReporte
                        : context.l10n.tipoMejoraReporte,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorTexto,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _colorEstado.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _colorEstado),
                  ),
                  child: Text(
                    _textoEstado(context),
                    style: TextStyle(
                      color: _colorEstado,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              reporte.descripcion,
              style: TextStyle(color: colorTexto),
            ),
            if (reporte.imagenUrl != null &&
                reporte.imagenUrl!.isNotEmpty) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: reporte.imagenUrl!,
                  height: 150,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorWidget: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image, size: 40),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '${reporte.fecha.day}/${reporte.fecha.month}/${reporte.fecha.year} '
              '${reporte.fecha.hour}:${reporte.fecha.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                color: colorTexto.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
            if (reporte.email != null && reporte.email!.isNotEmpty)
              Text(
                '${context.l10n.emailReporteLabel}: ${reporte.email}',
                style: TextStyle(
                  color: colorTexto.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            if (reporte.versionApp != null)
              Text(
                '${context.l10n.versionReporteLabel}: ${reporte.versionApp} (${reporte.plataforma ?? "?"})',
                style: TextStyle(
                  color: colorTexto.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (reporte.estado != 'en_proceso')
                  TextButton(
                    onPressed: () => onCambiarEstado('en_proceso'),
                    child: Text(context.l10n.estadoEnProcesoReporte),
                  ),
                if (reporte.estado != 'resuelto')
                  TextButton(
                    onPressed: () => onCambiarEstado('resuelto'),
                    child: Text(context.l10n.estadoResueltoReporte),
                  ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: onEliminar,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}