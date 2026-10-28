<p align="center">
    <img src="./assets/images/app_logo.png" alt="App Logo" width="200"/>
    <br>
    <b style="font-size: 2em;">Saldo Andalucía</b>
</p>

## Descripción

Aplicación móvil desarrollada en Flutter para la lectura directa del saldo disponible en tarjetas de transporte del Consorcio Metropolitano de Transportes de Andalucía (CMTA) mediante NFC.

La lectura se realiza localmente en el dispositivo comunicándose con tarjetas inteligentes basadas en el estándar **MIFARE Classic** (autenticación del Sector 9 y decodificación en *Little Endian* de los datos del Bloque 37).

## Motivación

La aplicación oficial de la red de consorcios provinciales carece de lectura directa del monedero por NFC. Aunque la aplicación del *Consorcio de Málaga* permite consultar tarjetas de otras provincias por interoperabilidad, esta opción es poco conocida fuera de su ámbito.

Como consecuencia, las alternativas disponibles en Google Play suelen depender de publicidad o rastreadores. Este desarrollo ofrece una herramienta abierta, ligera y sin anuncios para realizar esa consulta física de forma inmediata, dejando además la base lista para enlazar en el futuro con las pasarelas oficiales de recarga.


## Capturas de Pantalla

A continuación se muestra el diseño de la interfaz de la aplicación, compatible con el modo oscuro, utiliza una estética limpia con colores inspirados en la red intermodal y un fondo dinámico que recrea el patrón de filigranas de las tarjetas físicas:
<p align="center">
  <img src="doc/splash.png" width="250" alt="Pantalla de carga" style="display: inline-block; vertical-align: top; margin: 5px;"/>
  <img src="doc/light.png"  width="250" alt="Modo claro"        style="display: inline-block; vertical-align: top; margin: 5px;"/>
  <img src="doc/dark.png"   width="250" alt="Modo oscuro"       style="display: inline-block; vertical-align: top; margin: 5px;"/>
</p>

## Nota sobre funcionamiento en Android

Este repositorio no incluye ni distribuye claves criptográficas. Para realizar la lectura del monedero es necesario autenticar el **Sector 9** de la tarjeta MIFARE Classic, por lo que se debe suministrar la clave de acceso correspondiente en tiempo de compilación mediante variables de entorno de Dart (`--dart-define`).

## Limitaciones de funcionamiento en iOS

Aunque Flutter es multiplataforma, esta aplicación **no es compatible con iOS**. 

Los controladores NFC de los dispositivos iPhone carecen de soporte por hardware para el algoritmo propietario `Crypto1`, imprescindible para autenticar y leer tarjetas **MIFARE Classic** (un estándar cuya seguridad se considera obsoleta y que Apple restringe a nivel de sistema).


## Instrucciones de Compilación y Despliegue

### Configuración de Permisos (Android)

Para asegurar el correcto acceso al hardware de radiofrecuencia, verifica que tu archivo `android/app/src/main/AndroidManifest.xml` incluya las siguientes directivas. Deben posicionarse dentro de la etiqueta `<manifest>` y estrictamente antes de la apertura de la etiqueta `<application>`:

```xml
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="true" />
```

### 🎨 1. Generación de Recursos Visuales (Iconos y Splash Screen)
Si modificas los logotipos en `assets/images/` o la configuración en `pubspec.yaml`, ejecuta los siguientes comandos para regenerar los recursos nativos:

```bash
# Regenerar iconos de la aplicación
dart run flutter_launcher_icons

# Generar o actualizar la pantalla de carga (Splash Screen)
dart run flutter_native_splash:create

# Aplicar el nombre visual de la aplicación
dart run rename_app:main all="Saldo CMTA"
```

### ⚙️ 2. Ejecución en modo depuración (Local)
Para ejecutar la aplicación en un dispositivo físico en modo depuración, inyecta la clave de acceso en formato hexadecimal (12 caracteres / 6 bytes):

```bash
flutter run --dart-define=CLAVE_SECTOR_9=A1B2C3D4E5F6
```

### 📦 3. Compilación del APK final (Release)
Para generar el binario de producción para Android:

```bash
flutter build apk --release --dart-define=CLAVE_SECTOR_9=A1B2C3D4E5F6
```

## Créditos y Aviso Legal

* **Desarrollo y asistencia:** Desarrollado en Flutter a partir de documentación pública sobre el estándar MIFARE Classic, con asistencia de **Gemini** para la estructuración y revisión del código.
* **Recursos gráficos:** Iconos y pantalla de carga generados mediante herramientas de generación de imágenes y editados en **GIMP**.

### Exención de responsabilidad

Este software se proporciona **"tal cual"**, con fines exclusivamente educativos y de interoperabilidad técnica. El autor no está afiliado, asociado ni respaldado por ningún Consorcio de Transportes ni entidad pública. El uso de este código es responsabilidad exclusiva del usuario final.
## Licencia y Propiedad Intelectual

Este proyecto se distribuye bajo la licencia **Creative Commons Atribución-NoComercial-SinDerivadas 4.0 Internacional (CC BY-NC-ND 4.0)**.

Se permite consultar, descargar y compilar el código fuente únicamente para uso personal, estudio o auditoría técnica, siempre que se mantenga la atribución al autor original.

De acuerdo con los términos de esta licencia, **no está permitido**:
* Utilizar el código, total o parcialmente, con fines comerciales o lucrativos.
* Distribuir versiones modificadas o derivadas del software (incluyendo la incorporación de publicidad, rastreadores o sistemas de pago).
* Reutilizar el código, los recursos gráficos o la interfaz de usuario para publicar aplicaciones en tiendas oficiales (*Google Play*, *App Store*, etc.) sin autorización expresa y por escrito del autor.
