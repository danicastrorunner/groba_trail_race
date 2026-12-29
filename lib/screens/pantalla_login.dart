import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/colores.dart';
import '../utils/extensions.dart';

class PantallaInicioSesion extends StatefulWidget {
  const PantallaInicioSesion({super.key});

  @override
  State<PantallaInicioSesion> createState() =>
      _PantallaInicioSesionState();
}

class _PantallaInicioSesionState extends State<PantallaInicioSesion> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String? _validarEmail(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return context.l10n.camposObligatorios;
    }

    final email = valor.trim();
    final regex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!regex.hasMatch(email)) {
      return context.l10n.correoFormatoInvalido;
    }

    return null;
  }

  String? _validarPassword(String? valor) {
    if (valor == null || valor.isEmpty) {
      return context.l10n.camposObligatorios;
    }

    if (valor.length < 6) {
      return context.l10n.passwordMinimoCaracteres;
    }

    return null;
  }

  Future<void> iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    final email = emailController.text.trim();
    final password = passwordController.text;

    try {
      // 1️⃣ Primer intento de login
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2️⃣ Workaround bug #18796:
      //    Si después de un signOut() manual el stream de auth no emite,
      //    forzamos un signOut() + signIn() para que Dart vea el cambio
      //    y la UI navegue correctamente.
      await FirebaseAuth.instance.signOut();
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 3️⃣ Forzar reload del usuario por si acaso
      await FirebaseAuth.instance.currentUser?.reload();

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String mensaje;

      switch (e.code) {
        case 'user-not-found':
          mensaje = context.l10n.cuentaNoExisteCorreo;
          break;
        case 'wrong-password':
        case 'invalid-credential':
          mensaje = context.l10n.passwordIncorrecta;
          break;
        case 'invalid-email':
          mensaje = context.l10n.correoFormatoInvalido;
          break;
        case 'user-disabled':
          mensaje = context.l10n.cuentaDeshabilitada;
          break;
        case 'too-many-requests':
          mensaje = context.l10n.demasiadosIntentos;
          break;
        case 'network-request-failed':
          mensaje = context.l10n.sinConexionInternet;
          break;
        default:
          mensaje = context.l10n.errorIniciarSesion;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.errorInesperadoInicioSesion),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _recuperarContrasena() async {
    final emailPrefill = emailController.text.trim();
    final TextEditingController resetEmailController =
        TextEditingController(text: emailPrefill);
    final GlobalKey<FormState> resetFormKey = GlobalKey<FormState>();

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final colorTexto = isDark ? Colors.white : Colores.fondo;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colores.fondo1, Colores.fondo2, Colores.fondo3],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.recuperarContrasena,
                    style: TextStyle(
                      color: colorTexto,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Form(
                    key: resetFormKey,
                    child: TextFormField(
                      controller: resetEmailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      style: TextStyle(color: colorTexto),
                      decoration: InputDecoration(
                        labelText: context.l10n.correoElectronico,
                        labelStyle: TextStyle(color: colorTexto),
                        prefixIcon: Icon(Icons.email, color: colorTexto),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: colorTexto.withValues(alpha: 0.5),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: colorTexto, width: 2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: Colors.red, width: 2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: Colors.red, width: 2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        errorStyle: const TextStyle(color: Colors.red),
                      ),
                      validator: _validarEmail,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: Text(
                          context.l10n.cancelar,
                          style: TextStyle(
                            color: colorTexto.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (resetFormKey.currentState!.validate()) {
                            Navigator.pop(dialogContext, true);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colores.principal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          context.l10n.enviar,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirmado != true) return;

    final email = resetEmailController.text.trim();

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.correoRestablecimientoEnviado),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String mensaje;
      switch (e.code) {
        case 'user-not-found':
          mensaje = context.l10n.cuentaNoExisteCorreo;
          break;
        case 'invalid-email':
          mensaje = context.l10n.correoFormatoInvalido;
          break;
        case 'too-many-requests':
          mensaje = context.l10n.demasiadosIntentos;
          break;
        case 'network-request-failed':
          mensaje = context.l10n.sinConexionInternet;
          break;
        default:
          mensaje = context.l10n.errorRestablecerContrasena;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.errorRestablecerContrasena),
          backgroundColor: Colors.red,
        ),
      );
    }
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
                      context.l10n.inicioSesionTitulo,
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
                      Icon(Icons.login, size: 80, color: colorTexto),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          context.l10n.iniciarSesion,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colorTexto,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        style: TextStyle(color: colorTexto),
                        decoration: InputDecoration(
                          labelText: context.l10n.correoElectronico,
                          labelStyle: TextStyle(color: colorTexto),
                          prefixIcon: Icon(Icons.email, color: colorTexto),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: colorTexto.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: colorTexto, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          errorStyle: const TextStyle(color: Colors.red),
                        ),
                        validator: _validarEmail,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => iniciarSesion(),
                        style: TextStyle(color: colorTexto),
                        decoration: InputDecoration(
                          labelText: context.l10n.contrasena,
                          labelStyle: TextStyle(color: colorTexto),
                          prefixIcon: Icon(Icons.lock, color: colorTexto),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: colorTexto.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: colorTexto, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide:
                                const BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          errorStyle: const TextStyle(color: Colors.red),
                        ),
                        validator: _validarPassword,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _cargando ? null : _recuperarContrasena,
                          child: Text(
                            context.l10n.olvidasteContrasena,
                            style: TextStyle(
                              color: colorTexto,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: _cargando ? null : iniciarSesion,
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
                            : Text(context.l10n.ingresar),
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