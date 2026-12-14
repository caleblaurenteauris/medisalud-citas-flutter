import 'dart:async';

import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

Future<bool?> showFloatingNotice(
  BuildContext context, {
  required String title,
  required String message,
  IconData icon = Icons.info_outline_rounded,
  Color color = const Color(0xFF0F766E),
  String? actionLabel,
  String? secondaryLabel,
  bool confirm = false,
  bool autoDismiss = false,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: !confirm && !autoDismiss,
    barrierLabel: title,
    barrierColor: const Color(0x660F172A),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, animation, secondaryAnimation) => Center(
      child: _FloatingNoticeCard(
        title: title,
        message: message,
        icon: icon,
        color: color,
        actionLabel: actionLabel,
        secondaryLabel: secondaryLabel,
        confirm: confirm,
        autoDismiss: autoDismiss,
        onResult: (value) => Navigator.of(dialogContext).pop(value),
      ),
    ),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
            scale: Tween<double>(begin: .88, end: 1).animate(curved),
            child: child),
      );
    },
  );
}

class _FloatingNoticeCard extends StatefulWidget {
  const _FloatingNoticeCard({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    required this.actionLabel,
    required this.confirm,
    required this.autoDismiss,
    required this.onResult,
    this.secondaryLabel,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final String? actionLabel;
  final String? secondaryLabel;
  final bool confirm;
  final bool autoDismiss;
  final ValueChanged<bool> onResult;

  @override
  State<_FloatingNoticeCard> createState() => _FloatingNoticeCardState();
}

class _FloatingNoticeCardState extends State<_FloatingNoticeCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoDismiss) {
      _timer = Timer(const Duration(milliseconds: 850), () {
        if (mounted) widget.onResult(true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
        elevation: 0,
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 410),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 25, 24, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x330D1B3E),
                    blurRadius: 35,
                    offset: Offset(0, 16))
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(19)),
                  child: Icon(widget.icon, color: widget.color, size: 29),
                ),
                const SizedBox(height: 16),
                Text(widget.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                Text(widget.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.blueGrey.shade700, height: 1.45)),
                if (widget.autoDismiss) ...[
                  const SizedBox(height: 18),
                  const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4)),
                ] else ...[
                  const SizedBox(height: 21),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.secondaryLabel != null)
                        TextButton(
                            onPressed: () => widget.onResult(false),
                            child: Text(widget.secondaryLabel!)),
                      const SizedBox(width: 8),
                      FilledButton(
                          onPressed: () => widget.onResult(true),
                          child: Text(widget.actionLabel ??
                              AppLocalizations.of(context).noticeUnderstood)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}
