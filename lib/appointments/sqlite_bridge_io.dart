import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'models.dart';

/// Implementación nativa de persistencia local usando SQLite (`sqflite` / `sqflite_common_ffi`).
class PlatformLocalStorage {
  Database? _db;
  static bool _ffiInitialized = false;

  String get engineLabel =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS
          ? 'SQLite FFI local'
          : 'SQLite nativo';

  Future<Database> get _database async {
    if (_db != null && _db!.isOpen) return _db!;

    if ((Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
        !_ffiInitialized) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiInitialized = true;
    }

    final dir = await getApplicationSupportDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final dbPath = p.join(dir.path, 'citas_medicas_v1.db');

    _db = await openDatabase(
      dbPath,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE appointments (
            id TEXT NOT NULL,
            user_id TEXT NOT NULL,
            patient_name TEXT NOT NULL,
            patient_phone TEXT NOT NULL,
            doctor_id TEXT NOT NULL,
            doctor_name TEXT NOT NULL,
            specialty TEXT NOT NULL,
            clinic_branch TEXT NOT NULL,
            doctor_avatar_url TEXT NOT NULL,
            fee_pen REAL NOT NULL,
            date_iso TEXT NOT NULL,
            time_slot TEXT NOT NULL,
            modality TEXT NOT NULL,
            insurance_type TEXT NOT NULL DEFAULT 'particular',
            booking_code TEXT NOT NULL DEFAULT '',
            reason TEXT NOT NULL,
            notes TEXT NOT NULL,
            is_holiday INTEGER NOT NULL DEFAULT 0,
            holiday_name TEXT,
            status TEXT NOT NULL,
            synced_to_firebase INTEGER NOT NULL DEFAULT 0,
            sync_error TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (id, user_id)
          )
        ''');

        await db.execute('''
          CREATE INDEX idx_appointments_user_date
          ON appointments (user_id, date_iso, time_slot)
        ''');

        await db.execute('''
          CREATE TABLE doctors_cache (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            specialty TEXT NOT NULL,
            cmp_code TEXT NOT NULL,
            clinic_branch TEXT NOT NULL,
            city TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL,
            avatar_url TEXT NOT NULL,
            fee_pen REAL NOT NULL,
            rating REAL NOT NULL,
            available_slots TEXT NOT NULL,
            experience_years INTEGER NOT NULL,
            from_live_api INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE holidays_cache (
            year INTEGER NOT NULL,
            date_iso TEXT NOT NULL,
            local_name TEXT NOT NULL,
            country_code TEXT NOT NULL,
            PRIMARY KEY (year, date_iso)
          )
        ''');

        await db.execute('''
          CREATE TABLE app_preferences (
            pref_key TEXT PRIMARY KEY,
            pref_value TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE appointments ADD COLUMN insurance_type TEXT NOT NULL DEFAULT 'particular'",
          );
          await db.execute(
            "ALTER TABLE appointments ADD COLUMN booking_code TEXT NOT NULL DEFAULT ''",
          );
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS app_preferences (
              pref_key TEXT PRIMARY KEY,
              pref_value TEXT
            )
          ''');
        }
      },
    );
    return _db!;
  }

  Future<List<MedicalAppointment>> getAppointments(String userId) async {
    final db = await _database;
    final rows = await db.query(
      'appointments',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date_iso ASC, time_slot ASC',
    );
    return rows.map(MedicalAppointment.fromSqliteMap).toList();
  }

  Future<void> upsertAppointment(MedicalAppointment appt) async {
    final db = await _database;
    await db.insert(
      'appointments',
      appt.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAppointment(String id, String userId) async {
    final db = await _database;
    await db.delete(
      'appointments',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<void> markSynced(
    String id,
    String userId, {
    required bool synced,
    String? error,
  }) async {
    final db = await _database;
    await db.update(
      'appointments',
      {
        'synced_to_firebase': synced ? 1 : 0,
        'sync_error': error,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<bool> hasDuplicateSlot({
    required String userId,
    required String doctorId,
    required String dateIso,
    required String timeSlot,
    String? excludeId,
  }) async {
    final db = await _database;
    final where = excludeId == null
        ? 'user_id = ? AND doctor_id = ? AND date_iso = ? AND time_slot = ? AND status != ?'
        : 'user_id = ? AND doctor_id = ? AND date_iso = ? AND time_slot = ? AND status != ? AND id != ?';
    final args = excludeId == null
        ? [
            userId,
            doctorId,
            dateIso,
            timeSlot,
            AppointmentStatus.cancelada.name
          ]
        : [
            userId,
            doctorId,
            dateIso,
            timeSlot,
            AppointmentStatus.cancelada.name,
            excludeId,
          ];
    final rows = await db.query(
      'appointments',
      columns: ['id'],
      where: where,
      whereArgs: args,
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> cacheDoctors(List<DoctorProfile> doctors) async {
    final db = await _database;
    final batch = db.batch();
    batch.delete('doctors_cache');
    for (final doc in doctors) {
      batch.insert(
        'doctors_cache',
        doc.toSqliteMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<DoctorProfile>> getCachedDoctors() async {
    final db = await _database;
    final rows = await db.query('doctors_cache');
    return rows.map(DoctorProfile.fromSqliteMap).toList();
  }

  Future<void> cacheHolidays(int year, List<HolidayInfo> holidays) async {
    final db = await _database;
    final batch = db.batch();
    batch.delete('holidays_cache', where: 'year = ?', whereArgs: [year]);
    for (final holiday in holidays) {
      batch.insert(
        'holidays_cache',
        {'year': year, ...holiday.toSqliteMap()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<HolidayInfo>> getCachedHolidays(int year) async {
    final db = await _database;
    final rows = await db.query(
      'holidays_cache',
      where: 'year = ?',
      whereArgs: [year],
      orderBy: 'date_iso ASC',
    );
    return rows.map(HolidayInfo.fromSqliteMap).toList();
  }

  Future<String?> getPreference(String key) async {
    final db = await _database;
    final rows = await db.query(
      'app_preferences',
      columns: ['pref_value'],
      where: 'pref_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['pref_value']?.toString();
  }

  Future<void> setPreference(String key, String? value) async {
    final db = await _database;
    if (value == null || value.isEmpty) {
      await db.delete(
        'app_preferences',
        where: 'pref_key = ?',
        whereArgs: [key],
      );
      return;
    }
    await db.insert(
      'app_preferences',
      {'pref_key': key, 'pref_value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
