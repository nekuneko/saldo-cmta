import 'package:material_ui/material_ui.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'model_app_state.dart';
import 'service_nfc.dart';
import 'widget_transport_card.dart';

class TransportCardReader extends StatefulWidget {
  const TransportCardReader({super.key});
  
  @override
  State<TransportCardReader> createState() => _TransportCardReaderState();
}

class _TransportCardReaderState extends State<TransportCardReader> with WidgetsBindingObserver {
  final NfcService _nfcService = NfcService();
  AppState _currentState = AppState.nfcDisabled;
  String? _errorMessage;
  String _cardUID = "No detectado";
  String _saldoFinal = "";
  bool _showUID = false;

  bool get _isNfcDisabled => _currentState == AppState.nfcDisabled;
  bool get _isReading => _currentState == AppState.scanning ||
                         _currentState == AppState.authenticating ||
                         _currentState == AppState.reading;
  String get _status => _errorMessage ?? _currentState.message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkNfcAvailability();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkNfcAvailability();
    }
  }

  Future<void> _checkNfcAvailability() async {
    final bool isDisabled = await _nfcService.isNfcDisabled();

    setState(() {
      if (isDisabled) {
        _errorMessage = null;
        _currentState = AppState.nfcDisabled;
      } else if (_currentState == AppState.nfcDisabled) {
        _currentState = AppState.ready;
      }
    });
  }

   Future<void> _startNfcSession() async {
    // 1. VERIFICACIÓN PREVIA (Salida temprana si no hay NFC)
    await _checkNfcAvailability();
    if (_isNfcDisabled) return;

    setState(() {
      _errorMessage = null;
      _currentState = AppState.scanning;
      _cardUID = "No detectado";
      _saldoFinal = "";
    });

    try {
      // 2. Escaneo de radiofrecuencia
      NFCTag tag = await _nfcService.pollTag();

      // 3. Validación de tipo de tarjeta
      if (tag.type != NFCTagType.mifare_classic) {
        throw const FormatException("La tarjeta detectada no es una MIFARE Classic estándar.");
      }

      setState(() {
        _currentState = AppState.authenticating;
        _cardUID = tag.id.toUpperCase();
      });

      // 4. AUTENTICACIÓN CRIPTOGRÁFICA
      await _nfcService.authenticateSector9();
      
      setState(() {
        _currentState = AppState.reading;
      });

      // 5. Lectura nativa del Bloque 37
      var dataBlock37 = await _nfcService.readBlock37();

      // 6. Validar el bloque y procesar el saldo
      if (dataBlock37.length >= 4) {
        double saldo = _nfcService.parseSaldo(dataBlock37);
        setState(() {
          _saldoFinal = "${saldo.toStringAsFixed(2)} €";
          _currentState = AppState.success;
        });
      } else {
        throw const FormatException("Datos insuficientes en el sector del monedero.");
      }

    } catch (e) {
      final String rawError = e.toString().toLowerCase();
      String userFriendlyMessage = "Error inesperado durante la lectura.";

      // Comprobamos primero si es una de nuestras validaciones manuales de texto (FormatException)
      if (e is FormatException) {
        userFriendlyMessage = "Error: ${e.message}";
      } 
      // Si no, procesamos los errores físicos de la antena de radiofrecuencia
      else if (rawError.contains("timeout")) {
        userFriendlyMessage = "Error: Tiempo de espera agotado. No se detectó ninguna tarjeta.";
      } else if (rawError.contains("session invalidated") || rawError.contains("transceive") || rawError.contains("lost")) {
        userFriendlyMessage = "Error: Tarjeta retirada demasiado pronto. Mantén la tarjeta fija.";
      } else if (rawError.contains("system bus") || rawError.contains("collision")) {
        userFriendlyMessage = "Error: Múltiples tarjetas detectadas. Aproxima solo la tarjeta de transporte.";
      } else {
        userFriendlyMessage = "Error: ${e.toString().replaceAll("Exception:", "").trim()}";
      }

      setState(() {
        _errorMessage = userFriendlyMessage;
        _currentState = AppState.ready;
      });

    } finally {
      await _nfcService.finishSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    
    final Widget statusText = SizedBox(
      width: double.infinity,
      child: Text(
        _status,
        textAlign: TextAlign.center,
        // Permite escalado de accesibilidad grande sin desbordar la vista desplazable
        textScaler: MediaQuery.textScalerOf(context).clamp(minScaleFactor: 1.0, maxScaleFactor: 1.8),
        style: TextStyle(
          fontSize: 16,
          height: 1.3,
          color: (_isNfcDisabled || _errorMessage != null)
              ? Colors.orange.shade800
              : (isDarkMode ? Colors.white70 : colorJungleGreen),
          fontWeight: FontWeight.w500,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: isDarkMode ? ThemeData.dark().scaffoldBackgroundColor : Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Espacio superior equivalente para mantener el bloque central fijo en el medio
              const Expanded(child: SizedBox.shrink()),

              // BLOQUE CENTRAL FIJO: Tarjeta + Botón
              TransportCardWidget(
                saldoFinal: _saldoFinal,
                cardUID: _cardUID,
                showUID: _showUID,
                isDarkMode: isDarkMode,
                onTap: () {
                  setState(() {
                    _showUID = !_showUID; // Cambia entre true y false al tocar
                  });
                },
              ),
              const SizedBox(height: 20),
              // Botón de acción principal (Activar NFC o Escanear Tarjeta)
              SizedBox(
                height: 60,
                child: ElevatedButton(
                  onPressed: _isReading
                      ? null
                      : (_isNfcDisabled
                          ? () async => await _nfcService.openNfcSettings()
                          : _startNfcSession),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isNfcDisabled ? Colors.orange.shade800 : colorJungleGreen,
                    disabledBackgroundColor: colorJungleGreen.withValues(alpha: 0.6), // Opacidad si está leyendo
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isNfcDisabled ? Icons.settings : Icons.contactless_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _isNfcDisabled ? "ACTIVAR NFC" : "ESCANEAR TARJETA",
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white, // Letras en blanco
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ÁREA INFERIOR DESPLAZABLE PARA LOS MENSAJES
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20.0, bottom: 16.0),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: statusText,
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
