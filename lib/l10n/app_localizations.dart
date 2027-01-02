import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_gl.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('gl'),
    Locale('pt'),
  ];

  /// No description provided for @nombreApp.
  ///
  /// In es, this message translates to:
  /// **'Groba Trail Race'**
  String get nombreApp;

  /// No description provided for @lema.
  ///
  /// In es, this message translates to:
  /// **'La cima no se regala, se conquista paso a paso.'**
  String get lema;

  /// No description provided for @error.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @bienvenido.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido'**
  String get bienvenido;

  /// No description provided for @usuarioAnonimo.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get usuarioAnonimo;

  /// No description provided for @guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardar;

  /// No description provided for @poweredBy.
  ///
  /// In es, this message translates to:
  /// **'Powered by Dani Castro'**
  String get poweredBy;

  /// No description provided for @inicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get inicio;

  /// No description provided for @carreras.
  ///
  /// In es, this message translates to:
  /// **'Carreras'**
  String get carreras;

  /// No description provided for @noticias.
  ///
  /// In es, this message translates to:
  /// **'Noticias'**
  String get noticias;

  /// No description provided for @ajustes.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get ajustes;

  /// No description provided for @inscritos.
  ///
  /// In es, this message translates to:
  /// **'Inscritos'**
  String get inscritos;

  /// No description provided for @tienda.
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get tienda;

  /// No description provided for @acercaDe.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get acercaDe;

  /// No description provided for @cerrarSesion.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get cerrarSesion;

  /// No description provided for @deportistas.
  ///
  /// In es, this message translates to:
  /// **'Deportistas'**
  String get deportistas;

  /// No description provided for @felizCumpleanos.
  ///
  /// In es, this message translates to:
  /// **'¡Feliz cumpleaños, {nombre}! 🎂'**
  String felizCumpleanos(String nombre);

  /// No description provided for @mensajeCumpleanos.
  ///
  /// In es, this message translates to:
  /// **'Desde Groba Trail Team te deseamos un feliz cumpleaños y lo mejor deportivamente.'**
  String get mensajeCumpleanos;

  /// No description provided for @categoriaFavoritaLabelFiltro.
  ///
  /// In es, this message translates to:
  /// **'Categoría favorita: '**
  String get categoriaFavoritaLabelFiltro;

  /// No description provided for @comparteCocheFiltro.
  ///
  /// In es, this message translates to:
  /// **'Comparte coche'**
  String get comparteCocheFiltro;

  /// No description provided for @comparteAlojamientoFiltro.
  ///
  /// In es, this message translates to:
  /// **'Comparte alojamiento'**
  String get comparteAlojamientoFiltro;

  /// No description provided for @ordenarPor.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por: '**
  String get ordenarPor;

  /// No description provided for @masParticipaciones.
  ///
  /// In es, this message translates to:
  /// **'Más participaciones'**
  String get masParticipaciones;

  /// No description provided for @menosParticipaciones.
  ///
  /// In es, this message translates to:
  /// **'Menos participaciones'**
  String get menosParticipaciones;

  /// No description provided for @nombreAsc.
  ///
  /// In es, this message translates to:
  /// **'Nombre (A-Z)'**
  String get nombreAsc;

  /// No description provided for @nombreDesc.
  ///
  /// In es, this message translates to:
  /// **'Nombre (Z-A)'**
  String get nombreDesc;

  /// No description provided for @edadAsc.
  ///
  /// In es, this message translates to:
  /// **'Más joven primero'**
  String get edadAsc;

  /// No description provided for @edadDesc.
  ///
  /// In es, this message translates to:
  /// **'Más mayor primero'**
  String get edadDesc;

  /// No description provided for @categoriaAsc.
  ///
  /// In es, this message translates to:
  /// **'Categoría (A-Z)'**
  String get categoriaAsc;

  /// No description provided for @categoriaDesc.
  ///
  /// In es, this message translates to:
  /// **'Categoría (Z-A)'**
  String get categoriaDesc;

  /// No description provided for @todas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get todas;

  /// No description provided for @proximasCarreras.
  ///
  /// In es, this message translates to:
  /// **'🏃 Próximas carreras del club'**
  String get proximasCarreras;

  /// No description provided for @calendarioCarreras.
  ///
  /// In es, this message translates to:
  /// **'📅 Calendario de carreras'**
  String get calendarioCarreras;

  /// No description provided for @verTodas.
  ///
  /// In es, this message translates to:
  /// **'Ver todas →'**
  String get verTodas;

  /// No description provided for @avisoNoticia.
  ///
  /// In es, this message translates to:
  /// **'Nueva noticia'**
  String get avisoNoticia;

  /// No description provided for @noHayCarreras.
  ///
  /// In es, this message translates to:
  /// **'No hay carreras en el calendario.'**
  String get noHayCarreras;

  /// No description provided for @sinInteresados.
  ///
  /// In es, this message translates to:
  /// **'No hay interesados, ¡sé el primero!'**
  String get sinInteresados;

  /// No description provided for @nombreCaracteresInvalidos.
  ///
  /// In es, this message translates to:
  /// **'El nombre solo puede contener letras, espacios, apóstrofes y guiones.'**
  String get nombreCaracteresInvalidos;

  /// No description provided for @usuarioRegistradoCorrectamente.
  ///
  /// In es, this message translates to:
  /// **'Usuario registrado correctamente. Ya puedes iniciar sesión.'**
  String get usuarioRegistradoCorrectamente;

  /// No description provided for @apellidosCaracteresInvalidos.
  ///
  /// In es, this message translates to:
  /// **'Los apellidos solo pueden contener letras, espacios, apóstrofes y guiones.'**
  String get apellidosCaracteresInvalidos;

  /// No description provided for @inscritosLabel.
  ///
  /// In es, this message translates to:
  /// **'inscritos'**
  String get inscritosLabel;

  /// No description provided for @interesadosLabel.
  ///
  /// In es, this message translates to:
  /// **'interesados'**
  String get interesadosLabel;

  /// No description provided for @errorCargarFrase.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar la frase de Benito: '**
  String get errorCargarFrase;

  /// No description provided for @sinCompaneros.
  ///
  /// In es, this message translates to:
  /// **'Sin compañeros'**
  String get sinCompaneros;

  /// No description provided for @sinCompanerosInscritos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay compañeros inscritos en ninguna carrera.'**
  String get sinCompanerosInscritos;

  /// No description provided for @crearCuenta.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get crearCuenta;

  /// No description provided for @nombreDeportista.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombreDeportista;

  /// No description provided for @apellidosDeportista.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get apellidosDeportista;

  /// No description provided for @correo.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get correo;

  /// No description provided for @localidadDeportista.
  ///
  /// In es, this message translates to:
  /// **'Localidad'**
  String get localidadDeportista;

  /// No description provided for @fechaNacimientoDeportista.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get fechaNacimientoDeportista;

  /// No description provided for @seleccionarFechaDeportista.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar fecha'**
  String get seleccionarFechaDeportista;

  /// No description provided for @categoriaFavorita.
  ///
  /// In es, this message translates to:
  /// **'Categoría favorita'**
  String get categoriaFavorita;

  /// No description provided for @seleccionaEspecialidad.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu especialidad'**
  String get seleccionaEspecialidad;

  /// No description provided for @contrasena.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get contrasena;

  /// No description provided for @confirmarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmarContrasena;

  /// No description provided for @errorRegistrarUsuario.
  ///
  /// In es, this message translates to:
  /// **'Error al registrar el usuario'**
  String get errorRegistrarUsuario;

  /// No description provided for @errorInesperado.
  ///
  /// In es, this message translates to:
  /// **'Error inesperado: '**
  String get errorInesperado;

  /// No description provided for @campoObligatorio.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get campoObligatorio;

  /// No description provided for @errorNumeros.
  ///
  /// In es, this message translates to:
  /// **'No puede contener números'**
  String get errorNumeros;

  /// No description provided for @errorEmail.
  ///
  /// In es, this message translates to:
  /// **'Formato no válido'**
  String get errorEmail;

  /// No description provided for @errorPasswordCorta.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 6 caracteres'**
  String get errorPasswordCorta;

  /// No description provided for @errorPasswordNoCoincide.
  ///
  /// In es, this message translates to:
  /// **'No coinciden'**
  String get errorPasswordNoCoincide;

  /// No description provided for @iniciarSesion.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get iniciarSesion;

  /// No description provided for @correoLogin.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get correoLogin;

  /// No description provided for @contrasenaLogin.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get contrasenaLogin;

  /// No description provided for @errorIniciarSesion.
  ///
  /// In es, this message translates to:
  /// **'Error al iniciar sesión'**
  String get errorIniciarSesion;

  /// No description provided for @nuevaCarrera.
  ///
  /// In es, this message translates to:
  /// **'Nueva carrera'**
  String get nuevaCarrera;

  /// No description provided for @aquiCrearemosCarreras.
  ///
  /// In es, this message translates to:
  /// **'Aquí crearemos las carreras'**
  String get aquiCrearemosCarreras;

  /// No description provided for @nombreCarrera.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombreCarrera;

  /// No description provided for @fechaCarrera.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get fechaCarrera;

  /// No description provided for @localidadCarrera.
  ///
  /// In es, this message translates to:
  /// **'Localidad'**
  String get localidadCarrera;

  /// No description provided for @provincia.
  ///
  /// In es, this message translates to:
  /// **'Provincia'**
  String get provincia;

  /// No description provided for @pais.
  ///
  /// In es, this message translates to:
  /// **'País'**
  String get pais;

  /// No description provided for @organizador.
  ///
  /// In es, this message translates to:
  /// **'Organizador'**
  String get organizador;

  /// No description provided for @webOficial.
  ///
  /// In es, this message translates to:
  /// **'Web oficial'**
  String get webOficial;

  /// No description provided for @descripcion.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get descripcion;

  /// No description provided for @seleccionarFechaCarrera.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar fecha'**
  String get seleccionarFechaCarrera;

  /// No description provided for @carreraGuardadaCorrectamente.
  ///
  /// In es, this message translates to:
  /// **'Carrera guardada correctamente'**
  String get carreraGuardadaCorrectamente;

  /// No description provided for @modalidades.
  ///
  /// In es, this message translates to:
  /// **'Modalidades'**
  String get modalidades;

  /// No description provided for @anadirModalidad.
  ///
  /// In es, this message translates to:
  /// **'Añadir modalidad'**
  String get anadirModalidad;

  /// No description provided for @nombreModalidadOpcional.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la modalidad (opcional)'**
  String get nombreModalidadOpcional;

  /// No description provided for @kilometros.
  ///
  /// In es, this message translates to:
  /// **'Kilómetros'**
  String get kilometros;

  /// No description provided for @desnivelPositivo.
  ///
  /// In es, this message translates to:
  /// **'Desnivel positivo'**
  String get desnivelPositivo;

  /// No description provided for @guardarModalidad.
  ///
  /// In es, this message translates to:
  /// **'Guardar modalidad'**
  String get guardarModalidad;

  /// No description provided for @competiciones.
  ///
  /// In es, this message translates to:
  /// **'Competiciones'**
  String get competiciones;

  /// No description provided for @itra.
  ///
  /// In es, this message translates to:
  /// **'ITRA'**
  String get itra;

  /// No description provided for @utmb.
  ///
  /// In es, this message translates to:
  /// **'UTMB'**
  String get utmb;

  /// No description provided for @campeonatoGalicia.
  ///
  /// In es, this message translates to:
  /// **'Campeonato de Galicia'**
  String get campeonatoGalicia;

  /// No description provided for @campeonatoEspana.
  ///
  /// In es, this message translates to:
  /// **'Campeonato de España'**
  String get campeonatoEspana;

  /// No description provided for @errorCamposCarrera.
  ///
  /// In es, this message translates to:
  /// **'Debes rellenar todos los campos de la carrera.'**
  String get errorCamposCarrera;

  /// No description provided for @errorCamposModalidad.
  ///
  /// In es, this message translates to:
  /// **'Debes seleccionar los kilómetros y el desnivel.'**
  String get errorCamposModalidad;

  /// No description provided for @campeonatoGaliciaTrail.
  ///
  /// In es, this message translates to:
  /// **'Campeonato Gallego de Trail Running'**
  String get campeonatoGaliciaTrail;

  /// No description provided for @campeonatoEspanaTrail.
  ///
  /// In es, this message translates to:
  /// **'Campeonato de España de Trail Running'**
  String get campeonatoEspanaTrail;

  /// No description provided for @campeonatoGaliciaMontana.
  ///
  /// In es, this message translates to:
  /// **'Campeonato Gallego de Montaña'**
  String get campeonatoGaliciaMontana;

  /// No description provided for @campeonatoEspanaMontana.
  ///
  /// In es, this message translates to:
  /// **'Campeonato de España de Montaña'**
  String get campeonatoEspanaMontana;

  /// No description provided for @anadirBanner.
  ///
  /// In es, this message translates to:
  /// **'Añadir Banner (Opcional)'**
  String get anadirBanner;

  /// No description provided for @errorWebFormato.
  ///
  /// In es, this message translates to:
  /// **'La web oficial debe empezar por http:// o https://'**
  String get errorWebFormato;

  /// No description provided for @carreraGuardadaPublicada.
  ///
  /// In es, this message translates to:
  /// **'Carrera guardada y publicada.'**
  String get carreraGuardadaPublicada;

  /// No description provided for @propuestaEnviada.
  ///
  /// In es, this message translates to:
  /// **'Propuesta enviada. Un administrador la revisará.'**
  String get propuestaEnviada;

  /// No description provided for @anadirCarrera.
  ///
  /// In es, this message translates to:
  /// **'Añadir carrera'**
  String get anadirCarrera;

  /// No description provided for @noHayCarrerasDisponibles.
  ///
  /// In es, this message translates to:
  /// **'No hay carreras disponibles'**
  String get noHayCarrerasDisponibles;

  /// No description provided for @errorCargarCarreras.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar las carreras'**
  String get errorCargarCarreras;

  /// No description provided for @carrerasInscritos.
  ///
  /// In es, this message translates to:
  /// **'Carreras con inscritos'**
  String get carrerasInscritos;

  /// No description provided for @pendientesAprobacion.
  ///
  /// In es, this message translates to:
  /// **'Pendientes de aprobación'**
  String get pendientesAprobacion;

  /// No description provided for @calendarioOficial.
  ///
  /// In es, this message translates to:
  /// **'Calendario oficial'**
  String get calendarioOficial;

  /// No description provided for @buscarCarrera.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, localidad...'**
  String get buscarCarrera;

  /// No description provided for @noCarrerasFiltros.
  ///
  /// In es, this message translates to:
  /// **'No hay carreras que coincidan con los filtros o la búsqueda.'**
  String get noCarrerasFiltros;

  /// No description provided for @cargarMasCarreras.
  ///
  /// In es, this message translates to:
  /// **'Cargar más carreras'**
  String get cargarMasCarreras;

  /// No description provided for @noHayMasCarreras.
  ///
  /// In es, this message translates to:
  /// **'No hay más carreras disponibles.'**
  String get noHayMasCarreras;

  /// No description provided for @apuntados.
  ///
  /// In es, this message translates to:
  /// **'Apuntados:'**
  String get apuntados;

  /// No description provided for @nadieApuntado.
  ///
  /// In es, this message translates to:
  /// **'Nadie se ha apuntado todavía.'**
  String get nadieApuntado;

  /// No description provided for @verInformacion.
  ///
  /// In es, this message translates to:
  /// **'Ver información'**
  String get verInformacion;

  /// No description provided for @filtroCompeticion.
  ///
  /// In es, this message translates to:
  /// **'Competición'**
  String get filtroCompeticion;

  /// No description provided for @filtroGeografia.
  ///
  /// In es, this message translates to:
  /// **'Geografía'**
  String get filtroGeografia;

  /// No description provided for @filtroDistancia.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get filtroDistancia;

  /// No description provided for @filtroTodas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filtroTodas;

  /// No description provided for @filtroItra.
  ///
  /// In es, this message translates to:
  /// **'ITRA'**
  String get filtroItra;

  /// No description provided for @filtroUtmb.
  ///
  /// In es, this message translates to:
  /// **'UTMB'**
  String get filtroUtmb;

  /// No description provided for @filtroGallegaTrail.
  ///
  /// In es, this message translates to:
  /// **'Gallega Trail'**
  String get filtroGallegaTrail;

  /// No description provided for @filtroGallegaMontana.
  ///
  /// In es, this message translates to:
  /// **'Gallega Montaña'**
  String get filtroGallegaMontana;

  /// No description provided for @filtroEspanaTrail.
  ///
  /// In es, this message translates to:
  /// **'España Trail'**
  String get filtroEspanaTrail;

  /// No description provided for @filtroEspanaMontana.
  ///
  /// In es, this message translates to:
  /// **'España Montaña'**
  String get filtroEspanaMontana;

  /// No description provided for @filtroPontevedra.
  ///
  /// In es, this message translates to:
  /// **'Pontevedra'**
  String get filtroPontevedra;

  /// No description provided for @filtroACoruna.
  ///
  /// In es, this message translates to:
  /// **'A Coruña'**
  String get filtroACoruna;

  /// No description provided for @filtroOurense.
  ///
  /// In es, this message translates to:
  /// **'Ourense'**
  String get filtroOurense;

  /// No description provided for @filtroLugo.
  ///
  /// In es, this message translates to:
  /// **'Lugo'**
  String get filtroLugo;

  /// No description provided for @filtroRestoEspana.
  ///
  /// In es, this message translates to:
  /// **'Resto España'**
  String get filtroRestoEspana;

  /// No description provided for @filtroPortugal.
  ///
  /// In es, this message translates to:
  /// **'Portugal'**
  String get filtroPortugal;

  /// No description provided for @filtroExtranjero.
  ///
  /// In es, this message translates to:
  /// **'Extranjero'**
  String get filtroExtranjero;

  /// No description provided for @filtroKilometroVertical.
  ///
  /// In es, this message translates to:
  /// **'Kilómetro Vertical'**
  String get filtroKilometroVertical;

  /// No description provided for @filtroTrailCorto.
  ///
  /// In es, this message translates to:
  /// **'Trail Corto'**
  String get filtroTrailCorto;

  /// No description provided for @filtroTrailMedio.
  ///
  /// In es, this message translates to:
  /// **'Trail Medio'**
  String get filtroTrailMedio;

  /// No description provided for @filtroMaratonMontana.
  ///
  /// In es, this message translates to:
  /// **'Maratón de Montaña'**
  String get filtroMaratonMontana;

  /// No description provided for @filtroTrailLargo.
  ///
  /// In es, this message translates to:
  /// **'Trail Largo'**
  String get filtroTrailLargo;

  /// No description provided for @filtroUltraMedium.
  ///
  /// In es, this message translates to:
  /// **'Ultra Medium'**
  String get filtroUltraMedium;

  /// No description provided for @filtroUltraLong.
  ///
  /// In es, this message translates to:
  /// **'Ultra Long'**
  String get filtroUltraLong;

  /// No description provided for @filtroUltraXL.
  ///
  /// In es, this message translates to:
  /// **'Ultra XL'**
  String get filtroUltraXL;

  /// No description provided for @miCuenta.
  ///
  /// In es, this message translates to:
  /// **'Mi Cuenta'**
  String get miCuenta;

  /// No description provided for @editarPerfil.
  ///
  /// In es, this message translates to:
  /// **'Editar Perfil'**
  String get editarPerfil;

  /// No description provided for @editarPerfilSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Cambia tu foto, localidad y gustos'**
  String get editarPerfilSubtitulo;

  /// No description provided for @cambiarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Cambiar Contraseña'**
  String get cambiarContrasena;

  /// No description provided for @cambiarContrasenaSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Recibe un correo para restablecerla'**
  String get cambiarContrasenaSubtitulo;

  /// No description provided for @cerrarSesionSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Salir de la aplicación'**
  String get cerrarSesionSubtitulo;

  /// No description provided for @preferencias.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get preferencias;

  /// No description provided for @modoOscuro.
  ///
  /// In es, this message translates to:
  /// **'Modo Oscuro'**
  String get modoOscuro;

  /// No description provided for @modoOscuroSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la apariencia de la app'**
  String get modoOscuroSubtitulo;

  /// No description provided for @notificaciones.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notificaciones;

  /// No description provided for @notificacionesSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Avisos de nuevas carreras'**
  String get notificacionesSubtitulo;

  /// No description provided for @idioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get idioma;

  /// No description provided for @idiomaSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get idiomaSubtitulo;

  /// No description provided for @datosSoporte.
  ///
  /// In es, this message translates to:
  /// **'Datos y Soporte'**
  String get datosSoporte;

  /// No description provided for @exportarDatos.
  ///
  /// In es, this message translates to:
  /// **'Exportar mis datos'**
  String get exportarDatos;

  /// No description provided for @exportarDatosSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Descargar historial de carreras (CSV)'**
  String get exportarDatosSubtitulo;

  /// No description provided for @contacto.
  ///
  /// In es, this message translates to:
  /// **'Contacto'**
  String get contacto;

  /// No description provided for @contactoSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Enviar un correo al club'**
  String get contactoSubtitulo;

  /// No description provided for @sobreApp.
  ///
  /// In es, this message translates to:
  /// **'Sobre la App'**
  String get sobreApp;

  /// No description provided for @appDescripcion.
  ///
  /// In es, this message translates to:
  /// **'La aplicación oficial del club para gestionar nuestro calendario de carreras. Consulta de primera mano las pruebas disponibles, descubre qué compañeros están inscritos o interesados en cada una y organízate para compartir coche, alojamiento o entrenamientos. Todo el calendario del club, en tu bolsillo.'**
  String get appDescripcion;

  /// No description provided for @versionApp.
  ///
  /// In es, this message translates to:
  /// **'Versión 1.0.0 - Desarrollado por Dani Castro'**
  String get versionApp;

  /// No description provided for @reportarError.
  ///
  /// In es, this message translates to:
  /// **'Reportar un error o sugerencia'**
  String get reportarError;

  /// No description provided for @feedbackAsunto.
  ///
  /// In es, this message translates to:
  /// **'Feedback App Groba Trail Team'**
  String get feedbackAsunto;

  /// No description provided for @feedbackCuerpo.
  ///
  /// In es, this message translates to:
  /// **'Hola, me gustaría reportar lo siguiente:\n\n'**
  String get feedbackCuerpo;

  /// No description provided for @notificacionesActivadas.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones activadas'**
  String get notificacionesActivadas;

  /// No description provided for @notificacionesDesactivadas.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones desactivadas'**
  String get notificacionesDesactivadas;

  /// No description provided for @correoRestablecimiento.
  ///
  /// In es, this message translates to:
  /// **'Correo de restablecimiento enviado. Revisa tu bandeja.'**
  String get correoRestablecimiento;

  /// No description provided for @noCarrerasExportar.
  ///
  /// In es, this message translates to:
  /// **'No tienes carreras registradas para exportar.'**
  String get noCarrerasExportar;

  /// No description provided for @errorExportar.
  ///
  /// In es, this message translates to:
  /// **'Error al exportar: '**
  String get errorExportar;

  /// No description provided for @errorModoOscuro.
  ///
  /// In es, this message translates to:
  /// **'Modo oscuro en desarrollo...'**
  String get errorModoOscuro;

  /// No description provided for @errorIdioma.
  ///
  /// In es, this message translates to:
  /// **'Cambio de idioma en desarrollo...'**
  String get errorIdioma;

  /// No description provided for @errorCargarPerfil.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar el perfil'**
  String get errorCargarPerfil;

  /// No description provided for @misReportes.
  ///
  /// In es, this message translates to:
  /// **'Mis reportes'**
  String get misReportes;

  /// No description provided for @recuperarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get recuperarContrasena;

  /// No description provided for @enviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get enviar;

  /// No description provided for @olvidasteContrasena.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get olvidasteContrasena;

  /// No description provided for @correoRestablecimientoEnviado.
  ///
  /// In es, this message translates to:
  /// **'Te hemos enviado un correo para restablecer la contraseña. Revisa tu bandeja de entrada.'**
  String get correoRestablecimientoEnviado;

  /// No description provided for @errorRestablecerContrasena.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar el correo de restablecimiento. Inténtalo de nuevo.'**
  String get errorRestablecerContrasena;

  /// No description provided for @verMisReportes.
  ///
  /// In es, this message translates to:
  /// **'Ver el estado de tus reportes'**
  String get verMisReportes;

  /// No description provided for @noTienesReportes.
  ///
  /// In es, this message translates to:
  /// **'No has enviado ningún reporte todavía.'**
  String get noTienesReportes;

  /// No description provided for @estadoPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get estadoPendiente;

  /// No description provided for @estadoEnProceso.
  ///
  /// In es, this message translates to:
  /// **'En proceso'**
  String get estadoEnProceso;

  /// No description provided for @estadoResuelto.
  ///
  /// In es, this message translates to:
  /// **'Resuelto'**
  String get estadoResuelto;

  /// No description provided for @respuestaDelDesarrollador.
  ///
  /// In es, this message translates to:
  /// **'Respuesta del desarrollador'**
  String get respuestaDelDesarrollador;

  /// No description provided for @ingresar.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get ingresar;

  /// No description provided for @cantidadInscritos.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} inscritos'**
  String cantidadInscritos(int cantidad);

  /// No description provided for @cantidadInteresados.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} interesados'**
  String cantidadInteresados(int cantidad);

  /// No description provided for @cantidadCarreras.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} carreras'**
  String cantidadCarreras(int cantidad);

  /// No description provided for @eliminarMensaje.
  ///
  /// In es, this message translates to:
  /// **'Eliminar mensaje'**
  String get eliminarMensaje;

  /// No description provided for @desarrolladorLabel.
  ///
  /// In es, this message translates to:
  /// **'Desarrollador'**
  String get desarrolladorLabel;

  /// No description provided for @todos.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get todos;

  /// No description provided for @activos.
  ///
  /// In es, this message translates to:
  /// **'Activos'**
  String get activos;

  /// No description provided for @inactivos.
  ///
  /// In es, this message translates to:
  /// **'Inactivos'**
  String get inactivos;

  /// No description provided for @deportistasClub.
  ///
  /// In es, this message translates to:
  /// **'Deportistas del Club'**
  String get deportistasClub;

  /// No description provided for @buscarDeportista.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre...'**
  String get buscarDeportista;

  /// No description provided for @noHayDeportistas.
  ///
  /// In es, this message translates to:
  /// **'No hay deportistas registrados.'**
  String get noHayDeportistas;

  /// No description provided for @noResultados.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron resultados.'**
  String get noResultados;

  /// No description provided for @fechaLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha:'**
  String get fechaLabel;

  /// No description provided for @distanciasDesniveles.
  ///
  /// In es, this message translates to:
  /// **'Distancias y desniveles:'**
  String get distanciasDesniveles;

  /// No description provided for @companerosApuntados.
  ///
  /// In es, this message translates to:
  /// **'Compañeros apuntados:'**
  String get companerosApuntados;

  /// No description provided for @inscribirmeOficialmente.
  ///
  /// In es, this message translates to:
  /// **'Inscribirme oficialmente'**
  String get inscribirmeOficialmente;

  /// No description provided for @meInteresaNoOficial.
  ///
  /// In es, this message translates to:
  /// **'Me interesa (no oficial)'**
  String get meInteresaNoOficial;

  /// No description provided for @estasInscritoOficialmente.
  ///
  /// In es, this message translates to:
  /// **'Estás inscrito oficialmente'**
  String get estasInscritoOficialmente;

  /// No description provided for @marcadoComoInteresado.
  ///
  /// In es, this message translates to:
  /// **'Marcado como interesado'**
  String get marcadoComoInteresado;

  /// No description provided for @cancelarInscripcionInteres.
  ///
  /// In es, this message translates to:
  /// **'Cancelar inscripción / interés'**
  String get cancelarInscripcionInteres;

  /// No description provided for @cancelarInscripcion.
  ///
  /// In es, this message translates to:
  /// **'Cancelar inscripción'**
  String get cancelarInscripcion;

  /// No description provided for @confirmarCancelarInscripcion.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres borrar tu inscripción/interés en esta carrera?'**
  String get confirmarCancelarInscripcion;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @siCancelar.
  ///
  /// In es, this message translates to:
  /// **'Sí, cancelar'**
  String get siCancelar;

  /// No description provided for @teHasInscrito.
  ///
  /// In es, this message translates to:
  /// **'¡Te has inscrito!'**
  String get teHasInscrito;

  /// No description provided for @errorAlias.
  ///
  /// In es, this message translates to:
  /// **'Error al obtener el alias: '**
  String get errorAlias;

  /// No description provided for @deportesQuePracticas.
  ///
  /// In es, this message translates to:
  /// **'Deportes que practicas'**
  String get deportesQuePracticas;

  /// No description provided for @stravaUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'Strava (URL)'**
  String get stravaUrlLabel;

  /// No description provided for @instagramUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'Instagram (URL)'**
  String get instagramUrlLabel;

  /// No description provided for @utmbUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'UTMB / ITRA (URL)'**
  String get utmbUrlLabel;

  /// No description provided for @logisticaCarreras.
  ///
  /// In es, this message translates to:
  /// **'Logística para carreras'**
  String get logisticaCarreras;

  /// No description provided for @comparteCocheLabel.
  ///
  /// In es, this message translates to:
  /// **'Disponible para compartir coche'**
  String get comparteCocheLabel;

  /// No description provided for @comparteAlojamientoLabel.
  ///
  /// In es, this message translates to:
  /// **'Disponible para compartir alojamiento'**
  String get comparteAlojamientoLabel;

  /// No description provided for @debesRellenarTodos.
  ///
  /// In es, this message translates to:
  /// **'Debes rellenar todos los campos'**
  String get debesRellenarTodos;

  /// No description provided for @perfilActualizado.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado correctamente'**
  String get perfilActualizado;

  /// No description provided for @errorGuardar.
  ///
  /// In es, this message translates to:
  /// **'Error al guardar: '**
  String get errorGuardar;

  /// No description provided for @errorSubirImagen.
  ///
  /// In es, this message translates to:
  /// **'Error al subir la imagen.'**
  String get errorSubirImagen;

  /// No description provided for @cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// No description provided for @aceptar.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get aceptar;

  /// No description provided for @stravaPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'https://strava.com/atletas/...'**
  String get stravaPlaceholder;

  /// No description provided for @instagramPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'https://instagram.com/...'**
  String get instagramPlaceholder;

  /// No description provided for @utmbPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'https://utmb.world/...'**
  String get utmbPlaceholder;

  /// No description provided for @fichaDeportista.
  ///
  /// In es, this message translates to:
  /// **'Ficha del Deportista'**
  String get fichaDeportista;

  /// No description provided for @cumpleanos.
  ///
  /// In es, this message translates to:
  /// **'Cumpleaños'**
  String get cumpleanos;

  /// No description provided for @hoyEsSuCumple.
  ///
  /// In es, this message translates to:
  /// **'¡Hoy es su cumple! 🎂'**
  String get hoyEsSuCumple;

  /// No description provided for @errorAbrirEnlace.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace: '**
  String get errorAbrirEnlace;

  /// No description provided for @gestionarRol.
  ///
  /// In es, this message translates to:
  /// **'Gestionar Rol'**
  String get gestionarRol;

  /// No description provided for @cambiarRol.
  ///
  /// In es, this message translates to:
  /// **'Cambiar Rol'**
  String get cambiarRol;

  /// No description provided for @usuarioLabel.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get usuarioLabel;

  /// No description provided for @administradorLabel.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get administradorLabel;

  /// No description provided for @superAdministradorLabel.
  ///
  /// In es, this message translates to:
  /// **'Súper Administrador'**
  String get superAdministradorLabel;

  /// No description provided for @noHayNoticias.
  ///
  /// In es, this message translates to:
  /// **'No hay noticias publicadas todavía.'**
  String get noHayNoticias;

  /// No description provided for @cargarMasNoticias.
  ///
  /// In es, this message translates to:
  /// **'Cargar más noticias'**
  String get cargarMasNoticias;

  /// No description provided for @nuevaNoticia.
  ///
  /// In es, this message translates to:
  /// **'Nueva Noticia'**
  String get nuevaNoticia;

  /// No description provided for @editarNoticia.
  ///
  /// In es, this message translates to:
  /// **'Editar Noticia'**
  String get editarNoticia;

  /// No description provided for @tituloNoticia.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get tituloNoticia;

  /// No description provided for @contenidoNoticia.
  ///
  /// In es, this message translates to:
  /// **'Contenido'**
  String get contenidoNoticia;

  /// No description provided for @publicar.
  ///
  /// In es, this message translates to:
  /// **'Publicar'**
  String get publicar;

  /// No description provided for @editar.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get editar;

  /// No description provided for @eliminar.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get eliminar;

  /// No description provided for @eliminarNoticia.
  ///
  /// In es, this message translates to:
  /// **'Eliminar Noticia'**
  String get eliminarNoticia;

  /// No description provided for @confirmarEliminarNoticia.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que quieres eliminar esta noticia? No se puede deshacer.'**
  String get confirmarEliminarNoticia;

  /// No description provided for @miPerfil.
  ///
  /// In es, this message translates to:
  /// **'Mi Perfil'**
  String get miPerfil;

  /// No description provided for @noDatosPerfil.
  ///
  /// In es, this message translates to:
  /// **'No se han encontrado tus datos.'**
  String get noDatosPerfil;

  /// No description provided for @fechaNacimientoPerfil.
  ///
  /// In es, this message translates to:
  /// **'Fecha Nacimiento'**
  String get fechaNacimientoPerfil;

  /// No description provided for @rolClub.
  ///
  /// In es, this message translates to:
  /// **'Rol en el club'**
  String get rolClub;

  /// No description provided for @deportes.
  ///
  /// In es, this message translates to:
  /// **'Deportes'**
  String get deportes;

  /// No description provided for @modalidadesDeportista.
  ///
  /// In es, this message translates to:
  /// **'Modalidades:'**
  String get modalidadesDeportista;

  /// No description provided for @categoriaFavoritaLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría Favorita:'**
  String get categoriaFavoritaLabel;

  /// No description provided for @comparteCoche.
  ///
  /// In es, this message translates to:
  /// **'Comparte coche'**
  String get comparteCoche;

  /// No description provided for @comparteAlojamiento.
  ///
  /// In es, this message translates to:
  /// **'Comparte alojamiento'**
  String get comparteAlojamiento;

  /// No description provided for @disponible.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get disponible;

  /// No description provided for @misRedes.
  ///
  /// In es, this message translates to:
  /// **'Mis Redes'**
  String get misRedes;

  /// No description provided for @strava.
  ///
  /// In es, this message translates to:
  /// **'Strava'**
  String get strava;

  /// No description provided for @instagram.
  ///
  /// In es, this message translates to:
  /// **'Instagram'**
  String get instagram;

  /// No description provided for @tiendaProximamente.
  ///
  /// In es, this message translates to:
  /// **'Próximamente: Tienda del club'**
  String get tiendaProximamente;

  /// No description provided for @soloLetras.
  ///
  /// In es, this message translates to:
  /// **'Solo letras'**
  String get soloLetras;

  /// No description provided for @seleccionaCategoria.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una categoría'**
  String get seleccionaCategoria;

  /// No description provided for @guardarCambios.
  ///
  /// In es, this message translates to:
  /// **'Guardar Cambios'**
  String get guardarCambios;

  /// No description provided for @felizCumpleanosDialog.
  ///
  /// In es, this message translates to:
  /// **'¡Feliz cumpleaños! 🎂'**
  String get felizCumpleanosDialog;

  /// No description provided for @mensajeCumpleanosDialog.
  ///
  /// In es, this message translates to:
  /// **'Hoy es el cumpleaños de {nombre}.\n\n¡Felicítale y deséale lo mejor deportivamente!'**
  String mensajeCumpleanosDialog(String nombre);

  /// No description provided for @cerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get cerrar;

  /// No description provided for @datosCarrera.
  ///
  /// In es, this message translates to:
  /// **'{localidad} · {fecha}'**
  String datosCarrera(String localidad, String fecha);

  /// No description provided for @faltanDiasCumple.
  ///
  /// In es, this message translates to:
  /// **'Faltan {dias} días para su cumple'**
  String faltanDiasCumple(int dias);

  /// No description provided for @anadirProducto.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get anadirProducto;

  /// No description provided for @editarProducto.
  ///
  /// In es, this message translates to:
  /// **'Editar Producto'**
  String get editarProducto;

  /// No description provided for @nombreProducto.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombreProducto;

  /// No description provided for @descripcionProducto.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get descripcionProducto;

  /// No description provided for @precioProducto.
  ///
  /// In es, this message translates to:
  /// **'Precio (€)'**
  String get precioProducto;

  /// No description provided for @stockProducto.
  ///
  /// In es, this message translates to:
  /// **'Stock'**
  String get stockProducto;

  /// No description provided for @imagenUrlProducto.
  ///
  /// In es, this message translates to:
  /// **'URL de la imagen (opcional)'**
  String get imagenUrlProducto;

  /// No description provided for @tallasProducto.
  ///
  /// In es, this message translates to:
  /// **'Tallas (separadas por coma)'**
  String get tallasProducto;

  /// No description provided for @publicoProducto.
  ///
  /// In es, this message translates to:
  /// **'Público'**
  String get publicoProducto;

  /// No description provided for @tipoProducto.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get tipoProducto;

  /// No description provided for @activoProducto.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get activoProducto;

  /// No description provided for @publicoHombre.
  ///
  /// In es, this message translates to:
  /// **'Hombre'**
  String get publicoHombre;

  /// No description provided for @publicoMujer.
  ///
  /// In es, this message translates to:
  /// **'Mujer'**
  String get publicoMujer;

  /// No description provided for @publicoNinos.
  ///
  /// In es, this message translates to:
  /// **'Niños'**
  String get publicoNinos;

  /// No description provided for @publicoUnisex.
  ///
  /// In es, this message translates to:
  /// **'Unisex'**
  String get publicoUnisex;

  /// No description provided for @tipoCamisetas.
  ///
  /// In es, this message translates to:
  /// **'Camisetas'**
  String get tipoCamisetas;

  /// No description provided for @tipoPantalones.
  ///
  /// In es, this message translates to:
  /// **'Pantalones'**
  String get tipoPantalones;

  /// No description provided for @tipoAccesorios.
  ///
  /// In es, this message translates to:
  /// **'Accesorios'**
  String get tipoAccesorios;

  /// No description provided for @todosLosTipos.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get todosLosTipos;

  /// No description provided for @noHayProductos.
  ///
  /// In es, this message translates to:
  /// **'No hay productos.'**
  String get noHayProductos;

  /// No description provided for @noHayPedidos.
  ///
  /// In es, this message translates to:
  /// **'No hay pedidos.'**
  String get noHayPedidos;

  /// No description provided for @anadirAlCarrito.
  ///
  /// In es, this message translates to:
  /// **'Añadir al carrito'**
  String get anadirAlCarrito;

  /// No description provided for @agotado.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get agotado;

  /// No description provided for @miCarrito.
  ///
  /// In es, this message translates to:
  /// **'Mi Carrito'**
  String get miCarrito;

  /// No description provided for @carritoVacio.
  ///
  /// In es, this message translates to:
  /// **'Tu carrito está vacío.'**
  String get carritoVacio;

  /// No description provided for @tramitarPedido.
  ///
  /// In es, this message translates to:
  /// **'Tramitar Pedido'**
  String get tramitarPedido;

  /// No description provided for @checkout.
  ///
  /// In es, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @direccionEnvio.
  ///
  /// In es, this message translates to:
  /// **'Dirección de envío'**
  String get direccionEnvio;

  /// No description provided for @nombreCompleto.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get nombreCompleto;

  /// No description provided for @direccion.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get direccion;

  /// No description provided for @localidadEnvio.
  ///
  /// In es, this message translates to:
  /// **'Localidad'**
  String get localidadEnvio;

  /// No description provided for @codigoPostal.
  ///
  /// In es, this message translates to:
  /// **'Código Postal'**
  String get codigoPostal;

  /// No description provided for @telefono.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get telefono;

  /// No description provided for @metodoPago.
  ///
  /// In es, this message translates to:
  /// **'Método de pago'**
  String get metodoPago;

  /// No description provided for @bizum.
  ///
  /// In es, this message translates to:
  /// **'Bizum'**
  String get bizum;

  /// No description provided for @resumenPedido.
  ///
  /// In es, this message translates to:
  /// **'Resumen del pedido'**
  String get resumenPedido;

  /// No description provided for @confirmarPedido.
  ///
  /// In es, this message translates to:
  /// **'Confirmar pedido'**
  String get confirmarPedido;

  /// No description provided for @pagoPorBizum.
  ///
  /// In es, this message translates to:
  /// **'Pago por Bizum'**
  String get pagoPorBizum;

  /// No description provided for @hazUnBizumAlNumero.
  ///
  /// In es, this message translates to:
  /// **'Haz un Bizum al número:'**
  String get hazUnBizumAlNumero;

  /// No description provided for @importe.
  ///
  /// In es, this message translates to:
  /// **'Importe:'**
  String get importe;

  /// No description provided for @instruccionesBizum.
  ///
  /// In es, this message translates to:
  /// **'Una vez hecho el Bizum, pulsa \'Ya he pagado\'. El administrador verificará el pago y te avisará.'**
  String get instruccionesBizum;

  /// No description provided for @yaHePagado.
  ///
  /// In es, this message translates to:
  /// **'Ya he pagado'**
  String get yaHePagado;

  /// No description provided for @pedidoNumero.
  ///
  /// In es, this message translates to:
  /// **'Pedido #{numero}'**
  String pedidoNumero(String numero);

  /// No description provided for @estadoPedido.
  ///
  /// In es, this message translates to:
  /// **'Estado:'**
  String get estadoPedido;

  /// No description provided for @cambiarEstadoPedido.
  ///
  /// In es, this message translates to:
  /// **'Cambiar estado del pedido'**
  String get cambiarEstadoPedido;

  /// No description provided for @estadoPagado.
  ///
  /// In es, this message translates to:
  /// **'Pagado'**
  String get estadoPagado;

  /// No description provided for @estadoEnviado.
  ///
  /// In es, this message translates to:
  /// **'Enviado'**
  String get estadoEnviado;

  /// No description provided for @estadoEntregado.
  ///
  /// In es, this message translates to:
  /// **'Entregado'**
  String get estadoEntregado;

  /// No description provided for @estadoCancelado.
  ///
  /// In es, this message translates to:
  /// **'Cancelado'**
  String get estadoCancelado;

  /// No description provided for @misPedidos.
  ///
  /// In es, this message translates to:
  /// **'Mis pedidos'**
  String get misPedidos;

  /// No description provided for @verHistorialCompras.
  ///
  /// In es, this message translates to:
  /// **'Ver historial de compras'**
  String get verHistorialCompras;

  /// No description provided for @noTienesPedidos.
  ///
  /// In es, this message translates to:
  /// **'No tienes pedidos todavía.'**
  String get noTienesPedidos;

  /// No description provided for @esteDeportistaNoHaComprado.
  ///
  /// In es, this message translates to:
  /// **'Este deportista no ha realizado compras.'**
  String get esteDeportistaNoHaComprado;

  /// No description provided for @comprasDelDeportista.
  ///
  /// In es, this message translates to:
  /// **'Compras del Deportista'**
  String get comprasDelDeportista;

  /// No description provided for @administrarTienda.
  ///
  /// In es, this message translates to:
  /// **'Administrar Tienda'**
  String get administrarTienda;

  /// No description provided for @productos.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get productos;

  /// No description provided for @pedidos.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get pedidos;

  /// No description provided for @sonidos.
  ///
  /// In es, this message translates to:
  /// **'Sonidos'**
  String get sonidos;

  /// No description provided for @autorAnonimo.
  ///
  /// In es, this message translates to:
  /// **'Anónimo'**
  String get autorAnonimo;

  /// No description provided for @stock.
  ///
  /// In es, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @reportarBugMejora.
  ///
  /// In es, this message translates to:
  /// **'Reportar bug o mejora'**
  String get reportarBugMejora;

  /// No description provided for @ayudanosMejorarApp.
  ///
  /// In es, this message translates to:
  /// **'Ayúdanos a mejorar la app'**
  String get ayudanosMejorarApp;

  /// No description provided for @panelReportes.
  ///
  /// In es, this message translates to:
  /// **'Panel de reportes'**
  String get panelReportes;

  /// No description provided for @verReportesBugsMejoras.
  ///
  /// In es, this message translates to:
  /// **'Ver reportes de bugs y mejoras'**
  String get verReportesBugsMejoras;

  /// No description provided for @administracion.
  ///
  /// In es, this message translates to:
  /// **'Administración'**
  String get administracion;

  /// No description provided for @gestionUsuarios.
  ///
  /// In es, this message translates to:
  /// **'Gestión de usuarios'**
  String get gestionUsuarios;

  /// No description provided for @descripcionGestionUsuarios.
  ///
  /// In es, this message translates to:
  /// **'Ver, editar, cambiar rol o desactivar usuarios'**
  String get descripcionGestionUsuarios;

  /// No description provided for @logAuditoria.
  ///
  /// In es, this message translates to:
  /// **'Log de auditoría'**
  String get logAuditoria;

  /// No description provided for @descripcionLogAuditoria.
  ///
  /// In es, this message translates to:
  /// **'Ver quién hizo qué y cuándo'**
  String get descripcionLogAuditoria;

  /// No description provided for @asuntoContactoApp.
  ///
  /// In es, this message translates to:
  /// **'Contacto desde la App Groba Trail Race'**
  String get asuntoContactoApp;

  /// No description provided for @csvNombreCarrera.
  ///
  /// In es, this message translates to:
  /// **'Nombre Carrera'**
  String get csvNombreCarrera;

  /// No description provided for @csvFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get csvFecha;

  /// No description provided for @csvLocalidad.
  ///
  /// In es, this message translates to:
  /// **'Localidad'**
  String get csvLocalidad;

  /// No description provided for @csvEstado.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get csvEstado;

  /// No description provided for @textoCompartirCarreras.
  ///
  /// In es, this message translates to:
  /// **'Mis carreras - Groba Trail Race'**
  String get textoCompartirCarreras;

  /// No description provided for @rechazarCarrera.
  ///
  /// In es, this message translates to:
  /// **'Rechazar carrera'**
  String get rechazarCarrera;

  /// No description provided for @confirmarEliminarCarrera.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{nombre}\"?'**
  String confirmarEliminarCarrera(String nombre);

  /// No description provided for @vistaLista.
  ///
  /// In es, this message translates to:
  /// **'Vista lista'**
  String get vistaLista;

  /// No description provided for @vistaCalendario.
  ///
  /// In es, this message translates to:
  /// **'Vista calendario'**
  String get vistaCalendario;

  /// No description provided for @soloFavoritas.
  ///
  /// In es, this message translates to:
  /// **'Solo favoritas'**
  String get soloFavoritas;

  /// No description provided for @tallaUnica.
  ///
  /// In es, this message translates to:
  /// **'Única'**
  String get tallaUnica;

  /// No description provided for @errorCrearPedido.
  ///
  /// In es, this message translates to:
  /// **'Error al crear el pedido'**
  String get errorCrearPedido;

  /// No description provided for @deporteTrailRunning.
  ///
  /// In es, this message translates to:
  /// **'Trail Running'**
  String get deporteTrailRunning;

  /// No description provided for @deporteTriatlon.
  ///
  /// In es, this message translates to:
  /// **'Triatlón'**
  String get deporteTriatlon;

  /// No description provided for @deporteNatacion.
  ///
  /// In es, this message translates to:
  /// **'Natación'**
  String get deporteNatacion;

  /// No description provided for @deporteCiclismo.
  ///
  /// In es, this message translates to:
  /// **'Ciclismo'**
  String get deporteCiclismo;

  /// No description provided for @deporteBtt.
  ///
  /// In es, this message translates to:
  /// **'BTT'**
  String get deporteBtt;

  /// No description provided for @deporteAtletismo.
  ///
  /// In es, this message translates to:
  /// **'Atletismo'**
  String get deporteAtletismo;

  /// No description provided for @compartirCarreraTooltip.
  ///
  /// In es, this message translates to:
  /// **'Compartir carrera'**
  String get compartirCarreraTooltip;

  /// No description provided for @editarCarreraTooltip.
  ///
  /// In es, this message translates to:
  /// **'Editar carrera'**
  String get editarCarreraTooltip;

  /// No description provided for @organizadorLabel.
  ///
  /// In es, this message translates to:
  /// **'Organizador'**
  String get organizadorLabel;

  /// No description provided for @descripcionCarreraLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get descripcionCarreraLabel;

  /// No description provided for @distanciaLabel.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get distanciaLabel;

  /// No description provided for @detallePedido.
  ///
  /// In es, this message translates to:
  /// **'Detalle del pedido'**
  String get detallePedido;

  /// No description provided for @estadoPedidoTraducido.
  ///
  /// In es, this message translates to:
  /// **'{estado, select, pendiente {Pendiente} pagado {Pagado} enviado {Enviado} entregado {Entregado} cancelado {Cancelado} other {{estado}}}'**
  String estadoPedidoTraducido(String estado);

  /// No description provided for @desarrollador.
  ///
  /// In es, this message translates to:
  /// **'Desarrollador'**
  String get desarrollador;

  /// No description provided for @desactivarUsuario.
  ///
  /// In es, this message translates to:
  /// **'Desactivar usuario'**
  String get desactivarUsuario;

  /// No description provided for @activarUsuario.
  ///
  /// In es, this message translates to:
  /// **'Activar usuario'**
  String get activarUsuario;

  /// No description provided for @confirmarDesactivarUsuario.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres desactivar a {nombre}? No podrá iniciar sesión hasta que lo reactives.'**
  String confirmarDesactivarUsuario(String nombre);

  /// No description provided for @confirmarActivarUsuario.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres reactivar a {nombre}?'**
  String confirmarActivarUsuario(String nombre);

  /// No description provided for @usuarioDesactivado.
  ///
  /// In es, this message translates to:
  /// **'Usuario desactivado'**
  String get usuarioDesactivado;

  /// No description provided for @usuarioActivado.
  ///
  /// In es, this message translates to:
  /// **'Usuario activado'**
  String get usuarioActivado;

  /// No description provided for @objetivos.
  ///
  /// In es, this message translates to:
  /// **'Objetivos'**
  String get objetivos;

  /// No description provided for @inscrito.
  ///
  /// In es, this message translates to:
  /// **'Inscrito'**
  String get inscrito;

  /// No description provided for @interesado.
  ///
  /// In es, this message translates to:
  /// **'Interesado'**
  String get interesado;

  /// No description provided for @historialActividad.
  ///
  /// In es, this message translates to:
  /// **'Historial de actividad'**
  String get historialActividad;

  /// No description provided for @errorCargarHistorial.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el historial'**
  String get errorCargarHistorial;

  /// No description provided for @fechaRegistro.
  ///
  /// In es, this message translates to:
  /// **'Fecha de registro'**
  String get fechaRegistro;

  /// No description provided for @ultimaSesion.
  ///
  /// In es, this message translates to:
  /// **'Última sesión'**
  String get ultimaSesion;

  /// No description provided for @numeroCarrerasHistorial.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguna carrera} =1{1 carrera} other{{count} carreras}}'**
  String numeroCarrerasHistorial(int count);

  /// No description provided for @numeroPedidosHistorial.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ningún pedido} =1{1 pedido} other{{count} pedidos}}'**
  String numeroPedidosHistorial(int count);

  /// No description provided for @verCompras.
  ///
  /// In es, this message translates to:
  /// **'Ver compras'**
  String get verCompras;

  /// No description provided for @usuarioDesactivadoAviso.
  ///
  /// In es, this message translates to:
  /// **'Este usuario está desactivado y no puede iniciar sesión.'**
  String get usuarioDesactivadoAviso;

  /// No description provided for @rolTraducido.
  ///
  /// In es, this message translates to:
  /// **'{rol, select, usuario {Usuario} administrador {Administrador} superAdministrador {Superadministrador} desarrollador {Desarrollador} other {{rol}}}'**
  String rolTraducido(String rol);

  /// No description provided for @opcional.
  ///
  /// In es, this message translates to:
  /// **'opcional'**
  String get opcional;

  /// No description provided for @buscarUsuariosHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, localidad o email...'**
  String get buscarUsuariosHint;

  /// No description provided for @noUsuariosFiltros.
  ///
  /// In es, this message translates to:
  /// **'No hay usuarios con esos filtros'**
  String get noUsuariosFiltros;

  /// No description provided for @verFicha.
  ///
  /// In es, this message translates to:
  /// **'Ver ficha'**
  String get verFicha;

  /// No description provided for @desactivar.
  ///
  /// In es, this message translates to:
  /// **'Desactivar'**
  String get desactivar;

  /// No description provided for @activar.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get activar;

  /// No description provided for @errorCambiarRol.
  ///
  /// In es, this message translates to:
  /// **'Error al cambiar el rol'**
  String get errorCambiarRol;

  /// No description provided for @errorCambiarEstadoUsuario.
  ///
  /// In es, this message translates to:
  /// **'Error al cambiar el estado del usuario'**
  String get errorCambiarEstadoUsuario;

  /// No description provided for @cambiarRolDe.
  ///
  /// In es, this message translates to:
  /// **'Cambiar rol de {nombre}'**
  String cambiarRolDe(String nombre);

  /// No description provided for @rolCambiadoA.
  ///
  /// In es, this message translates to:
  /// **'Rol cambiado a {rol} para {nombre}'**
  String rolCambiadoA(String rol, String nombre);

  /// No description provided for @compartir.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get compartir;

  /// No description provided for @filtroCarrera.
  ///
  /// In es, this message translates to:
  /// **'Carrera'**
  String get filtroCarrera;

  /// No description provided for @filtroUsuario.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get filtroUsuario;

  /// No description provided for @filtroPedido.
  ///
  /// In es, this message translates to:
  /// **'Pedido'**
  String get filtroPedido;

  /// No description provided for @noRegistrosAuditoria.
  ///
  /// In es, this message translates to:
  /// **'No hay registros de auditoría'**
  String get noRegistrosAuditoria;

  /// No description provided for @inicioSesionTitulo.
  ///
  /// In es, this message translates to:
  /// **'Inicio de sesión'**
  String get inicioSesionTitulo;

  /// No description provided for @correoElectronico.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get correoElectronico;

  /// No description provided for @camposObligatorios.
  ///
  /// In es, this message translates to:
  /// **'Debes rellenar todos los campos'**
  String get camposObligatorios;

  /// No description provided for @correoFormatoInvalido.
  ///
  /// In es, this message translates to:
  /// **'El correo no tiene un formato válido'**
  String get correoFormatoInvalido;

  /// No description provided for @passwordMinimoCaracteres.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 6 caracteres'**
  String get passwordMinimoCaracteres;

  /// No description provided for @cuentaNoExisteCorreo.
  ///
  /// In es, this message translates to:
  /// **'No existe ninguna cuenta con ese correo'**
  String get cuentaNoExisteCorreo;

  /// No description provided for @passwordIncorrecta.
  ///
  /// In es, this message translates to:
  /// **'Contraseña incorrecta'**
  String get passwordIncorrecta;

  /// No description provided for @cuentaDeshabilitada.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta ha sido deshabilitada'**
  String get cuentaDeshabilitada;

  /// No description provided for @demasiadosIntentos.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Inténtalo más tarde'**
  String get demasiadosIntentos;

  /// No description provided for @sinConexionInternet.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet'**
  String get sinConexionInternet;

  /// No description provided for @errorInesperadoInicioSesion.
  ///
  /// In es, this message translates to:
  /// **'Error inesperado al iniciar sesión'**
  String get errorInesperadoInicioSesion;

  /// No description provided for @editarCarrera.
  ///
  /// In es, this message translates to:
  /// **'Editar carrera'**
  String get editarCarrera;

  /// No description provided for @carreraActualizadaCorrectamente.
  ///
  /// In es, this message translates to:
  /// **'Carrera actualizada correctamente'**
  String get carreraActualizadaCorrectamente;

  /// No description provided for @formatoImagenNoValido.
  ///
  /// In es, this message translates to:
  /// **'Formato de imagen no válido'**
  String get formatoImagenNoValido;

  /// No description provided for @panelReportesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Panel de reportes'**
  String get panelReportesTitulo;

  /// No description provided for @filtroTodosReportes.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filtroTodosReportes;

  /// No description provided for @estadoPendienteReporte.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get estadoPendienteReporte;

  /// No description provided for @estadoEnProcesoReporte.
  ///
  /// In es, this message translates to:
  /// **'En proceso'**
  String get estadoEnProcesoReporte;

  /// No description provided for @estadoResueltoReporte.
  ///
  /// In es, this message translates to:
  /// **'Resuelto'**
  String get estadoResueltoReporte;

  /// No description provided for @noHayReportes.
  ///
  /// In es, this message translates to:
  /// **'No hay reportes'**
  String get noHayReportes;

  /// No description provided for @eliminarReporteTitulo.
  ///
  /// In es, this message translates to:
  /// **'Eliminar reporte'**
  String get eliminarReporteTitulo;

  /// No description provided for @confirmarEliminarReporte.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro? Esta acción no se puede deshacer.'**
  String get confirmarEliminarReporte;

  /// No description provided for @tipoBugReporte.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get tipoBugReporte;

  /// No description provided for @tipoMejoraReporte.
  ///
  /// In es, this message translates to:
  /// **'Mejora'**
  String get tipoMejoraReporte;

  /// No description provided for @emailReporteLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get emailReporteLabel;

  /// No description provided for @versionReporteLabel.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get versionReporteLabel;

  /// No description provided for @registroTitulo.
  ///
  /// In es, this message translates to:
  /// **'Registro'**
  String get registroTitulo;

  /// No description provided for @nombreLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombreLabel;

  /// No description provided for @apellidosLabel.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get apellidosLabel;

  /// No description provided for @confirmarContrasenaLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmarContrasenaLabel;

  /// No description provided for @introduceNombre.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu nombre'**
  String get introduceNombre;

  /// No description provided for @nombreDemasiadoCorto.
  ///
  /// In es, this message translates to:
  /// **'El nombre es demasiado corto'**
  String get nombreDemasiadoCorto;

  /// No description provided for @introduceApellidos.
  ///
  /// In es, this message translates to:
  /// **'Introduce tus apellidos'**
  String get introduceApellidos;

  /// No description provided for @apellidosDemasiadoCortos.
  ///
  /// In es, this message translates to:
  /// **'Los apellidos son demasiado cortos'**
  String get apellidosDemasiadoCortos;

  /// No description provided for @introduceCorreo.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu correo electrónico'**
  String get introduceCorreo;

  /// No description provided for @introduceContrasena.
  ///
  /// In es, this message translates to:
  /// **'Introduce una contraseña'**
  String get introduceContrasena;

  /// No description provided for @confirmaContrasena.
  ///
  /// In es, this message translates to:
  /// **'Confirma la contraseña'**
  String get confirmaContrasena;

  /// No description provided for @contrasenasNoCoinciden.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get contrasenasNoCoinciden;

  /// No description provided for @cuentaYaExisteCorreo.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con ese correo'**
  String get cuentaYaExisteCorreo;

  /// No description provided for @contrasenaDebil.
  ///
  /// In es, this message translates to:
  /// **'La contraseña es demasiado débil'**
  String get contrasenaDebil;

  /// No description provided for @registroNoHabilitado.
  ///
  /// In es, this message translates to:
  /// **'El registro no está habilitado. Contacta con el club'**
  String get registroNoHabilitado;

  /// No description provided for @errorInesperadoRegistrarUsuario.
  ///
  /// In es, this message translates to:
  /// **'Error inesperado al registrar el usuario'**
  String get errorInesperadoRegistrarUsuario;

  /// No description provided for @reportarBugMejoraTitulo.
  ///
  /// In es, this message translates to:
  /// **'Reportar bug o mejora'**
  String get reportarBugMejoraTitulo;

  /// No description provided for @tipoReporte.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get tipoReporte;

  /// No description provided for @opcionBugReporte.
  ///
  /// In es, this message translates to:
  /// **'Bug'**
  String get opcionBugReporte;

  /// No description provided for @opcionMejoraReporte.
  ///
  /// In es, this message translates to:
  /// **'Mejora'**
  String get opcionMejoraReporte;

  /// No description provided for @descripcionReporte.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get descripcionReporte;

  /// No description provided for @describeBugMejora.
  ///
  /// In es, this message translates to:
  /// **'Describe el bug o la mejora'**
  String get describeBugMejora;

  /// No description provided for @descripcionReporteCorta.
  ///
  /// In es, this message translates to:
  /// **'La descripción es demasiado corta'**
  String get descripcionReporteCorta;

  /// No description provided for @emailReporteOpcional.
  ///
  /// In es, this message translates to:
  /// **'Email (opcional)'**
  String get emailReporteOpcional;

  /// No description provided for @podemosResponderte.
  ///
  /// In es, this message translates to:
  /// **'Para que podamos responderte'**
  String get podemosResponderte;

  /// No description provided for @capturaPantallaOpcional.
  ///
  /// In es, this message translates to:
  /// **'Captura de pantalla (opcional)'**
  String get capturaPantallaOpcional;

  /// No description provided for @seleccionarImagenReporte.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar imagen'**
  String get seleccionarImagenReporte;

  /// No description provided for @cambiarImagenReporte.
  ///
  /// In es, this message translates to:
  /// **'Cambiar imagen'**
  String get cambiarImagenReporte;

  /// No description provided for @enviarReporte.
  ///
  /// In es, this message translates to:
  /// **'Enviar reporte'**
  String get enviarReporte;

  /// No description provided for @graciasReporteEnviado.
  ///
  /// In es, this message translates to:
  /// **'¡Gracias! Reporte enviado'**
  String get graciasReporteEnviado;

  /// No description provided for @errorEnviarReporte.
  ///
  /// In es, this message translates to:
  /// **'Error al enviar'**
  String get errorEnviarReporte;

  /// No description provided for @compartidoDesdeGrobaTrail.
  ///
  /// In es, this message translates to:
  /// **'Compartido desde Groba Trail Team'**
  String get compartidoDesdeGrobaTrail;

  /// No description provided for @asuntoCompartirCarrera.
  ///
  /// In es, this message translates to:
  /// **'Carrera: {nombre}'**
  String asuntoCompartirCarrera(Object nombre);

  /// No description provided for @verDetalleCompleto.
  ///
  /// In es, this message translates to:
  /// **'Ver detalle completo'**
  String get verDetalleCompleto;

  /// No description provided for @obligatorio.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get obligatorio;

  /// No description provided for @seleccionarPais.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un país'**
  String get seleccionarPais;

  /// No description provided for @seleccionarProvincia.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una provincia'**
  String get seleccionarProvincia;

  /// No description provided for @formatoUrlNoValido.
  ///
  /// In es, this message translates to:
  /// **'Formato de URL no válido'**
  String get formatoUrlNoValido;

  /// No description provided for @espana.
  ///
  /// In es, this message translates to:
  /// **'España'**
  String get espana;

  /// No description provided for @enlaceDescargaNoValido.
  ///
  /// In es, this message translates to:
  /// **'Enlace de descarga no válido'**
  String get enlaceDescargaNoValido;

  /// No description provided for @noSePudoAbrirEnlaceDescarga.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace de descarga'**
  String get noSePudoAbrirEnlaceDescarga;

  /// No description provided for @nuevaVersionDisponible.
  ///
  /// In es, this message translates to:
  /// **'Nueva versión disponible'**
  String get nuevaVersionDisponible;

  /// No description provided for @actualizacionListaDescargar.
  ///
  /// In es, this message translates to:
  /// **'Hay una actualización lista para descargar (v{nuevaVersion}). Tu versión actual es la v{versionActual}.'**
  String actualizacionListaDescargar(String nuevaVersion, String versionActual);

  /// No description provided for @masTarde.
  ///
  /// In es, this message translates to:
  /// **'Más tarde'**
  String get masTarde;

  /// No description provided for @descargarApk.
  ///
  /// In es, this message translates to:
  /// **'Descargar APK'**
  String get descargarApk;

  /// No description provided for @noHayEventosEsteDia.
  ///
  /// In es, this message translates to:
  /// **'No hay eventos este día'**
  String get noHayEventosEsteDia;

  /// No description provided for @quitarDeFavoritos.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get quitarDeFavoritos;

  /// No description provided for @anadirAFavoritos.
  ///
  /// In es, this message translates to:
  /// **'Añadir a favoritos'**
  String get anadirAFavoritos;

  /// No description provided for @sonidosSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Reproducir sonidos al completar acciones'**
  String get sonidosSubtitulo;

  /// No description provided for @comentariosCarrera.
  ///
  /// In es, this message translates to:
  /// **'Comentarios de la carrera'**
  String get comentariosCarrera;

  /// No description provided for @escribeMensaje.
  ///
  /// In es, this message translates to:
  /// **'Escribe un mensaje (máx. 280 caracteres)...'**
  String get escribeMensaje;

  /// No description provided for @noHayComentarios.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay comentarios. ¡Sé el primero en escribir!'**
  String get noHayComentarios;

  /// No description provided for @confirmarBorrarMensaje.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres borrar este mensaje?'**
  String get confirmarBorrarMensaje;

  /// No description provided for @noHayProductosCategoria.
  ///
  /// In es, this message translates to:
  /// **'No hay productos disponibles en esta categoría.'**
  String get noHayProductosCategoria;

  /// No description provided for @detalleProducto.
  ///
  /// In es, this message translates to:
  /// **'Detalle del producto'**
  String get detalleProducto;

  /// No description provided for @tallasDisponibles.
  ///
  /// In es, this message translates to:
  /// **'Tallas disponibles:'**
  String get tallasDisponibles;

  /// No description provided for @stockUnidades.
  ///
  /// In es, this message translates to:
  /// **'Stock: {stock} unidades'**
  String stockUnidades(int stock);

  /// No description provided for @seleccionaTalla.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una talla'**
  String get seleccionaTalla;

  /// No description provided for @productoAnadido.
  ///
  /// In es, this message translates to:
  /// **'{nombre} añadido al carrito'**
  String productoAnadido(String nombre);

  /// No description provided for @total.
  ///
  /// In es, this message translates to:
  /// **'Total:'**
  String get total;

  /// No description provided for @estadoCambiadoA.
  ///
  /// In es, this message translates to:
  /// **'Estado cambiado a {estado}'**
  String estadoCambiadoA(String estado);

  /// No description provided for @informacionPedido.
  ///
  /// In es, this message translates to:
  /// **'Información del pedido'**
  String get informacionPedido;

  /// No description provided for @fechaPedido.
  ///
  /// In es, this message translates to:
  /// **'Fecha:'**
  String get fechaPedido;

  /// No description provided for @metodoPagoLabel.
  ///
  /// In es, this message translates to:
  /// **'Método de pago:'**
  String get metodoPagoLabel;

  /// No description provided for @productosLabel.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get productosLabel;

  /// No description provided for @seleccionaPublicoTipo.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos un público y un tipo'**
  String get seleccionaPublicoTipo;

  /// No description provided for @errorGuardarProducto.
  ///
  /// In es, this message translates to:
  /// **'Error al guardar: '**
  String get errorGuardarProducto;

  /// No description provided for @pedidosPendientes.
  ///
  /// In es, this message translates to:
  /// **'{count} pendientes'**
  String pedidosPendientes(int count);

  /// No description provided for @tallaLabel.
  ///
  /// In es, this message translates to:
  /// **'Talla: {talla} · {cantidad} x {precio} €'**
  String tallaLabel(String talla, int cantidad, String precio);

  /// No description provided for @errorCargarComentarios.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar los comentarios: '**
  String get errorCargarComentarios;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'gl', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'gl':
      return AppLocalizationsGl();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
