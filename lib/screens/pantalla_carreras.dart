import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/colores.dart';
import '../utils/extensions.dart';

import '../models/usuario.dart';
import '../models/carrera.dart';
import '../enums/rol_usuario.dart';
import '../enums/estado_inscripcion.dart';
import '../services/carrera_service.dart';
import '../services/inscripcion_service.dart';
import '../utils/color_provincia.dart';
import '../widgets/comunes/esqueleto_app.dart';
import '../widgets/comunes/leyenda_colores.dart'; 
import '../widgets/carrera/tarjeta_carrera_pendiente.dart';
import '../widgets/carrera/circuitos_carrera.dart'; 

import 'pantalla_nueva_carrera.dart';
import 'pantalla_detalle_carrera.dart';

class PantallaCarreras extends StatefulWidget {
  const PantallaCarreras({super.key});

  @override
  State<PantallaCarreras> createState() => _PantallaCarrerasState();
}

class _PantallaCarrerasState extends State<PantallaCarreras> {
  final CarreraService _carreraService = CarreraService();
  final InscripcionService _inscripcionService = InscripcionService();
  
  late Future<Map<String, dynamic>> _datosAdminFuture;

  // --- PAGINACIÓN ---
  final List<Carrera> _carrerasCargadas = [];
  DocumentSnapshot? _ultimoDocumento;
  bool _cargandoMas = false;
  bool _hayMasCarreras = true;

  // --- FILTROS ---
  String _filtroCompeticion = "";
  String _filtroGeografia = "";
  String _filtroDistancia = "";
  
  // --- BUSCADOR ---
  String _filtroBusqueda = "";

  @override
  void initState() {
    super.initState();
    _cargarDatosAdmin();
    _cargarPrimerasCarreras();
  }

  void _cargarDatosAdmin() {
    _datosAdminFuture = Future.wait([
      FirebaseFirestore.instance.collection('usuarios').doc(FirebaseAuth.instance.currentUser?.uid).get(),
      _carreraService.obtenerCarrerasPendientes(),
    ]).then((values) {
      return {
        'usuarioDoc': values[0] as DocumentSnapshot,
        'pendientes': values[1] as List<Carrera>,
      };
    });
  }

  Future<void> _cargarPrimerasCarreras() async {
    setState(() {
      _carrerasCargadas.clear();
      _ultimoDocumento = null;
      _hayMasCarreras = true;
    });
    await _cargarMasCarreras();
  }

  Future<void> _cargarMasCarreras() async {
    if (_cargandoMas || !_hayMasCarreras) return;

    setState(() => _cargandoMas = true);

    final resultado = await _carreraService.obtenerCarrerasPaginadas(
      limite: 10,
      ultimoDocumento: _ultimoDocumento,
    );

    final nuevasCarreras = resultado['carreras'] as List<Carrera>;
    final nuevoUltimoDoc = resultado['ultimoDocumento'] as DocumentSnapshot?;

    setState(() {
      if (nuevasCarreras.isNotEmpty) {
        _carrerasCargadas.addAll(nuevasCarreras);
        _ultimoDocumento = nuevoUltimoDoc;
      } else {
        _hayMasCarreras = false;
      }
      _cargandoMas = false;
    });
  }

  Future<void> _aprobarCarrera(Carrera carrera) async {
    await _carreraService.validarCarrera(carrera.id);
    _cargarDatosAdmin(); 
    _cargarPrimerasCarreras(); 
  }

  Future<void> _rechazarCarrera(Carrera carrera) async {
    await FirebaseFirestore.instance.collection('carreras').doc(carrera.id).delete();
    _cargarDatosAdmin();
    _cargarPrimerasCarreras();
  }

