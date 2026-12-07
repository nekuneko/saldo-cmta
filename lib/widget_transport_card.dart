import 'package:material_ui/material_ui.dart';
import 'model_app_state.dart';
import 'widget_text_pattern_painter.dart';

class TransportCardWidget extends StatelessWidget {
  final String saldoFinal;
  final String cardUID;
  final bool showUID;
  final bool isDarkMode;
  final VoidCallback onTap;

  const TransportCardWidget({
    super.key,
    required this.saldoFinal,
    required this.cardUID,
    required this.showUID,
    required this.isDarkMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Tarjeta de saldo simulada
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 5,
        clipBehavior: Clip.antiAlias, 
        shadowColor: isDarkMode ? Colors.white24 : Colors.black38, 
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide.none,
        ),
        child: Container(
          color: colorPaleAqua, // Fondo general de la tarjeta
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Franja superior de la tarjeta (Estilo tarjeta de transporte)
              Container(
                width: double.infinity,
                color: colorJungleGreen,
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    saldoFinal.isNotEmpty ? "SALDO DISPONIBLE" : "Consorcio de Transportes",
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white, // Letras en blanco
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      fontStyle: saldoFinal.isNotEmpty ? FontStyle.normal : FontStyle.italic,
                    ),
                  ),
                ),
              ),
              // Cuerpo de la tarjeta con el saldo y el UID
              SizedBox(
                width: double.infinity,
                child: CustomPaint(
                  painter: TextPatternPainter(
                    text: cardPattern[patternIndex], // El texto que se repetirá
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white24, // en un color blanquecino transparente
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 58,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                saldoFinal,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: colorJungleGreen,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          height: 20,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                showUID ? "UID Tarjeta: $cardUID" : "",
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 14,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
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
    );
  }
}
