import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- IMPORTS PARA IDIOMAS Y COLORES ---
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'config/colores.dart';
// -----------------------------------

import 'firebase_options.dart';

import 'screens/pantalla_bienvenida.dart';
import 'screens/pantalla_principal.dart';
import 'services/notificacion_service.dart';
import 'services/sonido_service.dart';
import 'services/deportista_service.dart';

// ==========================================
// GESTOR GLOBAL DE IDIOMA Y TEMA
// ==========================================
class AppSettings {
  static final ValueNotifier<Locale> localeNotifier =
      ValueNotifier(const Locale('es'));
  static final ValueNotifier<bool> darkModeNotifier = ValueNotifier(false);

  static void setLocale(String languageCode) {
    localeNotifier.value = Locale(languageCode);
  }

  static void setDarkMode(bool isDark) {
    darkModeNotifier.value = isDark;
    Colores.isDarkMode = isDark;
  }
}
// ==========================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar los datos de fechas de los cuatro idiomas.
  await initializeDateFormatting('es', null);
  await initializeDateFormatting('gl', null);
  await initializeDateFormatting('pt', null);
  await initializeDateFormatting('en', null);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // --- INICIALIZAR NOTIFICACIONES ---
  final notificacionService = NotificacionService();
  await notificacionService.inicializar();
  notificacionService.escucharNotificaciones();
  // ----------------------------------

  // --- INICIALIZAR SONIDOS ---
  await SonidoService().inicializar();
  // ----------------------------------

  runApp(const MiAplicacion());
}

class MiAplicacion extends StatelessWidget {
  const MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppSettings.localeNotifier,
      builder: (context, currentLocale, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: AppSettings.darkModeNotifier,
          builder: (context, isDark, _) {
            Colores.isDarkMode = isDark;

            return MaterialApp(
              debugShowCheckedModeBanner: false,

              // --- CONFIGURACIÓN DE IDIOMAS ---
              locale: currentLocale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('es'),
                Locale('gl'),
                Locale('pt'),
                Locale('en'),
              ],

              // --- CONFIGURACIÓN DEL TEMA (MODO OSCURO) ---
              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
              theme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.light,
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.dark,
              ),

              // --- NAVEGACIÓN ---
              home: StreamBuilder<User?>(
                // ✅ ANTES: authStateChanges()
                // ✅ AHORA: userChanges() — más reactivo, arregla el bug
                //    del login tras logout (issue #18796 de flutterfire)
                stream: FirebaseAuth.instance.userChanges(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasData) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      SonidoService().reproducir(SonidoApp.entrada);
                    });

                    return _VerificarActivo(user: snapshot.data!);
                  }

                  return const PantallaBienvenida();
                },
              ),
            );
          },
        );
      },
    );
  }
}

// ==========================================
// Verificar si el usuario está activo
// ==========================================
class _VerificarActivo extends StatelessWidget {
  final User user;
  const _VerificarActivo({required this.user});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final activo = data?['activo'] ?? true;

        if (!activo) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await FirebaseAuth.instance.signOut();
          });
          return const PantallaBienvenida();
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          DeportistaService().actualizarUltimaSesion();
        });

        return const PantallaPrincipal();
      },
    );
  }
}