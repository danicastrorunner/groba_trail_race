import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SonidoApp {
  entrada,
  pedidoCompletado,
  salida,
}

class SonidoService {
  static final SonidoService _instance = SonidoService._();
  factory SonidoService() => _instance;
  SonidoService._();

  final AudioPlayer _player = AudioPlayer();
  bool _habilitado = true;
  bool _inicializado = false;

  static const _claveHabilitado = 'sonidos_habilitados';

  Future<void> inicializar() async {
    if (_inicializado) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _habilitado = prefs.getBool(_claveHabilitado) ?? true;
    } catch (e) {
      debugPrint('Error inicializando SonidoService: $e');
    }
    _inicializado = true;
  }

  bool get habilitado => _habilitado;

  Future<void> setHabilitado(bool valor) async {
    _habilitado = valor;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_claveHabilitado, valor);
    } catch (e) {
      debugPrint('Error guardando preferencia de sonido: $e');
    }
  }

  Future<void> reproducir(SonidoApp sonido) async {
    if (!_habilitado) return;
    try {
      final asset = switch (sonido) {
        SonidoApp.entrada => 'sounds/entrada.mp3',
        SonidoApp.pedidoCompletado => 'sounds/pedido_completado.mp3',
        SonidoApp.salida => 'sounds/salida.mp3',
      };
      await _player.stop();
      await _player.play(AssetSource(asset));
    } catch (e) {
      debugPrint('Error reproduciendo sonido $sonido: $e');
    }
  }
}