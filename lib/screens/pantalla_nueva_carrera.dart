import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../config/colores.dart';
import '../utils/extensions.dart';

import '../services/carrera_service.dart';
import '../services/storage_service.dart';

import '../models/carrera.dart';
import '../models/modalidad.dart';

import '../widgets/nueva_carrera/formulario_carrera.dart';
import '../widgets/nueva_carrera/formulario_modalidad.dart';

class PantallaNuevaCarrera extends StatefulWidget {
  const PantallaNuevaCarrera({super.key});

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
    'España', 'Portugal', 'Francia', '---',
    'Afganistán', 'Albania', 'Alemania', 'Andorra', 'Angola', 'Antigua y Barbuda',
    'Arabia Saudita', 'Argelia', 'Argentina', 'Armenia', 'Australia', 'Austria',
    'Azerbaiyán', 'Bahamas', 'Bangladés', 'Barbados', 'Baréin', 'Bélgica', 'Belice',
    'Benín', 'Bielorrusia', 'Birmania (Myanmar)', 'Bolivia', 'Bosnia y Herzegovina',
    'Botsuana', 'Brasil', 'Brunéi', 'Bulgaria', 'Burkina Faso', 'Burundi', 'Bután',
    'Cabo Verde', 'Camboya', 'Camerún', 'Canadá', 'Catar', 'Chad', 'Chile', 'China',
    'Chipre', 'Colombia', 'Comoras', 'Corea del Norte', 'Corea del Sur', 'Costa de Marfil',
    'Costa Rica', 'Croacia', 'Cuba', 'Dinamarca', 'Dominica', 'Ecuador', 'Egipto',
    'El Salvador', 'Emiratos Árabes Unidos', 'Eritrea', 'Eslovaquia', 'Eslovenia',
    'Estados Unidos', 'Estonia', 'Etiopía', 'Filipinas', 'Finlandia', 'Fiyi', 'Gabón',
    'Gambia', 'Georgia', 'Ghana', 'Granada', 'Grecia', 'Guatemala', 'Guinea',
    'Guinea-Bisáu', 'Guinea Ecuatorial', 'Guyana', 'Haití', 'Honduras', 'Hungría',
    'India', 'Indonesia', 'Irak', 'Irán', 'Irlanda', 'Islandia', 'Islas Marshall',
    'Islas Salomón', 'Israel', 'Italia', 'Jamaica', 'Japón', 'Jordania', 'Kazajistán',
    'Kenia', 'Kirguistán', 'Kiribati', 'Kuwait', 'Laos', 'Lesoto', 'Letonia', 'Líbano',
    'Liberia', 'Libia', 'Liechtenstein', 'Lituania', 'Luxemburgo', 'Macedonia del Norte',
    'Madagascar', 'Malasia', 'Malaui', 'Maldivas', 'Malí', 'Malta', 'Marruecos',
    'Mauricio', 'Mauritania', 'México', 'Micronesia', 'Moldavia', 'Mónaco', 'Mongolia',
    'Montenegro', 'Mozambique', 'Namibia', 'Nauru', 'Nepal', 'Nicaragua', 'Níger',
    'Nigeria', 'Noruega', 'Nueva Zelanda', 'Omán', 'Países Bajos', 'Pakistán', 'Palaos',
    'Panamá', 'Papúa Nueva Guinea', 'Paraguay', 'Perú', 'Polonia', 'Reino Unido',
    'República Centroafricana', 'República Checa', 'República del Congo',
    'República Democrática del Congo', 'República Dominicana', 'Ruanda', 'Rumanía',
    'Rusia', 'Samoa', 'San Cristóbal y Nieves', 'San Marino', 'San Vicente y las Granadinas',
    'Santa Lucía', 'Santo Tomé y Príncipe', 'Senegal', 'Serbia', 'Seychelles',
    'Sierra Leona', 'Singapur', 'Siria', 'Somalia', 'Sri Lanka', 'Suazilandia (Esuatini)',
    'Sudáfrica', 'Sudán', 'Sudán del Sur', 'Suecia', 'Suiza', 'Surinam', 'Tailandia',
    'Tanzania', 'Tayikistán', 'Timor Oriental', 'Togo', 'Tonga', 'Trinidad y Tobago',
    'Túnez', 'Turkmenistán', 'Turquía', 'Tuvalu', 'Ucrania', 'Uganda', 'Uruguay',
    'Uzbekistán', 'Vanuatu', 'Venezuela', 'Vietnam', 'Yemen', 'Yibuti', 'Zambia', 'Zimbabue',
  ];

  final List<String> _provinciasEspana = [
    'Pontevedra', 'Ourense', 'A Coruña', 'Lugo', '---',
    'Álava', 'Albacete', 'Alicante', 'Almería', 'Asturias', 'Ávila', 'Badajoz',
    'Barcelona', 'Burgos', 'Cáceres', 'Cádiz', 'Cantabria', 'Castellón', 'Ceuta',
    'Ciudad Real', 'Córdoba', 'Cuenca', 'Girona', 'Granada', 'Guadalajara',
    'Guipúzcoa', 'Huelva', 'Huesca', 'Illes Balears', 'Jaén', 'La Rioja',
    'Las Palmas', 'León', 'Lleida', 'Madrid', 'Málaga', 'Melilla', 'Murcia',
    'Navarra', 'Palencia', 'Salamanca', 'Santa Cruz de Tenerife', 'Segovia',
    'Sevilla', 'Soria', 'Tarragona', 'Teruel', 'Toledo', 'Valencia', 'Valladolid',
    'Vizcaya', 'Zamora', 'Zaragoza',
  ];

  final _organizadorController = TextEditingController();
  final _webOficialController = TextEditingController();
  final _descripcionController = TextEditingController();

  final CarreraService _carreraService = CarreraService();
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  File? _imagenSeleccionada;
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

  Future<void> _seleccionarFecha() async {
    final DateTime? fechaSeleccionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (fechaSeleccionada != null) {
      setState(() {
        _fecha = fechaSeleccionada;
      });
    }
  }

  Future<void> _seleccionarImagen() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) {
      setState(() {
        _imagenSeleccionada = File(image.path);
      });
    }
  }

  Future<File> _comprimirImagen(File imagenOriginal) async {
    final bytes = await imagenOriginal.readAsBytes();
    final image = img.decodeImage(bytes);
    
    if (image == null) {
      throw Exception("Formato de imagen no válido");
    }

    img.Image imagenRedimensionada = image;
    if (image.width > 1200) {
      imagenRedimensionada = img.copyResize(image, width: 1200);
    }

    final compressedBytes = img.encodeJpg(imagenRedimensionada, quality: 80);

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
      id: _modalidadEditandoId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombreModalidadController.text.isEmpty ? null : _nombreModalidadController.text,
      kilometros: _kilometrosSeleccionados!,
      desnivelPositivo: _desnivelSeleccionado!,
    );

    setState(() {
      if (_modalidadEditandoId == null) {
        _modalidades.add(modalidad);
      } else {
        final indice = _modalidades.indexWhere((m) => m.id == _modalidadEditandoId);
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: colorTexto),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      context.l10n.nuevaCarrera,
                      style: TextStyle(color: colorTexto, fontSize: 20, fontWeight: FontWeight.bold),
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
                              height: 120,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: colorTexto, width: 2),
                                image: _imagenSeleccionada != null
                                    ? DecorationImage(
                                        image: FileImage(_imagenSeleccionada!),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: _imagenSeleccionada == null
                                  ? Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_photo_alternate, color: colorTexto, size: 40),
                                        const SizedBox(height: 5),
                                        Text(context.l10n.anadirBanner, style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold)),
                                      ],
                                    )
                                  : null,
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
                          onItraChanged: (valor) => setState(() => _itra = valor),
                          onUtmbChanged: (valor) => setState(() => _utmb = valor),
                          onCampeonatoGaliciaChanged: (valor) => setState(() => _campeonatoGalicia = valor),
                          onCampeonatoEspanaChanged: (valor) => setState(() => _campeonatoEspana = valor),
                          onCampeonatoGaliciaMontanaChanged: (valor) => setState(() => _campeonatoGaliciaMontana = valor),
                          onCampeonatoEspanaMontanaChanged: (valor) => setState(() => _campeonatoEspanaMontana = valor),
                        ),
                        
                        const SizedBox(height: 30),
                        Divider(color: colorTexto.withOpacity(0.3)),
                        const SizedBox(height: 15),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            context.l10n.modalidades,
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorTexto),
                          ),
                        ),
                        
                        if (_modalidades.isNotEmpty)
                          Divider(color: colorTexto.withOpacity(0.3)),
                        
                        for (final modalidad in _modalidades)
                          ListTile(
                            leading: Icon(Icons.directions_run, color: colorTexto),
                            title: Text(
                              modalidad.nombre == null || modalidad.nombre!.isEmpty
                                  ? "${modalidad.kilometros} km"
                                  : modalidad.nombre!,
                              style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              "${modalidad.kilometros} km · ${modalidad.desnivelPositivo} m+",
                              style: TextStyle(color: colorTexto.withOpacity(0.8)),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _modalidadEditandoId = modalidad.id;
                                      _nombreModalidadController.text = modalidad.nombre ?? '';
                                      _kilometrosSeleccionados = modalidad.kilometros;
                                      _desnivelSeleccionado = modalidad.desnivelPositivo;
                                      _mostrarFormularioModalidad = true;
                                    });
                                  },
                                  icon: Icon(Icons.edit, color: colorTexto),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _modalidades.removeWhere((m) => m.id == modalidad.id);
                                    });
                                  },
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                ),
                              ],
                            ),
                          ),

                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorTexto.withOpacity(0.2),
                            foregroundColor: colorTexto,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: colorTexto),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _mostrarFormularioModalidad = !_mostrarFormularioModalidad;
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
                              backgroundColor: isDark ? Colors.white : Colores.fondo, 
                              foregroundColor: isDark ? Colors.black : Colores.principal, 
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: _isLoading ? null : () async {
                              final localidad = _localidadController.text.trim();
                              final localidadValida = RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚüÜñÑçÇ\s'-]+$").hasMatch(localidad);

                              if (_nombreController.text.trim().isEmpty ||
                                  _fecha == null ||
                                  _localidadController.text.trim().isEmpty ||
                                  !localidadValida ||
                                  _provinciaController.text.trim().isEmpty ||
                                  _paisSeleccionado == null ||
                                  _paisSeleccionado == '---' ||
                                  _organizadorController.text.trim().isEmpty ||
                                  _webOficialController.text.trim().isEmpty ||
                                  _descripcionController.text.trim().isEmpty ||
                                  _modalidades.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(context.l10n.errorCamposCarrera)),
                                );
                                return;
                              }

                              if (!_webOficialController.text.startsWith('http')) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(context.l10n.errorWebFormato)),
                                );
                                return;
                              }

                              setState(() => _isLoading = true);

                              bool esAdmin = false;
                              final user = FirebaseAuth.instance.currentUser;
                              if (user != null) {
                                final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
                                if (doc.exists) {
                                  final rol = doc.data()?['rol'];
                                  if (rol == 'administrador' || rol == 'superAdministrador') {
                                    esAdmin = true;
                                  }
                                }
                              }

                              String idBase = _nombreController.text
                                  .trim()
                                  .toLowerCase()
                                  .replaceAll(' ', '-')
                                  .replaceAll(RegExp(r'[^a-z0-9\-]'), '');
                              final anio = _fecha!.year.toString();
                              final String idBonito = "$idBase$anio"; 

                              String? bannerUrl;
                              if (_imagenSeleccionada != null) {
                                try {
                                  // 1. Comprimir la imagen (ya lo teníamos)
                                  final imagenComprimida = await _comprimirImagen(_imagenSeleccionada!);
                                  
                                  // 2. Subir a Cloudinary
                                  final urlSubida = await _storageService.subirBannerCarrera(idBonito, imagenComprimida);
                                  
                                  // 3. Verificar que la subida fue bien
                                  if (urlSubida != null) {
                                    bannerUrl = urlSubida;
                                  } else {
                                    throw Exception("No se pudo obtener la URL de Cloudinary");
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("${context.l10n.errorSubirImagen} $e"), backgroundColor: Colors.red),
                                    );
                                    setState(() => _isLoading = false);
                                  }
                                  return;
                                }
                              }

                              final carrera = Carrera(
                                id: idBonito,
                                nombre: _nombreController.text,
                                fecha: _fecha!,
                                localidad: _localidadController.text,
                                provincia: _provinciaController.text,
                                pais: _paisSeleccionado!,
                                organizador: _organizadorController.text,
                                webOficial: _webOficialController.text,
                                descripcion: _descripcionController.text,
                                modalidades: _modalidades,
                                itra: _itra,
                                utmb: _utmb,
                                campeonatoGalicia: _campeonatoGalicia,
                                campeonatoEspana: _campeonatoEspana,
                                campeonatoGaliciaMontana: _campeonatoGaliciaMontana,
                                campeonatoEspanaMontana: _campeonatoEspanaMontana,
                                estado: esAdmin ? "validada" : "pendiente",
                                validada: esAdmin,
                                creadaPor: user?.uid ?? "desconocido",
                                fechaCreacion: DateTime.now(),
                                ultimaActualizacion: DateTime.now(),
                                bannerUrl: bannerUrl,
                              );
                          
                              await _carreraService.guardarCarrera(carrera);
                              
                              if (!mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(esAdmin 
                                    ? context.l10n.carreraGuardadaPublicada 
                                    : context.l10n.propuestaEnviada),
                                  backgroundColor: esAdmin ? Colors.green : Colors.orange,
                                ),
                              );
                              Navigator.pop(context);
                            },
                            child: _isLoading 
                                ? CircularProgressIndicator(color: isDark ? Colors.black : Colores.principal)
                                : Text(context.l10n.guardar, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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