import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'local_database_service.dart';
import 'models.dart';

/// Servicio REST que consume 3 APIs externas distintas mediante `package:http`:
/// 1. RandomUser API: Directorio dinámico de especialistas médicos.
/// 2. Open-Meteo API: Clima en tiempo real de la sede clínica y recomendación sanitaria.
/// 3. Nager.Date API: Feriados nacionales (Perú) para validar fechas de cita.
class MedicalApiService {
  MedicalApiService._();
  static final instance = MedicalApiService._();

  static const _timeout = Duration(seconds: 10);

  static const _specialties = [
    'Cardiología',
    'Medicina General',
    'Pediatría',
    'Dermatología',
    'Neurología',
    'Ginecología',
    'Traumatología',
    'Oftalmología',
  ];

  static const _branches = [
    ('Sede Miraflores', 'Lima'),
    ('Sede San Isidro', 'Lima'),
    ('Sede Cayma', 'Arequipa'),
    ('Sede El Golf', 'Trujillo'),
    ('Sede Wanchaq', 'Cusco'),
    ('Sede Surco', 'Lima'),
    ('Sede Yanahuara', 'Arequipa'),
    ('Sede Larco', 'Trujillo'),
  ];

  static const _fees = [140.0, 90.0, 110.0, 125.0, 160.0, 130.0, 135.0, 115.0];

  static const _slotGroups = [
    ['08:30', '10:00', '11:30', '15:30', '17:00'],
    ['09:00', '10:30', '14:00', '16:00', '18:00'],
    ['08:00', '09:30', '11:00', '15:00', '16:30'],
    ['09:30', '11:00', '14:30', '16:30', '18:30'],
  ];

  static const cityCoordinates = <String, (double lat, double lon)>{
    'Lima': (-12.0464, -77.0428),
    'Arequipa': (-16.4090, -71.5375),
    'Trujillo': (-8.1116, -79.0287),
    'Cusco': (-13.5319, -71.9675),
  };

