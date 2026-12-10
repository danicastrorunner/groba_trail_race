import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificacionService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Inicializar y guardar el token del dispositivo en la cuenta activa
  Future<void> inicializar() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      final token = await _messaging.getToken();

      if (token != null) {
        await _guardarTokenEnFirestore(token);
      }

      _messaging.onTokenRefresh.listen((nuevoToken) {
        _guardarTokenEnFirestore(nuevoToken);
      });
    }
  }

  // Guardar el token en el documento asociado al uid de autenticación
  Future<void> _guardarTokenEnFirestore(String token) async {
    final uid = _auth.currentUser?.uid;
    if (uid != null && uid.isNotEmpty) {
      await _firestore.collection('usuarios').doc(uid).set(
        {'fcmToken': token},
        SetOptions(merge: true),
      );
    }
  }

  // Escuchar notificaciones cuando la app está abierta (foreground)
  void escucharNotificaciones() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print(
          'Notificación recibida en primer plano: ${message.notification?.title}');
    });
  }
}