import 'package:auth_base_flutter/appointments/models.dart';
import 'package:auth_base_flutter/l10n/app_localizations.dart';
import 'package:auth_base_flutter/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppLocalizations soporta ES, EN, FR, AR con RTL e intl', (
    tester,
  ) async {
    Future<void> pumpWithLocale(Locale locale) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final l10n = context.l10n;
              final sampleDate = DateTime(2026, 11, 17);
              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.portalTitle),
                    Text(l10n.relativeInDays(0)),
                    Text(l10n.relativeInDays(3)),
                    Text(l10n.yearsExperience(1)),
                    Text(l10n.yearsExperience(5)),
                    Text(AppointmentStatus.confirmada.localizedLabel(l10n)),
                    Text(localizedSpecialty(l10n, 'Cardiología')),
                    Text(context.formatLongDate(sampleDate)),
                    Text(context.formatCurrency(1234.5, decimalDigits: 2)),
                    Text(context.formatPercent(0.65)),
                    Text(
                      Directionality.of(context) == TextDirection.rtl
                          ? 'DIR_RTL'
                          : 'DIR_LTR',
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpWithLocale(const Locale('es'));
    expect(find.text('Portal del Paciente'), findsOneWidget);
    expect(find.text('Hoy'), findsOneWidget);
    expect(find.text('En 3 días'), findsOneWidget);
    expect(find.text('Confirmada'), findsOneWidget);
    expect(find.text('Cardiología'), findsOneWidget);
    expect(find.text('DIR_LTR'), findsOneWidget);

    await pumpWithLocale(const Locale('en'));
    expect(find.text('Patient Portal'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('In 3 days'), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Cardiology'), findsOneWidget);
    expect(find.text('DIR_LTR'), findsOneWidget);

    await pumpWithLocale(const Locale('fr'));
    expect(find.text('Portail Patient'), findsOneWidget);
    expect(find.text("Aujourd'hui"), findsOneWidget);
    expect(find.text('Dans 3 jours'), findsOneWidget);
    expect(find.text('Confirmé'), findsOneWidget);
    expect(find.text('Cardiologie'), findsOneWidget);
    expect(find.text('DIR_LTR'), findsOneWidget);

    await pumpWithLocale(const Locale('ar'));
    expect(find.text('بوابة المريض'), findsOneWidget);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('مؤكد'), findsOneWidget);
    expect(find.text('أمراض القلب'), findsOneWidget);
    expect(find.text('DIR_RTL'), findsOneWidget);
  });
}
