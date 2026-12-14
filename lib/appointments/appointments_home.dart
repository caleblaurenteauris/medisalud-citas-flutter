import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../floating_notice.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_controller.dart';
import 'appointment_detail_screen.dart';
import 'book_appointment_screen.dart';
import 'firebase_sync_service.dart';
import 'local_database_service.dart';
import 'medical_api_service.dart';
import 'models.dart';
import 'route_transitions.dart';

/// Espacio principal de la App de Citas Médicas Multiplataforma (MediSalud).
class AppointmentsHome extends StatefulWidget {
  const AppointmentsHome({
    super.key,
    required this.user,
    required this.isAdmin,
    required this.onLogout,
    this.adminRequestsWidget,
  });

  final User user;
  final bool isAdmin;
  final Future<void> Function() onLogout;
  final Widget? adminRequestsWidget;

  @override
  State<AppointmentsHome> createState() => _AppointmentsHomeState();
}

class _AppointmentsHomeState extends State<AppointmentsHome> {
  final _api = MedicalApiService.instance;
  final _localDb = LocalDatabaseService.instance;
  final _syncService = FirebaseSyncService.instance;

  final _doctorSearch = TextEditingController();
  final _apptSearch = TextEditingController();
  late final PageController _pageController = PageController(initialPage: 0);

  int _tabIndex = 0;
  bool _loadingInitial = true;
  bool _syncing = false;
  bool _loadingWeather = false;
  bool _doctorsFromLiveApi = false;
  bool _holidaysFromLiveApi = false;

  String _selectedCity = 'Lima';
  String _selectedSpecialty = 'Todas';
  AppointmentStatus? _statusFilter;
  String? _syncNote;

  List<DoctorProfile> _doctors = const [];
  List<MedicalAppointment> _appointments = const [];
  List<HolidayInfo> _holidays = const [];
  ClinicWeather? _weather;
  String? _weatherErrorCity;

