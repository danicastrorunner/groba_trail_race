import 'dart:io';
import 'package:flutter/foundation.dart';                 // ✅ NUEVO: kIsWeb
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';

import '../config/colores.dart';
import '../utils/extensions.dart';

import '../services/carrera_service.dart';
import '../services/storage_service.dart';

import '../models/carrera.dart';
import '../models/modalidad.dart';

import '../widgets/nueva_carrera/formulario_carrera.dart';
import '../widgets/nueva_carrera/formulario_modalidad.dart';

class PantallaNuevaCarrera extends StatefulWidget {
  final Carrera? carreraEditar;

  const PantallaNuevaCarrera({super.key, this.carreraEditar});

  @override
  State<PantallaNuevaCarrera> createState() => _PantallaNuevaCarreraState();
}

class _PantallaNuevaCarreraState extends State<PantallaNuevaCarrera> {
  DateTime? _fecha;
  final _nombreController = TextEditingController();
  final _localidadController = TextEditingController();
  final _provinciaController = TextEditingController();

  String? _paisSeleccionado;

  final List<String> _paises = [
    'España',
    'Portugal',
    'Francia',
    '---',
    'Afganistán',
    'Albania',
    'Alemania',
    'Andorra',
    'Angola',
    'Antigua y Barbuda',
    'Arabia Saudita',
    'Argelia',
    'Argentina',
    'Armenia',
    'Australia',
    'Austria',
    'Azerbaiyán',
    'Bahamas',
    'Bangladés',
    'Barbados',
    'Baréin',
    'Bélgica',
    'Belice',
    'Benín',
    'Bielorrusia',
    'Birmania (Myanmar)',
    'Bolivia',
    'Bosnia y Herzegovina',
    'Botsuana',
    'Brasil',
    'Brunéi',
    'Bulgaria',
    'Burkina Faso',
    'Burundi',
    'Bután',
    'Cabo Verde',
    'Camboya',
    'Camerún',
    'Canadá',
    'Catar',
    'Chad',
    'Chile',
    'China',
    'Chipre',
    'Colombia',
    'Comoras',
    'Corea del Norte',
    'Corea del Sur',
    'Costa de Marfil',
    'Costa Rica',
    'Croacia',
    'Cuba',
    'Dinamarca',
    'Dominica',
    'Ecuador',
    'Egipto',
    'El Salvador',
    'Emiratos Árabes Unidos',
    'Eritrea',
    'Eslovaquia',
    'Eslovenia',
    'Estados Unidos',
    'Estonia',
    'Etiopía',
    'Filipinas',
    'Finlandia',
    'Fiyi',
    'Gabón',
    'Gambia',
    'Georgia',
    'Ghana',
    'Granada',
    'Grecia',
    'Guatemala',
    'Guinea',
    'Guinea-Bisáu',
    'Guinea Ecuatorial',
    'Guyana',
    'Haití',
    'Honduras',
    'Hungría',
    'India',
    'Indonesia',
    'Irak',
    'Irán',
    'Irlanda',
    'Islandia',
    'Islas Marshall',
    'Islas Salomón',
    'Israel',
    'Italia',
    'Jamaica',
    'Japón',
    'Jordania',
    'Kazajistán',
    'Kenia',
    'Kirguistán',
    'Kiribati',
    'Kuwait',
    'Laos',
    'Lesoto',
    'Letonia',
    'Líbano',
    'Liberia',
    'Libia',
    'Liechtenstein',
    'Lituania',
    'Luxemburgo',
    'Macedonia del Norte',
    'Madagascar',
    'Malasia',
    'Malaui',
    'Maldivas',
    'Malí',
    'Malta',
    'Marruecos',
    'Mauricio',
    'Mauritania',
    'México',
    'Micronesia',
    'Moldavia',
    'Mónaco',
    'Mongolia',
    'Montenegro',
    'Mozambique',
    'Namibia',
    'Nauru',
    'Nepal',
    'Nicaragua',
    'Níger',
    'Nigeria',
    'Noruega',
    'Nueva Zelanda',
    'Omán',
    'Países Bajos',
    'Pakistán',
    'Palaos',
    'Panamá',
    'Papúa Nueva Guinea',
    'Paraguay',
    'Perú',
    'Polonia',
    'Reino Unido',
    'República Centroafricana',
    'República Checa',
    'República del Congo',
    'República Democrática del Congo',
    'República Dominicana',
    'Ruanda',
    'Rumanía',
    'Rusia',
    'Samoa',
    'San Cristóbal y Nieves',
    'San Marino',
    'San Vicente y las Granadinas',
    'Santa Lucía',
    'Santo Tomé y Príncipe',
    'Senegal',
    'Serbia',
    'Seychelles',
    'Sierra Leona',
    'Singapur',
    'Siria',
    'Somalia',
    'Sri Lanka',
    'Suazilandia (Esuatini)',
    'Sudáfrica',
    'Sudán',
    'Sudán del Sur',
    'Suecia',
    'Suiza',
    'Surinam',
    'Tailandia',
    'Tanzania',
    'Tayikistán',
    'Timor Oriental',
    'Togo',
    'Tonga',
    'Trinidad y Tobago',
    'Túnez',
    'Turkmenistán',
    'Turquía',
    'Tuvalu',
    'Ucrania',
    'Uganda',
    'Uruguay',
    'Uzbekistán',
    'Vanuatu',
    'Venezuela',
    'Vietnam',
    'Yemen',
    'Yibuti',
    'Zambia',
    'Zimbabue',
  ];

