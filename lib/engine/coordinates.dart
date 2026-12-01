import 'dart:math' as math;
import 'dart:ui';

import 'package:pdfrx/pdfrx.dart';

/// Conversión de coordenadas entre el espacio de página PDF (puntos, origen
/// abajo-izquierda, SIN rotación) y el espacio local del overlay Flutter
/// (píxeles lógicos, origen arriba-izquierda, página rotada en pantalla).
class PageTransform {
  PageTransform._({
    required this.rotationDegrees,
    required this.pageWidth,
    required this.pageHeight,
    required this.scale,
  });

  final int rotationDegrees; // 0 | 90 | 180 | 270
  final double pageWidth; // ancho SIN rotar (puntos)
  final double pageHeight; // alto SIN rotar (puntos)
  final double scale; // px de pantalla por punto

  /// Construye la transformación desde la página pdfrx y su rect en pantalla.
  static PageTransform fromPage(PdfPage page, Rect pageRect) {
    final rot = switch (page.rotation) {
      PdfPageRotation.clockwise90 => 90,
      PdfPageRotation.clockwise180 => 180,
      PdfPageRotation.clockwise270 => 270,
      _ => 0,
    };
    final rotatedW = page.width;
    final rotatedH = page.height;
    final scale = rotatedW > 0 ? pageRect.width / rotatedW : 1.0;
    // page.width/height son los tamaños YA rotados; los sin rotar:
    final unrotatedW = (rot == 90 || rot == 270) ? rotatedH : rotatedW;
    final unrotatedH = (rot == 90 || rot == 270) ? rotatedW : rotatedH;
    return PageTransform._(
      rotationDegrees: rot,
      pageWidth: unrotatedW,
      pageHeight: unrotatedH,
      scale: scale,
    );
  }

  /// Punto local (relativo al overlay de página) -> espacio PDF.
  /// [local] es relativo a la esquina superior-izquierda del pageRect.
  math.Point<double> localToPdf(Offset local) {
    final xd = local.dx / scale;
    final yd = local.dy / scale;
    switch (rotationDegrees) {
      case 90:
        // Rotación CW 90°: pdfX = yd, pdfY = xd.
        return math.Point(yd, xd);
      case 180:
        return math.Point(pageWidth - xd, yd);
      case 270:
        return math.Point(pageWidth - yd, pageHeight - xd);
      default:
        return math.Point(xd, pageHeight - yd);
    }
  }

  /// Convierte un punto local absoluto (dentro del pageRect) a espacio PDF.
  math.Point<double> localToPdfAbs(Offset local, Rect pageRect) {
    return localToPdf(Offset(
      local.dx - pageRect.left,
      local.dy - pageRect.top,
    ));
  }

  /// Rect en pantalla (relativo al overlay de página) -> [l, b, r, t] en espacio PDF.
  List<double> localRectToPdfRect(Rect localRect, Rect pageRect) {
    final a = localToPdf(localRect.topLeft);
    final b = localToPdf(localRect.bottomRight);
    final l = math.min(a.x, b.x);
    final r = math.max(a.x, b.x);
    final btm = math.min(a.y, b.y);
    final top = math.max(a.y, b.y);
    return [l, btm, r, top];
  }

  /// [l, b, r, t] en espacio PDF -> Rect local RELATIVO al overlay de página.
  Rect pdfRectToLocal(List<double> rect) {
    final tl = pdfToLocal(math.Point(rect[0], rect[3]));
    final br = pdfToLocal(math.Point(rect[2], rect[1]));
    return Rect.fromPoints(tl, br);
  }

  /// [l, b, r, t] en espacio PDF -> Rect local absoluto (coords de overlay).
  Rect pdfRectToLocalRect(List<double> rect, Rect pageRect) {
    final tl = pdfToLocalAbs(math.Point(rect[0], rect[3]), pageRect);
    final br = pdfToLocalAbs(math.Point(rect[2], rect[1]), pageRect);
    return Rect.fromPoints(tl, br);
  }

  /// Punto PDF -> local absoluto (inverso de localToPdfAbs).
  Offset pdfToLocalAbs(math.Point<double> pdf, Rect pageRect) {
    final rel = pdfToLocal(pdf);
    return Offset(pageRect.left + rel.dx, pageRect.top + rel.dy);
  }

  /// Punto PDF -> local RELATIVO al overlay de página.
  Offset pdfToLocal(math.Point<double> pdf) {
    final x = pdf.x;
    final y = pdf.y;
    late double xd, yd;
    switch (rotationDegrees) {
      case 90:
        xd = y;
        yd = x;
      case 180:
        xd = pageWidth - x;
        yd = y;
      case 270:
        xd = pageHeight - y;
        yd = pageWidth - x;
      default:
        xd = x;
        yd = pageHeight - y;
    }
    return Offset(xd * scale, yd * scale);
  }
}
