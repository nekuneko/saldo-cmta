import 'dart:math';
import 'package:material_ui/material_ui.dart';

// Painter para dibujar el patron del fondo de la tarjeta
class TextPatternPainter extends CustomPainter {
  final String text;
  final TextStyle style;

  TextPatternPainter({required this.text, required this.style});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Calculamos de forma aproximada cuántos caracteres se necesitan para llenar la tarjeta.
    // Un carácter promedio a tamaño de fuente 9-10 ocupa unos 6 píxeles de ancho.
    final double caracteresPorLinea = size.width / 6;
    final double lineasAproximadas = size.height / (style.fontSize ?? 10);
    final int caracteresTotalesNecesarios = (caracteresPorLinea * lineasAproximadas).ceil();

    // 2. Multiplicamos dinámicamente la cadena.
    // Si el texto es corto, se repetirá muchas veces. Si es largo, se repetirá solo las necesarias.
    final int vecesARepetir = max(1, (caracteresTotalesNecesarios / text.length).ceil());
    final String textoMasivo = List.generate(vecesARepetir, (index) => text).join(" ");

    // 3. Configuramos el pintor fijando el ancho de la tarjeta para permitir el desborde real.
    final textPainter = TextPainter(
      text: TextSpan(
        text: textoMasivo.replaceAll('\n', ' '), // Limpiamos saltos accidentales
        style: style,
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.justify, // Mantiene el elegante justificado de lado a lado
    );

    // Forzamos a Flutter a renderizar con salto de línea al llegar al borde horizontal de la tarjeta.
    textPainter.layout(maxWidth: size.width);

    // 4. Pintamos el bloque entero. Ahora sí fluirá continuo y cubrirá toda la tarjeta.
    textPainter.paint(canvas, const Offset(0, 0));
  }

  // OPTIMIZACIÓN: Se permite que repinte solo si cambia el texto o el estilo, optimizando el uso de caché de Flutter
  @override
  bool shouldRepaint(covariant TextPatternPainter oldDelegate) {
    return oldDelegate.text != text || oldDelegate.style != style;
  }
}
