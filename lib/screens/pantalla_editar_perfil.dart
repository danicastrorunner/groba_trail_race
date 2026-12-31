import 'dart:io';
import 'package:flutter/foundation.dart';                 // ✅ NUEVO: kIsWeb y Uint8List
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';

import '../models/deportista.dart';
import '../services/deportista_service.dart';
import '../enums/categoria_trail.dart';
import '../config/colores.dart';
import '../services/storage_service.dart';
import '../utils/extensions.dart';
import '../utils/traducciones_enums.dart';

CategoriaTrail? _resolverCategoriaTrail(dynamic valor) {
  if (valor == null) return null;
  if (valor is CategoriaTrail) return valor;

  var texto = valor.toString().trim();
  if (texto.isEmpty) return null;
  if (texto.contains('.')) {
    texto = texto.split('.').last;
  }

  for (final categoria in CategoriaTrail.values) {
    if (categoria.name == texto) {
      return categoria;
    }
  }
  return null;
}

class PantallaEditarPerfil extends StatefulWidget {
  final Deportista deportista;

  const PantallaEditarPerfil({super.key, required this.deportista});

  @override
  State<PantallaEditarPerfil> createState() => _PantallaEditarPerfilState();
}

class _PantallaEditarPerfilState extends State<PantallaEditarPerfil> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final StorageService _storageService = StorageService();
  final DeportistaService _deportistaService = DeportistaService();

  late TextEditingController _nombreController;
  late TextEditingController _apellidosController;
  late TextEditingController _localidadController;

  late TextEditingController _stravaController;
  late TextEditingController _instagramController;
  late TextEditingController _utmbController;

  DateTime? _fechaNacimiento;
  CategoriaTrail? _categoriaSeleccionada;

  List<String> _deportesSeleccionados = [];
  final List<String> _todosLosDeportes = [
    'Trail Running',
    'Triatlón',
    'Natación',
    'Ciclismo',
    'BTT',
    'Atletismo',
  ];

  bool _comparteCoche = false;
  bool _comparteAlojamiento = false;

  bool _isLoading = false;

  // ✅ En móvil usamos File; en web usamos Uint8List
  File? _imagenSeleccionada;
  Uint8List? _imagenBytes;
  String? _urlFotoActual;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.deportista.nombre);
    _apellidosController =
        TextEditingController(text: widget.deportista.apellidos);
    _localidadController =
        TextEditingController(text: widget.deportista.localidad);

    _stravaController =
        TextEditingController(text: widget.deportista.stravaUrl ?? '');
    _instagramController =
        TextEditingController(text: widget.deportista.instagramUrl ?? '');
    _utmbController =
        TextEditingController(text: widget.deportista.utmbUrl ?? '');

    _categoriaSeleccionada =
        _resolverCategoriaTrail(widget.deportista.categoriaFavorita);
    _fechaNacimiento = widget.deportista.fechaNacimiento;
    _urlFotoActual = widget.deportista.foto;

    _deportesSeleccionados =
        widget.deportista.deportes.map((d) => d.toString()).toList();
    _comparteCoche = widget.deportista.comparteCoche;
    _comparteAlojamiento = widget.deportista.comparteAlojamiento;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidosController.dispose();
    _localidadController.dispose();
    _stravaController.dispose();
    _instagramController.dispose();
    _utmbController.dispose();
    super.dispose();
  }

  String _traducirDeporte(String deporte) {
    switch (deporte) {
      case 'Trail Running':
        return context.l10n.deporteTrailRunning;
      case 'Triatlón':
        return context.l10n.deporteTriatlon;
      case 'Natación':
        return context.l10n.deporteNatacion;
      case 'Ciclismo':
        return context.l10n.deporteCiclismo;
      case 'BTT':
        return context.l10n.deporteBtt;
      case 'Atletismo':
        return context.l10n.deporteAtletismo;
      default:
        return deporte;
    }
  }

  Future<void> _seleccionarFechaNacimiento() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaNacimiento ?? DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      helpText: context.l10n.fechaNacimientoDeportista,
      cancelText: context.l10n.cancelar,
      confirmText: context.l10n.aceptar,
    );

    if (picked != null) {
      setState(() {
        _fechaNacimiento = picked;
      });
    }
  }

  // ✅ MODIFICADO: lee los bytes siempre (web y móvil) y File solo en móvil
  Future<void> _seleccionarImagen() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (!mounted) return;
    setState(() {
      _imagenBytes = bytes;
      if (!kIsWeb) {
        _imagenSeleccionada = File(image.path);
      }
    });
  }

  Future<void> _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    if (_categoriaSeleccionada == null || _fechaNacimiento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.debesRellenarTodos)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? nuevaUrlFoto = _urlFotoActual;

      // ✅ Subida compatible con web (bytes) y móvil (file)
      if (kIsWeb && _imagenBytes != null) {
        final urlSubida = await _storageService.subirFotoPerfilBytes(
          widget.deportista.id,
          _imagenBytes!,
        );
        if (urlSubida != null) {
          nuevaUrlFoto = urlSubida.toString();
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(context.l10n.errorSubirImagen),
                  backgroundColor: Colors.red),
            );
            setState(() => _isLoading = false);
          }
          return;
        }
      } else if (!kIsWeb && _imagenSeleccionada != null) {
        final urlSubida = await _storageService.subirFotoPerfil(
          widget.deportista.id,
          _imagenSeleccionada!,
        );
        if (urlSubida != null) {
          nuevaUrlFoto = urlSubida.toString();
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(context.l10n.errorSubirImagen),
                  backgroundColor: Colors.red),
            );
            setState(() => _isLoading = false);
          }
          return;
        }
      }

      await _deportistaService.actualizarPerfil(
        deportistaId: widget.deportista.id,
        nombre: _nombreController.text,
        apellidos: _apellidosController.text,
        localidad: _localidadController.text,
        fechaNacimiento: _fechaNacimiento!,
        categoriaFavorita: _categoriaSeleccionada!.name,
        foto: nuevaUrlFoto,
        deportes: List<String>.from(_deportesSeleccionados),
        stravaUrl: _stravaController.text,
        instagramUrl: _instagramController.text,
        utmbUrl: _utmbController.text,
        comparteCoche: _comparteCoche,
        comparteAlojamiento: _comparteAlojamiento,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.l10n.perfilActualizado),
            backgroundColor: Colors.green),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("${context.l10n.errorGuardar}$e"),
            backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _estiloCampo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return InputDecoration(
      labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: colorTexto.withValues(alpha: 0.5)),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: colorTexto, width: 2),
      ),
      border: UnderlineInputBorder(
        borderSide: BorderSide(color: colorTexto),
      ),
      errorStyle: const TextStyle(
          color: Color(0xFFB71C1C), fontSize: 13, fontWeight: FontWeight.bold),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    // ✅ Preview compatible con web (memory) y móvil (file)
    ImageProvider? imagenMostrar;
    if (kIsWeb && _imagenBytes != null) {
      imagenMostrar = MemoryImage(_imagenBytes!);
    } else if (!kIsWeb && _imagenSeleccionada != null) {
      imagenMostrar = FileImage(_imagenSeleccionada!);
    } else if (_urlFotoActual != null && _urlFotoActual!.isNotEmpty) {
      imagenMostrar = CachedNetworkImageProvider(_urlFotoActual!);
    }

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
                      context.l10n.editarPerfil,
                      style: TextStyle(
                          color: colorTexto,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: GestureDetector(
                            onTap: _seleccionarImagen,
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                CircleAvatar(
                                  radius: 60,
                                  backgroundColor: colorTexto,
                                  backgroundImage: imagenMostrar,
                                  child: imagenMostrar == null
                                      ? Icon(Icons.person,
                                          color: Colores.principal, size: 80)
                                      : null,
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colores.principal,
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: colorTexto, width: 2),
                                  ),
                                  child: Icon(Icons.camera_alt,
                                      color: colorTexto, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(context.l10n.nombreDeportista,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _nombreController,
                          style: TextStyle(color: colorTexto),
                          decoration:
                              _estiloCampo(context).copyWith(labelText: null),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? context.l10n.campoObligatorio
                                  : null,
                        ),
                        const SizedBox(height: 20),
                        Text(context.l10n.apellidosDeportista,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _apellidosController,
                          style: TextStyle(color: colorTexto),
                          decoration:
                              _estiloCampo(context).copyWith(labelText: null),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? context.l10n.campoObligatorio
                                  : null,
                        ),
                        const SizedBox(height: 20),
                        Text(context.l10n.localidadDeportista,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _localidadController,
                          style: TextStyle(color: colorTexto),
                          decoration:
                              _estiloCampo(context).copyWith(labelText: null),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? context.l10n.campoObligatorio
                                  : null,
                        ),
                        const SizedBox(height: 20),
                        Text(context.l10n.fechaNacimientoDeportista,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _seleccionarFechaNacimiento,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 15, horizontal: 10),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: colorTexto.withValues(alpha: 0.5)),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _fechaNacimiento == null
                                      ? context.l10n.seleccionarFechaDeportista
                                      : DateFormat('dd/MM/yyyy')
                                          .format(_fechaNacimiento!),
                                  style: TextStyle(
                                      color: _fechaNacimiento == null
                                          ? colorTexto.withValues(alpha: 0.7)
                                          : colorTexto),
                                ),
                                Icon(Icons.calendar_today,
                                    size: 20, color: colorTexto),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(context.l10n.categoriaFavorita,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: DropdownButtonFormField<CategoriaTrail>(
                            value: _categoriaSeleccionada,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 15),
                            ),
                            icon: Icon(Icons.arrow_drop_down,
                                color: Colores.principal),
                            dropdownColor:
                                Theme.of(context).colorScheme.surface,
                            items: CategoriaTrail.values.map((categoria) {
                              return DropdownMenuItem(
                                value: categoria,
                                child: Text(
                                  categoria.nombreTraducido(context),
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (valor) {
                              setState(() => _categoriaSeleccionada = valor);
                            },
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(context.l10n.deportesQuePracticas,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _todosLosDeportes.map((deporte) {
                            final seleccionado =
                                _deportesSeleccionados.contains(deporte);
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
                                backgroundColor: seleccionado
                                    ? Colores.principal
                                    : Colors.transparent,
                                foregroundColor:
                                    seleccionado ? Colors.white : colorTexto,
                                side: BorderSide(
                                    color: seleccionado
                                        ? Colores.principal
                                        : colorTexto),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                              ),
                              child: Text(
                                _traducirDeporte(deporte),
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 30),
                        Text(context.l10n.stravaUrlLabel,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _stravaController,
                          style: TextStyle(color: colorTexto),
                          decoration: _estiloCampo(context).copyWith(
                              labelText: context.l10n.stravaPlaceholder),
                        ),
                        const SizedBox(height: 20),
                        Text(context.l10n.instagramUrlLabel,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _instagramController,
                          style: TextStyle(color: colorTexto),
                          decoration: _estiloCampo(context).copyWith(
                              labelText: context.l10n.instagramPlaceholder),
                        ),
                        const SizedBox(height: 20),
                        Text(context.l10n.utmbUrlLabel,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _utmbController,
                          style: TextStyle(color: colorTexto),
                          decoration: _estiloCampo(context).copyWith(
                              labelText: context.l10n.utmbPlaceholder),
                        ),
                        const SizedBox(height: 30),
                        Text(context.l10n.logisticaCarreras,
                            style: TextStyle(
                                color: colorTexto, fontWeight: FontWeight.bold)),
                        SwitchListTile(
                          title: Text(context.l10n.comparteCocheLabel,
                              style: TextStyle(color: colorTexto)),
                          value: _comparteCoche,
                          onChanged: (val) =>
                              setState(() => _comparteCoche = val),
                          activeColor:
                              isDark ? Colors.white : Colores.principal,
                          activeTrackColor: isDark ? Colors.white24 : null,
                        ),
                        SwitchListTile(
                          title: Text(context.l10n.comparteAlojamientoLabel,
                              style: TextStyle(color: colorTexto)),
                          value: _comparteAlojamiento,
                          onChanged: (val) =>
                              setState(() => _comparteAlojamiento = val),
                          activeColor:
                              isDark ? Colors.white : Colores.principal,
                          activeTrackColor: isDark ? Colors.white24 : null,
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? Colors.white : Colores.fondo,
                              foregroundColor:
                                  isDark ? Colors.black : Colores.principal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _isLoading ? null : _guardarCambios,
                            child: _isLoading
                                ? CircularProgressIndicator(
                                    color: isDark
                                        ? Colors.black
                                        : Colores.principal)
                                : Text(
                                    context.l10n.guardarCambios,
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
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
}