  final List<String> _provinciasEspana = [
    'Pontevedra',
    'Ourense',
    'A Coruña',
    'Lugo',
    '---',
    'Álava',
    'Albacete',
    'Alicante',
    'Almería',
    'Asturias',
    'Ávila',
    'Badajoz',
    'Barcelona',
    'Burgos',
    'Cáceres',
    'Cádiz',
    'Cantabria',
    'Castellón',
    'Ceuta',
    'Ciudad Real',
    'Córdoba',
    'Cuenca',
    'Girona',
    'Granada',
    'Guadalajara',
    'Guipúzcoa',
    'Huelva',
    'Huesca',
    'Illes Balears',
    'Jaén',
    'La Rioja',
    'Las Palmas',
    'León',
    'Lleida',
    'Madrid',
    'Málaga',
    'Melilla',
    'Murcia',
    'Navarra',
    'Palencia',
    'Salamanca',
    'Santa Cruz de Tenerife',
    'Segovia',
    'Sevilla',
    'Soria',
    'Tarragona',
    'Teruel',
    'Toledo',
    'Valencia',
    'Valladolid',
    'Vizcaya',
    'Zamora',
    'Zaragoza',
  ];

  final _organizadorController = TextEditingController();
  final _webOficialController = TextEditingController();
  final _descripcionController = TextEditingController();

  final CarreraService _carreraService = CarreraService();
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  // ✅ En móvil usamos File; en web usamos Uint8List
  File? _imagenSeleccionada;
  Uint8List? _imagenBytes;
  String? _bannerUrlActual;
  bool _isLoading = false;

  final List<Modalidad> _modalidades = [];
  bool _mostrarFormularioModalidad = false;
  String? _modalidadEditandoId;
  final _nombreModalidadController = TextEditingController();

  int? _kilometrosSeleccionados;
  int? _desnivelSeleccionado;

  final List<int> _listaKilometros = List.generate(500, (index) => index + 1);
  final List<int> _listaDesniveles = List.generate(201, (index) => index * 100);

  bool _itra = false;
  bool _utmb = false;
  bool _campeonatoGalicia = false;
  bool _campeonatoEspana = false;
  bool _campeonatoGaliciaMontana = false;
  bool _campeonatoEspanaMontana = false;

  bool get _esEdicion => widget.carreraEditar != null;

