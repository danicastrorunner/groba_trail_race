import 'package:flutter/material.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';   // ✅ NUEVO

import '../config/colores.dart';
import '../enums/rol_usuario.dart';
import '../models/deportista.dart';
import '../services/deportista_service.dart';
import '../utils/extensions.dart';
import 'pantalla_editar_perfil.dart';
import 'pantalla_ficha_deportista.dart';

// Traduce el nombre visible del rol sin modificar el enum original.
String _nombreRolTraducido(BuildContext context, RolUsuario rol) {
  switch (rol) {
    case RolUsuario.usuario:
      return context.l10n.usuarioLabel;
    case RolUsuario.administrador:
      return context.l10n.administradorLabel;
    case RolUsuario.superAdministrador:
      return context.l10n.superAdministradorLabel;
    case RolUsuario.desarrollador:
      return context.l10n.desarrolladorLabel;
  }
}

class PantallaGestionUsuarios extends StatefulWidget {
  const PantallaGestionUsuarios({super.key});

  @override
  State<PantallaGestionUsuarios> createState() =>
      _PantallaGestionUsuariosState();
}

class _PantallaGestionUsuariosState extends State<PantallaGestionUsuarios> {
  final DeportistaService _deportistaService = DeportistaService();
  final TextEditingController _busquedaController = TextEditingController();

  String _filtroBusqueda = '';
  RolUsuario? _filtroRol;
  bool? _filtroActivo;

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  List<Deportista> _filtrar(List<Deportista> todos) {
    return todos.where((d) {
      if (_filtroBusqueda.isNotEmpty) {
        final q = _filtroBusqueda.toLowerCase();
        final coincide = d.nombre.toLowerCase().contains(q) ||
            d.apellidos.toLowerCase().contains(q) ||
            d.localidad.toLowerCase().contains(q) ||
            d.email.toLowerCase().contains(q);
        if (!coincide) return false;
      }
      if (_filtroRol != null && d.rol != _filtroRol) return false;
      if (_filtroActivo != null && d.activo != _filtroActivo) return false;
      return true;
    }).toList();
  }

  Future<void> _cambiarRol(
      Deportista deportista, RolUsuario nuevoRol) async {
    try {
      await _deportistaService.actualizarRol(deportista.id, nuevoRol);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.rolCambiadoA(
                _nombreRolTraducido(context, nuevoRol),
                deportista.nombreCompleto,
              ),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${context.l10n.errorCambiarRol}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleActivo(Deportista deportista) async {
    try {
      if (deportista.activo) {
        await _deportistaService.desactivarDeportista(deportista.id);
      } else {
        await _deportistaService.activarDeportista(deportista.id);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              deportista.activo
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
            content: Text('${context.l10n.errorCambiarEstadoUsuario}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _mostrarDialogoRol(Deportista deportista) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          context.l10n.cambiarRolDe(deportista.nombreCompleto),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: RolUsuario.values.map((rol) {
            final esActual = deportista.rol == rol;
            return ListTile(
              leading: Icon(_iconoRol(rol)),
              title: Text(_nombreRolTraducido(context, rol)),
              trailing: esActual ? const Icon(Icons.check) : null,
              onTap: esActual
                  ? null
                  : () {
                      Navigator.pop(context);
                      _cambiarRol(deportista, rol);
                    },
            );
          }).toList(),
        ),
      ),
    );
  }

  IconData _iconoRol(RolUsuario rol) {
    switch (rol) {
      case RolUsuario.usuario:
        return Icons.person;
      case RolUsuario.administrador:
        return Icons.admin_panel_settings;
      case RolUsuario.superAdministrador:
        return Icons.security;
      case RolUsuario.desarrollador:
        return Icons.code;
    }
  }

