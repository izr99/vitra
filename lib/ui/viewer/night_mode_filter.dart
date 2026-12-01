import 'package:flutter/material.dart';
import 'dart:ui' show ColorFilter;

/// Matriz de inversión con preservación de tono (hue-rotate 180°) en escala
/// 0..255 de Flutter para el modo noche de lectura.
///
/// Convierte papel blanco (#FFF) en carbón cómodo (#181818) y texto negro (#000)
/// en blanco suave (#EEEEEE), manteniendo legibles enlaces, gráficos y colores.
/// Se aplica SOLO al lienzo en pantalla, nunca al archivo guardado ni impresión.
class NightModeFilter {
  NightModeFilter._();

  static const List<double> _matrix = [
    0.482, -1.201, -0.121, 0, 238, //
    -0.358, -0.361, -0.121, 0, 238, //
    -0.358, -1.201, 0.719, 0, 238, //
    0, 0, 0, 1, 0,
  ];

  static const ColorFilter filter = ColorFilter.matrix(_matrix);
}
