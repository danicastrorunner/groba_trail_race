import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../models/carrera.dart';
import '../models/inscripcion.dart';
import '../enums/estado_inscripcion.dart';
import '../services/inscripcion_service.dart';
import '../utils/extensions.dart';
import '../widgets/carrera/tablon_anuncios.dart'; // <-- IMPORT AÑADIDO

class PantallaDetalleCarrera extends StatefulWidget {
  final Carrera carrera;

  const PantallaDetalleCarrera({super.key, required this.carrera});

  @override
  State<PantallaDetalleCarrera> createState() => _PantallaDetalleCarreraState();
}

class _PantallaDetalleCarreraState extends State<PantallaDetalleCarrera> {
  final InscripcionService _inscripcionService = InscripcionService();
  final usuario = FirebaseAuth.instance.currentUser;
  
  Inscripcion? _miInscripcion;
  bool _cargando = true;
  String? _modalidadSeleccionadaId;
  bool _haHabidoCambios = false;
  
  List<Map<String, dynamic>> _listaCompaneros = [];

  @override
  void initState() {
    super.initState();
    _comprobarEstado();
    _cargarCompaneros();
  }

  Future<void> _cargarCompaneros() async {
    final lista = await _inscripcionService.obtenerNombresInscritos(widget.carrera.id);
    if (mounted) {
      setState(() {
        _listaCompaneros = lista;
      });
    }
  }

  Future<void> _comprobarEstado() async {
    if (usuario == null) return;
    final inscripcion = await _inscripcionService.comprobarInscripcion(usuario!.uid, widget.carrera.id);
    setState(() {
      _miInscripcion = inscripcion;
      _cargando = false;
      if (inscripcion != null) {
        _modalidadSeleccionadaId = inscripcion.modalidadId;
      } else if (widget.carrera.modalidades.isNotEmpty) {
        _modalidadSeleccionadaId = widget.carrera.modalidades.first.id;
      }
    });
  }

  Future<void> _apuntarse(EstadoInscripcion estado) async {
    if (usuario == null || _modalidadSeleccionadaId == null) return;

    setState(() => _cargando = true);

    String aliasUsuario = "usuario"; 
    try {
      final userDoc = await FirebaseFirestore.instance.collection('usuarios').doc(usuario!.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        final nombre = (data?['nombre'] ?? '').toString().trim().toLowerCase();
        final apellidos = (data?['apellidos'] ?? '').toString().trim().toLowerCase();
        
        final nombreLimpio = nombre.replaceAll(' ', '').replaceAll(RegExp(r'[^a-z]'), '');
        final apellidosLimpios = apellidos.replaceAll(' ', '').replaceAll(RegExp(r'[^a-z]'), '');

        String inicialesApellidos = '';
        if (apellidosLimpios.length >= 4) {
          inicialesApellidos = apellidosLimpios.substring(0, 4); 
        } else {
          inicialesApellidos = apellidosLimpios;
        }

        aliasUsuario = "$nombreLimpio$inicialesApellidos";
      }
    } catch (e) {
      print("${context.l10n.errorAlias}$e");
    }

    final String idInscripcion = "${aliasUsuario}_${widget.carrera.id}";

    final nuevaInscripcion = Inscripcion(
      id: idInscripcion,
      usuarioId: usuario!.uid,
      carreraId: widget.carrera.id,
      modalidadId: _modalidadSeleccionadaId!,
      estado: estado,
    );

    await _inscripcionService.guardar(nuevaInscripcion);
    await _cargarCompaneros();
    
    if (mounted) {
      setState(() {
        _miInscripcion = nuevaInscripcion;
        _cargando = false;
        _haHabidoCambios = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(estado == EstadoInscripcion.inscrito ? context.l10n.teHasInscrito : context.l10n.marcadoComoInteresado),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _borrarInscripcion() async {
    if (_miInscripcion == null) return;
    
    bool confirmar = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.cancelarInscripcion),
        content: Text(context.l10n.confirmarCancelarInscripcion),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.no)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.siCancelar)),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _cargando = true);
    await _inscripcionService.eliminar(_miInscripcion!.id);
    await _cargarCompaneros();
    
