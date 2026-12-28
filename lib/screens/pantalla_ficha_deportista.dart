import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/deportista.dart';
import '../models/carrera.dart';
import '../models/pedido.dart';
import '../enums/rol_usuario.dart';
import '../services/deportista_service.dart';
import '../config/colores.dart';
import '../utils/color_provincia.dart';
import '../utils/responsive.dart';
import '../widgets/comunes/calendario_eventos.dart';
import '../widgets/comunes/tarjeta_pulsable.dart';
import '../widgets/comunes/esqueleto_lista.dart';
import '../widgets/comunes/boton_favorito.dart';
import '../widgets/carrera/modal_carreras_del_dia.dart';
import 'pantalla_pedidos_deportista.dart';
import 'pantalla_detalle_carrera.dart';
import 'pantalla_editar_perfil.dart';
import '../utils/extensions.dart';

class PantallaFichaDeportista extends StatefulWidget {
  final Deportista deportista;

  const PantallaFichaDeportista({super.key, required this.deportista});

  @override
  State<PantallaFichaDeportista> createState() =>
      _PantallaFichaDeportistaState();
}

class _PantallaFichaDeportistaState extends State<PantallaFichaDeportista> {
  final DeportistaService _deportistaService = DeportistaService();

  late Deportista _deportistaActual;
  bool _esSuperAdmin = false;
  bool _esDesarrollador = false;
  bool _cargandoPermisos = true;

  bool _modoCalendario = false;

  Map<String, List<Map<String, dynamic>>> _objetivos =
      <String, List<Map<String, dynamic>>>{};

  Map<String, dynamic>? _historial;
  bool _cargandoHistorial = false;

  @override
  void initState() {
    super.initState();
    _deportistaActual = widget.deportista;
    _comprobarPermisos();
    _cargarObjetivos();
  }

  Future<void> _comprobarPermisos() async {
    final esSuper = await _deportistaService.esSuperAdminActual();
    final esDev = await _deportistaService.esDesarrolladorActual();
    if (!mounted) return;
    setState(() {
      _esSuperAdmin = esSuper;
      _esDesarrollador = esDev;
      _cargandoPermisos = false;
    });
    if (_puedeVerHistorial) {
      _cargarHistorial();
    }
  }

  bool get _puedeGestionar {
    if (_esSuperAdmin || _esDesarrollador) return true;
    return _deportistaActual.id == _deportistaService.obtenerActualId();
  }

  bool get _puedeVerHistorial => _esSuperAdmin || _esDesarrollador;

  Future<void> _cargarObjetivos() async {
    final mapa =
        await _deportistaService.obtenerObjetivosFuturos(_deportistaActual.id);
    if (!mounted) return;
    setState(() => _objetivos = mapa);
  }