  /// API 1: Obtiene médicos desde RandomUser API y los guarda en caché SQLite.
  Future<({List<DoctorProfile> doctors, bool fromLiveApi})> fetchDoctors({
    bool forceRefresh = false,
  }) async {
    final db = LocalDatabaseService.instance;
    if (!forceRefresh) {
      final cached = await db.getCachedDoctors();
      if (cached.isNotEmpty) {
        return (doctors: cached, fromLiveApi: cached.first.fromLiveApi);
      }
    }

    final uri = Uri.parse(
      'https://randomuser.me/api/?results=8&nat=es&seed=medisalud2026',
    );
    try {
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw const ApiException('No se pudo consultar el directorio médico.');
      }
      final body = jsonDecode(response.body);
      final results = (body is Map ? body['results'] : null) as List?;
      if (results == null || results.isEmpty) {
        throw const ApiException('La API médica devolvió una lista vacía.');
      }

      final doctors = <DoctorProfile>[];
      for (var i = 0; i < results.length; i++) {
        final raw = Map<String, dynamic>.from(results[i] as Map);
        final nameMap = Map<String, dynamic>.from(raw['name'] as Map? ?? {});
        final pictureMap =
            Map<String, dynamic>.from(raw['picture'] as Map? ?? {});
        final loginMap = Map<String, dynamic>.from(raw['login'] as Map? ?? {});
        final gender = (raw['gender'] ?? 'male').toString();
        final prefix = gender == 'female' ? 'Dra.' : 'Dr.';
        final first = (nameMap['first'] ?? 'Especialista').toString().trim();
        final last = (nameMap['last'] ?? 'Médico').toString().trim();
        final branch = _branches[i % _branches.length];
        final cmpNumber = 54120 + (i * 1379);

        doctors.add(
          DoctorProfile(
            id: (loginMap['uuid'] ?? 'doc_$i').toString(),
            name: '$prefix $first $last',
            specialty: _specialties[i % _specialties.length],
            cmpCode: 'CMP $cmpNumber',
            clinicBranch: branch.$1,
            city: branch.$2,
            email: (raw['email'] ?? 'citas@medisalud.pe').toString(),
            phone: (raw['cell'] ?? raw['phone'] ?? '999-000-111').toString(),
            avatarUrl: (pictureMap['medium'] ?? '').toString(),
            feePen: _fees[i % _fees.length],
            rating: double.parse((4.6 + ((i % 4) * 0.1)).toStringAsFixed(1)),
            availableSlots: _slotGroups[i % _slotGroups.length],
            experienceYears: 6 + (i * 2),
            fromLiveApi: true,
          ),
        );
      }

      await db.cacheDoctors(doctors);
      return (doctors: doctors, fromLiveApi: true);
    } catch (_) {
      final cached = await db.getCachedDoctors();
      if (cached.isNotEmpty) {
        return (doctors: cached, fromLiveApi: false);
      }
      final fallback = _fallbackDoctors();
      await db.cacheDoctors(fallback);
      return (doctors: fallback, fromLiveApi: false);
    }
  }

  /// API 2: Clima actual de la sede clínica mediante Open-Meteo REST API.
  Future<ClinicWeather> fetchClinicWeather(String city) async {
    final coords = cityCoordinates[city] ?? cityCoordinates['Lima']!;
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${coords.$1}&longitude=${coords.$2}'
      '&current=temperature_2m,relative_humidity_2m,weather_code'
      '&timezone=auto',
    );
    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw const ApiException('No se pudo obtener el clima de la sede.');
    }
    final data = jsonDecode(response.body);
    if (data is! Map || data['current'] is! Map) {
      throw const ApiException('Respuesta climática inesperada.');
    }
    final current = Map<String, dynamic>.from(data['current'] as Map);
    final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 20.0;
    final humidity = (current['relative_humidity_2m'] as num?)?.toInt() ?? 65;
    final code = (current['weather_code'] as num?)?.toInt() ?? 0;

    final (label, advice) = _interpretWeather(code, temp, humidity);
    return ClinicWeather(
      city: city,
      temperatureC: temp,
      humidity: humidity,
      weatherCode: code,
      conditionLabel: label,
      healthAdvice: advice,
      updatedAt: DateTime.now(),
    );
  }

  /// API 3: Feriados nacionales de Perú mediante Nager.Date REST API + caché SQLite.
  Future<({List<HolidayInfo> holidays, bool fromLiveApi})> fetchPeruHolidays(
    int year,
  ) async {
    final db = LocalDatabaseService.instance;
    final uri = Uri.parse(
      'https://date.nager.at/api/v3/PublicHolidays/$year/PE',
    );
    try {
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw const ApiException('No se pudo consultar feriados.');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const ApiException('Formato de feriados inválido.');
      }
      final holidays = decoded
          .whereType<Map>()
          .map(
            (m) => HolidayInfo(
              dateIso: '${m['date'] ?? ''}',
              localName: '${m['localName'] ?? m['name'] ?? 'Feriado'}',
              countryCode: '${m['countryCode'] ?? 'PE'}',
            ),
          )
          .where((h) => h.dateIso.isNotEmpty)
          .toList();
      await db.cacheHolidays(year, holidays);
      return (holidays: holidays, fromLiveApi: true);
    } catch (_) {
      final cached = await db.getCachedHolidays(year);
      return (holidays: cached, fromLiveApi: false);
    }
  }

  (String, String) _interpretWeather(int code, double temp, int humidity) {
    if (code >= 61 && code <= 82) {
      return (
        'Lluvia en curso',
        'Lleva paraguas y considera teleconsulta si tienes síntomas respiratorios.',
      );
    }
    if (code >= 95) {
      return (
        'Tormenta eléctrica',
        'Precaución al trasladarte a la sede; llega con 15 minutos de margen.',
      );
    }
    if (code >= 45 && code <= 48) {
      return (
        'Neblina densa',
        'Humedad alta ($humidity%). Abrígate bien al salir hacia tu consulta.',
      );
    }
    if (code >= 1 && code <= 3) {
      return (
        'Parcialmente nublado',
        temp < 17
            ? 'Clima fresco (${temp.toStringAsFixed(0)}°C). Usa abrigo ligero para el traslado.'
            : 'Condiciones estables para acudir puntualmente a tu cita presencial.',
      );
    }
    return (
      'Cielo despejado',
      temp >= 26
          ? 'Temperatura cálida (${temp.toStringAsFixed(0)}°C). Mantente hidratado antes de tu consulta.'
          : 'Excelente clima para asistir a tu cita presencial.',
    );
  }

  List<DoctorProfile> _fallbackDoctors() => const [
        DoctorProfile(
          id: 'fallback_1',
          name: 'Dra. Sofía Mendoza',
          specialty: 'Cardiología',
          cmpCode: 'CMP 54120',
          clinicBranch: 'Sede Miraflores',
          city: 'Lima',
          email: 'sofia.mendoza@medisalud.pe',
          phone: '987-412-301',
          avatarUrl: '',
          feePen: 140,
          rating: 4.9,
          availableSlots: ['08:30', '10:00', '11:30', '15:30', '17:00'],
          experienceYears: 11,
          fromLiveApi: false,
        ),
        DoctorProfile(
          id: 'fallback_2',
          name: 'Dr. Mateo Paredes',
          specialty: 'Medicina General',
          cmpCode: 'CMP 55499',
          clinicBranch: 'Sede San Isidro',
          city: 'Lima',
          email: 'mateo.paredes@medisalud.pe',
          phone: '982-119-405',
          avatarUrl: '',
          feePen: 90,
          rating: 4.8,
          availableSlots: ['09:00', '10:30', '14:00', '16:00', '18:00'],
          experienceYears: 8,
          fromLiveApi: false,
        ),
        DoctorProfile(
          id: 'fallback_3',
          name: 'Dra. Valeria Quispe',
          specialty: 'Pediatría',
          cmpCode: 'CMP 56878',
          clinicBranch: 'Sede Cayma',
          city: 'Arequipa',
          email: 'valeria.quispe@medisalud.pe',
          phone: '954-220-811',
          avatarUrl: '',
          feePen: 110,
          rating: 4.9,
          availableSlots: ['08:00', '09:30', '11:00', '15:00', '16:30'],
          experienceYears: 10,
          fromLiveApi: false,
        ),
        DoctorProfile(
          id: 'fallback_4',
          name: 'Dr. Andrés Salazar',
          specialty: 'Dermatología',
          cmpCode: 'CMP 58257',
          clinicBranch: 'Sede El Golf',
          city: 'Trujillo',
          email: 'andres.salazar@medisalud.pe',
          phone: '949-782-120',
          avatarUrl: '',
          feePen: 125,
          rating: 4.7,
          availableSlots: ['09:30', '11:00', '14:30', '16:30', '18:30'],
          experienceYears: 9,
          fromLiveApi: false,
        ),
      ];
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
