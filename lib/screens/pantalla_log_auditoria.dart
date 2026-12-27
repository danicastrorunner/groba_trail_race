import 'package:flutter/material.dart';

import '../config/colores.dart';
import '../models/log_auditoria.dart';
import '../services/auditoria_service.dart';
import '../utils/extensions.dart';

class PantallaLogAuditoria extends StatefulWidget {
  const PantallaLogAuditoria({super.key});

  @override
  State<PantallaLogAuditoria> createState() => _PantallaLogAuditoriaState();
}

class _PantallaLogAuditoriaState extends State<PantallaLogAuditoria> {
  final AuditoriaService _auditoriaService = AuditoriaService();
  String _filtroEntidad = 'todas';

  String _nombreEntidad(String entidad) {
    switch (entidad) {
      case 'carrera':
        return context.l10n.filtroCarrera;
      case 'usuario':
        return context.l10n.filtroUsuario;
      case 'pedido':
        return context.l10n.filtroPedido;
      default:
        return entidad;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;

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
              // --- Cabecera ---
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
                      context.l10n.logAuditoria,
                      style: TextStyle(
                        color: colorTexto,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // --- Filtros ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: ['todas', 'carrera', 'usuario', 'pedido']
                      .map((entidad) {
                    final activo = _filtroEntidad == entidad;

                    final nombre = entidad == 'todas'
                        ? context.l10n.filtroTodas
                        : _nombreEntidad(entidad);

                    return ChoiceChip(
                      label: Text(nombre),
                      selected: activo,
                      onSelected: (_) =>
                          setState(() => _filtroEntidad = entidad),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 10),

              // --- Lista ---
              Expanded(
                child: StreamBuilder<List<LogAuditoria>>(
                  stream: _auditoriaService.streamLogs(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final todos = snapshot.data ?? [];

                    final filtrados = _filtroEntidad == 'todas'
                        ? todos
                        : todos
                            .where((l) => l.entidad == _filtroEntidad)
                            .toList();

                    if (filtrados.isEmpty) {
                      return Center(
                        child: Text(
                          context.l10n.noRegistrosAuditoria,
                          style: TextStyle(color: colorTexto),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtrados.length,
                      itemBuilder: (context, index) {
                        return _TarjetaLog(log: filtrados[index]);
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

class _TarjetaLog extends StatelessWidget {
  final LogAuditoria log;

  const _TarjetaLog({required this.log});

  Color _colorAccion() {
    if (log.accion.contains('aprobada') ||
        log.accion.contains('creada') ||
        log.accion.contains('activado')) {
      return Colors.green;
    }

    if (log.accion.contains('rechazada') ||
        log.accion.contains('desactivado')) {
      return Colors.red;
    }

    if (log.accion.contains('editada') || log.accion.contains('cambiad')) {
      return Colors.orange;
    }

    return Colors.blue;
  }

  IconData _iconoAccion() {
    if (log.entidad == 'carrera') return Icons.emoji_events;
    if (log.entidad == 'usuario') return Icons.person;
    if (log.entidad == 'pedido') return Icons.shopping_bag;
    return Icons.info;
  }

  String _nombreEntidad(BuildContext context) {
    switch (log.entidad) {
      case 'carrera':
        return context.l10n.filtroCarrera;
      case 'usuario':
        return context.l10n.filtroUsuario;
      case 'pedido':
        return context.l10n.filtroPedido;
      default:
        return log.entidad;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final color = _colorAccion();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(_iconoAccion(), color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.accion.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${log.usuarioNombre} · ${_nombreEntidad(context)} #${log.entidadId.length > 6 ? log.entidadId.substring(0, 6) : log.entidadId}',
                    style: TextStyle(fontSize: 12, color: colorTexto),
                  ),
                  if (log.detalles.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      log.detalles.entries
                          .map((e) => '${e.key}: ${e.value}')
                          .join(' · '),
                      style: TextStyle(
                        fontSize: 11,
                        color: colorTexto.withValues(alpha: 0.6),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '${log.fecha.day}/${log.fecha.month}/${log.fecha.year} '
                    '${log.fecha.hour.toString().padLeft(2, '0')}:${log.fecha.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 11,
                      color: colorTexto.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}