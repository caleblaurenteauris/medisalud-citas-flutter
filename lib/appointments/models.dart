import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Paleta clínica compartida en toda la app MediSalud.
class ClinicPalette {
  static const primary = Color(0xFF0D6E66);
  static const primaryDark = Color(0xFF094D47);
  static const primaryLight = Color(0xFF14B8A6);
  static const primarySoft = Color(0xFFDFF4F1);
  static const secondary = Color(0xFF0284C7);
  static const secondarySoft = Color(0xFFE0F2FE);
  static const ink = Color(0xFF0F172A);
  static const border = Color(0xFFD1DFE2);
  static const canvas = Color(0xFFEAF0F3);
  static const surfaceSoft = Color(0xFFF3F7F9);
  static const cardShadow = Color(0x140F172A);
}

/// Estado clínico y administrativo de una cita médica.
enum AppointmentStatus {
  confirmada,
  pendiente,
  completada,
  cancelada;

  String get label => switch (this) {
        AppointmentStatus.confirmada => 'Confirmada',
        AppointmentStatus.pendiente => 'Pendiente',
        AppointmentStatus.completada => 'Completada',
        AppointmentStatus.cancelada => 'Cancelada',
      };

  Color get color => switch (this) {
        AppointmentStatus.confirmada => const Color(0xFF059669),
        AppointmentStatus.pendiente => const Color(0xFFD97706),
        AppointmentStatus.completada => ClinicPalette.primary,
        AppointmentStatus.cancelada => const Color(0xFFDC2626),
      };

  IconData get icon => switch (this) {
        AppointmentStatus.confirmada => Icons.check_circle_outline_rounded,
        AppointmentStatus.pendiente => Icons.schedule_rounded,
        AppointmentStatus.completada => Icons.task_alt_rounded,
        AppointmentStatus.cancelada => Icons.cancel_outlined,
      };

  static AppointmentStatus fromString(String? raw) => switch (raw) {
        'confirmada' => AppointmentStatus.confirmada,
        'pendiente' => AppointmentStatus.pendiente,
        'completada' => AppointmentStatus.completada,
        'cancelada' => AppointmentStatus.cancelada,
        _ => AppointmentStatus.confirmada,
      };
}

/// Modalidad de atención de la cita.
enum AppointmentModality {
  presencial,
  teleconsulta;

  String get label => switch (this) {
        AppointmentModality.presencial => 'Presencial',
        AppointmentModality.teleconsulta => 'Teleconsulta',
      };

  String get subtitle => switch (this) {
        AppointmentModality.presencial => 'Atención en consultorio clínico',
        AppointmentModality.teleconsulta => 'Videoconsulta médica segura',
      };

  IconData get icon => switch (this) {
        AppointmentModality.presencial => Icons.local_hospital_outlined,
        AppointmentModality.teleconsulta => Icons.videocam_outlined,
      };

  static AppointmentModality fromString(String? raw) =>
      raw == 'teleconsulta' || raw == 'Teleconsulta'
          ? AppointmentModality.teleconsulta
          : AppointmentModality.presencial;
}

/// Cobertura o tipo de atención médica del paciente.
enum CoverageType {
  particular,
  eps,
  privado;

  String get label => switch (this) {
        CoverageType.particular => 'Particular',
        CoverageType.eps => 'Seguro EPS',
        CoverageType.privado => 'Seguro Privado',
      };

  IconData get icon => switch (this) {
        CoverageType.particular => Icons.payments_outlined,
        CoverageType.eps => Icons.health_and_safety_outlined,
        CoverageType.privado => Icons.verified_user_outlined,
      };

  static CoverageType fromString(String? raw) => switch (raw) {
        'eps' => CoverageType.eps,
        'privado' => CoverageType.privado,
        _ => CoverageType.particular,
      };
}

/// Metadatos visuales por especialidad médica.
IconData specialtyIcon(String specialty) => switch (specialty) {
      'Cardiología' => Icons.favorite_outline_rounded,
      'Medicina General' => Icons.medical_services_outlined,
      'Pediatría' => Icons.child_care_rounded,
      'Dermatología' => Icons.spa_outlined,
      'Neurología' => Icons.psychology_outlined,
      'Ginecología' => Icons.volunteer_activism_outlined,
      'Traumatología' => Icons.accessibility_new_rounded,
      'Oftalmología' => Icons.visibility_outlined,
      _ => Icons.local_hospital_outlined,
    };

