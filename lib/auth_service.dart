import 'dart:async';
import 'dart:convert';

import 'app_config.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

const principalAdminEmail = String.fromEnvironment(
  'PRINCIPAL_ADMIN_EMAIL',
  defaultValue: 'caleblaurenteauris@gmail.com',
);
const smsScriptUrl = appsScriptUrl;
const googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue:
      '704719020597-1tmg3tr298b2ej2lj5nvv2hnke67tr1k.apps.googleusercontent.com',
);

bool get isPrincipalAdmin =>
    FirebaseAuth.instance.currentUser?.email?.toLowerCase() ==
    principalAdminEmail;

class AuthService {
  AuthService._();
  static final instance = AuthService._();
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  bool _googleInitialized = false;

  Future<UserCredential> signInEmail(String email, String password) =>
      auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<RegistrationDetails> verifyRegistrationCode(
      String email, String code) async {
    final response = await _callAppsScript({
      'accion': 'verificar',
      'email': email.trim().toLowerCase(),
      'codigo': code.trim(),
    });
    final data = response['datos'];
    if (data is! Map)
      throw const AuthException(
          'El formulario no devolvió los datos esperados.');
    return RegistrationDetails.fromJson(Map<String, dynamic>.from(data));
  }

  Future<RegistrationCompletion> createAccountFromForm({
    required RegistrationDetails details,
    required String email,
    required String code,
    required String password,
  }) async {
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final user = credential.user!;
    try {
      await user.updateDisplayName(details.fullName);
      var emailVerificationLinkSent = false;
      try {
        await _callAppsScript({
          'accion': 'confirmar_correo',
          'email': email.trim().toLowerCase(),
          'codigo': code.trim(),
        });
        await user.reload();
        await user.getIdToken(true);
      } catch (_) {
        emailVerificationLinkSent = true;
        try {
          await user.sendEmailVerification();
        } catch (_) {
          emailVerificationLinkSent = false;
        }
      }

      if (user.email?.toLowerCase() != principalAdminEmail) {
        await firestore.collection('access_requests').doc(user.uid).set({
          'name': details.fullName,
          'email': email.trim().toLowerCase(),
          'status': 'pending',
          'provider': 'registration_form',
          'requestedAt': FieldValue.serverTimestamp(),
        });
      }
      await auth.signOut();
      return RegistrationCompletion(
          emailVerificationLinkSent: emailVerificationLinkSent);
    } catch (_) {
      if (auth.currentUser?.uid == user.uid) await auth.signOut();
      rethrow;
    }
  }

