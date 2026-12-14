import 'models.dart';
import 'sqlite_bridge_io.dart'
    if (dart.library.js_interop) 'sqlite_bridge_web.dart';

/// Repositorio unificado de persistencia local (SQLite en móvil/escritorio, localStorage en Web).
class LocalDatabaseService {
  LocalDatabaseService._();
  static final instance = LocalDatabaseService._();

  final PlatformLocalStorage _storage = PlatformLocalStorage();

  String get engineLabel => _storage.engineLabel;

  Future<List<MedicalAppointment>> getAppointments(String userId) =>
      _storage.getAppointments(userId);

  Future<void> upsertAppointment(MedicalAppointment appt) =>
      _storage.upsertAppointment(appt);

  Future<void> deleteAppointment(String id, String userId) =>
      _storage.deleteAppointment(id, userId);

  Future<void> markSynced(
    String id,
    String userId, {
    required bool synced,
    String? error,
  }) =>
      _storage.markSynced(id, userId, synced: synced, error: error);

  Future<bool> hasDuplicateSlot({
    required String userId,
    required String doctorId,
    required String dateIso,
    required String timeSlot,
    String? excludeId,
  }) =>
      _storage.hasDuplicateSlot(
        userId: userId,
        doctorId: doctorId,
        dateIso: dateIso,
        timeSlot: timeSlot,
        excludeId: excludeId,
      );

  Future<void> cacheDoctors(List<DoctorProfile> doctors) =>
      _storage.cacheDoctors(doctors);

  Future<List<DoctorProfile>> getCachedDoctors() => _storage.getCachedDoctors();

  Future<void> cacheHolidays(int year, List<HolidayInfo> holidays) =>
      _storage.cacheHolidays(year, holidays);

  Future<List<HolidayInfo>> getCachedHolidays(int year) =>
      _storage.getCachedHolidays(year);

  Future<String?> getPreference(String key) => _storage.getPreference(key);

  Future<void> setPreference(String key, String? value) =>
      _storage.setPreference(key, value);
}
