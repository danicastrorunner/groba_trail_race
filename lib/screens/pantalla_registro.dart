import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/colores.dart';
import '../services/deportista_service.dart';
import '../utils/extensions.dart';
import 'pantalla_login.dart';   // ✅ NUEVO

class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidosController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmarPasswordController =
      TextEditingController();

  final DeportistaService _deportistaService = DeportistaService();

  bool _cargando = false;
  bool _mostrarPassword = false;
  bool _mostrarConfirmarPassword = false;

  @override
  void dispose() {
    nombreController.dispose();
    apellidosController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmarPasswordController.dispose();
    super.dispose();
  }

  // --- VALIDACIONES ---
  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return context.l10n.introduceNombre;
    }
    if (valor.trim().length < 2) {
      return context.l10n.nombreDemasiadoCorto;
    }
    final regex = RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚüÜñÑçÇ\s'\-]+$");
    if (!regex.hasMatch(valor.trim())) {
      return context.l10n.nombreCaracteresInvalidos;
    }
    return null;
  }

  String? _validarApellidos(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return context.l10n.introduceApellidos;
    }
    if (valor.trim().length < 2) {
      return context.l10n.apellidosDemasiadoCortos;
    }
    final regex = RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚüÜñÑçÇ\s'\-]+$");
    if (!regex.hasMatch(valor.trim())) {
      return context.l10n.apellidosCaracteresInvalidos;
    }
    return null;
  }

  String? _validarEmail(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return context.l10n.introduceCorreo;
    }
    final regex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!regex.hasMatch(valor.trim())) {
      return context.l10n.correoFormatoInvalido;
    }
    return null;
  }

  String? _validarPassword(String? valor) {
    if (valor == null || valor.isEmpty) {
      return context.l10n.introduceContrasena;
    }
    if (valor.length < 6) {
      return context.l10n.passwordMinimoCaracteres;
    }
    return null;
  }

  String? _validarConfirmarPassword(String? valor) {
    if (valor == null || valor.isEmpty) {
      return context.l10n.confirmaContrasena;
    }
    if (valor != passwordController.text) {
      return context.l10n.contrasenasNoCoinciden;
    }
    return null;
  }

  Future<void> registrarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    UserCredential? credencial;

    try {
      final email = emailController.text.trim();
      final nombre = nombreController.text.trim();
      final apellidos = apellidosController.text.trim();

      // 1. Crear usuario en Firebase Auth
      credencial =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: passwordController.text,
      );

      await credencial.user?.updateDisplayName('$nombre $apellidos');

      // 2. Crear su documento en Firestore `usuarios/{uid}`
      final uid = credencial.user?.uid;
      if (uid != null) {
        await _deportistaService.crearDeportista(
          uid: uid,
          nombre: nombre,
          apellidos: apellidos,
          email: email,
        );
      }

      await credencial.user?.reload();

      if (!mounted) return;

      // 3. Aviso de registro correcto
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(context.l10n.crearCuenta),
          content: Text(context.l10n.usuarioRegistradoCorrectamente),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.l10n.aceptar),
            ),
          ],
        ),
      );

      if (!mounted) return;

      // 4. Redirigir al login (reemplazando el registro en el historial)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PantallaInicioSesion()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String mensaje;
      switch (e.code) {
        case 'email-already-in-use':
          mensaje = context.l10n.cuentaYaExisteCorreo;
          break;
        case 'invalid-email':
          mensaje = context.l10n.correoFormatoInvalido;
          break;
        case 'weak-password':
          mensaje = context.l10n.contrasenaDebil;
          break;
        case 'operation-not-allowed':
          mensaje = context.l10n.registroNoHabilitado;
          break;
        case 'network-request-failed':
          mensaje = context.l10n.sinConexionInternet;
          break;
        default:
          mensaje = e.message ?? context.l10n.errorRegistrarUsuario;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (e) {
      // Si algo falla DESPUÉS de crear el usuario en Auth (por ejemplo,
      // al crear su documento en Firestore), borramos el usuario de Auth
      // para que no quede una cuenta a medias y el usuario pueda reintentar.
      try {
        await credencial?.user?.delete();
      } catch (_) {
        // Si el delete falla (por ejemplo, porque ya se cerró sesión),
        // no hacemos nada; el usuario quedará a medias y habrá que
        // completarlo a mano en Firestore.
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${context.l10n.errorInesperadoRegistrarUsuario} $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Widget _campoTexto({
    required TextEditingController controller,
    required String label,
    required IconData icono,
    required String? Function(String?) validator,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    Widget? suffixIcon,
    required Color colorTexto,
    Function(String)? onFieldSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autocorrect: false,
      style: TextStyle(color: colorTexto),
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: colorTexto),
        prefixIcon: Icon(icono, color: colorTexto),
        suffixIcon: suffixIcon,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: colorTexto.withValues(alpha: 0.5),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colorTexto, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        errorStyle: const TextStyle(color: Colors.red),
      ),
      validator: validator,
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
                      context.l10n.registroTitulo,
                      style: TextStyle(
                        color: colorTexto,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SizedBox(height: 10),
                      Icon(Icons.person_add, size: 80, color: colorTexto),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          context.l10n.crearCuenta,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colorTexto,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      _campoTexto(
                        controller: nombreController,
                        label: context.l10n.nombreLabel,
                        icono: Icons.person,
                        validator: _validarNombre,
                        colorTexto: colorTexto,
                      ),
                      const SizedBox(height: 20),
                      _campoTexto(
                        controller: apellidosController,
                        label: context.l10n.apellidosLabel,
                        icono: Icons.badge,
                        validator: _validarApellidos,
                        colorTexto: colorTexto,
                      ),
                      const SizedBox(height: 20),
                      _campoTexto(
                        controller: emailController,
                        label: context.l10n.correoElectronico,
                        icono: Icons.email,
                        validator: _validarEmail,
                        keyboardType: TextInputType.emailAddress,
                        colorTexto: colorTexto,
                      ),
                      const SizedBox(height: 20),
                      _campoTexto(
                        controller: passwordController,
                        label: context.l10n.contrasena,
                        icono: Icons.lock,
                        validator: _validarPassword,
                        obscureText: !_mostrarPassword,
                        colorTexto: colorTexto,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _mostrarPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: colorTexto,
                          ),
                          onPressed: () {
                            setState(
                                () => _mostrarPassword = !_mostrarPassword);
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      _campoTexto(
                        controller: confirmarPasswordController,
                        label: context.l10n.confirmarContrasenaLabel,
                        icono: Icons.lock_outline,
                        validator: _validarConfirmarPassword,
                        obscureText: !_mostrarConfirmarPassword,
                        textInputAction: TextInputAction.done,
                        colorTexto: colorTexto,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _mostrarConfirmarPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: colorTexto,
                          ),
                          onPressed: () {
                            setState(() => _mostrarConfirmarPassword =
                                !_mostrarConfirmarPassword);
                          },
                        ),
                        onFieldSubmitted: (_) => registrarUsuario(),
                      ),
                      const SizedBox(height: 35),
                      ElevatedButton(
                        onPressed: _cargando ? null : registrarUsuario,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colores.principal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: _cargando
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(context.l10n.crearCuenta),
                      ),
                      const SizedBox(height: 20),
                    ],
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