  List<(String label, IconData icon, IconData selected)> _destinations(
    AppLocalizations l10n,
  ) =>
      [
        (l10n.navHome, Icons.home_outlined, Icons.home_rounded),
        (
          l10n.navDoctors,
          Icons.medical_services_outlined,
          Icons.medical_services,
        ),
        (
          l10n.navAppointments,
          Icons.calendar_month_outlined,
          Icons.calendar_month,
        ),
        (l10n.navHolidays, Icons.celebration_outlined, Icons.celebration_rounded),
        (l10n.navMenu, Icons.grid_view_outlined, Icons.grid_view_rounded),
      ];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _doctorSearch.dispose();
    _apptSearch.dispose();
    super.dispose();
  }

  String get _userDisplayName {
    final name = widget.user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = widget.user.email?.trim();
    if (email != null && email.isNotEmpty) return email.split('@').first;
    return 'Paciente';
  }

  String get _userContact =>
      widget.user.email ?? widget.user.phoneNumber ?? 'Firebase Auth';

  String get _authProviderLabel {
    if (widget.user.isAnonymous) return 'WhatsApp OTP';
    final provider = widget.user.providerData.firstOrNull?.providerId;
    return switch (provider) {
      'google.com' => 'Google OAuth',
      'password' => 'Email & Password',
      'custom' => 'SMS / WhatsApp OTP',
      _ => 'Firebase Auth',
    };
  }

  void _goToTab(int index) {
    final clamped = index.clamp(0, 4);
    setState(() => _tabIndex = clamped);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        clamped,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _bootstrap() async {
    setState(() => _loadingInitial = true);
    await Future.wait([
      _loadLocalAppointments(),
      _loadDoctors(),
      _loadHolidays(),
      _loadWeather(_selectedCity),
    ]);
    if (!mounted) return;
    setState(() => _loadingInitial = false);
    await _syncWithFirebase(showNotice: false);
  }

  Future<void> _loadLocalAppointments() async {
    final list = await _localDb.getAppointments(widget.user.uid);
    if (!mounted) return;
    setState(() => _appointments = list);
  }

  Future<void> _loadDoctors({bool forceRefresh = false}) async {
    final res = await _api.fetchDoctors(forceRefresh: forceRefresh);
    if (!mounted) return;
    setState(() {
      _doctors = res.doctors;
      _doctorsFromLiveApi = res.fromLiveApi;
    });
  }

  Future<void> _loadHolidays() async {
    final year = DateTime.now().year;
    final res = await _api.fetchPeruHolidays(year);
    if (!mounted) return;
    setState(() {
      _holidays = res.holidays;
      _holidaysFromLiveApi = res.fromLiveApi;
    });
  }

  Future<void> _loadWeather(String city) async {
    setState(() {
      _loadingWeather = true;
      _weatherErrorCity = null;
    });
    try {
      final weather = await _api.fetchClinicWeather(city);
      if (!mounted) return;
      setState(() => _weather = weather);
    } catch (_) {
      if (!mounted) return;
      setState(() => _weatherErrorCity = city);
    } finally {
      if (mounted) setState(() => _loadingWeather = false);
    }
  }

  Future<void> _syncWithFirebase({bool showNotice = true}) async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      final summary = await _syncService.syncAll(widget.user.uid);
      final refreshed = await _localDb.getAppointments(widget.user.uid);
      if (!mounted) return;
      setState(() {
        _appointments = refreshed;
        _syncNote = summary.warning;
      });
      if (showNotice && mounted) {
        final l10n = context.l10n;
        final hasWarning = summary.warning != null;
        final countsText =
            l10n.syncSummaryMsg(summary.uploaded, summary.downloaded);
        await showFloatingNotice(
          context,
          title: hasWarning ? l10n.syncPartialTitle : l10n.syncCompleteTitle,
          message:
              hasWarning ? '${summary.warning}\n$countsText' : countsText,
          icon:
              hasWarning ? Icons.cloud_sync_outlined : Icons.cloud_done_rounded,
          color: hasWarning ? const Color(0xFFD97706) : ClinicPalette.primary,
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _refreshAllApis() async {
    await Future.wait([
      _loadDoctors(forceRefresh: true),
      _loadHolidays(),
      _loadWeather(_selectedCity),
    ]);
    if (!mounted) return;
    final l10n = context.l10n;
    await showFloatingNotice(
      context,
      title: l10n.apisUpdatedTitle,
      message: l10n.apisUpdatedMsg,
      icon: Icons.refresh_rounded,
      color: ClinicPalette.primary,
    );
  }

  Future<void> _openBooking({
    DoctorProfile? doctor,
    String? initialSlot,
  }) async {
    final l10n = context.l10n;
    if (_doctors.isEmpty) {
      await showFloatingNotice(
        context,
        title: l10n.loadingSpecialistsTitle,
        message: l10n.loadingSpecialistsMsg,
        icon: Icons.hourglass_top_rounded,
      );
      return;
    }

    final created = await Navigator.of(context).push<MedicalAppointment>(
      buildSmoothRoute(
        BookAppointmentScreen(
          userId: widget.user.uid,
          defaultPatientName: _userDisplayName,
          defaultPatientPhone: widget.user.phoneNumber ?? '',
          doctors: _doctors,
          holidays: _holidays,
          initialDoctor: doctor,
          initialSlot: initialSlot,
        ),
      ),
    );
    if (created != null && mounted) {
      await _loadLocalAppointments();
      if (!mounted) return;
      final refreshedL10n = context.l10n;
      await showFloatingNotice(
        context,
        title: refreshedL10n.apptConfirmedTitle(created.displayCode),
        message: created.syncedToFirebase
            ? refreshedL10n.savedDualMsg
            : (created.syncError ?? refreshedL10n.savedLocalPendingMsg),
        icon: Icons.event_available_rounded,
        color: created.syncedToFirebase
            ? ClinicPalette.primary
            : const Color(0xFFD97706),
      );
    }
  }

  Future<void> _openDetail(MedicalAppointment appt) async {
    final changed = await Navigator.of(context).push<bool>(
      buildSmoothRoute(
        AppointmentDetailScreen(
          appointment: appt,
          doctors: _doctors,
          holidays: _holidays,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _loadLocalAppointments();
    }
  }

  void _showDoctorSheet(DoctorProfile doctor) {
    final l10n = context.l10n;
    final specColor = specialtyColor(doctor.specialty);
    final specLabel = localizedSpecialty(l10n, doctor.specialty);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ClinicPalette.surfaceSoft,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: ClinicPalette.border),
                ),
                child: Row(
                  children: [
                    DoctorAvatar(
                      name: doctor.name,
                      avatarUrl: doctor.avatarUrl,
                      radius: 32,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: ClinicPalette.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: specColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$specLabel · ${doctor.cmpCode}',
                              style: TextStyle(
                                color: specColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _metaChip(
                    Icons.location_on_outlined,
                    '${doctor.clinicBranch} (${doctor.city})',
                  ),
                  _metaChip(
                    Icons.workspace_premium_outlined,
                    l10n.yearsExperience(doctor.experienceYears),
                  ),
                  _metaChip(
                    Icons.star_rounded,
                    l10n.doctorRatingLabel(
                      context.formatDecimal(doctor.rating, decimalDigits: 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ClinicPalette.surfaceSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ClinicPalette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.doctorContactLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${doctor.email} · ${doctor.phone}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.slotsTapToBook,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: doctor.availableSlots
                    .map(
                      (slot) => ActionChip(
                        label: Text(
                          slot,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ClinicPalette.primary,
                          ),
                        ),
                        backgroundColor: ClinicPalette.primarySoft,
                        side: const BorderSide(color: Color(0xFFBBE3DE)),
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          _openBooking(doctor: doctor, initialSlot: slot);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  _openBooking(doctor: doctor);
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(
                  l10n.scheduleConsultPrice(
                    context.formatCurrency(doctor.feePen),
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = _destinations(l10n);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 840;
    final pendingSync = _appointments.where((a) => !a.syncedToFirebase).length;

    return Scaffold(
      extendBody: !wide,
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.local_hospital_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'MediSalud',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    l10n.appSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 6),
            child: LanguageSelectorPill(onDarkBackground: true),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _syncing ? null : () => _syncWithFirebase(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: pendingSync > 0
                      ? const Color(0xFFFEF3C7)
                      : Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: pendingSync > 0
                        ? const Color(0xFFF59E0B)
                        : Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_syncing)
                      const SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      Icon(
                        pendingSync > 0
                            ? Icons.cloud_upload_outlined
                            : Icons.cloud_done_outlined,
                        size: 16,
                        color: pendingSync > 0
                            ? const Color(0xFFB45309)
                            : Colors.white,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      _syncing
                          ? l10n.syncStatusSyncing
                          : (pendingSync > 0
                              ? l10n.syncStatusPending(pendingSync)
                              : l10n.syncStatusUpToDate),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: pendingSync > 0
                            ? const Color(0xFFB45309)
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide) _buildWideGlassRail(l10n, destinations),
          Expanded(
            child: _loadingInitial
                ? Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: const ShimmerSkeletonList(),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: PageView(
                        controller: _pageController,
                        physics: const BouncingScrollPhysics(),
                        onPageChanged: (index) {
                          if (mounted && _tabIndex != index) {
                            setState(() => _tabIndex = index);
                          }
                        },
                        children: [
                          _buildOverviewTab(l10n, pendingSync),
                          _buildDoctorsTab(l10n),
                          _buildAppointmentsTab(l10n),
                          _buildHolidaysTab(l10n),
                          _buildMenuTab(l10n, pendingSync),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar:
          wide ? null : _buildLiquidGlassBottomBar(destinations),
      floatingActionButton: _tabIndex <= 2
          ? Padding(
              padding: EdgeInsets.only(bottom: wide ? 4 : 6),
              child: FloatingActionButton.extended(
                onPressed: () => _openBooking(),
                backgroundColor: ClinicPalette.primary,
                foregroundColor: Colors.white,
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  l10n.newAppointmentFab,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            )
          : null,
    );
  }

  /// Barra lateral de vidrio flotante para escritorio y tablets anchas.
  Widget _buildWideGlassRail(
    AppLocalizations l10n,
    List<(String label, IconData icon, IconData selected)> destinations,
  ) =>
      Container(
        width: 98,
        margin: const EdgeInsetsDirectional.fromSTEB(14, 16, 4, 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x140F172A),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Expanded(
              child: AnimatedBuilder(
                animation: _pageController,
                builder: (context, _) {
                  final progress = _pageController.hasClients &&
                          _pageController.position.haveDimensions
                      ? (_pageController.page ?? _tabIndex.toDouble())
                      : _tabIndex.toDouble();
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      const itemHeight = 68.0;
                      return Stack(
                        children: [
                          Positioned(
                            top: (progress * itemHeight) + 6,
                            left: 10,
                            right: 10,
                            height: itemHeight - 12,
                            child: Container(
                              decoration: BoxDecoration(
                                color: ClinicPalette.primarySoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: ClinicPalette.primary
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                            ),
                          ),
                          Column(
                            children: List.generate(destinations.length, (i) {
                              final item = destinations[i];
                              final proximity =
                                  (1.0 - (progress - i).abs()).clamp(0.0, 1.0);
                              final color = Color.lerp(
                                Colors.blueGrey.shade600,
                                ClinicPalette.primary,
                                proximity,
                              )!;
                              return SizedBox(
                                height: itemHeight,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => _goToTab(i),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Transform.scale(
                                          scale: 1.0 + (0.12 * proximity),
                                          child: Icon(
                                            proximity > 0.5 ? item.$3 : item.$2,
                                            color: color,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            item.$1,
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: proximity > 0.5
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                              color: color,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            IconButton(
              tooltip: l10n.logoutBtn,
              onPressed: widget.onLogout,
              icon: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      );

  /// Barra inferior estilo Liquid Glass con cápsula deslizante direccional (LTR + RTL).
  Widget _buildLiquidGlassBottomBar(
    List<(String label, IconData icon, IconData selected)> destinations,
  ) =>
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x220F172A),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.86),
                        Colors.white.withValues(alpha: 0.72),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.92),
                      width: 1.4,
                    ),
                  ),
                  child: AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, _) {
                      final progress = _pageController.hasClients &&
                              _pageController.position.haveDimensions
                          ? (_pageController.page ?? _tabIndex.toDouble())
                          : _tabIndex.toDouble();
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final slotWidth =
                              constraints.maxWidth / destinations.length;
                          return Stack(
                            children: [
                              PositionedDirectional(
                                start: progress * slotWidth,
                                top: 0,
                                bottom: 0,
                                width: slotWidth,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: AlignmentDirectional.topStart,
                                      end: AlignmentDirectional.bottomEnd,
                                      colors: [
                                        ClinicPalette.primary
                                            .withValues(alpha: 0.16),
                                        ClinicPalette.primaryLight
                                            .withValues(alpha: 0.22),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.8),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ClinicPalette.primary
                                            .withValues(alpha: 0.14),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Row(
                                children: List.generate(
                                  destinations.length,
                                  (i) {
                                    final item = destinations[i];
                                    final proximity =
                                        (1.0 - (progress - i).abs())
                                            .clamp(0.0, 1.0);
                                    final color = Color.lerp(
                                      Colors.blueGrey.shade700,
                                      ClinicPalette.primaryDark,
                                      proximity,
                                    )!;
                                    return Expanded(
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(24),
                                        onTap: () => _goToTab(i),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                            vertical: 4,
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Transform.scale(
                                                scale: 1.0 + (0.14 * proximity),
                                                child: Icon(
                                                  proximity > 0.5
                                                      ? item.$3
                                                      : item.$2,
                                                  size: 21,
                                                  color: color,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  item.$1,
                                                  maxLines: 1,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: proximity > 0.5
                                                        ? FontWeight.w800
                                                        : FontWeight.w600,
                                                    color: color,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildOverviewTab(AppLocalizations l10n, int pendingSync) {
    final activeAppointments = _appointments
        .where(
          (a) =>
              a.status == AppointmentStatus.confirmada ||
              a.status == AppointmentStatus.pendiente,
        )
        .toList();
    final completedCount = _appointments
        .where((a) => a.status == AppointmentStatus.completada)
        .length;
    final nextAppointment =
        activeAppointments.isNotEmpty ? activeAppointments.first : null;
    final specialties = {for (final d in _doctors) d.specialty}.toList();

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          _loadDoctors(forceRefresh: true),
          _loadWeather(_selectedCity),
          _syncWithFirebase(showNotice: false),
        ]);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 112),
        children: [
          AnimatedEntryCard(
            index: 0,
            child: _nextAppointmentHero(l10n, nextAppointment),
          ),
          const SizedBox(height: 16),
          AnimatedEntryCard(
            index: 1,
            child: FloatingSectionCard(
              title: l10n.specialtiesTitle,
              subtitle: l10n.specialtiesSubtitle,
              icon: Icons.grid_view_rounded,
              accent: ClinicPalette.primary,
              trailing: TextButton(
                onPressed: () => _goToTab(1),
                child: Text(l10n.seeAllBtn),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: specialties.map((spec) {
                    final color = specialtyColor(spec);
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 10),
                      child: BouncyTapCard(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          setState(() => _selectedSpecialty = spec);
                          _goToTab(1);
                        },
                        child: Container(
                          width: 145,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: color.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  specialtyIcon(spec),
                                  color: color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                localizedSpecialty(l10n, spec),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: ClinicPalette.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.seeDoctorsArrow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedEntryCard(index: 2, child: _weatherCard(l10n)),
          const SizedBox(height: 16),
          AnimatedEntryCard(
            index: 3,
            child: FloatingSectionCard(
              title: l10n.kpiTitle,
              subtitle: l10n.kpiSubtitle,
              icon: Icons.insights_rounded,
              accent: ClinicPalette.secondary,
              child: _kpiGrid(
                l10n,
                activeAppointments.length,
                completedCount,
                pendingSync,
              ),
            ),
          ),
          if (_syncNote != null) ...[
            const SizedBox(height: 14),
            _syncNoticeBanner(_syncNote!),
          ],
          const SizedBox(height: 16),
          AnimatedEntryCard(
            index: 4,
            child: FloatingSectionCard(
              title: l10n.upcomingTitle,
              subtitle: l10n.upcomingSubtitle,
              icon: Icons.calendar_today_rounded,
              accent: ClinicPalette.primary,
              trailing: TextButton(
                onPressed: () => _goToTab(2),
                child: Text(l10n.historyBtn),
              ),
              child: activeAppointments.isEmpty
                  ? _emptyInnerState(
                      icon: Icons.event_available_outlined,
                      title: l10n.emptyAgendaTitle,
                      subtitle: l10n.emptyAgendaSubtitle,
                      actionLabel: l10n.bookFirstBtn,
                      onAction: () => _openBooking(),
                    )
                  : Column(
                      children: activeAppointments
                          .take(3)
                          .toList()
                          .asMap()
                          .entries
                          .map(
                            (entry) => Padding(
                              padding: EdgeInsets.only(
                                bottom: entry.key ==
                                        (activeAppointments.take(3).length - 1)
                                    ? 0
                                    : 10,
                              ),
                              child: AnimatedEntryCard(
                                index: entry.key,
                                child: _appointmentCard(l10n, entry.value),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nextAppointmentHero(
    AppLocalizations l10n,
    MedicalAppointment? next,
  ) {
    final nextDate = next != null ? DateTime.tryParse(next.dateIso) : null;
    final nextSubtitle = next == null
        ? l10n.heroEmptySubtitle
        : l10n.heroNextAppointment(_relativeDateLabel(l10n, next.dateIso));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: ClinicPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1E094D47),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipPath(
            clipper: const OrganicWaveClipper(waveDepth: 22),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 34),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    ClinicPalette.primaryDark,
                    ClinicPalette.primary,
                    ClinicPalette.primaryLight,
                  ],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(27)),
              ),
              child: Stack(
                children: [
                  PositionedDirectional(
                    end: -12,
                    top: -12,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.helloUser(_userDisplayName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                if (next != null) ...[
                                  const PulsingDot(
                                    color: Color(0xFF6EE7B7),
                                    size: 8,
                                  ),
                                  const SizedBox(width: 7),
                                ],
                                Expanded(
                                  child: Text(
                                    nextSubtitle,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.monitor_heart_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: next != null
                ? Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ClinicPalette.surfaceSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: ClinicPalette.border),
                    ),
                    child: Row(
                      children: [
                        DoctorAvatar(
                          name: next.doctorName,
                          avatarUrl: next.doctorAvatarUrl,
                          radius: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                next.doctorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: ClinicPalette.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${localizedSpecialty(l10n, next.specialty)} · ${nextDate != null ? context.formatMediumDate(nextDate) : next.dateIso} ${next.timeSlot}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.blueGrey.shade600,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => _openDetail(next),
                          child: Text(
                            l10n.viewPassBtn,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _openBooking(),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: Text(
                          l10n.bookConsultationBtn,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      _softTag(Icons.storage_rounded, _localDb.engineLabel),
                      _softTag(Icons.cloud_done_outlined, 'Firebase Sync'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _softTag(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: ClinicPalette.primarySoft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: ClinicPalette.primary),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: ClinicPalette.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  String _relativeDateLabel(AppLocalizations l10n, String dateIso) {
    final parsed = DateTime.tryParse(dateIso);
    if (parsed == null) return dateIso;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(parsed.year, parsed.month, parsed.day)
        .difference(today)
        .inDays;
    if (diff >= 0) return l10n.relativeInDays(diff);
    return context.formatMediumDate(parsed);
  }

  IconData _weatherIcon(int code) {
    if (code >= 61 && code <= 82) return Icons.water_drop_outlined;
    if (code >= 95) return Icons.thunderstorm_outlined;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 1 && code <= 3) return Icons.cloud_outlined;
    return Icons.wb_sunny_outlined;
  }

  Widget _weatherCard(AppLocalizations l10n) {
    final weather = _weather;
    final weatherTexts =
        weather != null ? localizedWeatherInfo(context, weather) : null;

    return FloatingSectionCard(
      title: l10n.weatherTitle,
      subtitle: l10n.weatherSubtitle,
      icon: _weatherIcon(weather?.weatherCode ?? 0),
      accent: ClinicPalette.secondary,
      trailing: IconButton(
        tooltip: l10n.weatherRefreshTooltip,
        visualDensity: VisualDensity.compact,
        onPressed: _loadingWeather ? null : () => _loadWeather(_selectedCity),
        icon: _loadingWeather
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.refresh_rounded, size: 20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MedicalApiService.cityCoordinates.keys.map((city) {
              final selected = _selectedCity == city;
              return ChoiceChip(
                label: Text(
                  city,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? ClinicPalette.secondary
                        : ClinicPalette.ink,
                  ),
                ),
                selected: selected,
                selectedColor: ClinicPalette.secondarySoft,
                side: BorderSide(
                  color: selected
                      ? ClinicPalette.secondary
                      : ClinicPalette.border,
                ),
                onSelected: (_) {
                  setState(() => _selectedCity = city);
                  _loadWeather(city);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: weather != null && weatherTexts != null
                ? Container(
                    key: ValueKey(
                      '${weather.city}_${weather.temperatureC}_${context.intlLocale}',
                    ),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          ClinicPalette.surfaceSoft,
                          ClinicPalette.secondarySoft.withValues(alpha: 0.45),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: ClinicPalette.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: ClinicPalette.secondarySoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${context.formatDecimal(weather.temperatureC, decimalDigits: 1)}°C',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: ClinicPalette.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${weatherTexts.$1} · ${l10n.weatherHumidity(context.formatPercent(weather.humidity / 100.0))}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                weatherTexts.$2,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.blueGrey.shade700,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.weatherUpdatedAt(
                                  context.formatTime(weather.updatedAt),
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.blueGrey.shade500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Text(
                    _weatherErrorCity != null
                        ? l10n.weatherError(_weatherErrorCity!)
                        : l10n.weatherLoading,
                    style: TextStyle(color: Colors.blueGrey.shade600),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _kpiGrid(
    AppLocalizations l10n,
    int activeCount,
    int completedCount,
    int pendingSync,
  ) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 600;
          final tileWidth = isNarrow
              ? (constraints.maxWidth - 10) / 2
              : (constraints.maxWidth - 30) / 4;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _kpiTile(
                width: tileWidth,
                icon: Icons.event_available_rounded,
                label: l10n.kpiActiveVisits,
                value: activeCount,
                color: ClinicPalette.primary,
              ),
              _kpiTile(
                width: tileWidth,
                icon: Icons.task_alt_rounded,
                label: l10n.kpiCompleted,
                value: completedCount,
                color: ClinicPalette.secondary,
              ),
              _kpiTile(
                width: tileWidth,
                icon: Icons.medical_services_outlined,
                label: l10n.kpiSpecialists,
                value: _doctors.length,
                color: const Color(0xFF059669),
              ),
              _kpiTile(
                width: tileWidth,
                icon: Icons.cloud_sync_outlined,
                label: l10n.kpiPendingSync,
                value: pendingSync,
                color: pendingSync > 0
                    ? const Color(0xFFD97706)
                    : const Color(0xFF059669),
              ),
            ],
          );
        },
      );

  Widget _kpiTile({
    required double width,
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) =>
      Container(
        width: width,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.blueGrey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  AnimatedCountText(
                    value: value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _syncNoticeBanner(String text) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFDBA74)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12D97706),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Color(0xFFD97706)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF9A3412),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildDoctorsTab(AppLocalizations l10n) {
    final specialties = [
      'Todas',
      ...{for (final d in _doctors) d.specialty},
    ];
    final query = _doctorSearch.text.trim().toLowerCase();
    final filtered = _doctors.where((d) {
      final matchesSpec =
          _selectedSpecialty == 'Todas' || d.specialty == _selectedSpecialty;
      final locSpec = localizedSpecialty(l10n, d.specialty).toLowerCase();
      final matchesQuery = query.isEmpty ||
          d.name.toLowerCase().contains(query) ||
          d.specialty.toLowerCase().contains(query) ||
          locSpec.contains(query) ||
          d.city.toLowerCase().contains(query);
      return matchesSpec && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 112),
      children: [
        FloatingSectionCard(
          title: l10n.doctorsDirectoryTitle,
          subtitle: _doctorsFromLiveApi
              ? l10n.doctorsLiveSubtitle
              : l10n.doctorsCacheSubtitle,
          icon: Icons.medical_services_outlined,
          accent: ClinicPalette.primary,
          trailing: IconButton.filledTonal(
            tooltip: l10n.reloadDoctorsTooltip,
            onPressed: () => _loadDoctors(forceRefresh: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _doctorSearch,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.searchDoctorsHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _doctorSearch.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _doctorSearch.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: specialties.map((s) {
                    final selected = _selectedSpecialty == s;
                    final color = s == 'Todas'
                        ? ClinicPalette.primary
                        : specialtyColor(s);
                    final chipLabel = s == 'Todas'
                        ? l10n.filterAll
                        : localizedSpecialty(l10n, s);
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        avatar: s == 'Todas'
                            ? null
                            : Icon(specialtyIcon(s), size: 16, color: color),
                        label: Text(
                          chipLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: selected ? color : ClinicPalette.ink,
                          ),
                        ),
                        selected: selected,
                        selectedColor: color.withValues(alpha: 0.14),
                        side: BorderSide(
                          color: selected ? color : ClinicPalette.border,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedSpecialty = s),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          FloatingSectionCard(
            title: l10n.searchResultsTitle,
            icon: Icons.person_search_rounded,
            child: _emptyInnerState(
              icon: Icons.person_search_rounded,
              title: l10n.noMatchesTitle,
              subtitle: l10n.noMatchesSubtitle,
              actionLabel: l10n.showAllBtn,
              onAction: () {
                _doctorSearch.clear();
                setState(() => _selectedSpecialty = 'Todas');
              },
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 680;
              final cardWidth = twoCols
                  ? (constraints.maxWidth - 14) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: filtered.asMap().entries.map((entry) {
                  return SizedBox(
                    width: cardWidth,
                    child: AnimatedEntryCard(
                      index: entry.key,
                      child: _doctorCard(l10n, entry.value),
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  Widget _doctorCard(AppLocalizations l10n, DoctorProfile doctor) {
    final specColor = specialtyColor(doctor.specialty);
    final specLabel = localizedSpecialty(l10n, doctor.specialty);

    return BouncyTapCard(
      borderRadius: BorderRadius.circular(24),
      onTap: () => _showDoctorSheet(doctor),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ClinicPalette.border),
          boxShadow: const [
            BoxShadow(
              color: ClinicPalette.cardShadow,
              blurRadius: 18,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: specColor.withValues(alpha: 0.08),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(23)),
                border: Border(
                  bottom: BorderSide(color: specColor.withValues(alpha: 0.16)),
                ),
              ),
              child: Row(
                children: [
                  Icon(specialtyIcon(doctor.specialty),
                      size: 16, color: specColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      specLabel,
                      style: TextStyle(
                        color: specColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      l10n.availableBadge,
                      style: const TextStyle(
                        color: Color(0xFF059669),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      DoctorAvatar(
                        name: doctor.name,
                        avatarUrl: doctor.avatarUrl,
                        radius: 26,
                        heroTag: 'doctor_${doctor.id}',
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doctor.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                                color: ClinicPalette.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${doctor.cmpCode} · ${l10n.yearsExperience(doctor.experienceYears)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.blueGrey.shade600,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 15,
                              color: Color(0xFFD97706),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              context.formatDecimal(
                                doctor.rating,
                                decimalDigits: 1,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _metaChip(
                    Icons.location_on_outlined,
                    '${doctor.clinicBranch} · ${doctor.city}',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.quickSlotsLabel,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: doctor.availableSlots.take(4).map((slot) {
                      return ActionChip(
                        label: Text(
                          slot,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ClinicPalette.primary,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: ClinicPalette.primarySoft,
                        side: const BorderSide(color: Color(0xFFBBE3DE)),
                        onPressed: () =>
                            _openBooking(doctor: doctor, initialSlot: slot),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: ClinicPalette.border),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.baseFeeLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.blueGrey.shade600,
                              ),
                            ),
                            Text(
                              context.formatCurrency(doctor.feePen),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: ClinicPalette.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _showDoctorSheet(doctor),
                        child: Text(l10n.profileBtn),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () => _openBooking(doctor: doctor),
                        icon:
                            const Icon(Icons.calendar_month_rounded, size: 17),
                        label: Text(l10n.bookBtn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: ClinicPalette.surfaceSoft,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ClinicPalette.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.blueGrey.shade700),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blueGrey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildAppointmentsTab(AppLocalizations l10n) {
    final q = _apptSearch.text.trim().toLowerCase();
    final filtered = _appointments.where((a) {
      final matchesStatus = _statusFilter == null || a.status == _statusFilter;
      final locSpec = localizedSpecialty(l10n, a.specialty).toLowerCase();
      final matchesQuery = q.isEmpty ||
          a.doctorName.toLowerCase().contains(q) ||
          a.specialty.toLowerCase().contains(q) ||
          locSpec.contains(q) ||
          a.reason.toLowerCase().contains(q) ||
          a.displayCode.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();

    return RefreshIndicator(
      onRefresh: () => _syncWithFirebase(showNotice: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 112),
        children: [
          FloatingSectionCard(
            title: l10n.myAppointmentsTitle,
            subtitle: l10n.myAppointmentsSubtitle,
            icon: Icons.calendar_month_outlined,
            accent: ClinicPalette.primary,
            trailing: OutlinedButton.icon(
              onPressed: _syncing ? null : () => _syncWithFirebase(),
              icon: const Icon(Icons.sync_rounded, size: 17),
              label: Text(l10n.syncBtn),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _apptSearch,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.searchApptsHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _apptSearch.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _apptSearch.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(l10n.allCountLabel(_appointments.length)),
                          selected: _statusFilter == null,
                          selectedColor: ClinicPalette.primarySoft,
                          side: BorderSide(
                            color: _statusFilter == null
                                ? ClinicPalette.primary
                                : ClinicPalette.border,
                          ),
                          onSelected: (_) =>
                              setState(() => _statusFilter = null),
                        ),
                      ),
                      ...AppointmentStatus.values.map((status) {
                        final count = _appointments
                            .where((a) => a.status == status)
                            .length;
                        final selected = _statusFilter == status;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(
                              '${status.localizedLabel(l10n)} ($count)',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color:
                                    selected ? status.color : ClinicPalette.ink,
                              ),
                            ),
                            selected: selected,
                            selectedColor: status.color.withValues(alpha: 0.14),
                            side: BorderSide(
                              color: selected
                                  ? status.color
                                  : ClinicPalette.border,
                            ),
                            onSelected: (_) =>
                                setState(() => _statusFilter = status),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            FloatingSectionCard(
              title: l10n.historySectionTitle,
              icon: Icons.inbox_outlined,
              child: _emptyInnerState(
                icon: Icons.calendar_today_outlined,
                title: _appointments.isEmpty
                    ? l10n.emptyApptsTitle
                    : l10n.emptyFilterTitle,
                subtitle: _appointments.isEmpty
                    ? l10n.emptyApptsSubtitle
                    : l10n.emptyFilterSubtitle,
                actionLabel:
                    _appointments.isEmpty ? l10n.bookVisitBtn : l10n.showAllBtn,
                onAction: _appointments.isEmpty
                    ? () => _openBooking()
                    : () {
                        _apptSearch.clear();
                        setState(() => _statusFilter = null);
                      },
              ),
            )
          else
            ...filtered.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AnimatedEntryCard(
                      index: entry.key,
                      child: _appointmentCard(l10n, entry.value),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _appointmentCard(AppLocalizations l10n, MedicalAppointment appt) {
    final status = appt.status;
    final parsedDate = DateTime.tryParse(appt.dateIso);
    final dayLabel =
        parsedDate != null ? context.formatDayNumber(parsedDate) : '--';
    final monthLabel =
        parsedDate != null ? context.formatMonthShort(parsedDate) : '';

    return BouncyTapCard(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _openDetail(appt),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: ClinicPalette.border),
          boxShadow: const [
            BoxShadow(
              color: ClinicPalette.cardShadow,
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: status.color,
                  borderRadius: const BorderRadiusDirectional.horizontal(
                    start: Radius.circular(21),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 60,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ClinicPalette.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFBBE3DE)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              dayLabel,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ClinicPalette.primary,
                              ),
                            ),
                            Text(
                              monthLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: ClinicPalette.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              appt.timeSlot,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: ClinicPalette.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    appt.doctorName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                      color: ClinicPalette.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: appt.syncedToFirebase
                                        ? const Color(0xFFECFDF5)
                                        : const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        appt.syncedToFirebase
                                            ? Icons.cloud_done_outlined
                                            : Icons.cloud_upload_outlined,
                                        size: 14,
                                        color: appt.syncedToFirebase
                                            ? const Color(0xFF059669)
                                            : const Color(0xFFD97706),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        appt.syncedToFirebase
                                            ? l10n.cloudTag
                                            : l10n.localTag,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: appt.syncedToFirebase
                                              ? const Color(0xFF059669)
                                              : const Color(0xFFD97706),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${localizedSpecialty(l10n, appt.specialty)} · ${appt.clinicBranch}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.blueGrey.shade600,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              appt.reason,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 9),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _badge(
                                  icon: status.icon,
                                  label: status.localizedLabel(l10n),
                                  color: status.color,
                                ),
                                _badge(
                                  icon: appt.modality.icon,
                                  label: appt.modality.localizedLabel(l10n),
                                  color: ClinicPalette.secondary,
                                ),
                                _badge(
                                  icon: Icons.confirmation_number_outlined,
                                  label: appt.displayCode,
                                  color: const Color(0xFF475569),
                                ),
                                if (appt.isHoliday)
                                  _badge(
                                    icon: Icons.warning_amber_rounded,
                                    label: l10n.holidayTag,
                                    color: const Color(0xFFD97706),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge({
    required IconData icon,
    required String label,
    required Color color,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );

  /// Pestaña dedicada exclusivamente al calendario de feriados y horarios especiales.
  Widget _buildHolidaysTab(AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayIso = today.toIso8601String().substring(0, 10);
    final upcomingHolidays =
        _holidays.where((h) => h.dateIso.compareTo(todayIso) >= 0).toList();
    final listToShow =
        upcomingHolidays.isNotEmpty ? upcomingHolidays : _holidays;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 112),
      children: [
        AnimatedEntryCard(
          index: 0,
          child: FloatingSectionCard(
            title: l10n.holidaysScheduleTitle,
            subtitle: l10n.holidaysScheduleSubtitle,
            icon: Icons.schedule_rounded,
            accent: ClinicPalette.primary,
            child: Column(
              children: [
                _clinicScheduleInfoRow(
                  icon: Icons.local_hospital_outlined,
                  color: const Color(0xFFD97706),
                  title: l10n.holidaysUrgencyTitle,
                  detail: l10n.holidaysUrgencyDetail,
                ),
                const SizedBox(height: 10),
                _clinicScheduleInfoRow(
                  icon: Icons.videocam_outlined,
                  color: ClinicPalette.secondary,
                  title: l10n.holidaysTeleTitle,
                  detail: l10n.holidaysTeleDetail,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FloatingSectionCard(
          title: l10n.holidaysListTitle(now.year),
          subtitle: _holidaysFromLiveApi
              ? l10n.holidaysLiveSubtitle
              : l10n.holidaysCacheSubtitle,
          icon: Icons.celebration_outlined,
          accent: const Color(0xFFD97706),
          trailing: IconButton.filledTonal(
            tooltip: l10n.refreshHolidaysTooltip,
            onPressed: _loadHolidays,
            icon: const Icon(Icons.refresh_rounded),
          ),
          child: listToShow.isEmpty
              ? _emptyInnerState(
                  icon: Icons.event_busy_outlined,
                  title: l10n.emptyHolidaysTitle,
                  subtitle: l10n.emptyHolidaysSubtitle,
                  actionLabel: l10n.retryBtn,
                  onAction: _loadHolidays,
                )
              : Column(
                  children: listToShow.asMap().entries.map((entry) {
                    final h = entry.value;
                    final parsed = DateTime.tryParse(h.dateIso);
                    final dateDisplay = parsed != null
                        ? context.formatMediumDate(parsed)
                        : h.dateIso;
                    final diff = parsed != null
                        ? DateTime(parsed.year, parsed.month, parsed.day)
                            .difference(today)
                            .inDays
                        : -1;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: entry.key == listToShow.length - 1 ? 0 : 10,
                      ),
                      child: AnimatedEntryCard(
                        index: entry.key,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: ClinicPalette.surfaceSoft,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: ClinicPalette.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7ED),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFDBA74),
                                  ),
                                ),
                                child: Text(
                                  dateDisplay,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            h.localName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: ClinicPalette.ink,
                                            ),
                                          ),
                                        ),
                                        if (diff >= 0)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              l10n.relativeInDays(diff),
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFFB45309),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      l10n.holidayItemNote,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.blueGrey.shade600,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _clinicScheduleInfoRow({
    required IconData icon,
    required Color color,
    required String title,
    required String detail,
  }) =>
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: ClinicPalette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.blueGrey.shade700,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  /// Centro de configuración, idioma, perfil, monitor de APIs, accesos admin y cierre de sesión.
  Widget _buildMenuTab(AppLocalizations l10n, int pendingSync) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 112),
        children: [
          AnimatedEntryCard(
            index: 0,
            child: FloatingSectionCard(
              title: l10n.profileCardTitle,
              subtitle: l10n.profileCardSubtitle,
              icon: Icons.person_outline_rounded,
              accent: ClinicPalette.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      DoctorAvatar(
                        name: _userDisplayName,
                        avatarUrl: widget.user.photoURL ?? '',
                        radius: 28,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _userDisplayName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: ClinicPalette.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _userContact,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.blueGrey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _metaChip(Icons.verified_user_outlined, _authProviderLabel),
                      _metaChip(
                        Icons.badge_outlined,
                        widget.isAdmin ? l10n.roleAdmin : l10n.rolePatient,
                      ),
                      _metaChip(
                        Icons.event_note_outlined,
                        l10n.registeredVisitsCount(_appointments.length),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedEntryCard(index: 1, child: _languageSettingsCard(l10n)),
          if (widget.isAdmin && widget.adminRequestsWidget != null) ...[
            const SizedBox(height: 16),
            FloatingSectionCard(
              title: l10n.adminRequestsTitle,
              subtitle: l10n.adminRequestsSubtitle,
              icon: Icons.admin_panel_settings_outlined,
              accent: const Color(0xFF4F46E5),
              child: widget.adminRequestsWidget!,
            ),
          ],
          const SizedBox(height: 16),
          FloatingSectionCard(
            title: l10n.clinicPrefsTitle,
            subtitle: l10n.clinicPrefsSubtitle,
            icon: Icons.tune_rounded,
            accent: ClinicPalette.secondary,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MedicalApiService.cityCoordinates.keys.map((city) {
                final selected = _selectedCity == city;
                return ChoiceChip(
                  label: Text(
                    l10n.branchPrefix(city),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? ClinicPalette.secondary
                          : ClinicPalette.ink,
                    ),
                  ),
                  selected: selected,
                  selectedColor: ClinicPalette.secondarySoft,
                  side: BorderSide(
                    color: selected
                        ? ClinicPalette.secondary
                        : ClinicPalette.border,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedCity = city);
                    _loadWeather(city);
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          FloatingSectionCard(
            title: l10n.monitorTitle,
            subtitle: l10n.monitorSubtitle,
            icon: Icons.hub_outlined,
            accent: ClinicPalette.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _integrationRow(
                  l10n.monitorApi1,
                  _doctorsFromLiveApi ? l10n.statusLive : l10n.statusSqliteCache,
                  _doctorsFromLiveApi,
                ),
                _integrationRow(
                  l10n.monitorApi2,
                  _weather != null
                      ? '${_weather!.city} · ${context.formatDecimal(_weather!.temperatureC, decimalDigits: 1)}°C'
                      : l10n.statusOffline,
                  _weather != null,
                ),
                _integrationRow(
                  l10n.monitorApi3,
                  _holidaysFromLiveApi
                      ? l10n.statusLive
                      : l10n.statusSqliteCache,
                  _holidaysFromLiveApi,
                ),
                _integrationRow(
                  l10n.monitorLocalDb,
                  _localDb.engineLabel,
                  true,
                ),
                _integrationRow(
                  l10n.monitorFirestore,
                  _syncNote == null
                      ? (pendingSync == 0
                          ? l10n.statusSynced
                          : l10n.statusPendingCount(pendingSync))
                      : l10n.statusRulesPending,
                  _syncNote == null && pendingSync == 0,
                  isLast: true,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: _syncing ? null : () => _syncWithFirebase(),
                      icon: const Icon(Icons.cloud_sync_outlined, size: 18),
                      label: Text(l10n.syncFirebaseBtn),
                    ),
                    OutlinedButton.icon(
                      onPressed: _refreshAllApis,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.refreshApisBtn),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FloatingSectionCard(
            title: l10n.securitySectionTitle,
            subtitle: l10n.securitySectionSubtitle,
            icon: Icons.security_rounded,
            accent: const Color(0xFFDC2626),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.securitySectionDesc,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blueGrey.shade700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: widget.onLogout,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(
                    l10n.logoutBtn,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _languageSettingsCard(AppLocalizations l10n) {
    final controller = LocaleController.instance;
    final selectedCode = controller.selectedCode;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final now = DateTime.now();

    return FloatingSectionCard(
      title: l10n.languageSectionTitle,
      subtitle: l10n.languageSectionSubtitle,
      icon: Icons.translate_rounded,
      accent: const Color(0xFF4F46E5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(
                  l10n.languageSystemOption,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selectedCode == null
                        ? const Color(0xFF4F46E5)
                        : ClinicPalette.ink,
                  ),
                ),
                selected: selectedCode == null,
                selectedColor: const Color(0xFFEEF2FF),
                side: BorderSide(
                  color: selectedCode == null
                      ? const Color(0xFF4F46E5)
                      : ClinicPalette.border,
                ),
                onSelected: (_) => controller.setLocale(null),
              ),
              ...LocaleController.languages.map((lang) {
                final selected = selectedCode == lang.code;
                return ChoiceChip(
                  label: Text(
                    '${lang.shortCode} · ${lang.nativeName}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? const Color(0xFF4F46E5)
                          : ClinicPalette.ink,
                    ),
                  ),
                  selected: selected,
                  selectedColor: const Color(0xFFEEF2FF),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF4F46E5)
                        : ClinicPalette.border,
                  ),
                  onSelected: (_) => controller.setLocale(lang.locale),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ClinicPalette.surfaceSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ClinicPalette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.languagePreviewLabel} (${context.intlLocale} · ${isRtl ? 'RTL' : 'LTR'})',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.blueGrey.shade600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _metaChip(
                      Icons.calendar_today_rounded,
                      context.formatLongDate(now),
                    ),
                    _metaChip(
                      Icons.payments_outlined,
                      context.formatCurrency(1234.50, decimalDigits: 2),
                    ),
                    _metaChip(
                      Icons.percent_rounded,
                      context.formatPercent(0.65),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _integrationRow(
    String title,
    String status,
    bool ok, {
    bool isLast = false,
  }) =>
      Container(
        margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: ClinicPalette.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ClinicPalette.border),
        ),
        child: Row(
          children: [
            if (ok)
              const PulsingDot(color: Color(0xFF059669), size: 10)
            else
              const Icon(
                Icons.offline_bolt_outlined,
                color: Color(0xFFD97706),
                size: 20,
              ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: ok ? const Color(0xFFECFDF5) : const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                  color: ok ? const Color(0xFF059669) : const Color(0xFFD97706),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _emptyInnerState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
  }) =>
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: ClinicPalette.surfaceSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ClinicPalette.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: ClinicPalette.primary),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey.shade600, height: 1.4),
            ),
            const SizedBox(height: 14),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      );
}
