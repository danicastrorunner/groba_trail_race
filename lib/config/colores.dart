import 'package:flutter/material.dart';

class Colores {
  static bool isDarkMode = false;

  // ==========================================
  // COLORES DE ACENTO (Se mantienen siempre para no perder la identidad)
  // ==========================================
  static const Color _principal = Color(0xfff72585); // Rosa del club
  static const Color _secundario = Color(0xfff9844a); // Naranja
  static const Color _terciario = Color(0xfff9c74f); // Amarillo

  // ==========================================
  // COLORES DE FONDO (El degradado de las pantallas)
  // ==========================================
  // Paleta clara (tus colores originales)
  static const Color _fondoClaro1 = Color(0xfff72585);
  static const Color _fondoClaro2 = Color(0xfff9844a);
  static const Color _fondoClaro3 = Color(0xfff9c74f);

  // Paleta oscura (grises muy oscuros, casi negro)
  static const Color _fondoOscuro1 = Color(0xff1e1e1e);
  static const Color _fondoOscuro2 = Color(0xff121212);
  static const Color _fondoOscuro3 = Color(0xff0d0d0d);

  // ==========================================
  // COLORES DE INTERFAZ
  // ==========================================
  static const Color _fondoClaro = Colors.white;
  static const Color _fondoOscuro = Color(0xff1e1e1e);
  static const Color _textoClaro = Colors.black;
  static const Color _textoOscuro = Colors.white;
  static const Color _menuClaro = Colors.deepOrange;
  static const Color _menuOscuro = Color(0xff2c2c2c); // Gris oscuro en vez de naranja

  // ==========================================
  // GETTERS DINÁMICOS
  // ==========================================
  // Acentos (siempre iguales)
  static Color get principal => _principal;
  static Color get secundario => _secundario;
  static Color get terciario => _terciario;

  // Fondos de degradado (cambian según el modo)
  static Color get fondo1 => isDarkMode ? _fondoOscuro1 : _fondoClaro1;
  static Color get fondo2 => isDarkMode ? _fondoOscuro2 : _fondoClaro2;
  static Color get fondo3 => isDarkMode ? _fondoOscuro3 : _fondoClaro3;

  // Interfaz general
  static Color get fondo => isDarkMode ? _fondoOscuro : _fondoClaro;
  static Color get texto => isDarkMode ? _textoOscuro : _textoClaro;
  static Color get menu => isDarkMode ? _menuOscuro : _menuClaro;
}