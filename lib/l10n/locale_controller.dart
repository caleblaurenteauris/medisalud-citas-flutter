import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../appointments/local_database_service.dart';
import '../appointments/models.dart';
import 'app_localizations.dart';

/// Idiomas soportados con metadatos regionales y dirección de texto (LTR / RTL).
class SupportedLanguage {
  const SupportedLanguage({
    required this.code,
    required this.shortCode,
    required this.nativeName,
    required this.regionLabel,
    required this.intlLocale,
    this.isRtl = false,
  });

  final String code;
  final String shortCode;
  final String nativeName;
  final String regionLabel;
  final String intlLocale;
  final bool isRtl;

  Locale get locale => Locale(code);
}

/// Controlador global del idioma activo con persistencia local en SQLite / Web.
class LocaleController extends ChangeNotifier {
  LocaleController._();
  static final instance = LocaleController._();

  static const _prefKey = 'app_locale';

  static const languages = <SupportedLanguage>[
    SupportedLanguage(
      code: 'es',
      shortCode: 'ES',
      nativeName: 'Español',
      regionLabel: 'Perú · LTR',
      intlLocale: 'es_PE',
    ),
    SupportedLanguage(
      code: 'en',
      shortCode: 'EN',
      nativeName: 'English',
      regionLabel: 'US · LTR',
      intlLocale: 'en_US',
    ),
    SupportedLanguage(
      code: 'fr',
      shortCode: 'FR',
      nativeName: 'Français',
      regionLabel: 'France · LTR',
      intlLocale: 'fr_FR',
    ),
    SupportedLanguage(
      code: 'ar',
      shortCode: 'AR',
      nativeName: 'العربية',
      regionLabel: 'RTL',
      intlLocale: 'ar_SA',
      isRtl: true,
    ),
  ];

  Locale? _locale;
  bool _loaded = false;

  /// `null` sigue el idioma del sistema; de lo contrario fuerza el locale elegido.
  Locale? get locale => _locale;

  String? get selectedCode => _locale?.languageCode;

  Future<void> loadSavedLocale() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final saved = await LocalDatabaseService.instance.getPreference(_prefKey);
      if (saved != null &&
          saved.isNotEmpty &&
          languages.any((l) => l.code == saved)) {
        _locale = Locale(saved);
        notifyListeners();
      }
    } catch (_) {
      // Si falla la lectura inicial, mantiene el idioma por defecto del sistema.
    }
  }

  Future<void> setLocale(Locale? newLocale) async {
    if (_locale?.languageCode == newLocale?.languageCode) return;
    _locale = newLocale;
    notifyListeners();
    try {
      await LocalDatabaseService.instance.setPreference(
        _prefKey,
        newLocale?.languageCode,
      );
    } catch (_) {
      // El cambio en memoria sigue activo aunque falle la persistencia.
    }
  }

  static SupportedLanguage infoFor(String code) => languages.firstWhere(
        (l) => l.code == code,
        orElse: () => languages.first,
      );
}

/// Acceso rápido a traducciones y formateadores `intl` dependientes del locale activo.
extension ClinicL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get intlLocale {
    final code = Localizations.localeOf(this).languageCode;
    return LocaleController.infoFor(code).intlLocale;
  }

  String formatCurrency(double amount, {int decimalDigits = 0}) {
    try {
      return NumberFormat.currency(
        locale: intlLocale,
        symbol: 'S/ ',
        decimalDigits: decimalDigits,
      ).format(amount);
    } catch (_) {
      return 'S/ ${amount.toStringAsFixed(decimalDigits)}';
    }
  }

  String formatDecimal(num value, {int decimalDigits = 1}) {
    try {
      return NumberFormat.decimalPatternDigits(
        locale: intlLocale,
        decimalDigits: decimalDigits,
      ).format(value);
    } catch (_) {
      return value.toStringAsFixed(decimalDigits);
    }
  }

  String formatPercent(double ratio) {
    try {
      return NumberFormat.percentPattern(intlLocale).format(ratio);
    } catch (_) {
      return '${(ratio * 100).round()}%';
    }
  }

  String formatLongDate(DateTime date) {
    try {
      return DateFormat.yMMMMd(intlLocale).format(date);
    } catch (_) {
      return DateFormat.yMMMMd('es').format(date);
    }
  }

  String formatMediumDate(DateTime date) {
    try {
      return DateFormat.MMMEd(intlLocale).format(date);
    } catch (_) {
      return DateFormat.MMMEd('es').format(date);
    }
  }

  String formatFullDateWithYear(DateTime date) {
    try {
      return DateFormat.yMMMEd(intlLocale).format(date);
    } catch (_) {
      return DateFormat.yMMMEd('es').format(date);
    }
  }

  String formatWeekdayShort(DateTime date) {
    try {
      return DateFormat.E(intlLocale).format(date);
    } catch (_) {
      return DateFormat.E('es').format(date);
    }
  }

  String formatMonthShort(DateTime date) {
    try {
      return DateFormat.MMM(intlLocale).format(date).toUpperCase();
    } catch (_) {
      return DateFormat.MMM('es').format(date).toUpperCase();
    }
  }

  String formatDayNumber(DateTime date) {
    try {
      return NumberFormat('0', intlLocale).format(date.day);
    } catch (_) {
      return '${date.day}';
    }
  }

  String formatTime(DateTime date) {
    try {
      return DateFormat.Hm(intlLocale).format(date);
    } catch (_) {
      return DateFormat.Hm('es').format(date);
    }
  }
}