  @override
  void initState() {
    super.initState();
    final c = widget.carreraEditar;
    if (c != null) {
      _nombreController.text = c.nombre;
      _fecha = c.fecha;
      _localidadController.text =
          c.localidad.isNotEmpty ? c.localidad : c.lugar;
      _provinciaController.text = c.provincia;
      if (_paises.contains(c.pais) && c.pais != '---') {
        _paisSeleccionado = c.pais;
      } else if (c.pais.isNotEmpty) {
        _paisSeleccionado = c.pais;
      }
      _organizadorController.text = c.organizador;
      _webOficialController.text = c.webOficial;
      _descripcionController.text = c.descripcion;
      _bannerUrlActual = c.bannerUrl;

      _itra = c.itra;
      _utmb = c.utmb;
      _campeonatoGalicia = c.campeonatoGalicia;
      _campeonatoEspana = c.campeonatoEspana;
      _campeonatoGaliciaMontana = c.campeonatoGaliciaMontana;
      _campeonatoEspanaMontana = c.campeonatoEspanaMontana;

      for (final m in c.modalidades) {
        _modalidades.add(
          Modalidad(
            id: m.id,
            nombre: m.nombre,
            distanciaKm: m.distanciaKm,
            desnivelPositivo: m.desnivelPositivo,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _localidadController.dispose();
    _provinciaController.dispose();
    _organizadorController.dispose();
    _webOficialController.dispose();
    _descripcionController.dispose();
    _nombreModalidadController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final hoy = DateTime.now();
    final fechaInicial = _fecha ?? hoy;
    final primeraFecha =
        fechaInicial.isBefore(hoy) ? fechaInicial : DateTime(2020);

    final DateTime? fechaSeleccionada = await showDatePicker(
      context: context,
      initialDate: fechaInicial,
      firstDate: _esEdicion ? primeraFecha : hoy,
      lastDate: DateTime(2100),
    );

    if (fechaSeleccionada != null) {
      setState(() {
        _fecha = fechaSeleccionada;
      });
    }
  }

  // ✅ MODIFICADO: lee los bytes siempre (web y móvil) y File solo en móvil
  Future<void> _seleccionarImagen() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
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

  // ✅ NUEVO: comprime a partir de bytes (sirve en web y móvil)
  Uint8List _comprimirImagenBytes(Uint8List original) {
    final image = img.decodeImage(original);
    if (image == null) {
      throw Exception(context.l10n.formatoImagenNoValido);
    }

    img.Image imagenRedimensionada = image;
    if (image.width > 1200) {
      imagenRedimensionada = img.copyResize(image, width: 1200);
    }

    final compressedBytes = img.encodeJpg(imagenRedimensionada, quality: 80);
    return Uint8List.fromList(compressedBytes);
  }

  // ✅ Se mantiene para móvil (por si se usa en algún sitio)
  Future<File> _comprimirImagen(File imagenOriginal) async {
    final bytes = await imagenOriginal.readAsBytes();
    final compressedBytes = _comprimirImagenBytes(bytes);

    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/banner_comprimido.jpg');
    await tempFile.writeAsBytes(compressedBytes);

    return tempFile;
  }

  void _guardarModalidad() {
    if (_kilometrosSeleccionados == null || _desnivelSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errorCamposModalidad)),
      );
      return;
    }

    final modalidad = Modalidad(
      id: _modalidadEditandoId ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombreModalidadController.text.trim(),
      distanciaKm: _kilometrosSeleccionados!.toDouble(),
      desnivelPositivo: _desnivelSeleccionado!,
    );

    setState(() {
      if (_modalidadEditandoId == null) {
        _modalidades.add(modalidad);
      } else {
        final indice =
            _modalidades.indexWhere((m) => m.id == _modalidadEditandoId);
        if (indice != -1) {
          _modalidades[indice] = modalidad;
        }
      }

      _modalidadEditandoId = null;
      _mostrarFormularioModalidad = false;
      _nombreModalidadController.clear();
      _kilometrosSeleccionados = null;
      _desnivelSeleccionado = null;
    });
  }

  // ✅ MODIFICADO: preview compatible con web (memory) y móvil (file)
  Widget _construirPreviewBanner(Color colorTexto) {
    if (kIsWeb && _imagenBytes != null) {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: Image.memory(
          _imagenBytes!,
          fit: BoxFit.contain,
        ),
      );
    }
    if (!kIsWeb && _imagenSeleccionada != null) {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: Image.file(
          _imagenSeleccionada!,
          fit: BoxFit.contain,
        ),
      );
    }
    if (_bannerUrlActual != null && _bannerUrlActual!.trim().isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: CachedNetworkImage(
          imageUrl: _bannerUrlActual!.trim(),
          fit: BoxFit.contain,
          placeholder: (_, __) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorWidget: (_, __, ___) => const Center(
            child: Icon(Icons.broken_image, size: 40),
          ),
        ),
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate, color: colorTexto, size: 40),
        const SizedBox(height: 5),
        Text(
          context.l10n.anadirBanner,
          style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold),
        ),
      ],
    );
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
                      _esEdicion
                          ? context.l10n.editarCarrera
                          : context.l10n.nuevaCarrera,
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
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Center(
                          child: GestureDetector(
                            onTap: _seleccionarImagen,
                            child: Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surface
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: colorTexto, width: 2),
                              ),
                              child: _construirPreviewBanner(colorTexto),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        FormularioCarrera(
                          nombreController: _nombreController,
                          localidadController: _localidadController,
                          provinciaController: _provinciaController,
                          organizadorController: _organizadorController,
                          webController: _webOficialController,
                          descripcionController: _descripcionController,
                          fecha: _fecha,
                          onSeleccionarFecha: _seleccionarFecha,
                          paisSeleccionado: _paisSeleccionado,
                          paises: _paises,
                          onPaisChanged: (valor) {
                            setState(() {
                              _paisSeleccionado = valor;
                              if (valor != 'España') {
                                _provinciaController.clear();
                              }
                            });
                          },
                          provincias: _provinciasEspana,
                          onProvinciaChanged: (provincia) {
                            setState(() {
                              _provinciaController.text = provincia ?? '';
                            });
                          },
                          itra: _itra,
                          utmb: _utmb,
                          campeonatoGalicia: _campeonatoGalicia,
                          campeonatoEspana: _campeonatoEspana,
                          campeonatoGaliciaMontana: _campeonatoGaliciaMontana,
                          campeonatoEspanaMontana: _campeonatoEspanaMontana,
                          onItraChanged: (valor) =>
                              setState(() => _itra = valor),
                          onUtmbChanged: (valor) =>
                              setState(() => _utmb = valor),
                          onCampeonatoGaliciaChanged: (valor) =>
                              setState(() => _campeonatoGalicia = valor),
                          onCampeonatoEspanaChanged: (valor) =>
                              setState(() => _campeonatoEspana = valor),
                          onCampeonatoGaliciaMontanaChanged: (valor) =>
                              setState(() => _campeonatoGaliciaMontana = valor),
                          onCampeonatoEspanaMontanaChanged: (valor) =>
                              setState(() => _campeonatoEspanaMontana = valor),
                        ),
                        const SizedBox(height: 30),
                        Divider(color: colorTexto.withValues(alpha: 0.3)),
                        const SizedBox(height: 15),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            context.l10n.modalidades,
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: colorTexto),
                          ),
                        ),
                        if (_modalidades.isNotEmpty)
                          Divider(color: colorTexto.withValues(alpha: 0.3)),
                        for (final modalidad in _modalidades)
                          ListTile(
                            leading:
                                Icon(Icons.directions_run, color: colorTexto),
                            title: Text(
                              modalidad.nombre.isEmpty
                                  ? "${modalidad.kilometros.toInt()} km"
                                  : modalidad.nombre,
                              style: TextStyle(
                                  color: colorTexto,
                                  fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              "${modalidad.kilometros.toInt()} km · ${modalidad.desnivelPositivo} m+",
                              style: TextStyle(
                                  color: colorTexto.withValues(alpha: 0.8)),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _modalidadEditandoId = modalidad.id;
                                      _nombreModalidadController.text =
                                          modalidad.nombre;
                                      _kilometrosSeleccionados =
                                          modalidad.kilometros.toInt();
                                      _desnivelSeleccionado =
                                          modalidad.desnivelPositivo;
                                      _mostrarFormularioModalidad = true;
                                    });
                                  },
                                  icon: Icon(Icons.edit, color: colorTexto),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _modalidades.removeWhere(
                                          (m) => m.id == modalidad.id);
                                    });
                                  },
                                  icon: const Icon(Icons.delete,
                                      color: Colors.redAccent),
                                ),
                              ],
                            ),
                          ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorTexto.withValues(alpha: 0.2),
                            foregroundColor: colorTexto,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: colorTexto),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _mostrarFormularioModalidad =
                                  !_mostrarFormularioModalidad;
                            });
                          },
                          icon: const Icon(Icons.add),
                          label: Text(context.l10n.anadirModalidad),
                        ),
                        const SizedBox(height: 15),
                        if (_mostrarFormularioModalidad)
                          FormularioModalidad(
                            nombreController: _nombreModalidadController,
                            kilometrosSeleccionados: _kilometrosSeleccionados,
                            desnivelSeleccionado: _desnivelSeleccionado,
                            listaKilometros: _listaKilometros,
                            listaDesniveles: _listaDesniveles,
                            onKilometrosChanged: (valor) {
                              setState(() {
                                _kilometrosSeleccionados = valor;
                              });
                            },
                            onDesnivelChanged: (valor) {
                              setState(() {
                                _desnivelSeleccionado = valor;
                              });
                            },
                            onGuardar: _guardarModalidad,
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
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: _isLoading
                                ? null
                                : () async {
                                    final localidad =
                                        _localidadController.text.trim();
                                    final localidadValida = RegExp(
                                            r"^[a-zA-ZáéíóúÁÉÍÓÚüÜñÑçÇ\s'-]+$")
                                        .hasMatch(localidad);

                                    if (_nombreController.text.trim().isEmpty ||
                                        _fecha == null ||
                                        _localidadController.text
                                            .trim()
                                            .isEmpty ||
                                        !localidadValida ||
                                        _provinciaController.text
                                            .trim()
                                            .isEmpty ||
                                        _paisSeleccionado == null ||
                                        _paisSeleccionado == '---' ||
                                        _organizadorController.text
                                            .trim()
                                            .isEmpty ||
                                        _webOficialController.text
                                            .trim()
                                            .isEmpty ||
                                        _descripcionController.text
                                            .trim()
                                            .isEmpty ||
                                        _modalidades.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content: Text(context
                                                .l10n.errorCamposCarrera)),
                                      );
                                      return;
                                    }

                                    if (!_webOficialController.text
                                        .startsWith('http')) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                context.l10n.errorWebFormato)),
                                      );
                                      return;
                                    }

                                    setState(() => _isLoading = true);

                                    bool esAdmin = false;
                                    final user =
                                        FirebaseAuth.instance.currentUser;
                                    if (user != null) {
                                      final doc = await FirebaseFirestore
                                          .instance
                                          .collection('usuarios')
                                          .doc(user.uid)
                                          .get();
                                      if (doc.exists) {
                                        final rol = doc.data()?['rol'];
                                        if (rol == 'administrador' ||
                                            rol == 'superAdministrador') {
                                          esAdmin = true;
                                        }
                                      }
                                    }

                                    final String idCarrera;
                                    if (_esEdicion) {
                                      idCarrera = widget.carreraEditar!.id;
                                    } else {
                                      final idBase = _nombreController.text
                                          .trim()
                                          .toLowerCase()
                                          .replaceAll(' ', '-')
                                          .replaceAll(
                                              RegExp(r'[^a-z0-9\-]'), '');
                                      final anio = _fecha!.year.toString();
                                      idCarrera = "$idBase$anio";
                                    }

                                    String? bannerUrl = _bannerUrlActual;

                                    // ✅ Subida compatible con web (bytes) y móvil (file)
                                    if (kIsWeb && _imagenBytes != null) {
                                      try {
                                        final comprimidos =
                                            _comprimirImagenBytes(
                                                _imagenBytes!);
                                        final urlSubida = await _storageService
                                            .subirBannerCarreraBytes(
                                                idCarrera, comprimidos);

                                        if (urlSubida != null) {
                                          bannerUrl = urlSubida;
                                        } else {
                                          throw Exception(
                                              "No se pudo obtener la URL de Cloudinary");
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    "${context.l10n.errorSubirImagen} $e"),
                                                backgroundColor: Colors.red),
                                          );
                                          setState(() => _isLoading = false);
                                        }
                                        return;
                                      }
                                    } else if (!kIsWeb &&
                                        _imagenSeleccionada != null) {
                                      try {
                                        final imagenComprimida =
                                            await _comprimirImagen(
                                                _imagenSeleccionada!);
                                        final urlSubida = await _storageService
                                            .subirBannerCarrera(
                                                idCarrera, imagenComprimida);

                                        if (urlSubida != null) {
                                          bannerUrl = urlSubida;
                                        } else {
                                          throw Exception(
                                              "No se pudo obtener la URL de Cloudinary");
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    "${context.l10n.errorSubirImagen} $e"),
                                                backgroundColor: Colors.red),
                                          );
                                          setState(() => _isLoading = false);
                                        }
                                        return;
                                      }
                                    }

                                    final modalidadesCarrera = _modalidades
                                        .map((m) => ModalidadCarrera(
                                              id: m.id,
                                              nombre: m.nombre,
                                              distanciaKm: m.distanciaKm,
                                              desnivelPositivo:
                                                  m.desnivelPositivo,
                                            ))
                                        .toList();

                                    final carrera = Carrera(
                                      id: idCarrera,
                                      nombre: _nombreController.text.trim(),
                                      fecha: _fecha!,
                                      lugar: _localidadController.text.trim(),
                                      localidad:
                                          _localidadController.text.trim(),
                                      provincia:
                                          _provinciaController.text.trim(),
                                      pais: _paisSeleccionado!,
                                      organizador:
                                          _organizadorController.text.trim(),
                                      webOficial:
                                          _webOficialController.text.trim(),
                                      descripcion:
                                          _descripcionController.text.trim(),
                                      modalidades: modalidadesCarrera,
                                      itra: _itra,
                                      utmb: _utmb,
                                      campeonatoGalicia: _campeonatoGalicia,
                                      campeonatoEspana: _campeonatoEspana,
                                      campeonatoGaliciaMontana:
                                          _campeonatoGaliciaMontana,
                                      campeonatoEspanaMontana:
                                          _campeonatoEspanaMontana,
                                      estado: _esEdicion
                                          ? widget.carreraEditar!.estado
                                          : (esAdmin
                                              ? "validada"
                                              : "pendiente"),
                                      validada: _esEdicion
                                          ? widget.carreraEditar!.validada
                                          : esAdmin,
                                      creadaPor: _esEdicion
                                          ? widget.carreraEditar!.creadaPor
                                          : (user?.uid ?? "desconocido"),
                                      fechaCreacion: _esEdicion
                                          ? widget.carreraEditar!.fechaCreacion
                                          : DateTime.now(),
                                      ultimaActualizacion: DateTime.now(),
                                      bannerUrl: bannerUrl,
                                    );

                                    await _carreraService
                                        .guardarCarrera(carrera);

                                    if (!mounted) return;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(_esEdicion
                                            ? context.l10n
                                                .carreraActualizadaCorrectamente
                                            : (esAdmin
                                                ? context.l10n
                                                    .carreraGuardadaPublicada
                                                : context
                                                    .l10n.propuestaEnviada)),
                                        backgroundColor:
                                            _esEdicion || esAdmin
                                                ? Colors.green
                                                : Colors.orange,
                                      ),
                                    );
                                    Navigator.pop(context, carrera);
                                  },
                            child: _isLoading
                                ? CircularProgressIndicator(
                                    color: isDark
                                        ? Colors.black
                                        : Colores.principal)
                                : Text(context.l10n.guardar,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 20),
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