  // --- WIDGET PARA LOS DESPLEGABLES ---
  Widget _desplegableFiltro(String label, String valorActual, List<String> opciones, ValueChanged<String?> onChanged) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorLabel = isDark ? Colors.pinkAccent : Colores.principal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonFormField<String>(
        value: valorActual,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: colorLabel, fontSize: 12, fontWeight: FontWeight.bold),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        icon: Icon(Icons.arrow_drop_down, color: colorLabel),
        dropdownColor: Theme.of(context).colorScheme.surface,
        items: opciones.map((opcion) {
          return DropdownMenuItem<String>(
            value: opcion,
            child: Text(opcion, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13), overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    // Rellenamos los filtros si están vacíos
    if (_filtroCompeticion.isEmpty) {
      _filtroCompeticion = context.l10n.filtroTodas;
      _filtroGeografia = context.l10n.filtroTodas;
      _filtroDistancia = context.l10n.filtroTodas;
    }

    return EsqueletoApp(
      currentIndex: 1,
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
              // --- CABECERA CON MENÚ ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                    Text(
                      context.l10n.carreras,
                      style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // --- BARRA DE BÚSQUEDA ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: TextField(
                  style: TextStyle(color: colorTexto),
                  decoration: InputDecoration(
                    hintText: context.l10n.buscarCarrera,
                    hintStyle: TextStyle(color: colorTexto.withOpacity(0.6)),
                    prefixIcon: Icon(Icons.search, color: colorTexto),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: colorTexto.withOpacity(0.5)),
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
              
              Expanded(
                child: FutureBuilder<Map<String, dynamic>>(
                  future: _datosAdminFuture,
                  builder: (context, adminSnapshot) {
                    if (adminSnapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator(color: colorTexto));
                    }

                    final usuarioDoc = adminSnapshot.data?['usuarioDoc'] as DocumentSnapshot?;
                    final pendientes = adminSnapshot.data?['pendientes'] as List<Carrera>? ?? [];
                    
                    bool esAdmin = false;
                    if (usuarioDoc != null && usuarioDoc.exists) {
                      final user = Usuario.fromFirestore(usuarioDoc);
                      esAdmin = user.rol == RolUsuario.administrador || user.rol == RolUsuario.superAdministrador;
                    }

                    // --- APLICAR FILTROS (DESPLEGABLES + BUSCADOR) ---
                    final carrerasFiltradas = _carrerasCargadas.where((carrera) {
                      final nombre = carrera.nombre.toLowerCase();
                      final localidad = carrera.localidad.toLowerCase();
                      final provincia = carrera.provincia.toLowerCase();
                      final coincideTexto = nombre.contains(_filtroBusqueda) || 
                                            localidad.contains(_filtroBusqueda) || 
                                            provincia.contains(_filtroBusqueda);

                      if (!coincideTexto) return false;

                      bool cumpleCompeticion = true;
                      if (_filtroCompeticion == context.l10n.filtroItra) cumpleCompeticion = carrera.itra;
                      if (_filtroCompeticion == context.l10n.filtroUtmb) cumpleCompeticion = carrera.utmb;
                      if (_filtroCompeticion == context.l10n.filtroGallegaTrail) cumpleCompeticion = carrera.campeonatoGalicia;
                      if (_filtroCompeticion == context.l10n.filtroGallegaMontana) cumpleCompeticion = carrera.campeonatoGaliciaMontana;
                      if (_filtroCompeticion == context.l10n.filtroEspanaTrail) cumpleCompeticion = carrera.campeonatoEspana;
                      if (_filtroCompeticion == context.l10n.filtroEspanaMontana) cumpleCompeticion = carrera.campeonatoEspanaMontana;

                      bool cumpleGeografia = true;
                      if (_filtroGeografia == context.l10n.filtroPontevedra) cumpleGeografia = carrera.provincia == 'Pontevedra';
                      if (_filtroGeografia == context.l10n.filtroACoruna) cumpleGeografia = carrera.provincia == 'A Coruña';
                      if (_filtroGeografia == context.l10n.filtroOurense) cumpleGeografia = carrera.provincia == 'Ourense';
                      if (_filtroGeografia == context.l10n.filtroLugo) cumpleGeografia = carrera.provincia == 'Lugo';
                      if (_filtroGeografia == context.l10n.filtroRestoEspana) {
                        cumpleGeografia = carrera.pais == 'España' && 
                                          carrera.provincia != 'Pontevedra' && 
                                          carrera.provincia != 'A Coruña' && 
                                          carrera.provincia != 'Ourense' && 
                                          carrera.provincia != 'Lugo';
                      }
                      if (_filtroGeografia == context.l10n.filtroPortugal) cumpleGeografia = carrera.pais == 'Portugal';
                      if (_filtroGeografia == context.l10n.filtroExtranjero) cumpleGeografia = carrera.pais != 'España' && carrera.pais != 'Portugal';

                      bool cumpleDistancia = true;
                      if (_filtroDistancia != context.l10n.filtroTodas && carrera.modalidades.isNotEmpty) {
                        cumpleDistancia = carrera.modalidades.any((mod) {
                          if (_filtroDistancia == context.l10n.filtroKilometroVertical) return mod.kilometros <= 6;
                          if (_filtroDistancia == context.l10n.filtroTrailCorto) return mod.kilometros >= 8 && mod.kilometros <= 20;
                          if (_filtroDistancia == context.l10n.filtroTrailMedio) return mod.kilometros >= 21 && mod.kilometros <= 30;
                          if (_filtroDistancia == context.l10n.filtroMaratonMontana) return mod.kilometros >= 36 && mod.kilometros <= 45;
                          if (_filtroDistancia == context.l10n.filtroTrailLargo) return mod.kilometros >= 45 && mod.kilometros <= 70;
                          if (_filtroDistancia == context.l10n.filtroUltraMedium) return mod.kilometros >= 42 && mod.kilometros <= 69;
                          if (_filtroDistancia == context.l10n.filtroUltraLong) return mod.kilometros >= 70 && mod.kilometros <= 99;
                          if (_filtroDistancia == context.l10n.filtroUltraXL) return mod.kilometros >= 100;
                          return true;
                        });
                      } else if (_filtroDistancia != context.l10n.filtroTodas && carrera.modalidades.isEmpty) {
                        cumpleDistancia = false;
                      }

                      return cumpleCompeticion && cumpleGeografia && cumpleDistancia;
                    }).toList();

                    return Stack(
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            if (esAdmin && pendientes.isNotEmpty) ...[
                              Text(context.l10n.pendientesAprobacion, style: TextStyle(color: colorTexto, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              ...pendientes.map((carrera) => TarjetaCarreraPendiente(
                                carrera: carrera,
                                onAprobar: () => _aprobarCarrera(carrera),
                                onRechazar: () => _rechazarCarrera(carrera),
                              )),
                              const SizedBox(height: 20),
                              Divider(color: colorTexto.withOpacity(0.3)),
                              const SizedBox(height: 10),
                            ],

                            Text(context.l10n.calendarioOficial, style: TextStyle(color: colorTexto, fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            
                            const LeyendaColores(),
                            const SizedBox(height: 15),

                            // --- FILTROS DESPLEGABLES ---
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _desplegableFiltro(
                                        context.l10n.filtroCompeticion, 
                                        _filtroCompeticion, 
                                        [context.l10n.filtroTodas, context.l10n.filtroItra, context.l10n.filtroUtmb, context.l10n.filtroGallegaTrail, context.l10n.filtroGallegaMontana, context.l10n.filtroEspanaTrail, context.l10n.filtroEspanaMontana], 
                                        (valor) => setState(() => _filtroCompeticion = valor!)
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _desplegableFiltro(
                                        context.l10n.filtroGeografia, 
                                        _filtroGeografia, 
                                        [context.l10n.filtroTodas, context.l10n.filtroPontevedra, context.l10n.filtroACoruna, context.l10n.filtroOurense, context.l10n.filtroLugo, context.l10n.filtroRestoEspana, context.l10n.filtroPortugal, context.l10n.filtroExtranjero], 
                                        (valor) => setState(() => _filtroGeografia = valor!)
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                _desplegableFiltro(
                                  context.l10n.filtroDistancia, 
                                  _filtroDistancia, 
                                  [context.l10n.filtroTodas, context.l10n.filtroKilometroVertical, context.l10n.filtroTrailCorto, context.l10n.filtroTrailMedio, context.l10n.filtroMaratonMontana, context.l10n.filtroTrailLargo, context.l10n.filtroUltraMedium, context.l10n.filtroUltraLong, context.l10n.filtroUltraXL], 
                                  (valor) => setState(() => _filtroDistancia = valor!)
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // --- LISTA FILTRADA ---
                            if (carrerasFiltradas.isEmpty && !_cargandoMas)
                              Center(child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  context.l10n.noCarrerasFiltros,
                                  style: TextStyle(color: colorTexto),
                                ),
                              )),
                            
                            ...carrerasFiltradas.map((carrera) => TarjetaCarreraVisual(
                              carrera: carrera,
                              inscripcionService: _inscripcionService,
                            )),

                            // --- BOTÓN CARGAR MÁS / FIN DE LISTA ---
                            if (_cargandoMas)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: CircularProgressIndicator(color: colorTexto),
                                ),
                              )
                            else if (_hayMasCarreras && carrerasFiltradas.isNotEmpty)
                              Center(
                                child: TextButton(
                                  onPressed: _cargarMasCarreras,
                                  child: Text(
                                    context.l10n.cargarMasCarreras,
                                    style: TextStyle(color: colorTexto, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              )
                            else if (!_hayMasCarreras && carrerasFiltradas.isNotEmpty)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    context.l10n.noHayMasCarreras,
                                    style: TextStyle(color: colorTexto.withOpacity(0.7), fontSize: 14),
                                  ),
                                ),
                              ),
                            
                            const SizedBox(height: 80),
                          ],
                        ),
                        
                        // --- BOTÓN FLOTANTE (SOLO ADMINS) ---
                        Positioned(
                          bottom: 20,
                          right: 20,
                          child: FutureBuilder<DocumentSnapshot>(
                            future: FirebaseFirestore.instance
                                .collection('usuarios')
                                .doc(FirebaseAuth.instance.currentUser?.uid)
                                .get(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) return const SizedBox.shrink();
                              final usuario = Usuario.fromFirestore(snapshot.data!);
                              
                              if (usuario.rol == RolUsuario.administrador || usuario.rol == RolUsuario.superAdministrador) {
                                return FloatingActionButton.extended(
                                  backgroundColor: isDark ? Colors.white : Colores.fondo,
                                  foregroundColor: isDark ? Colors.black : Colores.principal,
                                  onPressed: () async {
                                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaNuevaCarrera()));
                                    _cargarDatosAdmin();
                                    _cargarPrimerasCarreras();
                                  },
                                  icon: Icon(Icons.add, color: isDark ? Colors.black : Colores.principal),
                                  label: Text(context.l10n.anadirCarrera, style: TextStyle(color: isDark ? Colors.black : Colores.principal, fontWeight: FontWeight.bold)),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ],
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

// ==========================================
// WIDGET AUXILIAR PARA LA TARJETA VISUAL
// ==========================================
class TarjetaCarreraVisual extends StatelessWidget {
  final Carrera carrera;
  final InscripcionService inscripcionService;

  const TarjetaCarreraVisual({
    super.key,
    required this.carrera,
    required this.inscripcionService,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: inscripcionService.obtenerNombresInscritos(carrera.id),
      builder: (context, companerosSnapshot) {
        final companeros = companerosSnapshot.data ?? [];

        return Card(
          color: Theme.of(context).colorScheme.surface,
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PantallaDetalleCarrera(carrera: carrera)),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                    border: Border(
                      top: BorderSide(
                        color: ColorProvincia.obtenerColor(carrera.provincia, carrera.pais),
                        width: 8,
                      ),
                    ),
                  ),
                  child: carrera.bannerUrl != null && carrera.bannerUrl!.isNotEmpty
                      ? Image.network(carrera.bannerUrl!, fit: BoxFit.cover)
                      : Center(child: Icon(Icons.terrain, size: 50, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        carrera.nombre,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "${carrera.fecha.day}/${carrera.fecha.month}/${carrera.fecha.year} · ${carrera.localidad}",
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 14),
                      ),
                      
                      CircuitosCarrera(carrera: carrera),
                      
                      const SizedBox(height: 15),
                      
                      Text(context.l10n.apuntados, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 5),
                      if (companeros.isEmpty)
                        Text(context.l10n.nadieApuntado, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                      ...companeros.map((c) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(
                              c['estado'] == EstadoInscripcion.inscrito ? Icons.check_circle : Icons.star,
                              color: c['estado'] == EstadoInscripcion.inscrito ? Colors.green : Colors.amber,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              c['nombre'],
                              style: TextStyle(
                                color: c['estado'] == EstadoInscripcion.inscrito ? Colors.green[800] : Colors.amber[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}