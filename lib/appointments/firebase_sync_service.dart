import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'local_database_service.dart';
import 'models.dart';

/// Sincronización bidireccional entre SQLite local y Firebase Firestore (ejer9-dashboard).
class FirebaseSyncService {
  FirebaseSyncService._();
  static final instance = FirebaseSyncService._();

  final _firestore = FirebaseFirestore.instance;
  final _localDb = LocalDatabaseService.instance;

  CollectionReference<Map<String, dynamic>> _userAppointmentsRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('appointments');

  /// Guarda primero en SQLite y luego intenta sincronizar ese registro con Firebase.
  Future<MedicalAppointment> saveAndSync(MedicalAppointment appointment) async {
    final pendingAppt = appointment.copyWith(
      syncedToFirebase: false,
      clearSyncError: true,
    );
    await _localDb.upsertAppointment(pendingAppt);

    try {
      await _userAppointmentsRef(appointment.userId)
          .doc(appointment.id)
          .set(pendingAppt.toFirestoreMap(), SetOptions(merge: true))
          .timeout(const Duration(seconds: 8));
      final synced = pendingAppt.copyWith(
        syncedToFirebase: true,
        clearSyncError: true,
      );
      await _localDb.upsertAppointment(synced);
      return synced;
    } on FirebaseException catch (e) {
      final msg = _friendlyFirestoreError(e);
      await _localDb.markSynced(
        appointment.id,
        appointment.userId,
        synced: false,
        error: msg,
      );
      return pendingAppt.copyWith(syncedToFirebase: false, syncError: msg);
    } on TimeoutException {
      const msg = 'Sin conexión estable. Guardado localmente en espera de red.';
      await _localDb.markSynced(
        appointment.id,
        appointment.userId,
        synced: false,
        error: msg,
      );
      return pendingAppt.copyWith(syncedToFirebase: false, syncError: msg);
    } catch (_) {
      const msg = 'Guardado localmente. Sincronización pendiente con Firebase.';
      await _localDb.markSynced(
        appointment.id,
        appointment.userId,
        synced: false,
        error: msg,
      );
      return pendingAppt.copyWith(syncedToFirebase: false, syncError: msg);
    }
  }

  /// Elimina la cita en SQLite y, si existe en Firestore, la remueve también.
  Future<String?> deleteEverywhere(String id, String userId) async {
    await _localDb.deleteAppointment(id, userId);
    try {
      await _userAppointmentsRef(userId)
          .doc(id)
          .delete()
          .timeout(const Duration(seconds: 8));
      return null;
    } on FirebaseException catch (e) {
      return _friendlyFirestoreError(e);
    } catch (_) {
      return 'Se eliminó localmente; no se pudo confirmar en Firebase.';
    }
  }

  /// Sincronización completa: sube citas locales pendientes y descarga novedades de Firestore.
  Future<SyncSummary> syncAll(String userId) async {
    final localItems = await _localDb.getAppointments(userId);
    var uploaded = 0;
    var downloaded = 0;
    String? warning;

    final ref = _userAppointmentsRef(userId);

    for (final item in localItems.where((a) => !a.syncedToFirebase)) {
      try {
        await ref
            .doc(item.id)
            .set(item.toFirestoreMap(), SetOptions(merge: true))
            .timeout(const Duration(seconds: 8));
        await _localDb.markSynced(item.id, userId, synced: true);
        uploaded++;
      } on FirebaseException catch (e) {
        warning = _friendlyFirestoreError(e);
        await _localDb.markSynced(
          item.id,
          userId,
          synced: false,
          error: warning,
        );
      } catch (_) {
        warning ??= 'Algunos registros locales esperan conexión para subir.';
      }
    }

    try {
      final remoteSnap = await ref.get().timeout(const Duration(seconds: 8));
      final updatedLocal = await _localDb.getAppointments(userId);
      final localById = {for (final a in updatedLocal) a.id: a};

      for (final doc in remoteSnap.docs) {
        final data = doc.data();
        if ((data['id'] ?? '').toString().isEmpty) {
          data['id'] = doc.id;
        }
        if ((data['userId'] ?? '').toString().isEmpty) {
          data['userId'] = userId;
        }
        final remoteAppt = MedicalAppointment.fromFirestoreMap(data);
        final existing = localById[remoteAppt.id];
        if (existing == null ||
            remoteAppt.updatedAt.isAfter(existing.updatedAt)) {
          await _localDb.upsertAppointment(remoteAppt);
          downloaded++;
        }
      }
    } on FirebaseException catch (e) {
      warning ??= _friendlyFirestoreError(e);
    } on TimeoutException {
      warning ??= 'Tiempo de espera agotado al consultar Firebase.';
    } catch (_) {
      warning ??= 'No se pudieron consultar citas remotas en este momento.';
    }

    final finalList = await _localDb.getAppointments(userId);
    final pendingCount = finalList.where((a) => !a.syncedToFirebase).length;
    return SyncSummary(
      uploaded: uploaded,
      downloaded: downloaded,
      pendingCount: pendingCount,
      warning: warning,
    );
  }

  String _friendlyFirestoreError(FirebaseException e) => switch (e.code) {
        'permission-denied' =>
          'Reglas de Firestore restringen esta ruta. Datos seguros en SQLite.',
        'unavailable' ||
        'network-request-failed' =>
          'Sin conexión a Firebase. Guardado localmente en SQLite.',
        'unauthenticated' => 'Sesión expirada para sincronizar con Firebase.',
        _ => 'Pendiente de sincronización con Firebase (${e.code}).',
      };
}
