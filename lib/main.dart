import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/date_symbol_data_local.dart';

// --- IMPORTS PARA IDIOMAS Y COLORES ---
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'config/colores.dart';
// -----------------------------------

import 'firebase_options.dart';

import 'screens/pantalla_bienvenida.dart';
import 'screens/pantalla_principal.dart';
import 'services/notificacion_service.dart';

// ==========================================
// GESTOR GLOBAL DE IDIOMA Y TEMA
// ==========================================
class AppSettings {
  static final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('es'));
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
  await initializeDateFormatting('es_ES', null);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // --- INICIALIZAR NOTIFICACIONES ---
  final notificacionService = NotificacionService();
  await notificacionService.inicializar();
  notificacionService.escucharNotificaciones();
  // ----------------------------------

  runApp(const MiAplicacion());
}

class MiAplicacion extends StatelessWidget {
  const MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuchamos los cambios de idioma
    return ValueListenableBuilder<Locale>(
      valueListenable: AppSettings.localeNotifier,
      builder: (context, currentLocale, _) {
        // Escuchamos los cambios de modo oscuro
        return ValueListenableBuilder<bool>(
          valueListenable: AppSettings.darkModeNotifier,
          builder: (context, isDark, _) {
            
            // Sincronizamos los colores globales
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
                Locale('es'), // Español
                Locale('gl'), // Gallego
                Locale('pt'), // Portugués
                Locale('en'), // Inglés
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

              // --- TU LÓGICA DE NAVEGACIÓN ORIGINAL ---
              home: StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (context, snapshot) {

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasData) {
                    return const PantallaPrincipal();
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
