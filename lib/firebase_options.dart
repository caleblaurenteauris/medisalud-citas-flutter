import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Credenciales de aplicación pública del proyecto Firebase ejer9-dashboard.
/// No colocar aquí claves privadas de GREEN-API o TextBee.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.iOS:
      case TargetPlatform.fuchsia:
        return web;
    }
  }

  static const web = FirebaseOptions(
    apiKey: 'AIzaSyCBbaOdlMKWwEK4i2CGBaHAXJTkKJMFFNM',
    appId: '1:704719020597:web:107d12e7477c2f2ef9c77c',
    messagingSenderId: '704719020597',
    projectId: 'ejer9-dashboard',
    authDomain: 'ejer9-dashboard.firebaseapp.com',
    storageBucket: 'ejer9-dashboard.firebasestorage.app',
  );

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyCAwjN54LIDXdyNz4hdOt8E5cDpFGqxpX0',
    appId: '1:704719020597:android:c85817208c344240f9c77c',
    messagingSenderId: '704719020597',
    projectId: 'ejer9-dashboard',
    storageBucket: 'ejer9-dashboard.firebasestorage.app',
  );
}
