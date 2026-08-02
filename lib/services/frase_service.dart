import '../models/frase.dart';

class FraseService {

  final List<Frase> _frases = [

    Frase(
      id: "1",
      texto: "La cima no se regala, se conquista paso a paso.",
      autor: "Benito",
      activa: true,
    ),

    Frase(
      id: "2",
      texto: "Hoy puede ser un gran día para descubrir una nueva aventura.",
      autor: "Benito",
      activa: true,
    ),

    Frase(
      id: "3",
      texto: "Nunca sabes de lo que eres capaz hasta que llegas a la meta.",
      autor: "Benito",
      activa: true,
    ),

    Frase(
      id: "4",
      texto: "No entrenes para correr. Entrena para disfrutar del monte.",
      autor: "Benito",
      activa: true,
    ),

    Frase(
      id: "5",
      texto: "Encuentra tu equipo. Descubre nuevas carreras.",
      autor: "Benito",
      activa: true,
    ),

  ];

  List<Frase> obtenerTodas() {
    return _frases;
  }

}