  Future<void> _cargarHistorial() async {
    if (!_puedeVerHistorial) return;
    setState(() => _cargandoHistorial = true);
    try {
      final historial =
          await _deportistaService.obtenerHistorial(_deportistaActual.id);
      if (mounted) {
        setState(() {
          _historial = historial;
          _cargandoHistorial = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _cargandoHistorial = false);
        debugPrint('Error cargando historial: $e');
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

  String _calcularDiasParaCumple(DateTime? fechaNacimiento) {
    if (fechaNacimiento == null) return '—';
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
            content: Text(
              "${context.l10n.rolCambiadoA}"
              "${context.l10n.rolTraducido(nuevoRol.name)}",
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${context.l10n.error}: $e"),
          backgroundColor: Colors.red,
        ),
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
            ListTile(
              leading: const Icon(Icons.code),
              title: Text(context.l10n.desarrollador),
              onTap: () {
                Navigator.pop(context);
                _cambiarRol(RolUsuario.desarrollador);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarPerfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PantallaEditarPerfil(deportista: _deportistaActual),
      ),
    );
    final actualizado =
        await _deportistaService.obtenerPorId(_deportistaActual.id);
    if (actualizado != null && mounted) {
      setState(() => _deportistaActual = actualizado);
    }
  }

  Future<void> _toggleActivo() async {
    final esActivo = _deportistaActual.activo;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          esActivo
              ? context.l10n.desactivarUsuario
              : context.l10n.activarUsuario,
        ),
        content: Text(
          esActivo
              ? context.l10n.confirmarDesactivarUsuario(
                  _deportistaActual.nombreCompleto,
                )
              : context.l10n.confirmarActivarUsuario(
                  _deportistaActual.nombreCompleto,
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              esActivo
                  ? context.l10n.desactivar
                  : context.l10n.activar,
            ),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      if (esActivo) {
        await _deportistaService.desactivarDeportista(_deportistaActual.id);
      } else {
        await _deportistaService.activarDeportista(_deportistaActual.id);
      }

      final actualizado =
          await _deportistaService.obtenerPorId(_deportistaActual.id);
      if (actualizado != null && mounted) {
        setState(() => _deportistaActual = actualizado);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              esActivo
                  ? context.l10n.usuarioDesactivado
                  : context.l10n.usuarioActivado,
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${context.l10n.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _bloqueEstadoCarreras(
    BuildContext context, {
    required String titulo,
    required List<Map<String, dynamic>> items,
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
            child: Text(
              "-",
              style: TextStyle(color: colorOnSurface.withValues(alpha: 0.6)),
            ),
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

            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: colorEstado.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorEstado.withValues(alpha: 0.3)),
              ),
              child: TarjetaPulsable(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PantallaDetalleCarrera(carrera: carrera),
                    ),
                  );
                  _cargarObjetivos();
                },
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
                      color: colorOnSurface,
                    ),
                  ),
                  subtitle: Text(
                    subtitulo,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorOnSurface.withValues(alpha: 0.75),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorEstado.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          etiquetaEstado,
                          style: TextStyle(
                            color: colorEstado,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      BotonFavorito(
                        carreraId: carrera.id,
                        size: 20,
                        colorActivo: Colors.amber,
                        colorInactivo: colorOnSurface,
                      ),
                    ],
                  ),
                  onTap: null,
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _tarjetaCarrerasDeportista(
    BuildContext context,
    String deportistaId,
  ) {
    final colorOnSurface = Theme.of(context).colorScheme.onSurface;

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
              Icon(Icons.directions_run, color: Colores.principal),
              const SizedBox(width: 10),
              Text(
                context.l10n.objetivos,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colores.principal,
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
                      ? context.l10n.vistaLista
                      : context.l10n.vistaCalendario,
                  icon: AnimatedScale(
                    scale: _modoCalendario ? 1.15 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      _modoCalendario ? Icons.view_list : Icons.calendar_month,
                      color: Colores.principal,
                      size: 24,
                    ),
                  ),
                  onPressed: () {
                    setState(() => _modoCalendario = !_modoCalendario);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _modoCalendario
                ? KeyedSubtree(
                    key: const ValueKey('calendario_objetivos'),
                    child: _vistaCalendarioObjetivos(context),
                  )
                : Column(
                    key: const ValueKey('lista_objetivos'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bloqueEstadoCarreras(
                        context,
                        titulo: context.l10n.inscrito,
                        items: _objetivos['inscritas'] ?? [],
                        colorEstado: Colors.green.shade700,
                        iconoEstado: Icons.check_circle,
                        etiquetaEstado: context.l10n.inscrito,
                      ),
                      const SizedBox(height: 12),
                      _bloqueEstadoCarreras(
                        context,
                        titulo: context.l10n.interesado,
                        items: _objetivos['interesadas'] ?? [],
                        colorEstado: Colors.amber.shade800,
                        iconoEstado: Icons.star,
                        etiquetaEstado: context.l10n.interesado,
                      ),
                      if ((_objetivos['inscritas'] ?? []).isEmpty &&
                          (_objetivos['interesadas'] ?? []).isEmpty)
                        Text(
                          context.l10n.nadieApuntado,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorOnSurface.withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _vistaCalendarioObjetivos(BuildContext context) {
    final inscritas = _objetivos['inscritas'] ?? [];
    final interesadas = _objetivos['interesadas'] ?? [];
    final todos = [...inscritas, ...interesadas];

    if (todos.isEmpty) {
      return Text(
        context.l10n.nadieApuntado,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: 0.7),
        ),
      );
    }

    return CalendarioEventos<Map<String, dynamic>>(
      elementos: todos,
      obtenerFecha: (item) => (item['carrera'] as Carrera).fecha,
      obtenerColorMarcador: (item) {
        final carrera = item['carrera'] as Carrera;
        return ColorProvincia.obtenerColor(carrera.provincia, carrera.pais);
      },
      obtenerIconoMarcador: (item) {
        final estado = (item['estado'] ?? '').toString();
        if (estado == 'inscrito') return Icons.check;
        if (estado == 'interesado') return Icons.star;
        return null;
      },
      obtenerColorIcono: (item) {
        final estado = (item['estado'] ?? '').toString();
        if (estado == 'inscrito') return Colors.green.shade700;
        if (estado == 'interesado') return Colors.amber.shade800;
        return null;
      },
      onDiaPulsado: (context, itemsDelDia) async {
        final carrerasDelDia =
            itemsDelDia.map((item) => item['carrera'] as Carrera).toList();
        await mostrarCarrerasDelDia(
          context,
          dia: carrerasDelDia.first.fecha,
          carreras: carrerasDelDia,
          soloLectura: true,
        );
        await _cargarObjetivos();
      },
    );
  }
    Widget _seccionHistorial(BuildContext context) {
    if (!_puedeVerHistorial) return const SizedBox.shrink();

    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final colorSuperficie = Theme.of(context).colorScheme.surface;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorSuperficie,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // ✅ ANTES: Colors.deepPurple
              Icon(Icons.history, color: Colores.principal),
              const SizedBox(width: 10),
              Text(
                context.l10n.historialActividad,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  // ✅ ANTES: colorTexto
                  color: Colores.principal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_cargandoHistorial)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_historial == null)
            Text(
              context.l10n.errorCargarHistorial,
              style: TextStyle(color: colorTexto.withValues(alpha: 0.6)),
            )
          else ...[
            _filaHistorial(
              context: context,
              icono: Icons.calendar_today,
              titulo: context.l10n.fechaRegistro,
              valor: _formatearFecha(_historial!['fechaRegistro'] as DateTime?),
            ),
            const Divider(),
            _filaHistorial(
              context: context,
              icono: Icons.access_time,
              titulo: context.l10n.ultimaSesion,
              valor:
                  _formatearFechaHora(_historial!['ultimaSesion'] as DateTime?),
            ),
            const Divider(),
            _filaHistorial(
              context: context,
              icono: Icons.emoji_events,
              titulo: context.l10n.inscrito,
              valor: context.l10n.numeroCarrerasHistorial(
                (_historial!['carrerasInscritas'] as List).length,
              ),
            ),
            if ((_historial!['carrerasInscritas'] as List).isNotEmpty) ...[
              const SizedBox(height: 8),
              ...(_historial!['carrerasInscritas'] as List).map((item) {
                final carrera = item['carrera'] as Carrera;
                final modalidad = (item['modalidad'] ?? '').toString();
                final fecha =
                    '${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year}';
                return Padding(
                  padding: const EdgeInsets.only(left: 32, top: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 6,
                        color: colorTexto.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$fecha · ${carrera.nombre}'
                          '${modalidad.isNotEmpty ? " · $modalidad" : ""}',
                          style: TextStyle(fontSize: 12, color: colorTexto),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            const Divider(),
            _filaHistorial(
              context: context,
              icono: Icons.shopping_bag,
              titulo: context.l10n.verCompras,
              valor: context.l10n.numeroPedidosHistorial(
                (_historial!['pedidos'] as List).length,
              ),
            ),
            if ((_historial!['pedidos'] as List).isNotEmpty) ...[
              const SizedBox(height: 8),
              ...(_historial!['pedidos'] as List).map((item) {
                final pedido = item as Pedido;
                final fecha =
                    '${pedido.fecha.day}/${pedido.fecha.month}/${pedido.fecha.day}';
                return Padding(
                  padding: const EdgeInsets.only(left: 32, top: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 6,
                        color: colorTexto.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$fecha · Pedido #${pedido.id.substring(0, 6)} '
                          '· ${pedido.total.toStringAsFixed(2)} € · '
                          '${context.l10n.estadoPedidoTraducido(pedido.estado)}',
                          style: TextStyle(fontSize: 12, color: colorTexto),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }

  Widget _filaHistorial({
    required BuildContext context,
    required IconData icono,
    required String titulo,
    required String valor,
  }) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // ✅ ANTES: Colors.deepPurple
          Icon(icono, color: Colores.principal, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    color: colorTexto.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
                Text(
                  valor,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: colorTexto,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return '—';
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  String _formatearFechaHora(DateTime? fecha) {
    if (fecha == null) return '—';
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');
    return '${fecha.day}/${fecha.month}/${fecha.year} $hora:$minuto';
  }

  @override
  Widget build(BuildContext context) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final d = _deportistaActual;

    final fechaOriginal = d.fechaNacimiento;
    String fechaFormateada = '—';
    String textoCumple = '—';
    if (fechaOriginal != null) {
      final fechaUtc = fechaOriginal.toUtc();
      final fechaCorregida =
          DateTime.utc(fechaUtc.year, fechaUtc.month, fechaUtc.day);
      fechaFormateada =
          "${fechaCorregida.day}/${fechaCorregida.month}/${fechaCorregida.year}";
      textoCumple = _calcularDiasParaCumple(fechaCorregida);
    }
    final textoFechaCompleta =
        fechaOriginal != null ? "$fechaFormateada - $textoCumple" : '—';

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
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: Responsive.anchoMaximoContenido,
                ),
                child: const EsqueletoLista(cantidad: 2),
              ),
            ),
          ),
        ),
      );
    }

    final claveCategoria =
        _deportistaService.normalizarClaveCategoria(d.categoriaFavorita);
    final tieneCategoria = claveCategoria.isNotEmpty;
    final textoCategoriaFavorita = _deportistaService.traducirCategoriaFavorita(
      context,
      d.categoriaFavorita,
    );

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
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (_puedeGestionar)
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert, color: colorTexto),
                        onSelected: (opcion) {
                          switch (opcion) {
                            case 'editar':
                              _editarPerfil();
                              break;
                            case 'rol':
                              _mostrarDialogoRol();
                              break;
                            case 'activo':
                              _toggleActivo();
                              break;
                            case 'pedidos':
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PantallaPedidosDeportista(
                                    deportistaId: _deportistaActual.id,
                                  ),
                                ),
                              );
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'editar',
                            child: ListTile(
                              leading: const Icon(Icons.edit),
                              title: Text(context.l10n.editarPerfil),
                              dense: true,
                            ),
                          ),
                          if (_esSuperAdmin || _esDesarrollador) ...[
                            PopupMenuItem(
                              value: 'rol',
                              child: ListTile(
                                leading: const Icon(Icons.admin_panel_settings),
                                title: Text(context.l10n.cambiarRol),
                                dense: true,
                              ),
                            ),
                            PopupMenuItem(
                              value: 'activo',
                              child: ListTile(
                                leading: Icon(
                                  _deportistaActual.activo
                                      ? Icons.block
                                      : Icons.check_circle,
                                ),
                                title: Text(
                                  _deportistaActual.activo
                                      ? context.l10n.desactivar
                                      : context.l10n.activar,
                                ),
                                dense: true,
                              ),
                            ),
                            PopupMenuItem(
                              value: 'pedidos',
                              child: ListTile(
                                leading: const Icon(Icons.shopping_bag),
                                title: Text(context.l10n.verCompras),
                                dense: true,
                              ),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
              if (!d.activo)
                Container(
                  width: double.infinity,
                  color: Colors.red.shade700,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.block, color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.usuarioDesactivadoAviso,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Center(
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: colorTexto,
                            backgroundImage:
                                d.foto != null && d.foto!.isNotEmpty
                                    ? NetworkImage(d.foto!)
                                    : null,
                            child: d.foto == null || d.foto!.isEmpty
                                ? Icon(
                                    Icons.person,
                                    color: Colores.principal,
                                    size: 80,
                                  )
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
                              color: colorTexto,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Center(
                          child: Container(
                            margin: const EdgeInsets.only(top: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              context.l10n
                                  .rolTraducido(d.rol.name)
                                  .toUpperCase(),
                              style: TextStyle(
                                color: colorTexto,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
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
                              _filaDato(
                                context,
                                Icons.location_on,
                                context.l10n.localidadDeportista,
                                d.localidad,
                              ),
                              const Divider(),
                              _filaDato(
                                context,
                                Icons.cake,
                                context.l10n.cumpleanos,
                                textoFechaCompleta,
                              ),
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
                                    Icon(
                                      Icons.sports,
                                      color: Colores.principal,
                                    ),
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
                                if (d.deportes.isNotEmpty) ...[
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
                                    children: d.deportes.map((itemDeporte) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colores.principal
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        child: Text(
                                          itemDeporte.toString(),
                                          style: TextStyle(
                                            color: Colores.principal,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                                if (d.deportes.isNotEmpty && tieneCategoria)
                                  const SizedBox(height: 15),
                                if (tieneCategoria) ...[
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
                                  Text(
                                    textoCategoriaFavorita,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 20),
                        _tarjetaCarrerasDeportista(context, d.id),
                        const SizedBox(height: 20),
                        _seccionHistorial(context),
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
                                    Icon(
                                      Icons.directions_car,
                                      color: Colores.principal,
                                    ),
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
                                if (d.comparteCoche)
                                  _filaDato(
                                    context,
                                    Icons.check_circle,
                                    context.l10n.comparteCoche,
                                    context.l10n.disponible,
                                  ),
                                if (d.comparteAlojamiento)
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
                                    Icon(
                                      Icons.link,
                                      color: Colores.principal,
                                    ),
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
                                      if (d.stravaUrl != null &&
                                          d.stravaUrl!.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.orange.shade800,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () =>
                                              _abrirUrl(d.stravaUrl!),
                                          icon: const Icon(Icons.directions_run),
                                          label: Text(context.l10n.strava),
                                        ),
                                      if (d.instagramUrl != null &&
                                          d.instagramUrl!.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.pink.shade400,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () =>
                                              _abrirUrl(d.instagramUrl!),
                                          icon: const Icon(Icons.camera_alt),
                                          label: Text(context.l10n.instagram),
                                        ),
                                      if (d.utmbUrl != null &&
                                          d.utmbUrl!.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.blue.shade800,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () =>
                                              _abrirUrl(d.utmbUrl!),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filaDato(
    BuildContext context,
    IconData icono,
    String titulo,
    String? valor,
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
                  (valor == null || valor.isEmpty) ? '—' : valor,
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