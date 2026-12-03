import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/usuario.dart';
import '../enums/categoria_trail.dart';
import '../config/colores.dart';
import '../widgets/comunes/esqueleto_app.dart';
import 'pantalla_ficha_deportista.dart';
import '../utils/extensions.dart';
import '../utils/traducciones_enums.dart';

class PantallaDeportistas extends StatefulWidget {
  const PantallaDeportistas({super.key});

  @override
  State<PantallaDeportistas> createState() => _PantallaDeportistasState();
}

class _PantallaDeportistasState extends State<PantallaDeportistas> {
  String _filtroBusqueda = "";
  final Set<String> _deportesSeleccionados = {};
  CategoriaTrail? _categoriaFavoritaSeleccionada;
  bool _soloComparteCoche = false;
  bool _soloComparteAlojamiento = false;
  String _ordenacion = "participaciones_desc";

  final List<String> _todosLosDeportes = ['Trail Running', 'Triatlón', 'Natación', 'Ciclismo', 'BTT', 'Atletismo'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;
    final colorTextoDropdown = isDark ? Colors.white : Colors.black;

    return EsqueletoApp(
      currentIndex: 2,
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
              // --- CABECERA ---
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
                    Text(context.l10n.deportistasClub, style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              // --- BARRA DE BÚSQUEDA ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: TextField(
                  style: TextStyle(color: colorTexto),
                  decoration: InputDecoration(
                    hintText: context.l10n.buscarDeportista,
                    hintStyle: TextStyle(color: colorTexto.withOpacity(0.6)),
                    prefixIcon: Icon(Icons.search, color: colorTexto),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colorTexto.withOpacity(0.5))),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colorTexto, width: 2)),
                  ),
                  onChanged: (valor) {
                    setState(() {
                      _filtroBusqueda = valor.toLowerCase();
                    });
                  },
                ),
              ),

              // --- FILTROS POR DEPORTE (BOTONES OUTLINED) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _todosLosDeportes.map((deporte) {
                    final seleccionado = _deportesSeleccionados.contains(deporte);
                    return OutlinedButton(
                      onPressed: () {
                        setState(() {
                          if (seleccionado) {
                            _deportesSeleccionados.remove(deporte);
                          } else {
                            _deportesSeleccionados.add(deporte);
                          }
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: seleccionado ? Colores.principal : Colors.transparent,
                        foregroundColor: seleccionado ? Colors.white : colorTexto,
                        side: BorderSide(color: seleccionado ? Colores.principal : colorTexto),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      child: Text(deporte, style: const TextStyle(fontSize: 12)),
                    );
                  }).toList(),
                ),
              ),

              // --- FILTRO POR CATEGORÍA FAVORITA ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: Row(
                  children: [
                    Text(context.l10n.categoriaFavoritaLabelFiltro, style: TextStyle(color: colorTexto, fontSize: 14)),
                    const SizedBox(width: 10),
                    DropdownButton<CategoriaTrail?>(
                      value: _categoriaFavoritaSeleccionada,
                      dropdownColor: isDark ? Colors.grey[900] : Colors.white,
                      style: TextStyle(color: colorTextoDropdown, fontSize: 14),
                      underline: Container(height: 1, color: colorTexto.withOpacity(0.5)),
                      items: [
                        DropdownMenuItem<CategoriaTrail?>(value: null, child: Text(context.l10n.todas)),
                        ...CategoriaTrail.values.map((cat) => DropdownMenuItem<CategoriaTrail?>(
                          value: cat,
                          child: Text(cat.nombreTraducido(context)),
                        )),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          _categoriaFavoritaSeleccionada = valor;
                        });
                      },
                    ),
                  ],
                ),
              ),

              // --- FILTROS DE LOGÍSTICA ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: SwitchListTile(
                        title: Text(context.l10n.comparteCocheFiltro, style: TextStyle(color: colorTexto, fontSize: 12)),
                        value: _soloComparteCoche,
                        onChanged: (val) => setState(() => _soloComparteCoche = val),
                        activeColor: Colores.principal,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    Expanded(
                      child: SwitchListTile(
                        title: Text(context.l10n.comparteAlojamientoFiltro, style: TextStyle(color: colorTexto, fontSize: 12)),
                        value: _soloComparteAlojamiento,
                        onChanged: (val) => setState(() => _soloComparteAlojamiento = val),
                        activeColor: Colores.principal,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ),

              // --- ORDENACIÓN ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: Row(
                  children: [
                    Text(context.l10n.ordenarPor, style: TextStyle(color: colorTexto, fontSize: 14)),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: _ordenacion,
                      dropdownColor: isDark ? Colors.grey[900] : Colors.white,
                      style: TextStyle(color: colorTextoDropdown, fontSize: 14),
                      underline: Container(height: 1, color: colorTexto.withOpacity(0.5)),
                      items: [
                        DropdownMenuItem(value: "participaciones_desc", child: Text(context.l10n.masParticipaciones)),
                        DropdownMenuItem(value: "participaciones_asc", child: Text(context.l10n.menosParticipaciones)),
                        DropdownMenuItem(value: "nombre_asc", child: Text(context.l10n.nombreAsc)),
                        DropdownMenuItem(value: "nombre_desc", child: Text(context.l10n.nombreDesc)),
                        DropdownMenuItem(value: "edad_asc", child: Text(context.l10n.edadAsc)),
                        DropdownMenuItem(value: "edad_desc", child: Text(context.l10n.edadDesc)),
                        DropdownMenuItem(value: "categoria_asc", child: Text(context.l10n.categoriaAsc)),
                        DropdownMenuItem(value: "categoria_desc", child: Text(context.l10n.categoriaDesc)),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          _ordenacion = valor!;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // --- LISTA DE DEPORTISTAS ---
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator(color: colorTexto));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(child: Text(context.l10n.noHayDeportistas, style: TextStyle(color: colorTexto)));
                    }

                    var listaUsuarios = snapshot.data!.docs.map((doc) => Usuario.fromFirestore(doc)).toList();

                    // 1. Filtro por texto
                    if (_filtroBusqueda.isNotEmpty) {
                      listaUsuarios = listaUsuarios.where((u) {
                        final nombreCompleto = "${u.nombre} ${u.apellidos}".toLowerCase();
                        return nombreCompleto.contains(_filtroBusqueda);
                      }).toList();
                    }

                    // 2. Filtro por deporte
                    if (_deportesSeleccionados.isNotEmpty) {
                      listaUsuarios = listaUsuarios.where((u) {
                        return u.deportes.any((deporte) => _deportesSeleccionados.contains(deporte));
                      }).toList();
                    }

                    // 3. Filtro por categoría favorita
                    if (_categoriaFavoritaSeleccionada != null) {
                      listaUsuarios = listaUsuarios.where((u) {
                        return u.categoriaFavorita == _categoriaFavoritaSeleccionada;
                      }).toList();
                    }

                    // 4. Filtro por logística
                    if (_soloComparteCoche) {
                      listaUsuarios = listaUsuarios.where((u) => u.comparteCoche).toList();
                    }
                    if (_soloComparteAlojamiento) {
                      listaUsuarios = listaUsuarios.where((u) => u.comparteAlojamiento).toList();
                    }

                    // 5. Ordenación
                    switch (_ordenacion) {
                      case "participaciones_desc":
                        listaUsuarios.sort((a, b) => b.totalParticipaciones.compareTo(a.totalParticipaciones));
                        break;
                      case "participaciones_asc":
                        listaUsuarios.sort((a, b) => a.totalParticipaciones.compareTo(b.totalParticipaciones));
                        break;
                      case "nombre_asc":
                        listaUsuarios.sort((a, b) => "${a.nombre} ${a.apellidos}".compareTo("${b.nombre} ${b.apellidos}"));
                        break;
                      case "nombre_desc":
                        listaUsuarios.sort((a, b) => "${b.nombre} ${b.apellidos}".compareTo("${a.nombre} ${a.apellidos}"));
                        break;
                      case "edad_asc":
                        listaUsuarios.sort((a, b) => b.fechaNacimiento.compareTo(a.fechaNacimiento));
                        break;
                      case "edad_desc":
                        listaUsuarios.sort((a, b) => a.fechaNacimiento.compareTo(b.fechaNacimiento));
                        break;
                      case "categoria_asc":
                        listaUsuarios.sort((a, b) => a.categoriaFavorita.name.compareTo(b.categoriaFavorita.name));
                        break;
                      case "categoria_desc":
                        listaUsuarios.sort((a, b) => b.categoriaFavorita.name.compareTo(a.categoriaFavorita.name));
                        break;
                    }

                    if (listaUsuarios.isEmpty) {
                      return Center(child: Text(context.l10n.noResultados, style: TextStyle(color: colorTexto)));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: listaUsuarios.length,
                      itemBuilder: (context, index) {
                        final user = listaUsuarios[index];
                        return Card(
                          color: Theme.of(context).colorScheme.surface,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(10),
                            leading: CircleAvatar(
                              radius: 25,
                              backgroundColor: Colores.principal,
                              backgroundImage: user.foto != null && user.foto!.isNotEmpty ? NetworkImage(user.foto!) : null,
                              child: user.foto == null || user.foto!.isEmpty ? const Icon(Icons.person, color: Colors.white) : null,
                            ),
                            title: Text("${user.nombre} ${user.apellidos}", style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                            subtitle: Text(
                              user.categoriaFavorita.nombreTraducido(context).toUpperCase(),
                              style: TextStyle(color: Colores.principal, fontSize: 12),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${user.totalParticipaciones}",
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colores.principal, fontSize: 16),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.directions_run, color: Colores.principal, size: 18),
                                const SizedBox(width: 8),
                                Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => PantallaFichaDeportista(deportista: user)));
                            },
                          ),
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