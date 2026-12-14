import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../floating_notice.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_controller.dart';
import 'firebase_sync_service.dart';
import 'local_database_service.dart';
import 'models.dart';
import 'route_transitions.dart';

/// Pantalla intuitiva para agendar una nueva cita médica o reprogramar una existente.
class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({
    super.key,
    required this.userId,
    required this.defaultPatientName,
    required this.defaultPatientPhone,
    required this.doctors,
    required this.holidays,
    this.initialDoctor,
    this.initialSlot,
    this.existingAppointment,
  });

  final String userId;
  final String defaultPatientName;
  final String defaultPatientPhone;
  final List<DoctorProfile> doctors;
  final List<HolidayInfo> holidays;
  final DoctorProfile? initialDoctor;
  final String? initialSlot;
  final MedicalAppointment? existingAppointment;

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _patientName;
  late final TextEditingController _patientPhone;
  late final TextEditingController _reason;
  late final TextEditingController _notes;

  late DoctorProfile _selectedDoctor;
  late DateTime _selectedDate;
  late String _selectedSlot;
  late AppointmentModality _modality;
  late CoverageType _coverage;
  bool _busy = false;

  bool get _isEditing => widget.existingAppointment != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAppointment;
    _selectedDoctor = _resolveInitialDoctor(existing);
    _selectedDate = existing != null
        ? (DateTime.tryParse(existing.dateIso) ?? _tomorrow())
        : _tomorrow();

    final preferredSlot = existing?.timeSlot ?? widget.initialSlot;
    _selectedSlot = (preferredSlot != null &&
            _selectedDoctor.availableSlots.contains(preferredSlot))
        ? preferredSlot
        : _selectedDoctor.availableSlots.first;

    _modality = existing?.modality ?? AppointmentModality.presencial;
    _coverage = existing?.coverage ?? CoverageType.particular;

    _patientName = TextEditingController(
      text: existing?.patientName ?? widget.defaultPatientName,
    );
    _patientPhone = TextEditingController(
      text: existing?.patientPhone ?? widget.defaultPatientPhone,
    );
    _reason = TextEditingController(text: existing?.reason ?? '');
    _notes = TextEditingController(text: existing?.notes ?? '');
  }

  DoctorProfile _resolveInitialDoctor(MedicalAppointment? existing) {
    if (existing != null) {
      final match = widget.doctors.where((d) => d.id == existing.doctorId);
      if (match.isNotEmpty) return match.first;
    }
    return widget.initialDoctor ?? widget.doctors.first;
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime _tomorrow() => _today().add(const Duration(days: 1));

  @override
  void dispose() {
    _patientName.dispose();
    _patientPhone.dispose();
    _reason.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  HolidayInfo? _holidayForDate(DateTime date) {
    final iso = _toIsoDate(date);
    for (final h in widget.holidays) {
      if (h.dateIso == iso) return h;
    }
    return null;
  }

  double get _discountRatio => switch (_coverage) {
        CoverageType.particular => 0.0,
        CoverageType.eps => 0.65,
        CoverageType.privado => 0.80,
      };

  double get _estimatedFee => switch (_coverage) {
        CoverageType.particular => _selectedDoctor.feePen,
        CoverageType.eps => (_selectedDoctor.feePen * 0.35).roundToDouble(),
        CoverageType.privado => (_selectedDoctor.feePen * 0.2).roundToDouble(),
      };

  Future<void> _pickDate() async {
    final l10n = context.l10n;
    final today = _today();
    final initial = _selectedDate.isBefore(today) ? today : _selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 120)),
      helpText: l10n.datePickerHelp,
      cancelText: l10n.cancelBtn,
      confirmText: l10n.chooseBtn,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  String _generateId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rand = Random.secure().nextInt(8999) + 1000;
    return 'cita_${now}_$rand';
  }

  String _generateBookingCode() {
    final rand = Random.secure().nextInt(8999) + 1000;
    return 'MS-$rand';
  }

  Future<void> _saveAppointment() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);

    try {
      final dateIso = _toIsoDate(_selectedDate);
      final duplicated = await LocalDatabaseService.instance.hasDuplicateSlot(
        userId: widget.userId,
        doctorId: _selectedDoctor.id,
        dateIso: dateIso,
        timeSlot: _selectedSlot,
        excludeId: widget.existingAppointment?.id,
      );

      if (duplicated) {
        if (!mounted) return;
        await showFloatingNotice(
          context,
          title: l10n.slotOccupiedTitle,
          message: l10n.slotOccupiedMsg(
            _selectedDoctor.name,
            context.formatMediumDate(_selectedDate),
            _selectedSlot,
          ),
          icon: Icons.event_busy_rounded,
          color: Colors.deepOrange,
        );
        return;
      }

      final holiday = _holidayForDate(_selectedDate);
      final now = DateTime.now();
      final existing = widget.existingAppointment;

      final appointment = MedicalAppointment(
        id: existing?.id ?? _generateId(),
        userId: widget.userId,
        patientName: _patientName.text.trim(),
        patientPhone: _patientPhone.text.trim(),
        doctorId: _selectedDoctor.id,
        doctorName: _selectedDoctor.name,
        specialty: _selectedDoctor.specialty,
        clinicBranch: _selectedDoctor.clinicBranch,
        doctorAvatarUrl: _selectedDoctor.avatarUrl,
        feePen: _estimatedFee,
        dateIso: dateIso,
        timeSlot: _selectedSlot,
        modality: _modality,
        coverage: _coverage,
        bookingCode: existing?.bookingCode ?? _generateBookingCode(),
        reason: _reason.text.trim(),
        notes: _notes.text.trim(),
        isHoliday: holiday != null,
        holidayName: holiday?.localName,
        status: existing?.status == AppointmentStatus.cancelada
            ? AppointmentStatus.confirmada
            : (existing?.status ?? AppointmentStatus.confirmada),
        syncedToFirebase: false,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      final saved = await FirebaseSyncService.instance.saveAndSync(appointment);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (_) {
      if (!mounted) return;
      await showFloatingNotice(
        context,
        title: l10n.couldNotSaveTitle,
        message: l10n.couldNotSaveMsg,
        icon: Icons.error_outline_rounded,
        color: Colors.deepOrange,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final holiday = _holidayForDate(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.bookTitleEdit : l10n.bookTitleNew),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: LanguageSelectorPill(onDarkBackground: true),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedEntryCard(
                      index: 0,
                      child: _doctorSelectorCard(l10n),
                    ),
                    const SizedBox(height: 16),
                    AnimatedEntryCard(
                      index: 1,
                      child: _modalityAndScheduleCard(l10n, holiday),
                    ),
                    const SizedBox(height: 16),
                    AnimatedEntryCard(
                      index: 2,
                      child: _patientFormCard(l10n),
                    ),
                    const SizedBox(height: 16),
                    AnimatedEntryCard(
                      index: 3,
                      child: _summaryBar(l10n),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _busy ? null : _saveAppointment,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              _isEditing
                                  ? Icons.save_rounded
                                  : Icons.check_circle_outline_rounded,
                            ),
                      label: Text(
                        _busy
                            ? l10n.savingDualBtn
                            : (_isEditing
                                ? l10n.saveChangesBtn
                                : l10n.confirmBookingBtn),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _doctorSelectorCard(AppLocalizations l10n) {
    final specLabel = localizedSpecialty(l10n, _selectedDoctor.specialty);
    final specColor = specialtyColor(_selectedDoctor.specialty);

    return FloatingSectionCard(
      title: l10n.step1Title,
      subtitle: '$specLabel · ${_selectedDoctor.clinicBranch}',
      icon: Icons.medical_services_outlined,
      accent: specColor,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: specColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          context.formatCurrency(_selectedDoctor.feePen),
          style: TextStyle(
            color: specColor,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DoctorAvatar(
                name: _selectedDoctor.name,
                avatarUrl: _selectedDoctor.avatarUrl,
                radius: 28,
                heroTag: 'doctor_${_selectedDoctor.id}',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedDoctor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_selectedDoctor.cmpCode} · ${l10n.yearsExperience(_selectedDoctor.experienceYears)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.blueGrey.shade600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_selectedDoctor.clinicBranch} (${_selectedDoctor.city})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ClinicPalette.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.doctors.length > 1) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedDoctor.id,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.changeSpecialistLabel,
                prefixIcon: const Icon(Icons.swap_horiz_rounded),
              ),
              items: widget.doctors
                  .map(
                    (d) => DropdownMenuItem<String>(
                      value: d.id,
                      child: Text(
                        '${d.name} · ${localizedSpecialty(l10n, d.specialty)} (${context.formatCurrency(d.feePen)})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _busy
                  ? null
                  : (id) {
                      if (id == null) return;
                      final found = widget.doctors.firstWhere(
                        (d) => d.id == id,
                      );
                      setState(() {
                        _selectedDoctor = found;
                        if (!found.availableSlots.contains(_selectedSlot)) {
                          _selectedSlot = found.availableSlots.first;
                        }
                      });
                    },
            ),
          ],
        ],
      ),
    );
  }

  Widget _modalityAndScheduleCard(
    AppLocalizations l10n,
    HolidayInfo? holiday,
  ) {
    final today = _today();
    final quickDays = List.generate(7, (i) => today.add(Duration(days: i)));

    return FloatingSectionCard(
      title: l10n.step2Title,
      subtitle: l10n.step2Subtitle,
      icon: Icons.event_available_rounded,
      accent: ClinicPalette.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: AppointmentModality.values.map((m) {
              final selected = _modality == m;
              return Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: m == AppointmentModality.presencial ? 6 : 0,
                    start: m == AppointmentModality.teleconsulta ? 6 : 0,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _busy ? null : () => setState(() => _modality = m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selected
                            ? ClinicPalette.primarySoft
                            : const Color(0xFFF6FAFB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? ClinicPalette.primary
                              : ClinicPalette.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                m.icon,
                                size: 18,
                                color: selected
                                    ? ClinicPalette.primary
                                    : Colors.blueGrey,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  m.localizedLabel(l10n),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? ClinicPalette.primary
                                        : ClinicPalette.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            m.localizedSubtitle(l10n),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.blueGrey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.selectedDateLabel(
                    context.formatMediumDate(_selectedDate),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _busy ? null : _pickDate,
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: Text(l10n.calendarBtn),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: quickDays.map((day) {
                final isSelected = _toIsoDate(day) == _toIsoDate(_selectedDate);
                final isHol = _holidayForDate(day) != null;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _busy
                        ? null
                        : () => setState(() => _selectedDate = day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 64,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? ClinicPalette.primary
                            : const Color(0xFFF6FAFB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? ClinicPalette.primary
                              : (isHol
                                  ? const Color(0xFFFDBA74)
                                  : ClinicPalette.border),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            context.formatWeekdayShort(day),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white70
                                  : Colors.blueGrey.shade600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            context.formatDayNumber(day),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color:
                                  isSelected ? Colors.white : ClinicPalette.ink,
                            ),
                          ),
                          if (isHol)
                            Container(
                              margin: const EdgeInsets.only(top: 3),
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.amberAccent
                                    : const Color(0xFFD97706),
                                shape: BoxShape.circle,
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
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: holiday == null
                ? const SizedBox.shrink()
                : Container(
                    key: ValueKey(holiday.dateIso),
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFDBA74)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFD97706),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.holidayWarningBanner(holiday.localName),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF9A3412),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.availableSlotsTitle,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedDoctor.availableSlots.map((slot) {
              final selected = _selectedSlot == slot;
              return ChoiceChip(
                selected: selected,
                label: Text(
                  slot,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? ClinicPalette.primary : ClinicPalette.ink,
                  ),
                ),
                selectedColor: ClinicPalette.primarySoft,
                side: BorderSide(
                  color:
                      selected ? ClinicPalette.primary : ClinicPalette.border,
                ),
                onSelected:
                    _busy ? null : (_) => setState(() => _selectedSlot = slot),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _patientFormCard(AppLocalizations l10n) {
    final quickReasons = [
      l10n.quickReason1,
      l10n.quickReason2,
      l10n.quickReason3,
      l10n.quickReason4,
      l10n.quickReason5,
    ];

    return FloatingSectionCard(
      title: l10n.step3Title,
      subtitle: l10n.step3Subtitle,
      icon: Icons.assignment_outlined,
      accent: ClinicPalette.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.coverageTypeLabel,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CoverageType.values.map((cov) {
              final selected = _coverage == cov;
              return ChoiceChip(
                selected: selected,
                avatar: Icon(cov.icon, size: 16),
                label: Text(cov.localizedLabel(l10n)),
                selectedColor: ClinicPalette.primarySoft,
                side: BorderSide(
                  color:
                      selected ? ClinicPalette.primary : ClinicPalette.border,
                ),
                onSelected:
                    _busy ? null : (_) => setState(() => _coverage = cov),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _patientName,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.patientFullNameLabel,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            validator: (v) {
              if (v == null || v.trim().length < 3) {
                return l10n.patientNameError;
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _patientPhone,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d+\-\s]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.patientPhoneLabel,
              hintText: '987654321 / +51987654321',
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            validator: (v) {
              final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length < 7 || digits.length > 15) {
                return l10n.patientPhoneError;
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          Text(
            l10n.quickReasonsLabel,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: quickReasons
                .map(
                  (tag) => ActionChip(
                    label: Text(tag, style: const TextStyle(fontSize: 12.5)),
                    backgroundColor: const Color(0xFFF6FAFB),
                    side: const BorderSide(color: ClinicPalette.border),
                    onPressed:
                        _busy ? null : () => setState(() => _reason.text = tag),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _reason,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.reasonLabel,
              hintText: l10n.reasonHint,
              prefixIcon: const Icon(Icons.assignment_outlined),
            ),
            validator: (v) {
              if (v == null || v.trim().length < 4) {
                return l10n.reasonError;
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notes,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.notesLabel,
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryBar(AppLocalizations l10n) => AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ClinicPalette.primarySoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFBBE3DE)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l10n.estimatedCopayLabel(
                            _coverage.localizedLabel(l10n),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.blueGrey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_discountRatio > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF059669),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            l10n.coverageDiscountBadge(
                              context.formatPercent(_discountRatio),
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${context.formatMediumDate(_selectedDate)} · $_selectedSlot',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ClinicPalette.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_discountRatio > 0)
                  Text(
                    context.formatCurrency(_selectedDoctor.feePen),
                    style: TextStyle(
                      fontSize: 12,
                      decoration: TextDecoration.lineThrough,
                      color: Colors.blueGrey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    context.formatCurrency(_estimatedFee, decimalDigits: 2),
                    key: ValueKey('$_estimatedFee-${context.intlLocale}'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ClinicPalette.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