  Future<UserCredential> signInGoogle() async {
    if (kIsWeb) {
      return auth.signInWithPopup(
        GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
      );
    }
    if (defaultTargetPlatform == TargetPlatform.windows) {
      // firebase_auth_windows usa el proveedor nativo de Firebase; google_sign_in
      // no registra un plugin de escritorio para Windows.
      return auth.signInWithProvider(GoogleAuthProvider());
    }
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize(
        serverClientId:
            googleServerClientId.isEmpty ? null : googleServerClientId,
      );
      _googleInitialized = true;
    }
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthException(
        'Google no devolvió el token. Revisa el cliente OAuth y la huella SHA-1.',
      );
    }
    return auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  Future<void> sendSms(String phone) async {
    if (appsScriptUrl.isEmpty) {
      throw const AuthException(
        'El servicio de verificación aún no está configurado.',
      );
    }
    await _callAppsScript({'accion': 'sms_enviar', 'telefono': phone.trim()});
  }

  Future<UserCredential> verifySms(String phone, String code) async {
    final result = await _callAppsScript({
      'accion': 'sms_ingresar',
      'telefono': phone.trim(),
      'codigo': code.trim(),
    });
    final token = result['token']?.toString();
    if (token == null || token.isEmpty || token == 'null') {
      throw const AuthException(
        'El servidor SMS no devolvió el token de acceso.',
      );
    }
    return auth.signInWithCustomToken(token);
  }

  Future<void> beginWhatsApp(String name, String phone) async {
    if (auth.currentUser == null) await auth.signInAnonymously();
    final user = auth.currentUser;
    if (user == null || !user.isAnonymous) {
      throw const AuthException(
        'No se pudo iniciar la sesión temporal de WhatsApp.',
      );
    }
    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw const AuthException(
        'No se pudo validar la sesión temporal de WhatsApp.',
      );
    }
    await _callAppsScript({
      'accion': 'whatsapp_enviar',
      'telefono': phone.trim(),
      'nombre': name.trim().isEmpty ? 'Usuario' : name.trim(),
      'idToken': idToken,
    });
  }

  Future<UserCredential> verifyWhatsApp(String phone, String code) async {
    final user = auth.currentUser;
    if (user == null || !user.isAnonymous) {
      throw const AuthException(
        'La sesión temporal de WhatsApp venció. Solicita un código nuevo.',
      );
    }
    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw const AuthException(
        'No se pudo validar la sesión temporal de WhatsApp.',
      );
    }
    final result = await _callAppsScript({
      'accion': 'whatsapp_verificar',
      'telefono': phone.trim(),
      'codigo': code.trim(),
      'idToken': idToken,
    });
    final token = result['token']?.toString();
    if (token == null || token.isEmpty || token == 'null') {
      throw const AuthException(
        'El servidor WhatsApp no devolvió el token de acceso.',
      );
    }
    return auth.signInWithCustomToken(token);
  }

  Future<Map<String, dynamic>> _callAppsScript(Map<String, String> data) async {
    final uri = Uri.tryParse(appsScriptUrl);
    if (uri == null || !uri.hasScheme) {
      throw const AuthException('La URL de Apps Script no es válida.');
    }
    try {
      final client = http.Client();
      try {
        var response = await client
            .post(
              uri,
              headers: {'Content-Type': 'text/plain'},
              body: jsonEncode(data),
            )
            .timeout(const Duration(seconds: 30));
        final redirect = response.headers['location'];
        if (response.statusCode >= 300 &&
            response.statusCode < 400 &&
            redirect != null) {
          response = await client
              .get(Uri.parse(redirect))
              .timeout(const Duration(seconds: 30));
        }
        if (response.statusCode != 200) {
          throw const AuthException(
            'El servicio de verificación no pudo procesar la solicitud.',
          );
        }
        final result = jsonDecode(response.body) as Map<String, dynamic>;
        if (result['ok'] != true) {
          throw AuthException(_smsMessage(result['error']?.toString()));
        }
        return result;
      } finally {
        client.close();
      }
    } on TimeoutException {
      throw const AuthException(
        'El servicio de verificación tardó demasiado. Inténtalo nuevamente.',
      );
    } on http.ClientException {
      throw const AuthException(
        'No se pudo conectar con Apps Script. Revisa internet y la URL.',
      );
    } on FormatException {
      throw const AuthException(
        'Apps Script devolvió una respuesta no válida.',
      );
    }
  }

  String _smsMessage(String? code) => switch (code) {
        'TELEFONO_INVALIDO' =>
          'Ingresa un celular peruano válido con prefijo +51.',
        'CODIGO_FORMATO' => 'El código debe tener 6 dígitos.',
        'SIN_CODIGO' =>
          'No encontramos un registro con ese correo. Revisa que sea el mismo del formulario.',
        'CODIGO_INCORRECTO' =>
          'El código no coincide. Revísalo e inténtalo de nuevo.',
        'DEMASIADOS_INTENTOS' =>
          'Se superó el número de intentos. Solicita un nuevo código.',
        'CONTRASENA_INVALIDA' =>
          'La contraseña debe tener al menos 8 caracteres y combinar letras y números.',
        'SIN_CUENTA' =>
          'No se pudo terminar de crear la cuenta. Contacta al administrador.',
        'SIN_REGISTRO' =>
          'No encontramos el formulario enviado con ese correo.',
        'SESION_TEMPORAL_INVALIDA' =>
          'La sesión temporal venció. Vuelve a iniciar la verificación por WhatsApp.',
        'WHATSAPP_NO_CONFIGURADO' =>
          'WhatsApp aún no está configurado. El administrador debe revisar GREEN-API.',
        'WHATSAPP_NO_ENVIADO' =>
          'GREEN-API no pudo enviar el mensaje. Revisa que la instancia esté autorizada '
              'y el teléfono vinculado tenga conexión.',
        'WHATSAPP_ESPERA' =>
          'Espera un minuto antes de solicitar otro código por WhatsApp.',
        'WHATSAPP_LIMITE_DIARIO' =>
          'Se alcanzó el límite diario de códigos por WhatsApp.',
        'ACCESO_DENEGADO' =>
          'El administrador denegó el acceso de esta cuenta.',
        'CUENTA_DESHABILITADA' =>
          'Esta cuenta está deshabilitada. Pide al administrador que la revise.',
        'CODIGO_EXPIRADO' => 'El código venció. Solicita uno nuevo.',
        'ESPERA' => 'Espera un minuto antes de solicitar otro código.',
        'LIMITE_NUMERO' ||
        'LIMITE_DIARIO' =>
          'Se alcanzó el límite temporal de mensajes de verificación.',
        'SMS_NO_ENVIADO' ||
        'SMS_NO_CONFIGURADO' ||
        'NO_CONFIGURADO' =>
          'TextBee aún no está listo. Revisa la configuración del servidor.',
        _ =>
          'No se pudo completar la verificación. Revisa el correo y el código e inténtalo otra vez.',
      };

  Future<void> _submitAccessRequest(
    User user, {
    required String provider,
  }) async {
    if (user.email?.toLowerCase() == principalAdminEmail) return;
    final ref = firestore.collection('access_requests').doc(user.uid);
    final existing = await ref.get();
    if (!existing.exists) {
      await ref.set({
        'name': user.displayName ?? user.email?.split('@').first ?? 'Usuario',
        'email': user.email ?? '',
        'status': 'pending',
        'provider': provider,
        'requestedAt': FieldValue.serverTimestamp(),
      });
      throw const AuthException(
        'Tu acceso está pendiente de aprobación del administrador.',
      );
    }
    final status = existing.data()?['status'];
    if (status == 'denied') {
      throw const AuthException(
        'El administrador denegó el acceso de esta cuenta.',
      );
    }
    if (status != 'approved') {
      throw const AuthException(
        'Tu acceso está pendiente de aprobación del administrador.',
      );
    }
  }

  Future<void> checkAccess(User user) async {
    if (user.email?.toLowerCase() == principalAdminEmail) return;
    if (user.isAnonymous) {
      final request =
          await firestore.collection('access_requests').doc(user.uid).get();
      if (!request.exists) {
        throw const AuthException('Completa la verificación por WhatsApp.');
      }
      final status = request.data()?['status'];
      if (status == 'denied') {
        throw const AuthException('El administrador denegó el acceso.');
      }
      if (status != 'approved') {
        throw const AuthException(
          'WhatsApp verificado. Tu acceso está pendiente de aprobación.',
        );
      }
      return;
    }
    if (user.email != null &&
        user.providerData.any((p) => p.providerId == 'password') &&
        !user.emailVerified) {
      throw const AuthException(
        'Verifica tu correo desde el enlace que te enviamos.',
      );
    }
    await _submitAccessRequest(
      user,
      provider: user.providerData.firstOrNull?.providerId ?? 'unknown',
    );
  }

  Future<void> signOut() async {
    await auth.signOut();
    try {
      await GoogleSignIn.instance.signOut().timeout(const Duration(seconds: 2));
    } catch (_) {
      // Firebase ya quedó desconectado; la sesión Google es secundaria.
    }
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}

class RegistrationDetails {
  const RegistrationDetails(
      {required this.firstName,
      required this.lastName,
      required this.dni,
      required this.phone,
      required this.position});
  final String firstName;
  final String lastName;
  final String dni;
  final String phone;
  final String position;
  String get fullName => '$firstName $lastName'.trim();
  factory RegistrationDetails.fromJson(Map<String, dynamic> json) =>
      RegistrationDetails(
        firstName: '${json['nombres'] ?? ''}',
        lastName: '${json['apellidos'] ?? ''}',
        dni: '${json['dni'] ?? ''}',
        phone: '${json['celular'] ?? ''}',
        position: '${json['cargo'] ?? ''}',
      );
}

class RegistrationCompletion {
  const RegistrationCompletion({required this.emailVerificationLinkSent});
  final bool emailVerificationLinkSent;
}
