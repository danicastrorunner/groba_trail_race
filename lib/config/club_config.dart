import 'package:flutter/material.dart';

class ClubConfig {
  final String nombreClub;
  final String nombreApp;

  final Color colorPrimario;
  final Color colorSecundario;
  final Color colorTerciario;

  final String logo;
  final String mascota;

  const ClubConfig({
    required this.nombreClub,
    required this.nombreApp,
    required this.colorPrimario,
    required this.colorSecundario,
    required this.colorTerciario,
    required this.logo,
    required this.mascota,
  });
}