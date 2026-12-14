import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../floating_notice.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_controller.dart';
import 'book_appointment_screen.dart';
import 'firebase_sync_service.dart';
import 'models.dart';
import 'route_transitions.dart';

/// Pase digital y detalle completo de una cita médica.
class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({
    super.key,
    required this.appointment,
    required this.doctors,
    required this.holidays,
  });

  final MedicalAppointment appointment;
  final List<DoctorProfile> doctors;
  final List<HolidayInfo> holidays;

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  late MedicalAppointment _appointment;
  bool _busy = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _appointment = widget.appointment;
  }

  Future<void> _updateStatus(AppointmentStatus newStatus) async {
    if (_busy || _appointment.status == newStatus) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final updated = _appointment.copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
      );
      final saved = await FirebaseSyncService.instance.saveAndSync(updated);
      if (!mounted) return;
      setState(() {
        _appointment = saved;
        _changed = true;
      });
      final statusLabel = newStatus.localizedLabel(l10n);
      await showFloatingNotice(
        context,
        title: l10n.statusUpdatedTitle,
        message: saved.syncedToFirebase
            ? l10n.statusUpdatedCloudMsg(statusLabel)
            : '${l10n.statusUpdatedLocalMsg(statusLabel)} ${saved.syncError ?? ''}',
        icon: newStatus.icon,
        color: newStatus.color,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reschedule() async {
    if (_busy) return;
    final l10n = context.l10n;
    final edited = await Navigator.of(context).push<MedicalAppointment>(
      buildSmoothRoute(
        BookAppointmentScreen(
          userId: _appointment.userId,
          defaultPatientName: _appointment.patientName,
          defaultPatientPhone: _appointment.patientPhone,
          doctors: widget.doctors,
          holidays: widget.holidays,
          existingAppointment: _appointment,
        ),
      ),
    );
    if (edited != null && mounted) {
      setState(() {
        _appointment = edited;
        _changed = true;
      });
      await showFloatingNotice(
        context,
        title: l10n.apptRescheduledTitle,
        message: edited.syncedToFirebase
            ? l10n.savedDualMsg
            : edited.syncError ?? l10n.savedLocalPendingMsg,
        icon: Icons.event_available_rounded,
        color: ClinicPalette.primary,
      );
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final l10n = context.l10n;
    final confirm = await showFloatingNotice(
      context,
      title: l10n.deleteConfirmTitle,
      message: l10n.deleteConfirmMsg,
      icon: Icons.delete_outline_rounded,
      color: const Color(0xFFDC2626),
      confirm: true,
      actionLabel: l10n.deleteBtn,
      secondaryLabel: l10n.backBtn,
    );
    if (confirm != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final warning = await FirebaseSyncService.instance.deleteEverywhere(
        _appointment.id,
        _appointment.userId,
      );
      if (!mounted) return;
      if (warning != null) {
        await showFloatingNotice(
          context,
          title: l10n.deletedLocallyTitle,
          message: warning,
          icon: Icons.info_outline_rounded,
          color: Colors.deepOrange,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = _appointment.status;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.detailAppBarTitle),
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(_changed),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: [
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 6),
              child: LanguageSelectorPill(onDarkBackground: true),
            ),
            IconButton(
              tooltip: l10n.deleteApptTooltip,
              onPressed: _busy ? null : _delete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFFFCDD2),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                children: [
                  AnimatedEntryCard(
                    index: 0,
                    child: _ticketHeaderCard(l10n, status),
                  ),
                  const SizedBox(height: 16),
                  AnimatedEntryCard(index: 1, child: _infoCard(l10n)),
                  const SizedBox(height: 16),
                  AnimatedEntryCard(index: 2, child: _syncCard(l10n)),
                  const SizedBox(height: 22),
                  AnimatedEntryCard(
                    index: 3,
                    child: _actionsPanel(l10n, status),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ticketHeaderCard(AppLocalizations l10n, AppointmentStatus status) {
    final parsedDate = DateTime.tryParse(_appointment.dateIso);
    final formattedDate = parsedDate != null
        ? context.formatFullDateWithYear(parsedDate)
        : _appointment.dateIso;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ClinicPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F766E),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipPath(
            clipper: const OrganicWaveClipper(waveDepth: 14),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.confirmation_number_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        Clipboard.setData(
                          ClipboardData(text: _appointment.displayCode),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.codeCopiedMsg),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.digitalPassHeader(_appointment.displayCode),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status.localizedLabel(l10n),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Row(
              children: [
                DoctorAvatar(
                  name: _appointment.doctorName,
                  avatarUrl: _appointment.doctorAvatarUrl,
                  radius: 30,
                  heroTag: 'appt_${_appointment.id}',
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _appointment.doctorName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: ClinicPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${localizedSpecialty(l10n, _appointment.specialty)} · ${_appointment.clinicBranch}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.blueGrey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const TicketPerforationDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _pill(
                  icon: Icons.calendar_today_rounded,
                  label: '$formattedDate · ${_appointment.timeSlot}',
                  color: ClinicPalette.primary,
                ),
                _pill(
                  icon: _appointment.modality.icon,
                  label: _appointment.modality.localizedLabel(l10n),
                  color: ClinicPalette.secondary,
                ),
                _pill(
                  icon: _appointment.coverage.icon,
                  label: _appointment.coverage.localizedLabel(l10n),
                  color: const Color(0xFF475569),
                ),
                if (_appointment.isHoliday)
                  _pill(
                    icon: Icons.celebration_outlined,
                    label: l10n.holidayPillLabel(
                      _appointment.holidayName ?? l10n.holidayTag,
                    ),
                    color: const Color(0xFFD97706),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(AppLocalizations l10n) => FloatingSectionCard(
        title: l10n.clinicalInfoTitle,
        subtitle: l10n.clinicalInfoSubtitle,
        icon: Icons.medical_information_outlined,
        accent: ClinicPalette.primary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _rowItem(
              Icons.person_outline_rounded,
              l10n.patientLabel,
              '${_appointment.patientName} (${_appointment.patientPhone})',
            ),
            _rowItem(
              Icons.payments_outlined,
              l10n.estimatedCopayLabel(_appointment.coverage.localizedLabel(l10n)),
              context.formatCurrency(_appointment.feePen, decimalDigits: 2),
            ),
            _rowItem(
              Icons.assignment_outlined,
              l10n.reasonLabel,
              _appointment.reason,
            ),
            if (_appointment.notes.trim().isNotEmpty)
              _rowItem(
                Icons.notes_rounded,
                l10n.symptomsNotesLabel,
                _appointment.notes,
              ),
            _rowItem(
              Icons.history_rounded,
              l10n.createdLabel,
              '${context.formatLongDate(_appointment.createdAt)} · ${context.formatTime(_appointment.createdAt)}',
            ),
          ],
        ),
      );

  Widget _syncCard(AppLocalizations l10n) => AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _appointment.syncedToFirebase
              ? const Color(0xFFECFDF5)
              : const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _appointment.syncedToFirebase
                ? const Color(0xFFA7F3D0)
                : const Color(0xFFFDBA74),
          ),
        ),
        child: Row(
          children: [
            Icon(
              _appointment.syncedToFirebase
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_upload_outlined,
              color: _appointment.syncedToFirebase
                  ? const Color(0xFF059669)
                  : const Color(0xFFD97706),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _appointment.syncedToFirebase
                        ? l10n.dualBackupActive
                        : l10n.pendingFirebaseBackup,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (!_appointment.syncedToFirebase &&
                      _appointment.syncError != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      _appointment.syncError!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.blueGrey.shade700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );

  Widget _actionsPanel(AppLocalizations l10n, AppointmentStatus status) =>
      FloatingSectionCard(
        title: l10n.actionsTitle,
        subtitle: l10n.actionsSubtitle,
        icon: Icons.tune_rounded,
        accent: ClinicPalette.secondary,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _reschedule,
              icon: const Icon(Icons.edit_calendar_rounded),
              label: Text(l10n.rescheduleEditBtn),
            ),
            if (status != AppointmentStatus.completada)
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _updateStatus(AppointmentStatus.completada),
                icon: const Icon(Icons.task_alt_rounded),
                label: Text(l10n.markCompletedBtn),
              ),
            if (status == AppointmentStatus.cancelada)
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _updateStatus(AppointmentStatus.confirmada),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(l10n.reactivateBtn),
              )
            else if (status != AppointmentStatus.cancelada &&
                status != AppointmentStatus.completada)
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _updateStatus(AppointmentStatus.cancelada),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                ),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(l10n.cancelVisitBtn),
              ),
          ],
        ),
      );

  Widget _rowItem(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: ClinicPalette.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _pill({
    required IconData icon,
    required String label,
    required Color color,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      );
}
