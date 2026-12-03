import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificacionService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Inicializar y guardar el token
  Future<void> inicializar() async {
    // 1. Pedir permiso al usuario (obligatorio en iOS, recomendado en Android)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // 2. Obtener el token del dispositivo
      final token = await _messaging.getToken();
      
      if (token != null) {
        await _guardarTokenEnFirestore(token);
      }

      // 3. Escuchar si el token cambia (por ejemplo, al reinstalar la app)
      _messaging.onTokenRefresh.listen((nuevoToken) {
        _guardarTokenEnFirestore(nuevoToken);
      });
    }
  }

  // Guardar el token en el documento del usuario
  Future<void> _guardarTokenEnFirestore(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _firestore.collection('usuarios').doc(user.uid).update({
        'fcmToken': token,
      });
    }
  }

  // Escuchar notificaciones cuando la app está abierta (foreground)
  void escucharNotificaciones() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Notificación recibida en primer plano: ${message.notification?.title}');
      // Aquí podrías mostrar un SnackBar o un diálogo
    });
  }
}