import 'dart:math';
import 'package:material_ui/material_ui.dart';

// Definición de la paleta de colores para fácil acceso
const colorJungleGreen =  Color(0xFF007136);
const colorPaleAqua    =  Color(0xFFB3E1C5);

// Definición del patrón del fondo de la tarjeta
const List<String> cardPattern = [
  "NeKu NeKo",
  "Junta de Andalucía. Diputación provincial de Cádiz. Ayuntamiento de Cádiz. Ayuntamiento de Chiclana. Ayuntamiento de El Puerto de Santa María. Ayuntamiento de Jerez. Ayuntamiento de Puerto Real. Ayuntamiento de Rota. Ayuntamiento de San Fernando."
];
// Randomizar el patrón de la tarjeta cuando se abre la app
final int patternIndex = Random().nextInt(cardPattern.length); 

enum AppState {
  nfcDisabled("La comunicación NFC está desactivada"),
  ready("Pulse para iniciar escaneo"),
  scanning("Aproxime su tarjeta monedero a la parte trasera de su móvil..."),
  authenticating("Tarjeta detectada\nAutenticando Sector 9..."),
  reading("Clave aceptada\nLeyendo bloque 37..."),
  success("Lectura completada con éxito\nPulse para volver a escanear");

  final String message;
  const AppState(this.message);
}
