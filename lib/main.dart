import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';

// Definición de la paleta de colores para fácil acceso
const colorJungleGreen =  Color(0xFF007136);
const colorPaleAqua    =  Color(0xFFB3E1C5);

// Definición del patrón del fondo de la tarjeta
const List<String> _cardPattern = [
  "NeKu NeKo",
  "Junta de Andalucía. Diputación provincial de Cádiz. Ayuntamiento de Cádiz. Ayuntamiento de Chiclana. Ayuntamiento de El Puerto de Santa María. Ayuntamiento de Jerez. Ayuntamiento de Puerto Real. Ayuntamiento de Rota. Ayuntamiento de San Fernando."
];
// Randomizar el patrón de la tarjeta cuando se abre la app
final int _patternIndex = Random().nextInt(_cardPattern.length); 


void main() {
 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const TransportCardReader(),
    );
  }
}

class TransportCardReader extends StatefulWidget {
  const TransportCardReader({super.key});
  
  @override
  State<TransportCardReader> createState() => _TransportCardReaderState();
}

class _TransportCardReaderState extends State<TransportCardReader> {
  String _status = "Listo para escanear";
  String _cardUID = "-";
  String _saldoFinal = "-.-- €";
  bool _isReading = false;
  bool _showUID = false;

  // 1 unidad = 0.005 euros
  double _parseSaldo(List<int> blockData) {
    int b0 = blockData[0] & 0xFF;
    int b1 = blockData[1] & 0xFF;
    int b2 = blockData[2] & 0xFF;
    int b3 = blockData[3] & 0xFF;

    // Reconstrucción del entero de 32 bits en Little Endian (Unidades extraídas)
    int unidades = (b3 << 24) | (b2 << 16) | (b1 << 8) | b0;
    
    // Retornamos el saldo calculado
    return unidades * 0.005;
  }

  Future<void> _startNfcSession() async {

    // VERIFICAR SI EL NFC ESTÁ DISPONIBLE Y ACTIVADO
    var availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      setState(() {
        _status = "Por favor, activa el NFC en los ajustes de tu móvil.";
        _isReading = false;
      });
      return; // Cancelamos el escaneo antes de que falle
    }

    setState(() {
      _isReading = true;
      _status = "Aproxima la tarjeta de transporte...";
      _cardUID = "-";
      _saldoFinal = "-.-- €";
    });

    try {
      // 1. Escaneo de radiofrecuencia
      NFCTag tag = await FlutterNfcKit.poll(
        timeout: const Duration(seconds: 20),
      );

      setState(() {
        _cardUID = tag.id.toUpperCase();
        _status = "Tarjeta detectada. Autenticando Sector 9...";
      });

      if (tag.type != NFCTagType.mifare_classic) {
        throw Exception("La tarjeta no es una MIFARE Classic estándar.");
      }

      // 2. Aquí debes escribir TU CLAVE REAL DEL SECTOR 9 
      // Si no se pasa ninguna clave al compilar, usará una vacía por defecto
      const String llave = String.fromEnvironment('CLAVE_SECTOR_9', defaultValue: '');

      int sectorMonedero = 9;  // Sector 9
      int bloqueMonedero = 37; // Bloque 37 físico de la tarjeta (Sector 9, Bloque 1)

      // Probamos la llave usando la API NATIVA de la librería
        try {
          // authenticateSector abstrae de forma correcta el comando de hardware
          await FlutterNfcKit.authenticateSector(sectorMonedero, keyA: llave);
        } catch (e) {
          throw Exception("Llave criptográfica denegada. Acceso restringido al Sector 9.");
        }
      
      setState(() { _status = "Clave aceptada. Leyendo bloque 37..."; });

      // 3. Lectura nativa del Bloque 37 usando la API nativa de la librería
      var dataBlock37 = await FlutterNfcKit.readBlock(bloqueMonedero);

      // 4. Procesar el saldo
      if (dataBlock37.length >= 4) {
        double saldo = _parseSaldo(dataBlock37);
        setState(() {
          _saldoFinal = "${saldo.toStringAsFixed(2)} €";
          _status = "Lectura completada con éxito";
        });
      } else {
        throw Exception("Datos insuficientes en el sector del monedero.");
      }

    } catch (e) {
      setState(() {
        _status = "Error: ${e.toString().replaceAll("Exception:", "")}";
      });
    } finally {
      await FlutterNfcKit.finish(); // Cerramos la sesión NFC de forma limpia
      setState(() { _isReading = false; });
    }
  }


  @override
  Widget build(BuildContext context) {
    final isDarkMode = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDarkMode ? ThemeData.dark().scaffoldBackgroundColor : Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tarjeta de saldo simulada
            GestureDetector(
              onTap: () {
                setState(() {
                  _showUID = !_showUID; // Cambia entre true y false al tocar
                });
              },
              child: Card(
                elevation: isDarkMode ? 0 : 4,
                clipBehavior: Clip.antiAlias, 
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isDarkMode ? const BorderSide(color: Colors.white12) : BorderSide.none,
                ),
                child: Container(
                  color: colorPaleAqua, // Fondo general de la tarjeta
                  child: Column(
                    children: [
                      // Franja superior de la tarjeta (Estilo tarjeta de transporte)
                      Container(
                        width: double.infinity,
                        color: colorJungleGreen,
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: const Text(
                          "SALDO ACUMULADO",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white, // Letras en blanco
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      // Cuerpo de la tarjeta con el saldo y el UID
                      SizedBox(
                        width: double.infinity,
                        child: CustomPaint(
                          painter: TextPatternPainter(
                            text: _cardPattern[_patternIndex], // El texto que se repetirá
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white24 // en un color blanquecino transparente
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              children: [
                                const SizedBox(height: 10),
                                Text(
                                  _saldoFinal,
                                  style: const TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: colorJungleGreen
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  _showUID ? "UID Tarjeta: $_cardUID" : "",
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              _status,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: _isReading 
                    ? Colors.orange.shade800 
                    : (isDarkMode ? Colors.white70 : colorJungleGreen),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 40),
            // Botón de escaneo personalizado
            ElevatedButton.icon(
              onPressed: _isReading ? null : _startNfcSession,
              icon: const Icon(Icons.contactless_outlined, color: Colors.white),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  "ESCANEAR TARJETA",
                  style: TextStyle(
                    fontSize: 18, 
                    color: Colors.white, // Letras en blanco
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorJungleGreen, // Fondo del botón verde oscuro
                disabledBackgroundColor: colorJungleGreen.withValues(alpha: 0.6), // Opacidad si está deshabilitado
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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




