// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get nombreApp => 'Groba Trail Race';

  @override
  String get lema => 'The summit isn\'t given, it\'s conquered step by step.';

  @override
  String get error => 'Error';

  @override
  String get bienvenido => 'Welcome';

  @override
  String get usuarioAnonimo => 'User';

  @override
  String get guardar => 'Save';

  @override
  String get poweredBy => 'Powered by Dani Castro';

  @override
  String get inicio => 'Home';

  @override
  String get carreras => 'Races';

  @override
  String get noticias => 'News';

  @override
  String get ajustes => 'Settings';

  @override
  String get inscritos => 'Registered';

  @override
  String get tienda => 'Store';

  @override
  String get acercaDe => 'About';

  @override
  String get cerrarSesion => 'Log out';

  @override
  String get deportistas => 'Athletes';

  @override
  String felizCumpleanos(String nombre) {
    return 'Happy birthday, $nombre! 🎂';
  }

  @override
  String get mensajeCumpleanos =>
      'From Groba Trail Team we wish you a happy birthday and the best in sports.';

  @override
  String get categoriaFavoritaLabelFiltro => 'Favourite category: ';

  @override
  String get comparteCocheFiltro => 'Carpool';

  @override
  String get comparteAlojamientoFiltro => 'Share accommodation';

  @override
  String get ordenarPor => 'Sort by: ';

  @override
  String get masParticipaciones => 'Most participations';

  @override
  String get menosParticipaciones => 'Fewest participations';

  @override
  String get nombreAsc => 'Name (A-Z)';

  @override
  String get nombreDesc => 'Name (Z-A)';

  @override
  String get edadAsc => 'Youngest first';

  @override
  String get edadDesc => 'Oldest first';

  @override
  String get categoriaAsc => 'Category (A-Z)';

  @override
  String get categoriaDesc => 'Category (Z-A)';

  @override
  String get todas => 'All';

  @override
  String get proximasCarreras => '🏃 Upcoming club races';

  @override
  String get calendarioCarreras => '📅 Race calendar';

  @override
  String get verTodas => 'See all →';

  @override
  String get avisoNoticia => 'New article';

  @override
  String get noHayCarreras => 'No races in the calendar.';

  @override
  String get sinIntrepidos => 'No intrepids';

  @override
  String get inscritosLabel => 'registered';

  @override
  String get interesadosLabel => 'interested';

  @override
  String get errorCargarFrase => 'Error loading Benito\'s quote: ';

  @override
  String get sinCompaneros => 'No teammates';

  @override
  String get sinCompanerosInscritos =>
      'No teammates registered for any race yet.';

  @override
  String get crearCuenta => 'Create account';

  @override
  String get nombreDeportista => 'Name';

  @override
  String get apellidosDeportista => 'Surname';

  @override
  String get correo => 'Email';

  @override
  String get localidadDeportista => 'City';

  @override
  String get fechaNacimientoDeportista => 'Date of birth';

  @override
  String get seleccionarFechaDeportista => 'Select date';

  @override
  String get categoriaFavorita => 'Favourite category';

  @override
  String get seleccionaEspecialidad => 'Select your specialty';

  @override
  String get contrasena => 'Password';

  @override
  String get confirmarContrasena => 'Confirm password';

  @override
  String get errorRegistrarUsuario => 'Error registering user';

  @override
  String get errorInesperado => 'Unexpected error: ';

  @override
  String get campoObligatorio => 'Required';

  @override
  String get errorNumeros => 'Cannot contain numbers';

  @override
  String get errorEmail => 'Invalid format';

  @override
  String get errorPasswordCorta => 'Minimum 6 characters';

  @override
  String get errorPasswordNoCoincide => 'Passwords do not match';

  @override
  String get iniciarSesion => 'Log In';

  @override
  String get ingresar => 'Enter';

  @override
  String get correoLogin => 'Email';

  @override
  String get contrasenaLogin => 'Password';

  @override
  String get errorIniciarSesion => 'Error logging in';

  @override
  String get nuevaCarrera => 'New race';

  @override
  String get aquiCrearemosCarreras => 'Here we will create the races';

  @override
  String get nombreCarrera => 'Name';

  @override
  String get fechaCarrera => 'Date';

  @override
  String get localidadCarrera => 'City';

  @override
  String get provincia => 'Province';

  @override
  String get pais => 'Country';

  @override
  String get organizador => 'Organizer';

  @override
  String get webOficial => 'Official website';

  @override
  String get descripcion => 'Description';

  @override
  String get seleccionarFechaCarrera => 'Select date';

  @override
  String get carreraGuardadaCorrectamente => 'Race saved successfully';

  @override
  String get modalidades => 'Categories';

  @override
  String get anadirModalidad => 'Add category';

  @override
  String get nombreModalidadOpcional => 'Category name (optional)';

  @override
  String get kilometros => 'Kilometers';

  @override
  String get desnivelPositivo => 'Elevation gain';

  @override
  String get guardarModalidad => 'Save category';

  @override
  String get competiciones => 'Competitions';

  @override
  String get itra => 'ITRA';

  @override
  String get utmb => 'UTMB';

  @override
  String get campeonatoGalicia => 'Galician Championship';

  @override
  String get campeonatoEspana => 'Spanish Championship';

  @override
  String get errorCamposCarrera => 'You must fill in all race fields.';

  @override
  String get errorCamposModalidad =>
      'You must select kilometers and elevation gain.';

  @override
  String get campeonatoGaliciaTrail => 'Galician Trail Running Championship';

  @override
  String get campeonatoEspanaTrail => 'Spanish Trail Running Championship';

  @override
  String get campeonatoGaliciaMontana => 'Galician Mountain Championship';

  @override
  String get campeonatoEspanaMontana => 'Spanish Mountain Championship';

  @override
  String get anadirBanner => 'Add Banner (Optional)';

  @override
  String get errorWebFormato =>
      'The official website must start with http:// or https://';

  @override
  String get carreraGuardadaPublicada => 'Race saved and published.';

  @override
  String get propuestaEnviada =>
      'Proposal sent. An administrator will review it.';

  @override
  String get anadirCarrera => 'Add race';

  @override
  String get noHayCarrerasDisponibles => 'No races available';

  @override
  String get errorCargarCarreras => 'Error loading races';

  @override
  String get carrerasInscritos => 'Races with registrations';

  @override
  String get pendientesAprobacion => 'Pending approval';

  @override
  String get calendarioOficial => 'Official calendar';

  @override
  String get buscarCarrera => 'Search by name, city...';

  @override
  String get noCarrerasFiltros => 'No races match the filters or search.';

  @override
  String get cargarMasCarreras => 'Load more races';

  @override
  String get noHayMasCarreras => 'No more races available.';

  @override
  String get apuntados => 'Registered:';

  @override
  String get nadieApuntado => 'No one has registered yet.';

  @override
  String get verInformacion => 'View information';

  @override
  String get filtroCompeticion => 'Competition';

  @override
  String get filtroGeografia => 'Geography';

  @override
  String get filtroDistancia => 'Distance';

  @override
  String get filtroTodas => 'All';

  @override
  String get filtroItra => 'ITRA';

  @override
  String get filtroUtmb => 'UTMB';

  @override
  String get filtroGallegaTrail => 'Galician Trail';

  @override
  String get filtroGallegaMontana => 'Galician Mountain';

  @override
  String get filtroEspanaTrail => 'Spain Trail';

  @override
  String get filtroEspanaMontana => 'Spain Mountain';

  @override
  String get filtroPontevedra => 'Pontevedra';

  @override
  String get filtroACoruna => 'A Coruña';

  @override
  String get filtroOurense => 'Ourense';

  @override
  String get filtroLugo => 'Lugo';

  @override
  String get filtroRestoEspana => 'Rest of Spain';

  @override
  String get filtroPortugal => 'Portugal';

  @override
  String get filtroExtranjero => 'Abroad';

  @override
  String get filtroKilometroVertical => 'Vertical Kilometer';

  @override
  String get filtroTrailCorto => 'Short Trail';

  @override
  String get filtroTrailMedio => 'Medium Trail';

  @override
  String get filtroMaratonMontana => 'Mountain Marathon';

  @override
  String get filtroTrailLargo => 'Long Trail';

  @override
  String get filtroUltraMedium => 'Ultra Medium';

  @override
  String get filtroUltraLong => 'Ultra Long';

  @override
  String get filtroUltraXL => 'Ultra XL';

  @override
  String get miCuenta => 'My Account';

  @override
  String get editarPerfil => 'Edit Profile';

  @override
  String get editarPerfilSubtitulo => 'Change your photo, city and preferences';

  @override
  String get cambiarContrasena => 'Change Password';

  @override
  String get cambiarContrasenaSubtitulo => 'Receive an email to reset it';

  @override
  String get cerrarSesionSubtitulo => 'Exit the application';

  @override
  String get preferencias => 'Preferences';

  @override
  String get modoOscuro => 'Dark Mode';

  @override
  String get modoOscuroSubtitulo => 'Change the app\'s appearance';

  @override
  String get notificaciones => 'Notifications';

  @override
  String get notificacionesSubtitulo => 'Alerts for new races';

  @override
  String get idioma => 'Language';

  @override
  String get idiomaSubtitulo => 'English';

  @override
  String get datosSoporte => 'Data & Support';

  @override
  String get exportarDatos => 'Export my data';

  @override
  String get exportarDatosSubtitulo => 'Download race history (CSV)';

  @override
  String get contacto => 'Contact';

  @override
  String get contactoSubtitulo => 'Send an email to the club';

  @override
  String get sobreApp => 'About the App';

  @override
  String get appDescripcion =>
      'The club\'s official app to manage our race calendar. Check available races first-hand, find out which teammates are registered or interested in each one, and organize yourselves to share a car, accommodation or training. The whole club calendar, in your pocket.';

  @override
  String get versionApp => 'Version 1.0.0 - Developed by Dani Castro';

  @override
  String get reportarError => 'Report an error or suggestion';

  @override
  String get feedbackAsunto => 'Groba Trail Team App Feedback';

  @override
  String get feedbackCuerpo =>
      'Hello, I would like to report the following:\n\n';

  @override
  String get notificacionesActivadas => 'Notifications enabled';

  @override
  String get notificacionesDesactivadas => 'Notifications disabled';

  @override
  String get correoRestablecimiento =>
      'Reset email sent. Please check your inbox.';

  @override
  String get noCarrerasExportar => 'You have no registered races to export.';

  @override
  String get errorExportar => 'Error exporting: ';

  @override
  String get errorModoOscuro => 'Dark mode in development...';

  @override
  String get errorIdioma => 'Language change in development...';

  @override
  String get errorCargarPerfil => 'Error loading profile: ';

  @override
  String get deportistasClub => 'Club Athletes';

  @override
  String get buscarDeportista => 'Search by name...';

  @override
  String get noHayDeportistas => 'No registered athletes.';

  @override
  String get noResultados => 'No results found.';

  @override
  String get fechaLabel => 'Date:';

  @override
  String get distanciasDesniveles => 'Distances and elevation gains:';

  @override
  String get companerosApuntados => 'Registered teammates:';

  @override
  String get inscribirmeOficialmente => 'Register officially';

  @override
  String get meInteresaNoOficial => 'I\'m interested (unofficial)';

  @override
  String get estasInscritoOficialmente => 'You are officially registered';

  @override
  String get marcadoComoInteresado => 'Marked as interested';

  @override
  String get cancelarInscripcionInteres => 'Cancel registration / interest';

  @override
  String get cancelarInscripcion => 'Cancel registration';

  @override
  String get confirmarCancelarInscripcion =>
      'Are you sure you want to delete your registration/interest in this race?';

  @override
  String get no => 'No';

  @override
  String get siCancelar => 'Yes, cancel';

  @override
  String get teHasInscrito => 'You are registered!';

  @override
  String get errorAlias => 'Error getting alias: ';

  @override
  String get deportesQuePracticas => 'Sports you practice';

  @override
  String get stravaUrlLabel => 'Strava (URL)';

  @override
  String get instagramUrlLabel => 'Instagram (URL)';

  @override
  String get utmbUrlLabel => 'UTMB / ITRA (URL)';

  @override
  String get logisticaCarreras => 'Race logistics';

  @override
  String get comparteCocheLabel => 'Available to carpool';

  @override
  String get comparteAlojamientoLabel => 'Available to share accommodation';

  @override
  String get debesRellenarTodos => 'You must fill in all fields';

  @override
  String get perfilActualizado => 'Profile updated successfully';

  @override
  String get errorGuardar => 'Error saving: ';

  @override
  String get errorSubirImagen => 'Error uploading image.';

  @override
  String get cancelar => 'Cancel';

  @override
  String get aceptar => 'Accept';

  @override
  String get stravaPlaceholder => 'https://strava.com/athletes/...';

  @override
  String get instagramPlaceholder => 'https://instagram.com/...';

  @override
  String get utmbPlaceholder => 'https://utmb.world/...';

  @override
  String get fichaDeportista => 'Athlete Profile';

  @override
  String get cumpleanos => 'Birthday';

  @override
  String get hoyEsSuCumple => 'Today is their birthday! 🎂';

  @override
  String get errorAbrirEnlace => 'Could not open link: ';

  @override
  String get gestionarRol => 'Manage Role';

  @override
  String get cambiarRol => 'Change Role';

  @override
  String get usuarioLabel => 'User';

  @override
  String get administradorLabel => 'Administrator';

  @override
  String get superAdministradorLabel => 'Super Administrator';

  @override
  String get rolCambiadoA => 'Role changed to ';

  @override
  String get noHayNoticias => 'No news published yet.';

  @override
  String get cargarMasNoticias => 'Load more news';

  @override
  String get nuevaNoticia => 'New Article';

  @override
  String get editarNoticia => 'Edit Article';

  @override
  String get tituloNoticia => 'Title';

  @override
  String get contenidoNoticia => 'Content';

  @override
  String get publicar => 'Publish';

  @override
  String get editar => 'Edit';

  @override
  String get eliminar => 'Delete';

  @override
  String get eliminarNoticia => 'Delete Article';

  @override
  String get confirmarEliminarNoticia =>
      'Are you sure you want to delete this article? This cannot be undone.';

  @override
  String get miPerfil => 'My Profile';

  @override
  String get noDatosPerfil => 'Your data could not be found.';

  @override
  String get fechaNacimientoPerfil => 'Date of Birth';

  @override
  String get rolClub => 'Club Role';

  @override
  String get deportes => 'Sports';

  @override
  String get modalidadesDeportista => 'Categories:';

  @override
  String get categoriaFavoritaLabel => 'Favourite Category:';

  @override
  String get comparteCoche => 'Carpools';

  @override
  String get comparteAlojamiento => 'Shares accommodation';

  @override
  String get disponible => 'Available';

  @override
  String get misRedes => 'My Networks';

  @override
  String get strava => 'Strava';

  @override
  String get instagram => 'Instagram';

  @override
  String get tiendaProximamente => 'Coming soon: Club Store';

  @override
  String get soloLetras => 'Letters only';

  @override
  String get seleccionaCategoria => 'Select a category';

  @override
  String get guardarCambios => 'Save Changes';

  @override
  String get felizCumpleanosDialog => 'Happy birthday! 🎂';

  @override
  String mensajeCumpleanosDialog(String nombre) {
    return 'Today is $nombre\'s birthday.\n\nWish them all the best in sports!';
  }

  @override
  String get cerrar => 'Close';

  @override
  String datosCarrera(String localidad, String fecha) {
    return '$localidad · $fecha';
  }

  @override
  String faltanDiasCumple(int dias) {
    return 'There are $dias days left until their birthday';
  }

  @override
  String get anadirProducto => 'Add product';

  @override
  String get editarProducto => 'Edit Product';

  @override
  String get nombreProducto => 'Name';

  @override
  String get descripcionProducto => 'Description';

  @override
  String get precioProducto => 'Price (€)';

  @override
  String get stockProducto => 'Stock';

  @override
  String get imagenUrlProducto => 'Image URL (optional)';

  @override
  String get tallasProducto => 'Sizes (comma separated)';

  @override
  String get publicoProducto => 'Audience';

  @override
  String get tipoProducto => 'Type';

  @override
  String get activoProducto => 'Active';

  @override
  String get publicoHombre => 'Men';

  @override
  String get publicoMujer => 'Women';

  @override
  String get publicoNinos => 'Kids';

  @override
  String get publicoUnisex => 'Unisex';

  @override
  String get tipoCamisetas => 'T-shirts';

  @override
  String get tipoPantalones => 'Trousers';

  @override
  String get tipoAccesorios => 'Accessories';

  @override
  String get todosLosTipos => 'All';

  @override
  String get noHayProductos => 'No products.';

  @override
  String get noHayPedidos => 'No orders.';

  @override
  String get anadirAlCarrito => 'Add to cart';

  @override
  String get agotado => 'Out of stock';

  @override
  String get miCarrito => 'My Cart';

  @override
  String get carritoVacio => 'Your cart is empty.';

  @override
  String get tramitarPedido => 'Checkout';

  @override
  String get checkout => 'Checkout';

  @override
  String get direccionEnvio => 'Shipping address';

  @override
  String get nombreCompleto => 'Full name';

  @override
  String get direccion => 'Address';

  @override
  String get localidadEnvio => 'City';

  @override
  String get codigoPostal => 'Postal Code';

  @override
  String get telefono => 'Phone';

  @override
  String get metodoPago => 'Payment method';

  @override
  String get bizum => 'Bizum';

  @override
  String get resumenPedido => 'Order summary';

  @override
  String get confirmarPedido => 'Confirm order';

  @override
  String get pagoPorBizum => 'Payment via Bizum';

  @override
  String get hazUnBizumAlNumero => 'Make a Bizum to the number:';

  @override
  String get importe => 'Amount:';

  @override
  String get instruccionesBizum =>
      'Once you\'ve made the Bizum, click \'I\'ve paid\'. The administrator will verify the payment and notify you.';

  @override
  String get yaHePagado => 'I\'ve paid';

  @override
  String pedidoNumero(String numero) {
    return 'Order #$numero';
  }

  @override
  String get estadoPedido => 'Status:';

  @override
  String get cambiarEstadoPedido => 'Change order status';

  @override
  String get estadoPendiente => 'Pending';

  @override
  String get estadoPagado => 'Paid';

  @override
  String get estadoEnviado => 'Shipped';

  @override
  String get estadoEntregado => 'Delivered';

  @override
  String get estadoCancelado => 'Cancelled';

  @override
  String get misPedidos => 'My orders';

  @override
  String get verHistorialCompras => 'View purchase history';

  @override
  String get noTienesPedidos => 'You have no orders yet.';

  @override
  String get esteDeportistaNoHaComprado =>
      'This athlete has not made any purchases.';

  @override
  String get comprasDelDeportista => 'Athlete\'s Purchases';

  @override
  String get verCompras => 'View purchases';

  @override
  String get administrarTienda => 'Manage Store';

  @override
  String get productos => 'Products';

  @override
  String get pedidos => 'Orders';

  @override
  String get comentariosCarrera => 'Race comments';

  @override
  String get escribeMensaje => 'Write a message (max. 280 characters)...';

  @override
  String get noHayComentarios => 'No comments yet. Be the first to write!';

  @override
  String get confirmarBorrarMensaje =>
      'Are you sure you want to delete this message?';

  @override
  String get noHayProductosCategoria =>
      'No products available in this category.';

  @override
  String get detalleProducto => 'Product details';

  @override
  String get tallasDisponibles => 'Available sizes:';

  @override
  String stockUnidades(int stock) {
    return 'Stock: $stock units';
  }

  @override
  String get seleccionaTalla => 'Select a size';

  @override
  String productoAnadido(String nombre) {
    return '$nombre added to cart';
  }

  @override
  String get total => 'Total:';

  @override
  String estadoCambiadoA(String estado) {
    return 'Status changed to $estado';
  }

  @override
  String get informacionPedido => 'Order information';

  @override
  String get fechaPedido => 'Date:';

  @override
  String get metodoPagoLabel => 'Payment method:';

  @override
  String get productosLabel => 'Products';

  @override
  String get seleccionaPublicoTipo =>
      'Select at least one audience and one type';

  @override
  String get errorGuardarProducto => 'Error saving: ';

  @override
  String pedidosPendientes(int count) {
    return '$count pending';
  }

  @override
  String tallaLabel(String talla, int cantidad, String precio) {
    return 'Size: $talla · $cantidad x $precio €';
  }

  @override
  String get errorCargarComentarios => 'Error loading comments: ';
}
