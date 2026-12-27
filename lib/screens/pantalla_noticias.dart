import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../models/noticia.dart';
import '../services/deportista_service.dart';
import '../services/noticia_service.dart';
import '../widgets/comunes/esqueleto_app.dart';
import '../utils/extensions.dart';

class PantallaNoticias extends StatefulWidget {
  const PantallaNoticias({super.key});

  @override
  State<PantallaNoticias> createState() => _PantallaNoticiasState();
}

class _PantallaNoticiasState extends State<PantallaNoticias> {
  final NoticiaService _noticiaService = NoticiaService();
  final DeportistaService _deportistaService = DeportistaService();

  final List<Noticia> _noticiasCargadas = [];
  DocumentSnapshot? _ultimoDocumento;
  bool _cargandoMas = false;
  bool _hayMasNoticias = true;

  bool _esAdmin = false;
  String _nombreDeportista = "Admin";

  @override
  void initState() {
    super.initState();
    _cargarPrimerasNoticias();
    _comprobarPermisosYCargarNombre();
  }

  Future<void> _comprobarPermisosYCargarNombre() async {
    final deportista = await _deportistaService.obtenerActual();
    if (deportista != null && mounted) {
      setState(() {
        _esAdmin = _deportistaService.tienePermisosAdmin(deportista);
        _nombreDeportista = deportista.nombreCompleto;
      });
    }
  }

  Future<void> _cargarPrimerasNoticias() async {
    setState(() {
      _noticiasCargadas.clear();
      _ultimoDocumento = null;
      _hayMasNoticias = true;
    });
    await _cargarMasNoticias();
  }

  Future<void> _cargarMasNoticias() async {
    if (_cargandoMas || !_hayMasNoticias) return;

    setState(() => _cargandoMas = true);

    final resultado = await _noticiaService.obtenerNoticiasPaginadas(
      limite: 10,
      ultimoDocumento: _ultimoDocumento,
    );

    final nuevasNoticias = resultado['noticias'] as List<Noticia>;
    final nuevoUltimoDoc = resultado['ultimoDocumento'] as DocumentSnapshot?;

    setState(() {
      if (nuevasNoticias.isNotEmpty) {
        _noticiasCargadas.addAll(nuevasNoticias);
        _ultimoDocumento = nuevoUltimoDoc;
      } else {
        _hayMasNoticias = false;
      }
      _cargandoMas = false;
    });
  }

