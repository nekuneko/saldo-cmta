<div align="center">
  <img src="./doc/app_logo_icon.png" alt="Logo Saldo CMTA" width="150"/>
  <h1>Saldo CMTA</h1>
  <p><strong>Lector NFC nativo para tarjetas del Consorcio Metropolitano de Transportes de Andalucía</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
    <img src="https://img.shields.io/badge/NFC-MIFARE%20Classic-007136?style=for-the-badge" alt="NFC MIFARE Classic" />
    <img src="https://img.shields.io/badge/License-CC%20BY--NC--ND%204.0-lightgrey?style=for-the-badge" alt="Licencia" />
  </p>

  <p>
    <a href="#caracteristicas">Características</a> •
    <a href="#demostracion">Demostración</a> •
    <a href="#capturas-de-pantalla">Capturas</a> •
    <a href="#requisitos-y-compatibilidad">Compatibilidad</a> •
    <a href="#compilacion-e-instalacion">Compilación</a> •
    <a href="#licencia">Licencia</a>
  </p>
</div>

---
<a id="descripcion"></a>
## 📋 Descripción

**Saldo CMTA** es una aplicación móvil desarrollada en Flutter que permite consultar de forma inmediata y sin conexión a internet el saldo disponible en las tarjetas de transporte del Consorcio Metropolitano de Transportes de Andalucía (CMTA).

La lectura se realiza localmente en el dispositivo comunicándose por radiofrecuencia con tarjetas inteligentes basadas en el estándar **MIFARE Classic** (autenticación del **Sector 9** y decodificación en *Little Endian* del **Bloque 37**).

### 💡 Motivación

La aplicación oficial de la red de consorcios provinciales carece de lectura directa del monedero por NFC. Aunque la aplicación del *Consorcio de Málaga* permite consultar tarjetas de otras provincias por interoperabilidad, esta función es poco conocida fuera de su ámbito.

Por otro lado, las alternativas de terceros en Google Play suelen depender de publicidad o rastreadores. Este proyecto ofrece una herramienta abierta, ligera y sin anuncios para consultar la tarjeta física al instante, sentando además la base para enlazar en el futuro con las pasarelas oficiales de recarga.

---
<a id="caracteristicas"></a>
## ✨ Características

* **Lectura instantánea por NFC:** Consulta directa del monedero físico sin conexión a internet ni servidores intermedios.
* **Privacidad total:** Cero anuncios, cero rastreadores y lectura 100 % local.
* **Diseño adaptativo:** Soporte nativo para **modo claro y modo oscuro**, con filigranas dinámicas inspiradas en las tarjetas físicas del consorcio y accesibilidad para tamaños de fuente grandes.
* **Gestión inteligente de hardware:** Detección automática del estado del NFC con acceso directo a los ajustes del sistema y lectura opcional del UID de la tarjeta.

---
<a id="demostracion"></a>
## 📱 Demostración

<div align="center">
  <img src="doc/demo.webp" width="230" alt="Demostración de lectura NFC en Saldo CMTA" />
  <br>
  <sub>Flujo completo: activación de NFC, escaneo de tarjeta y lectura instantánea del saldo</sub>
</div>

--- 
<a id="capturas-de-pantalla"></a>
## 📱 Capturas de Pantalla

| Inicio | NFC desactivado | Modo claro | Modo oscuro |
| :---: | :---: | :---: | :---: |
| <img src="doc/splash.png" width="175" alt="Pantalla de carga"/> | <img src="doc/nfc.png" width="175" alt="Advertencia NFC"/> | <img src="doc/light.png" width="175" alt="Modo claro"/> | <img src="doc/dark.png" width="175" alt="Modo oscuro"/> |
| <sub>Pantalla de carga de la aplicación</sub> | <sub>Aviso con tamaño de letra al máximo y acceso a ajustes</sub> | <sub>En espera de acercar la tarjeta al lector NFC</sub> | <sub>Lectura completada del saldo disponible</sub> |

---

<a id="requisitos-y-compatibilidad"></a>
## ⚠️ Requisitos y Compatibilidad

> [!IMPORTANT]
> **Claves criptográficas no incluidas:** Este repositorio no almacena ni distribuye claves de acceso. Para leer el monedero es imprescindible suministrar la clave del **Sector 9** en tiempo de compilación mediante `--dart-define`.

> [!WARNING]
> **Incompatibilidad con iOS:** Aunque Flutter es multiplataforma, esta aplicación **solo funciona en Android**. Los controladores NFC de Apple carecen de soporte por hardware para el cifrado propietario `Crypto1`, necesario para autenticar tarjetas **MIFARE Classic**.

---

<a id="compilacion-e-instalacion"></a>
## 🛠️ Compilación e Instalación

### 1. Permisos en Android
Verifica que `android/app/src/main/AndroidManifest.xml` incluya estas directivas dentro de `<manifest>` (antes de `<application>`):

```xml
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="true" />
```

### 2. Generación de recursos visuales *(Opcional)*
Si modificas los logotipos en `assets/images/` o la configuración en `pubspec.yaml`:

```bash
dart run flutter_launcher_icons          # Regenerar iconos de la app
dart run flutter_native_splash:create   # Actualizar pantalla de carga
dart run rename_app:main all="Saldo CMTA" # Aplicar nombre de la aplicación
```

### 3. Ejecución y compilación
Inyecta la clave de lectura del Sector 9 en formato hexadecimal (12 caracteres / 6 bytes):

* **Modo depuración (dispositivo físico):**
  ```bash
  flutter run --dart-define=CLAVE_SECTOR_9=A1B2C3D4E5F6
  ```

* **Generar APK de producción (Release):**
  ```bash
  flutter build apk --release --dart-define=CLAVE_SECTOR_9=A1B2C3D4E5F6
  ```

---
<a id="creditos"></a>
## 🤝 Créditos y Exención de Responsabilidad

* **Desarrollo:** Creado en Flutter a partir de documentación pública sobre el estándar MIFARE Classic, con asistencia de **Gemini** para la estructuración y revisión del código.
* **Recursos gráficos:** Iconos y pantalla de carga generados con herramientas de IA y editados en **GIMP**.

> [!NOTE]
> Este software se proporciona **"tal cual"**, con fines exclusivamente educativos y de interoperabilidad técnica. El autor no está afiliado, asociado ni respaldado por ningún Consorcio de Transportes ni entidad pública.

---
<a id="licencia"></a>
## 📄 Licencia

Distribuido bajo la licencia **Creative Commons Atribución-NoComercial-SinDerivadas 4.0 Internacional (CC BY-NC-ND 4.0)**.

Se permite consultar, descargar y compilar el código fuente únicamente para uso personal, estudio o auditoría técnica, manteniendo la atribución al autor original. **No está permitido**:

* Utilizar el código, total o parcialmente, con fines comerciales o lucrativos.
* Distribuir versiones modificadas o derivadas (incluyendo publicidad, rastreadores o sistemas de pago).
* Publicar aplicaciones derivadas en tiendas oficiales (*Google Play*, *App Store*, etc.) sin autorización expresa y por escrito del autor.