  Color _colorRol(RolUsuario rol) {
    switch (rol) {
      case RolUsuario.usuario:
        return Colors.blue;
      case RolUsuario.administrador:
        return Colors.orange;
      case RolUsuario.superAdministrador:
        return Colors.red;
      case RolUsuario.desarrollador:
        return Colors.purple;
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      context.l10n.gestionUsuarios,
                      style: TextStyle(
                        color: colorTexto,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // --- Búsqueda ---
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 5),
                child: TextField(
                  controller: _busquedaController,
                  style: TextStyle(color: colorTexto),
                  decoration: InputDecoration(
                    hintText: context.l10n.buscarUsuariosHint,
                    hintStyle:
                        TextStyle(color: colorTexto.withValues(alpha: 0.6)),
                    prefixIcon: Icon(Icons.search, color: colorTexto),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                          color: colorTexto.withValues(alpha: 0.5)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: colorTexto, width: 2),
                    ),
                  ),
                  onChanged: (valor) {
                    setState(() {
                      _filtroBusqueda = valor.toLowerCase();
                    });
                  },
                ),
              ),

              // --- Filtros ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(context.l10n.todos),
                      selected:
                          _filtroRol == null && _filtroActivo == null,
                      onSelected: (_) {
                        setState(() {
                          _filtroRol = null;
                          _filtroActivo = null;
                        });
                      },
                    ),
                    ChoiceChip(
                      label: Text(context.l10n.activos),
                      selected: _filtroActivo == true,
                      onSelected: (_) {
                        setState(() {
                          _filtroActivo =
                              _filtroActivo == true ? null : true;
                        });
                      },
                    ),
                    ChoiceChip(
                      label: Text(context.l10n.inactivos),
                      selected: _filtroActivo == false,
                      onSelected: (_) {
                        setState(() {
                          _filtroActivo =
                              _filtroActivo == false ? null : false;
                        });
                      },
                    ),
                    ...RolUsuario.values.map((rol) {
                      return ChoiceChip(
                        label: Text(_nombreRolTraducido(context, rol)),
                        selected: _filtroRol == rol,
                        onSelected: (_) {
                          setState(() {
                            _filtroRol =
                                _filtroRol == rol ? null : rol;
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // --- Lista ---
              Expanded(
                child: FutureBuilder<List<Deportista>>(
                  future: _deportistaService.obtenerTodos(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }

                    final todos = snapshot.data ?? [];
                    final filtrados = _filtrar(todos);

                    if (filtrados.isEmpty) {
                      return Center(
                        child: Text(
                          context.l10n.noUsuariosFiltros,
                          style: TextStyle(color: colorTexto),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtrados.length,
                      itemBuilder: (context, index) {
                        final d = filtrados[index];
                        return _TarjetaUsuario(
                          deportista: d,
                          colorRol: _colorRol(d.rol),
                          iconoRol: _iconoRol(d.rol),
                          onEditar: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PantallaEditarPerfil(deportista: d),
                              ),
                            );
                          },
                          onCambiarRol: () => _mostrarDialogoRol(d),
                          onToggleActivo: () => _toggleActivo(d),
                          onVerFicha: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PantallaFichaDeportista(deportista: d),
                              ),
                            );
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

class _TarjetaUsuario extends StatelessWidget {
  final Deportista deportista;
  final Color colorRol;
  final IconData iconoRol;
  final VoidCallback onEditar;
  final VoidCallback onCambiarRol;
  final VoidCallback onToggleActivo;
  final VoidCallback onVerFicha;

  const _TarjetaUsuario({
    required this.deportista,
    required this.colorRol,
    required this.iconoRol,
    required this.onEditar,
    required this.onCambiarRol,
    required this.onToggleActivo,
    required this.onVerFicha,
  });

  @override
  Widget build(BuildContext context) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final inactivo = !deportista.activo;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: inactivo ? Colors.grey : colorRol,
              backgroundImage: deportista.foto.isNotEmpty
                  ? CachedNetworkImageProvider(deportista.foto)
                  : null,
              child: deportista.foto.isEmpty
                  ? Text(
                      deportista.nombre.isNotEmpty
                          ? deportista.nombre[0].toUpperCase()
                          : '?',
                      style: const TextStyle(color: Colors.white),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          deportista.nombreCompleto,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: inactivo ? Colors.grey : colorTexto,
                            decoration: inactivo
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (inactivo) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.block,
                            size: 14, color: Colors.grey),
                      ],
                    ],
                  ),
                  Text(
                    deportista.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorTexto.withValues(alpha: 0.6),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(iconoRol, size: 14, color: colorRol),
                      const SizedBox(width: 4),
                      Text(
                        _nombreRolTraducido(context, deportista.rol),
                        style: TextStyle(
                          fontSize: 11,
                          color: colorRol,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (accion) {
                switch (accion) {
                  case 'ficha':
                    onVerFicha();
                    break;
                  case 'editar':
                    onEditar();
                    break;
                  case 'rol':
                    onCambiarRol();
                    break;
                  case 'activo':
                    onToggleActivo();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'ficha',
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(context.l10n.verFicha),
                    dense: true,
                  ),
                ),
                PopupMenuItem(
                  value: 'editar',
                  child: ListTile(
                    leading: const Icon(Icons.edit),
                    title: Text(context.l10n.editarPerfil),
                    dense: true,
                  ),
                ),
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
                    leading: Icon(deportista.activo
                        ? Icons.block
                        : Icons.check_circle),
                    title: Text(
                      deportista.activo
                          ? context.l10n.desactivar
                          : context.l10n.activar,
                    ),
                    dense: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}