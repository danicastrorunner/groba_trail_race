import 'package:flutter/material.dart';

class ColorProvincia {
  static Color obtenerColor(String provincia, String pais) {
    // Portugal -> Verde oscuro
    if (pais == 'Portugal') {
      return Colors.green.shade900; 
    }

    // Si es fuera de España (y no es Portugal) -> Negro
    if (pais != 'España') {
      return Colors.black;
    }

    // Provincias de España
    switch (provincia) {
      case 'Pontevedra': 
        return Colors.red.shade600;
      case 'A Coruña': 
        return Colors.blue.shade600;
      case 'Ourense': 
        return Colors.amber.shade600;
      case 'Lugo': 
        return Colors.green.shade400; // Verde más claro
      default: 
        return Colors.purple.shade600; // Resto de España -> Violeta
    }
  }
}