  // --- DIÁLOGO REUTILIZABLE PARA CREAR/EDITAR ---
  void _mostrarDialogoNoticia({Noticia? noticiaAEditar}) {
    final tituloController =
        TextEditingController(text: noticiaAEditar?.titulo ?? '');
    final contenidoController =
        TextEditingController(text: noticiaAEditar?.contenido ?? '');
    final esEdicion = noticiaAEditar != null;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(esEdicion
              ? context.l10n.editarNoticia
              : context.l10n.nuevaNoticia),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tituloController,
                decoration:
                    InputDecoration(labelText: context.l10n.tituloNoticia),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contenidoController,
                maxLines: 4,
                decoration:
                    InputDecoration(labelText: context.l10n.contenidoNoticia),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.cancelar),
            ),
            ElevatedButton(
              onPressed: () async {
                if (tituloController.text.isEmpty ||
                    contenidoController.text.isEmpty) return;

                if (esEdicion) {
                  final noticiaActualizada = Noticia(
                    id: noticiaAEditar.id,
                    titulo: tituloController.text,
                    contenido: contenidoController.text,
                    fechaPublicacion: noticiaAEditar.fechaPublicacion,
                    autor: noticiaAEditar.autor,
                  );
                  await _noticiaService.actualizarNoticia(noticiaActualizada);
                } else {
                  final nuevaNoticia = Noticia(
                    id: '',
                    titulo: tituloController.text,
                    contenido: contenidoController.text,
                    fechaPublicacion: DateTime.now(),
                    autor: _nombreDeportista,
                  );
                  await _noticiaService.guardarNoticia(nuevaNoticia);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                  _cargarPrimerasNoticias();
                }
              },
              child:
                  Text(esEdicion ? context.l10n.guardar : context.l10n.publicar),
            ),
          ],
        );
      },
    );
  }

  // --- DIÁLOGO PARA CONFIRMAR ELIMINACIÓN ---
  Future<void> _confirmarEliminarNoticia(Noticia noticia) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.eliminarNoticia),
        content: Text(context.l10n.confirmarEliminarNoticia),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.eliminar,
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _noticiaService.eliminarNoticia(noticia.id);
      _cargarPrimerasNoticias();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return EsqueletoApp(
      currentIndex: 3,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colores.fondo1, Colores.fondo2, Colores.fondo3],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: Row(
                      children: [
                        Builder(
                          builder: (context) {
                            return IconButton(
                              icon: Icon(Icons.menu,
                                  color: isDark ? Colors.white : Colores.fondo,
                                  size: 32),
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                            );
                          },
                        ),
                        Text(context.l10n.noticias,
                            style: TextStyle(
                                color: isDark ? Colors.white : Colores.fondo,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _noticiasCargadas.isEmpty && _cargandoMas
                        ? Center(
                            child: CircularProgressIndicator(
                                color: isDark ? Colors.white : Colores.fondo))
                        : _noticiasCargadas.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    context.l10n.noHayNoticias,
                                    style: TextStyle(
                                        color: isDark
                                            ? Colors.white
                                            : Colores.fondo,
                                        fontSize: 16),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(20),
                                itemCount: _noticiasCargadas.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == _noticiasCargadas.length) {
                                    if (_cargandoMas) {
                                      return Center(
                                          child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: CircularProgressIndicator(
                                            color: isDark
                                                ? Colors.white
                                                : Colores.fondo),
                                      ));
                                    }
                                    if (_hayMasNoticias) {
                                      return Center(
                                        child: TextButton(
                                          onPressed: _cargarMasNoticias,
                                          child: Text(
                                              context.l10n.cargarMasNoticias,
                                              style: TextStyle(
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colores.fondo,
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  }

                                  final noticia = _noticiasCargadas[index];
                                  return _TarjetaNoticia(
                                    noticia: noticia,
                                    esAdmin: _esAdmin,
                                    onEditar: () => _mostrarDialogoNoticia(
                                        noticiaAEditar: noticia),
                                    onEliminar: () =>
                                        _confirmarEliminarNoticia(noticia),
                                  );
                                },
                              ),
                  ),
                ],
              ),
              if (_esAdmin)
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: FloatingActionButton.extended(
                    backgroundColor: isDark ? Colors.white : Colores.fondo,
                    foregroundColor:
                        isDark ? Colors.black : Colores.principal,
                    onPressed: () => _mostrarDialogoNoticia(),
                    icon: Icon(Icons.add,
                        color: isDark ? Colors.black : Colores.principal),
                    label: Text(context.l10n.nuevaNoticia,
                        style: TextStyle(
                            color: isDark ? Colors.black : Colores.principal,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// WIDGET AUXILIAR PARA LA TARJETA DE NOTICIA
// ==========================================
class _TarjetaNoticia extends StatelessWidget {
  final Noticia noticia;
  final bool esAdmin;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const _TarjetaNoticia({
    required this.noticia,
    required this.esAdmin,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final fechaUtc = noticia.fechaPublicacion.toUtc();
    final dia = fechaUtc.day.toString().padLeft(2, '0');
    final mes = fechaUtc.month.toString().padLeft(2, '0');
    final anio = fechaUtc.year.toString();
    final fechaFormateada = "$dia/$mes/$anio";

    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    noticia.titulo,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                ),
                if (esAdmin)
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.5)),
                    onSelected: (value) {
                      if (value == 'editar') onEditar();
                      if (value == 'eliminar') onEliminar();
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem(
                          value: 'editar', child: Text(context.l10n.editar)),
                      PopupMenuItem(
                          value: 'eliminar',
                          child: Text(context.l10n.eliminar,
                              style: const TextStyle(color: Colors.red))),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 14,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6)),
                const SizedBox(width: 5),
                Text(fechaFormateada,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontSize: 12)),
                const SizedBox(width: 15),
                Icon(Icons.person,
                    size: 14,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6)),
                const SizedBox(width: 5),
                Text(
                  noticia.autor.isEmpty
                      ? context.l10n.autorAnonimo
                      : noticia.autor,
                  style: TextStyle(
                    color: Colores.principal,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            Text(
              noticia.contenido,
              style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Theme.of(context).colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}