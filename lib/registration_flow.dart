import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';
import 'auth_service.dart';
import 'floating_notice.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_controller.dart';

class RegistrationFlow extends StatefulWidget {
  const RegistrationFlow({super.key});

  @override
  State<RegistrationFlow> createState() => _RegistrationFlowState();
}

class _RegistrationFlowState extends State<RegistrationFlow>
    with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _verifyForm = GlobalKey<FormState>();
  final _passwordForm = GlobalKey<FormState>();
  late final AnimationController _animation = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520))
    ..forward();
  int _step = 0;
  bool _busy = false;
  bool _showPassword = false;
  bool _emailLinkSent = false;
  RegistrationDetails? _details;
  String? _generatedPassword;
  String get _normalizedEmail => _email.text.trim().toLowerCase();

  @override
  void dispose() {
    _animation.dispose();
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String _newPassword() {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
    const digits = '23456789';
    const all = '$letters$digits';
    final random = Random.secure();
    final chars = <String>[
      letters[random.nextInt(letters.length)],
      digits[random.nextInt(digits.length)],
      ...List.generate(10, (_) => all[random.nextInt(all.length)]),
    ]..shuffle(random);
    return chars.join();
  }

  Future<void> _openForm() async {
    final url = registrationFormUrl;
    if (url.isEmpty) {
      await showFloatingNotice(context,
          title: 'Formulario en preparación',
          message:
              'El responsable debe publicar el formulario de registro y configurar su enlace antes de recibir solicitudes.',
          icon: Icons.description_outlined);
      return;
    }
    final opened =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      await showFloatingNotice(context,
          title: context.l10n.couldNotContinueTitle,
          message:
              'Comprueba que el dispositivo tenga un navegador disponible e inténtalo otra vez.',
          icon: Icons.open_in_browser_rounded,
          color: Colors.deepOrange);
    }
  }

  Future<void> _verifyCode() async {
    if (!_verifyForm.currentState!.validate()) return;
    await _run(() async {
      final details = await AuthService.instance
          .verifyRegistrationCode(_normalizedEmail, _code.text.trim());
      final password = _newPassword();
      if (!mounted) return;
      setState(() {
        _details = details;
        _generatedPassword = password;
        _password.text = password;
        _confirmPassword.text = password;
        _step = 2;
      });
    });
  }

  Future<void> _createAccount() async {
    if (!_passwordForm.currentState!.validate()) return;
    await _run(() async {
      final result = await AuthService.instance.createAccountFromForm(
        details: _details!,
        email: _normalizedEmail,
        code: _code.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      setState(() {
        _emailLinkSent = result.emailVerificationLinkSent;
        _step = 3;
      });
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        await showFloatingNotice(context,
            title: context.l10n.couldNotContinueTitle,
            message: _message(error),
            icon: Icons.error_outline_rounded,
            color: Colors.deepOrange);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _message(Object error) {
    if (error is AuthException) return error.message;
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'email-already-in-use' =>
          'Ese correo ya está registrado. Inicia sesión con la cuenta existente.',
        'invalid-email' =>
          'Escribe el mismo correo que pusiste en el formulario.',
        'weak-password' =>
          'La contraseña debe tener al menos 8 caracteres, letras y números.',
        'network-request-failed' =>
          'No hay conexión. Revisa internet e inténtalo de nuevo.',
        _ =>
          'No se pudo completar el registro. Revisa tus datos e inténtalo otra vez.',
      };
    }
    if (error is PlatformException) {
      return 'No se pudo abrir el formulario. Comprueba el navegador disponible.';
    }
    return 'Ocurrió un problema de conexión. Inténtalo otra vez.';
  }

  (double score, Color color, String label) _passwordStrength(
      AppLocalizations l10n, String value) {
    var pts = 0;
    if (value.length >= 8) pts++;
    if (value.length >= 12) pts++;
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) {
      pts++;
    }
    if (RegExp(r'\d').hasMatch(value)) pts++;
    if (pts <= 1) return (0.33, Colors.deepOrange, l10n.strengthWeak);
    if (pts <= 3) return (0.66, const Color(0xFFD97706), l10n.strengthMedium);
    return (1.0, const Color(0xFF059669), l10n.strengthStrong);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titles = [
      l10n.regStepForm,
      l10n.regStepVerify,
      l10n.regStepPassword,
      l10n.regStepDone,
    ];
    const stepIcons = [
      Icons.description_outlined,
      Icons.mark_email_read_outlined,
      Icons.lock_outline_rounded,
      Icons.verified_rounded,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.regTitle),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: LanguageSelectorPill(onDarkBackground: true),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color(0xFFCDEAE5),
              Color(0xFFE7EFF4),
              Color(0xFFD6E6F6),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _animation,
                  curve: Curves.easeOut,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Card(
                    elevation: 14,
                    shadowColor: const Color(0x1C0F172A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: const BorderSide(color: Color(0xFFD1DFE2)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: _step == 3
                                      ? const Color(0xFFECFDF5)
                                      : const Color(0xFFDFF4F1),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(
                                  stepIcons[_step],
                                  size: 30,
                                  color: _step == 3
                                      ? const Color(0xFF059669)
                                      : const Color(0xFF0F766E),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              titles[_step],
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 18),
                            _progress(titles),
                            const SizedBox(height: 22),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              child: _stepContent(
                                key: ValueKey(_step),
                                l10n: l10n,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _progress(List<String> titles) => Row(
        children: List.generate(
          4,
          (index) {
            final active = index <= _step;
            return Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(end: index == 3 ? 0 : 7),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      height: 6,
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF0F766E)
                            : const Color(0xFFDFE9EA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      titles[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            index == _step ? FontWeight.w800 : FontWeight.w600,
                        color: active
                            ? const Color(0xFF0F766E)
                            : Colors.blueGrey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

  Widget _stepContent({required Key key, required AppLocalizations l10n}) =>
      Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (_step) {
          0 => _formStep(l10n),
          1 => _verificationStep(l10n),
          2 => _passwordStep(l10n),
          _ => _completeStep(l10n),
        },
      );

  List<Widget> _formStep(AppLocalizations l10n) => [
        Text(
          l10n.regFormInstructions,
          textAlign: TextAlign.center,
          style: const TextStyle(height: 1.45, color: Colors.blueGrey),
        ),
        const SizedBox(height: 18),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: l10n.regFormEmailLabel,
            prefixIcon: const Icon(Icons.alternate_email_rounded),
          ),
        ),
        const SizedBox(height: 13),
        OutlinedButton.icon(
          onPressed: _busy ? null : _openForm,
          icon: const Icon(Icons.open_in_new_rounded),
          label: Text(l10n.regOpenFormBtn),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _busy
              ? null
              : () {
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                      .hasMatch(_normalizedEmail)) {
                    showFloatingNotice(
                      context,
                      title: l10n.regCheckEmailTitle,
                      message: l10n.regCheckEmailMsg,
                      icon: Icons.alternate_email_rounded,
                    );
                    return;
                  }
                  setState(() => _step = 1);
                },
          icon: const Icon(Icons.mark_email_read_outlined),
          label: Text(l10n.regAlreadySentBtn),
        ),
      ];

  List<Widget> _verificationStep(AppLocalizations l10n) => [
        Text(
          l10n.regVerifyInstructions(_normalizedEmail),
          textAlign: TextAlign.center,
          style: const TextStyle(height: 1.4, color: Colors.blueGrey),
        ),
        const SizedBox(height: 16),
        Form(
          key: _verifyForm,
          child: TextFormField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 8,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.regCodeLabel,
              counterText: '',
              prefixIcon: const Icon(Icons.password_rounded),
            ),
            validator: (value) =>
                value == null || !RegExp(r'^\d{8}$').hasMatch(value.trim())
                    ? l10n.regCode8DigitsError
                    : null,
          ),
        ),
        const SizedBox(height: 13),
        FilledButton.icon(
          onPressed: _busy ? null : _verifyCode,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.verified_outlined),
          label: Text(l10n.verifyCodeBtn),
        ),
        TextButton(
          onPressed: _busy ? null : () => setState(() => _step = 0),
          child: Text(l10n.regBackToFormBtn),
        ),
      ];

  List<Widget> _passwordStep(AppLocalizations l10n) {
    final strength = _passwordStrength(l10n, _password.text);
    return [
      Text(
        l10n.regPasswordInstructions(_details!.fullName),
        textAlign: TextAlign.center,
        style: const TextStyle(height: 1.45, color: Colors.blueGrey),
      ),
      const SizedBox(height: 16),
      Form(
        key: _passwordForm,
        child: Column(
          children: [
            TextFormField(
              controller: _password,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: l10n.passwordLabel,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (v) => _validatePassword(l10n, v),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _password.text.isEmpty ? 0.08 : strength.$1,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(strength.$2),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.regPasswordStrengthLabel(strength.$3),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: strength.$2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmPassword,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: l10n.regConfirmPasswordLabel,
                prefixIcon: const Icon(Icons.lock_reset_rounded),
              ),
              validator: (value) => value != _password.text
                  ? l10n.regPasswordsMismatch
                  : null,
            ),
          ],
        ),
      ),
      if (_generatedPassword != null)
        TextButton.icon(
          onPressed: () => setState(() {
            _password.text = _generatedPassword!;
            _confirmPassword.text = _generatedPassword!;
          }),
          icon: const Icon(Icons.refresh_rounded),
          label: Text(l10n.regUseGeneratedBtn),
        ),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: _busy ? null : _createAccount,
        icon: _busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.person_add_alt_1_rounded),
        label: Text(l10n.regCreateAccountBtn),
      ),
    ];
  }

  String? _validatePassword(AppLocalizations l10n, String? value) {
    if (value == null || value.length < 8) return l10n.regPasswordLenError;
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return l10n.regPasswordMixError;
    }
    return null;
  }

  List<Widget> _completeStep(AppLocalizations l10n) => [
        const Icon(
          Icons.check_circle_rounded,
          size: 54,
          color: Color(0xFF10B981),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.regAccountCreatedTitle(_details!.firstName),
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.regAccountCreatedDesc,
          textAlign: TextAlign.center,
          style: const TextStyle(height: 1.45, color: Colors.blueGrey),
        ),
        if (_emailLinkSent) ...[
          const SizedBox(height: 12),
          Text(
            l10n.regEmailLinkSentNote,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9A6700), height: 1.4),
          ),
        ],
        const SizedBox(height: 17),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F5F3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _normalizedEmail,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      _password.text,
                      style: const TextStyle(
                        fontSize: 19,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.regCopyPasswordTooltip,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _password.text));
                      showFloatingNotice(
                        context,
                        title: l10n.regPasswordCopiedTitle,
                        message: l10n.regPasswordCopiedMsg,
                        icon: Icons.copy_rounded,
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_normalizedEmail),
          child: Text(l10n.regBackToLoginBtn),
        ),
      ];
}