    if (mounted) {
      setState(() {
        _miInscripcion = null;
        _cargando = false;
        _haHabidoCambios = true; 
        if (widget.carrera.modalidades.isNotEmpty) {
          _modalidadSeleccionadaId = widget.carrera.modalidades.first.id;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final c = widget.carrera;

    return PopScope( 
      canPop: false, 
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _haHabidoCambios); 
      },
      child: Scaffold(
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
                        onPressed: () => Navigator.pop(context, _haHabidoCambios),
                      ),
                      Expanded(
                        child: Text(
                          c.nombre,
                          style: TextStyle(
                            color: colorTexto,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: _cargando 
                      ? Center(child: CircularProgressIndicator(color: colorTexto))
                      : ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            // --- TARJETA DE INFORMACIÓN ---
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.nombre, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                                  const SizedBox(height: 10),
                                  Text("${c.localidad} (${c.provincia})", style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                                  const SizedBox(height: 10),
                                  Text("${context.l10n.fechaLabel} ${c.fecha.day}/${c.fecha.month}/${c.fecha.year}", style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurface)),
                                  const SizedBox(height: 15),
                                  
                                  Text(context.l10n.distanciasDesniveles, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                                  ...c.modalidades.map((m) => Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Text("• ${m.nombre ?? 'Distancia'} : ${m.kilometros} km · ${m.desnivelPositivo} m+", style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                  )),
                                  
                                  const SizedBox(height: 20),
                                  
                                  Text(context.l10n.companerosApuntados, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                                  if (_listaCompaneros.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 5),
                                      child: Text(context.l10n.nadieApuntado, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                                    ),
                                  ..._listaCompaneros.map((companero) => Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Row(
                                      children: [
                                        Icon(
                                          companero['estado'] == EstadoInscripcion.inscrito ? Icons.check_circle : Icons.star,
                                          color: companero['estado'] == EstadoInscripcion.inscrito ? Colors.green : Colors.amber,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          companero['nombre'],
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: companero['estado'] == EstadoInscripcion.inscrito ? Colors.green[800] : Colors.amber[800],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 30),

                            // --- BOTONES DE INSCRIPCIÓN ---
                            if (_miInscripcion == null) ...[
                              ElevatedButton.icon(
                                onPressed: () => _apuntarse(EstadoInscripcion.inscrito),
                                icon: const Icon(Icons.check_circle),
                                label: Text(context.l10n.inscribirmeOficialmente),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.surface,
                                  foregroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: () => _apuntarse(EstadoInscripcion.interesado),
                                icon: const Icon(Icons.star),
                                label: Text(context.l10n.meInteresaNoOficial),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colorTexto,
                                  side: BorderSide(color: colorTexto, width: 2),
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _miInscripcion!.estado == EstadoInscripcion.inscrito ? Icons.check_circle : Icons.star, 
                                      color: _miInscripcion!.estado == EstadoInscripcion.inscrito ? Colors.green : Colors.amber,
                                      size: 30,
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Text(
                                        _miInscripcion!.estado == EstadoInscripcion.inscrito ? context.l10n.estasInscritoOficialmente : context.l10n.marcadoComoInteresado,
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 15),
                              TextButton.icon(
                                onPressed: _borrarInscripcion,
                                icon: Icon(Icons.delete, color: isDark ? Colors.white70 : Colors.red),
                                label: Text(context.l10n.cancelarInscripcionInteres, style: TextStyle(color: isDark ? Colors.white70 : Colors.red)),
                              ),
                            ],
                            
                            const SizedBox(height: 30),

                            // --- TABLÓN DE ANUNCIOS ---
                            TablonAnuncios(carreraId: c.id), // <-- AÑADIDO

                            const SizedBox(height: 30),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}