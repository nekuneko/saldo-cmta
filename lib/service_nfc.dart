import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter/services.dart';

class NfcService {
  static const _nfcSettingsChannel = MethodChannel('com.nekuneko.saldo_andalucia/settings');

  Future<void> openNfcSettings() async {
    await _nfcSettingsChannel.invokeMethod('openNfcSettings');
  }

  Future<bool> isNfcDisabled() async {
    final availability = await FlutterNfcKit.nfcAvailability;
    return availability != NFCAvailability.available;
  }

  Future<NFCTag> pollTag() async {
    return await FlutterNfcKit.poll(
      timeout: const Duration(seconds: 20),
    );
  }

  Future<void> authenticateSector9() async {
    // 4. AUTENTICACIÓN CRIPTOGRÁFICA (Aquí se debe recibir la clave del sector 9) 
    // Si no se proporciona ninguna clave al compilar, usará una vacía por defecto
    const String llave = String.fromEnvironment('CLAVE_SECTOR_9', defaultValue: '');

    // Probamos la llave usando la API NATIVA de la librería
    try {
      await FlutterNfcKit.authenticateSector(9, keyA: llave); // Autenticar la clave en el sector 9 (Monedero)
    } catch (_) {
      // Si falla la llave nativa, capturamos el error específico aquí dentro
      throw const FormatException("Llave criptográfica denegada. Acceso restringido al Sector 9.");
    }
  }

  Future<List<int>> readBlock37() async {
    // 5. Lectura nativa del Bloque 37 usando la API nativa de la librería
    return await FlutterNfcKit.readBlock(37); // Bloque 37 físico de la tarjeta (Sector 9, Bloque 1)
  }

  Future<void> finishSession() async {
    await FlutterNfcKit.finish();
  }

  double parseSaldo(List<int> blockData) {
    int b0 = blockData[0] & 0xFF;
    int b1 = blockData[1] & 0xFF;
    int b2 = blockData[2] & 0xFF;
    int b3 = blockData[3] & 0xFF;

    // Reconstrucción del entero de 32 bits en Little Endian (Unidades extraídas)
    int unidades = (b3 << 24) | (b2 << 16) | (b1 << 8) | b0;
    
    // Retornamos el saldo calculado
    // 1 unidad = 0.005 euros
    return unidades * 0.005;
  }
}
