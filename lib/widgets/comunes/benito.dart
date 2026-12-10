import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/colores.dart';
import '../../config/imagenes.dart';

class CabeceraBenito extends StatefulWidget {
  const CabeceraBenito({super.key});

  @override
  State<CabeceraBenito> createState() => _CabeceraBenitoState();
}

class _CabeceraBenitoState extends State<CabeceraBenito> {
  String _fraseActual = "";
  String _imagenActual = Imagenes.benitoFeliz;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarBenitoAleatorio();
  }

  Future<void> _cargarBenitoAleatorio() async {
    final randomImagen = Random().nextInt(Imagenes.todasLasImagenesBenito.length);
    final String imagenElegida = Imagenes.todasLasImagenesBenito[randomImagen];

    String fraseElegida = "La cima no se regala, se conquista paso a paso.";
    try {
      final snapshot = await FirebaseFirestore.instance.collection('frases').get();
      if (snapshot.docs.isNotEmpty) {
        final randomFrase = Random().nextInt(snapshot.docs.length);
        fraseElegida = snapshot.docs[randomFrase].data()['frase'] ?? fraseElegida;
      }
    } catch (e) {
      print("Error al cargar la frase de Benito: $e");
    }

    if (mounted) {
      setState(() {
        _imagenActual = imagenElegida;
        _fraseActual = fraseElegida;
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    if (_cargando) {
      return Row(
        children: [
          Image.asset(Imagenes.benitoFeliz, height: 70),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              "...",
              style: TextStyle(color: colorTexto, fontSize: 18, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Image.asset(_imagenActual, height: 70),
        const SizedBox(width: 15),
        Expanded(
          child: Text(
            _fraseActual,
            style: TextStyle(
              color: colorTexto,
              fontSize: 18,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}