/// Traducción de modelos manteniendo las claves canónicas en SQLite y Firestore.
extension AppointmentStatusL10n on AppointmentStatus {
  String localizedLabel(AppLocalizations l10n) => l10n.statusSelectLabel(name);
}

extension AppointmentModalityL10n on AppointmentModality {
  String localizedLabel(AppLocalizations l10n) =>
      l10n.modalitySelectLabel(name);

  String localizedSubtitle(AppLocalizations l10n) =>
      l10n.modalitySelectSubtitle(name);
}

extension CoverageTypeL10n on CoverageType {
  String localizedLabel(AppLocalizations l10n) =>
      l10n.coverageSelectLabel(name);
}

String localizedSpecialty(AppLocalizations l10n, String canonicalSpecialty) {
  final key = switch (canonicalSpecialty) {
    'Cardiología' => 'cardiologia',
    'Medicina General' => 'medicina_general',
    'Pediatría' => 'pediatria',
    'Dermatología' => 'dermatologia',
    'Neurología' => 'neurologia',
    'Ginecología' => 'ginecologia',
    'Traumatología' => 'traumatologia',
    'Oftalmología' => 'oftalmologia',
    _ => canonicalSpecialty,
  };
  return l10n.specialtySelectLabel(key);
}

(String condition, String advice) localizedWeatherInfo(
  BuildContext context,
  ClinicWeather weather,
) {
  final l10n = context.l10n;
  final code = weather.weatherCode;
  final tempStr = context.formatDecimal(weather.temperatureC, decimalDigits: 0);
  final humidityPct = context.formatPercent(weather.humidity / 100.0);

  if (code >= 61 && code <= 82) {
    return (l10n.weatherCondRain, l10n.weatherAdviceRain);
  }
  if (code >= 95) {
    return (l10n.weatherCondStorm, l10n.weatherAdviceStorm);
  }
  if (code >= 45 && code <= 48) {
    return (l10n.weatherCondFog, l10n.weatherAdviceFog(humidityPct));
  }
  if (code >= 1 && code <= 3) {
    return (
      l10n.weatherCondCloudy,
      weather.temperatureC < 17
          ? l10n.weatherAdviceCool(tempStr)
          : l10n.weatherAdviceStable,
    );
  }
  return (
    l10n.weatherCondClear,
    weather.temperatureC >= 26
        ? l10n.weatherAdviceWarm(tempStr)
        : l10n.weatherAdviceGreat,
  );
}

/// Botón compacto y animado para cambiar el idioma en tiempo de ejecución desde cualquier pantalla.
class LanguageSelectorPill extends StatelessWidget {
  const LanguageSelectorPill({
    super.key,
    this.onDarkBackground = false,
  });

  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final activeCode = Localizations.localeOf(context).languageCode;
    final info = LocaleController.infoFor(activeCode);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showLanguageSelectorSheet(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: onDarkBackground
                ? Colors.white.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: onDarkBackground
                  ? Colors.white.withValues(alpha: 0.28)
                  : ClinicPalette.border,
            ),
            boxShadow: onDarkBackground
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x120F172A),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.translate_rounded,
                size: 16,
                color: onDarkBackground ? Colors.white : ClinicPalette.primary,
              ),
              const SizedBox(width: 5),
              Text(
                info.shortCode,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: onDarkBackground ? Colors.white : ClinicPalette.ink,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: onDarkBackground
                    ? Colors.white70
                    : Colors.blueGrey.shade600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hoja modal animada para seleccionar idioma en tiempo de ejecución y previsualizar formatos `intl`.
Future<void> showLanguageSelectorSheet(BuildContext context) {
  final l10n = context.l10n;
  final controller = LocaleController.instance;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetCtx) => AnimatedBuilder(
      animation: controller,
      builder: (ctx, _) {
        final selectedCode = controller.selectedCode;
        final activeLocale = Localizations.localeOf(ctx).languageCode;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: ClinicPalette.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.language_rounded,
                        color: ClinicPalette.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.languageSectionTitle,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: ClinicPalette.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.languageSectionSubtitle,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.blueGrey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _LanguageOptionTile(
                  shortCode: 'SYS',
                  title: l10n.languageSystemOption,
                  subtitle: activeLocale.toUpperCase(),
                  selected: selectedCode == null,
                  onTap: () {
                    controller.setLocale(null);
                    Navigator.of(sheetCtx).pop();
                  },
                ),
                const SizedBox(height: 8),
                ...LocaleController.languages.map(
                  (lang) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _LanguageOptionTile(
                      shortCode: lang.shortCode,
                      title: lang.nativeName,
                      subtitle: lang.regionLabel,
                      selected: selectedCode == lang.code,
                      onTap: () {
                        controller.setLocale(lang.locale);
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.shortCode,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String shortCode;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? ClinicPalette.primarySoft
                : ClinicPalette.surfaceSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? ClinicPalette.primary : ClinicPalette.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? ClinicPalette.primary : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color:
                        selected ? ClinicPalette.primary : ClinicPalette.border,
                  ),
                ),
                child: Text(
                  shortCode,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    color: selected ? Colors.white : ClinicPalette.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? ClinicPalette.primaryDark
                            : ClinicPalette.ink,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: ClinicPalette.primary,
                ),
            ],
          ),
        ),
      );
}
