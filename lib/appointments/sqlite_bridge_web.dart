import 'dart:convert';
import 'package:web/web.dart' as web;

import 'models.dart';

/// Implementación web de persistencia local (respaldo en localStorage del navegador).
class PlatformLocalStorage {
  static const _appointmentsKey = 'medisalud_appointments_v1';
  static const _doctorsKey = 'medisalud_doctors_v1';
  static const _holidaysPrefix = 'medisalud_holidays_v1_';

  String get engineLabel => 'Almacenamiento local Web';

  Future<List<MedicalAppointment>> getAppointments(String userId) async {
    final raw = web.window.localStorage.getItem(_appointmentsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    final list = decoded
        .whereType<Map>()
        .map((m) =>
            MedicalAppointment.fromSqliteMap(Map<String, dynamic>.from(m)))
        .where((a) => a.userId == userId)
        .toList();
    list.sort((a, b) =>
        '${a.dateIso}${a.timeSlot}'.compareTo('${b.dateIso}${b.timeSlot}'));
    return list;
  }

  Future<List<MedicalAppointment>> _allAppointments() async {
    final raw = web.window.localStorage.getItem(_appointmentsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) =>
            MedicalAppointment.fromSqliteMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> _saveAllAppointments(List<MedicalAppointment> all) async {
    final encoded = jsonEncode(all.map((e) => e.toSqliteMap()).toList());
    web.window.localStorage.setItem(_appointmentsKey, encoded);
  }

  Future<void> upsertAppointment(MedicalAppointment appt) async {
    final all = await _allAppointments();
    final idx =
        all.indexWhere((a) => a.id == appt.id && a.userId == appt.userId);
    if (idx >= 0) {
      all[idx] = appt;
    } else {
      all.add(appt);
    }
    await _saveAllAppointments(all);
  }

  Future<void> deleteAppointment(String id, String userId) async {
    final all = await _allAppointments();
    all.removeWhere((a) => a.id == id && a.userId == userId);
    await _saveAllAppointments(all);
  }

  Future<void> markSynced(
    String id,
    String userId, {
    required bool synced,
    String? error,
  }) async {
    final all = await _allAppointments();
    final idx = all.indexWhere((a) => a.id == id && a.userId == userId);
    if (idx >= 0) {
      all[idx] = all[idx].copyWith(
        syncedToFirebase: synced,
        syncError: error,
        clearSyncError: error == null,
      );
      await _saveAllAppointments(all);
    }
  }

  Future<bool> hasDuplicateSlot({
    required String userId,
    required String doctorId,
    required String dateIso,
    required String timeSlot,
    String? excludeId,
  }) async {
    final list = await getAppointments(userId);
    return list.any(
      (a) =>
          a.id != excludeId &&
          a.doctorId == doctorId &&
          a.dateIso == dateIso &&
          a.timeSlot == timeSlot &&
          a.status != AppointmentStatus.cancelada,
    );
  }

  Future<void> cacheDoctors(List<DoctorProfile> doctors) async {
    final encoded = jsonEncode(doctors.map((d) => d.toSqliteMap()).toList());
    web.window.localStorage.setItem(_doctorsKey, encoded);
  }

  Future<List<DoctorProfile>> getCachedDoctors() async {
    final raw = web.window.localStorage.getItem(_doctorsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) => DoctorProfile.fromSqliteMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> cacheHolidays(int year, List<HolidayInfo> holidays) async {
    final encoded = jsonEncode(holidays.map((h) => h.toSqliteMap()).toList());
    web.window.localStorage.setItem('$_holidaysPrefix$year', encoded);
  }

  Future<List<HolidayInfo>> getCachedHolidays(int year) async {
    final raw = web.window.localStorage.getItem('$_holidaysPrefix$year');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((m) => HolidayInfo.fromSqliteMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<String?> getPreference(String key) async =>
      web.window.localStorage.getItem('medisalud_pref_$key');

  Future<void> setPreference(String key, String? value) async {
    final storageKey = 'medisalud_pref_$key';
    if (value == null || value.isEmpty) {
      web.window.localStorage.removeItem(storageKey);
    } else {
      web.window.localStorage.setItem(storageKey, value);
    }
  }
}