/// Color distintivo por especialidad para identificación rápida en tarjetas.
Color specialtyColor(String specialty) => switch (specialty) {
      'Cardiología' => const Color(0xFFE11D48),
      'Medicina General' => const Color(0xFF0D6E66),
      'Pediatría' => const Color(0xFF0284C7),
      'Dermatología' => const Color(0xFFD97706),
      'Neurología' => const Color(0xFF4F46E5),
      'Ginecología' => const Color(0xFF9333EA),
      'Traumatología' => const Color(0xFFEA580C),
      'Oftalmología' => const Color(0xFF0891B2),
      _ => ClinicPalette.primary,
    };

/// Perfil de médico especialista obtenido desde la API REST y cacheado en SQLite.
class DoctorProfile {
  const DoctorProfile({
    required this.id,
    required this.name,
    required this.specialty,
    required this.cmpCode,
    required this.clinicBranch,
    required this.city,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    required this.feePen,
    required this.rating,
    required this.availableSlots,
    required this.experienceYears,
    required this.fromLiveApi,
  });

  final String id;
  final String name;
  final String specialty;
  final String cmpCode;
  final String clinicBranch;
  final String city;
  final String email;
  final String phone;
  final String avatarUrl;
  final double feePen;
  final double rating;
  final List<String> availableSlots;
  final int experienceYears;
  final bool fromLiveApi;

  Map<String, dynamic> toSqliteMap() => {
        'id': id,
        'name': name,
        'specialty': specialty,
        'cmp_code': cmpCode,
        'clinic_branch': clinicBranch,
        'city': city,
        'email': email,
        'phone': phone,
        'avatar_url': avatarUrl,
        'fee_pen': feePen,
        'rating': rating,
        'available_slots': availableSlots.join('|'),
        'experience_years': experienceYears,
        'from_live_api': fromLiveApi ? 1 : 0,
      };

  factory DoctorProfile.fromSqliteMap(Map<String, dynamic> map) {
    final slotsRaw = (map['available_slots'] ?? '').toString();
    return DoctorProfile(
      id: '${map['id'] ?? ''}',
      name: '${map['name'] ?? ''}',
      specialty: '${map['specialty'] ?? ''}',
      cmpCode: '${map['cmp_code'] ?? ''}',
      clinicBranch: '${map['clinic_branch'] ?? ''}',
      city: '${map['city'] ?? 'Lima'}',
      email: '${map['email'] ?? ''}',
      phone: '${map['phone'] ?? ''}',
      avatarUrl: '${map['avatar_url'] ?? ''}',
      feePen: (map['fee_pen'] as num?)?.toDouble() ?? 120,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      availableSlots: slotsRaw.isEmpty
          ? const ['09:00', '10:30', '15:00', '17:00']
          : slotsRaw.split('|'),
      experienceYears: (map['experience_years'] as num?)?.toInt() ?? 8,
      fromLiveApi: (map['from_live_api'] as num?)?.toInt() == 1,
    );
  }
}

/// Clima en tiempo real de una sede médica (Open-Meteo API).
class ClinicWeather {
  const ClinicWeather({
    required this.city,
    required this.temperatureC,
    required this.humidity,
    required this.weatherCode,
    required this.conditionLabel,
    required this.healthAdvice,
    required this.updatedAt,
  });

  final String city;
  final double temperatureC;
  final int humidity;
  final int weatherCode;
  final String conditionLabel;
  final String healthAdvice;
  final DateTime updatedAt;
}

/// Feriado nacional para validar fechas de atención (Nager.Date API).
class HolidayInfo {
  const HolidayInfo({
    required this.dateIso,
    required this.localName,
    required this.countryCode,
  });

  final String dateIso;
  final String localName;
  final String countryCode;

  Map<String, dynamic> toSqliteMap() => {
        'date_iso': dateIso,
        'local_name': localName,
        'country_code': countryCode,
      };

