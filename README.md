# MediSalud — App Multiplataforma de Gestión de Citas Médicas

Aplicación desarrollada en **Flutter** para **Android, Web y Windows** orientada a la reserva, consulta y control de citas médicas por especialidad y sede, con persistencia local, sincronización en la nube, consumo de APIs REST, autenticación multicanal y soporte multiidioma.

---

## Funcionalidades principales

- **Gestión de citas médicas:**
  - Directorio de especialistas por especialidad y sede clínica (`Lima`, `Arequipa`, `Trujillo`, `Cusco`).
  - Reserva de turnos con validación automática para evitar cruces o duplicidad de horarios.
  - Visualización de pase digital con código de cita y seguimiento de estado (*Confirmada*, *Pendiente*, *Completada*, *Cancelada*).
- **Persistencia local y sincronización en la nube:**
  - Almacenamiento local mediante **SQLite** (`sqflite` / `sqflite_common_ffi` en móvil y escritorio, con almacenamiento local en Web).
  - Sincronización bidireccional con **Cloud Firestore** por usuario.
- **Consumo de 3 APIs REST (`http`):**
  - **RandomUser API:** generación del directorio dinámico de especialistas médicos con caché local.
  - **Open-Meteo API:** consulta de clima en tiempo real de la sede seleccionada.
  - **Nager.Date API:** consulta de feriados nacionales de Perú para validar fechas de atención.
- **Autenticación y control de acceso:**
  - Inicio de sesión con **Correo y contraseña**, **Google Sign-In**, **OTP por SMS** (TextBee) y **OTP por WhatsApp** (GREEN-API).
  - Flujo de registro y aprobación de solicitudes de acceso mediante **Google Apps Script** y Firestore.
- **Internacionalización y localización (`i18n / l10n`):**
  - Soporte completo en **4 idiomas**: Español (`es`), Inglés (`en`), Francés (`fr`) y Árabe (`ar` con dirección **RTL**).
  - Formateo regional de fechas, moneda y porcentajes con `package:intl`.

---

## Stack tecnológico

- **Framework y lenguaje:** Flutter / Dart (`SDK ^3.5.0`)
- **Backend y nube:** Firebase Authentication, Cloud Firestore, Google Apps Script (`backend/textbee/Code.gs`)
- **Persistencia local:** SQLite (`sqflite`, `sqflite_common_ffi`)
- **APIs y utilidades:** `http`, `google_sign_in`, `url_launcher`, `flutter_localizations`, `intl`

---

## Estructura principal

```text
lib/
├── appointments/          # Módulos de citas, APIs REST, SQLite y sincronización Firestore
├── l10n/                  # Archivos .arb (es, en, fr, ar) y controlador de idioma
├── app_config.dart        # Configuración de endpoints Apps Script (--dart-define)
├── auth_service.dart      # Lógica de autenticación multicanal
├── registration_flow.dart # Flujo de registro y verificación
└── main.dart              # Punto de entrada, tema Material 3 y login
backend/
└── textbee/               # Código Google Apps Script para registro y envío OTP
```

---

## Cómo ejecutar el proyecto

```bash
# 1. Instalar dependencias
flutter pub get

# 2. Generar archivos de localización (si es necesario)
flutter gen-l10n

# 3. Ejecutar pruebas unitarias y análisis estático
flutter analyze
flutter test

# 4. Iniciar la aplicación (Web, Android o Windows)
flutter run -d chrome
```

> **Nota sobre configuración:** Las claves privadas de TextBee, GREEN-API y el proyecto Firebase del backend se configuran como propiedades privadas en Google Apps Script, sin exponerse en el cliente Flutter. Consulta [MANUAL_APPS_SCRIPT.md](MANUAL_APPS_SCRIPT.md) para el detalle del despliegue.