  factory HolidayInfo.fromSqliteMap(Map<String, dynamic> map) => HolidayInfo(
        dateIso: '${map['date_iso'] ?? ''}',
        localName: '${map['local_name'] ?? ''}',
        countryCode: '${map['country_code'] ?? 'PE'}',
      );
}

/// Cita médica almacenada localmente en SQLite y sincronizada con Firestore.
class MedicalAppointment {
  const MedicalAppointment({
    required this.id,
    required this.userId,
    required this.patientName,
    required this.patientPhone,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.clinicBranch,
    required this.doctorAvatarUrl,
    required this.feePen,
    required this.dateIso,
    required this.timeSlot,
    required this.modality,
    required this.coverage,
    required this.bookingCode,
    required this.reason,
    required this.notes,
    required this.isHoliday,
    this.holidayName,
    required this.status,
    required this.syncedToFirebase,
    this.syncError,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String patientName;
  final String patientPhone;
  final String doctorId;
  final String doctorName;
  final String specialty;
  final String clinicBranch;
  final String doctorAvatarUrl;
  final double feePen;
  final String dateIso;
  final String timeSlot;
  final AppointmentModality modality;
  final CoverageType coverage;
  final String bookingCode;
  final String reason;
  final String notes;
  final bool isHoliday;
  final String? holidayName;
  final AppointmentStatus status;
  final bool syncedToFirebase;
  final String? syncError;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayCode => bookingCode.isNotEmpty
      ? bookingCode
      : 'MS-${id.hashCode.abs().toString().padLeft(4, '0').substring(0, 4)}';

  MedicalAppointment copyWith({
    String? id,
    String? userId,
    String? patientName,
    String? patientPhone,
    String? doctorId,
    String? doctorName,
    String? specialty,
    String? clinicBranch,
    String? doctorAvatarUrl,
    double? feePen,
    String? dateIso,
    String? timeSlot,
    AppointmentModality? modality,
    CoverageType? coverage,
    String? bookingCode,
    String? reason,
    String? notes,
    bool? isHoliday,
    String? holidayName,
    bool clearHolidayName = false,
    AppointmentStatus? status,
    bool? syncedToFirebase,
    String? syncError,
    bool clearSyncError = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      MedicalAppointment(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        patientName: patientName ?? this.patientName,
        patientPhone: patientPhone ?? this.patientPhone,
        doctorId: doctorId ?? this.doctorId,
        doctorName: doctorName ?? this.doctorName,
        specialty: specialty ?? this.specialty,
        clinicBranch: clinicBranch ?? this.clinicBranch,
        doctorAvatarUrl: doctorAvatarUrl ?? this.doctorAvatarUrl,
        feePen: feePen ?? this.feePen,
        dateIso: dateIso ?? this.dateIso,
        timeSlot: timeSlot ?? this.timeSlot,
        modality: modality ?? this.modality,
        coverage: coverage ?? this.coverage,
        bookingCode: bookingCode ?? this.bookingCode,
        reason: reason ?? this.reason,
        notes: notes ?? this.notes,
        isHoliday: isHoliday ?? this.isHoliday,
        holidayName:
            clearHolidayName ? null : (holidayName ?? this.holidayName),
        status: status ?? this.status,
        syncedToFirebase: syncedToFirebase ?? this.syncedToFirebase,
        syncError: clearSyncError ? null : (syncError ?? this.syncError),
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toSqliteMap() => {
        'id': id,
        'user_id': userId,
        'patient_name': patientName,
        'patient_phone': patientPhone,
        'doctor_id': doctorId,
        'doctor_name': doctorName,
        'specialty': specialty,
        'clinic_branch': clinicBranch,
        'doctor_avatar_url': doctorAvatarUrl,
        'fee_pen': feePen,
        'date_iso': dateIso,
        'time_slot': timeSlot,
        'modality': modality.name,
        'insurance_type': coverage.name,
        'booking_code': displayCode,
        'reason': reason,
        'notes': notes,
        'is_holiday': isHoliday ? 1 : 0,
        'holiday_name': holidayName,
        'status': status.name,
        'synced_to_firebase': syncedToFirebase ? 1 : 0,
        'sync_error': syncError,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory MedicalAppointment.fromSqliteMap(Map<String, dynamic> map) {
    final id = '${map['id'] ?? ''}';
    final rawCode = '${map['booking_code'] ?? ''}';
    return MedicalAppointment(
      id: id,
      userId: '${map['user_id'] ?? ''}',
      patientName: '${map['patient_name'] ?? ''}',
      patientPhone: '${map['patient_phone'] ?? ''}',
      doctorId: '${map['doctor_id'] ?? ''}',
      doctorName: '${map['doctor_name'] ?? ''}',
      specialty: '${map['specialty'] ?? ''}',
      clinicBranch: '${map['clinic_branch'] ?? ''}',
      doctorAvatarUrl: '${map['doctor_avatar_url'] ?? ''}',
      feePen: (map['fee_pen'] as num?)?.toDouble() ?? 120,
      dateIso: '${map['date_iso'] ?? ''}',
      timeSlot: '${map['time_slot'] ?? ''}',
      modality: AppointmentModality.fromString(map['modality']?.toString()),
      coverage: CoverageType.fromString(map['insurance_type']?.toString()),
      bookingCode: rawCode,
      reason: '${map['reason'] ?? ''}',
      notes: '${map['notes'] ?? ''}',
      isHoliday: (map['is_holiday'] as num?)?.toInt() == 1,
      holidayName: map['holiday_name']?.toString(),
      status: AppointmentStatus.fromString(map['status']?.toString()),
      syncedToFirebase: (map['synced_to_firebase'] as num?)?.toInt() == 1,
      syncError: map['sync_error']?.toString(),
      createdAt:
          DateTime.tryParse('${map['created_at'] ?? ''}') ?? DateTime.now(),
      updatedAt:
          DateTime.tryParse('${map['updated_at'] ?? ''}') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => {
        'id': id,
        'userId': userId,
        'patientName': patientName,
        'patientPhone': patientPhone,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'specialty': specialty,
        'clinicBranch': clinicBranch,
        'doctorAvatarUrl': doctorAvatarUrl,
        'feePen': feePen,
        'dateIso': dateIso,
        'timeSlot': timeSlot,
        'modality': modality.name,
        'coverage': coverage.name,
        'bookingCode': displayCode,
        'reason': reason,
        'notes': notes,
        'isHoliday': isHoliday,
        'holidayName': holidayName,
        'status': status.name,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory MedicalAppointment.fromFirestoreMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
      return DateTime.now();
    }

    return MedicalAppointment(
      id: '${map['id'] ?? ''}',
      userId: '${map['userId'] ?? ''}',
      patientName: '${map['patientName'] ?? ''}',
      patientPhone: '${map['patientPhone'] ?? ''}',
      doctorId: '${map['doctorId'] ?? ''}',
      doctorName: '${map['doctorName'] ?? ''}',
      specialty: '${map['specialty'] ?? ''}',
      clinicBranch: '${map['clinicBranch'] ?? ''}',
      doctorAvatarUrl: '${map['doctorAvatarUrl'] ?? ''}',
      feePen: (map['feePen'] as num?)?.toDouble() ?? 120,
      dateIso: '${map['dateIso'] ?? ''}',
      timeSlot: '${map['timeSlot'] ?? ''}',
      modality: AppointmentModality.fromString(map['modality']?.toString()),
      coverage: CoverageType.fromString(map['coverage']?.toString()),
      bookingCode: '${map['bookingCode'] ?? ''}',
      reason: '${map['reason'] ?? ''}',
      notes: '${map['notes'] ?? ''}',
      isHoliday: map['isHoliday'] == true,
      holidayName: map['holidayName']?.toString(),
      status: AppointmentStatus.fromString(map['status']?.toString()),
      syncedToFirebase: true,
      syncError: null,
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }
}

/// Resultado de sincronización entre SQLite y Firebase Firestore.
class SyncSummary {
  const SyncSummary({
    required this.uploaded,
    required this.downloaded,
    required this.pendingCount,
    this.warning,
  });

  final int uploaded;
  final int downloaded;
  final int pendingCount;
  final String? warning;
}
