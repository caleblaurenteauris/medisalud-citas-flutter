import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'appointments/appointments_home.dart';
import 'appointments/route_transitions.dart';
import 'auth_service.dart';
import 'firebase_options.dart';
import 'floating_notice.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_controller.dart';
import 'registration_flow.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    LocaleController.instance.loadSavedLocale(),
  ]);
  runApp(const AuthBaseApp());
}

class AuthBaseApp extends StatelessWidget {
  const AuthBaseApp({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: LocaleController.instance,
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
          debugShowCheckedModeBanner: false,
          locale: LocaleController.instance.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0D6E66),
              primary: const Color(0xFF0D6E66),
              secondary: const Color(0xFF0284C7),
              brightness: Brightness.light,
              surface: Colors.white,
            ),
            scaffoldBackgroundColor: const Color(0xFFEAF0F3),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0D6E66),
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 2,
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFFF3F7F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFD1DFE2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: Color(0xFF0D6E66), width: 1.6),
              ),
            ),
          ),
          home: const AuthShell(),
        ),
      );
}

enum LoginMethod { email, google, sms, whatsapp }

class AuthShell extends StatefulWidget {
  const AuthShell({super.key});
  @override
  State<AuthShell> createState() => _AuthShellState();
}

class _AuthShellState extends State<AuthShell> {
  final service = AuthService.instance;
  User? user;
  bool loading = true;
  bool authorized = false;
  String? notice;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final current = service.auth.currentUser;
    if (current != null) {
      await _authorize(current, keepPendingSession: current.isAnonymous);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _authorize(
    User current, {
    bool keepPendingSession = false,
  }) async {
    try {
      await service.checkAccess(current);
      if (!mounted) return;
      setState(() {
        user = current;
        authorized = true;
        notice = null;
      });
    } catch (error) {
      if (!keepPendingSession && !current.isAnonymous) {
        await service.auth.signOut();
      }
      if (!mounted) return;
      setState(() {
        user = current.isAnonymous ? current : null;
        authorized = false;
        notice = _message(error);
      });
    }
  }

  String _message(Object error) {
    if (error is AuthException) return error.message;
    if (error is PlatformException) {
      return switch (error.code) {
        'sign_in_failed' ||
        'google_sign_in' =>
          'Google no pudo iniciar sesión. Revisa la configuración OAuth y la huella SHA-1.',
        'network_error' =>
          'Sin conexión. Revisa internet e inténtalo de nuevo.',
        _ =>
          'El servicio de autenticación no respondió correctamente. Inténtalo otra vez.',
      };
    }
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Correo o contraseña incorrectos.',
        'email-already-in-use' =>
          'Ese correo ya tiene una cuenta. Inicia sesión.',
        'weak-password' => 'Usa una contraseña de al menos 6 caracteres.',
        'invalid-email' => 'Escribe un correo válido.',
        'network-request-failed' =>
          'Sin conexión. Revisa internet e inténtalo de nuevo.',
        'account-exists-with-different-credential' =>
          'Ese correo ya está vinculado a otro método de acceso.',
        'popup-closed-by-user' =>
          'Se cerró la ventana de Google antes de terminar.',
        'operation-not-allowed' =>
          'Este método aún no está habilitado en Firebase Authentication.',
        _ => 'No se pudo completar el inicio de sesión. (${error.code})',
      };
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _logout() async {
    final l10n = context.l10n;
    final confirm = await showFloatingNotice(
      context,
      title: l10n.logoutConfirmTitle,
      message: l10n.logoutConfirmMessage,
      icon: Icons.logout_rounded,
      color: const Color(0xFF0F766E),
      confirm: true,
      actionLabel: l10n.logoutBtn,
      secondaryLabel: l10n.stayBtn,
    );
    if (confirm != true || !mounted) return;

    try {
      await service.signOut().timeout(const Duration(seconds: 4));
    } catch (_) {
      try {
        await service.auth.signOut().timeout(const Duration(seconds: 3));
      } catch (_) {}
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true)
            .popUntil((route) => route.isFirst);
        setState(() {
          user = null;
          authorized = false;
          notice = null;
        });
        try {
          await showFloatingNotice(
            context,
            title: l10n.goodbyeTitle,
            message: l10n.goodbyeMessage,
            icon: Icons.waving_hand_rounded,
            color: const Color(0xFF0F766E),
            autoDismiss: true,
          );
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final screen = authorized && user != null
        ? Dashboard(
            key: const ValueKey('dashboard'),
            user: user!,
            onLogout: _logout,
          )
        : LoginScreen(
            key: const ValueKey('login'),
            notice: notice,
            keepWhatsAppSession: user?.isAnonymous == true,
            onSignedIn: _authorize,
            onLogout: user?.isAnonymous == true ? _logout : null,
          );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
          child: child,
        ),
      ),
      child: screen,
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.notice,
    required this.onSignedIn,
    this.onLogout,
    this.keepWhatsAppSession = false,
  });
  final String? notice;
  final bool keepWhatsAppSession;
  final Future<void> Function(User user, {bool keepPendingSession}) onSignedIn;
  final Future<void> Function()? onLogout;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  )..forward();
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat(reverse: true);
  LoginMethod _method = LoginMethod.email;
  bool _codeSent = false;
  bool _busy = false;
  bool _showPassword = false;

  @override
  void initState() {
    super.initState();
    final initialNotice = widget.notice;
    if (initialNotice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showAccessNotice(initialNotice);
      });
    }
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final updatedNotice = widget.notice;
    if (updatedNotice != null && updatedNotice != oldWidget.notice) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showAccessNotice(updatedNotice);
      });
    }
  }

  Future<void> _showAccessNotice(String message) {
    final l10n = context.l10n;
    return showFloatingNotice(
      context,
      title: message.toLowerCase().contains('pendiente')
          ? l10n.requestReviewTitle
          : l10n.accessNoticeTitle,
      message: message,
      icon: Icons.info_outline_rounded,
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    _ambient.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        await showFloatingNotice(
          context,
          title: context.l10n.couldNotContinueTitle,
          message: _friendly(error),
          icon: Icons.error_outline_rounded,
          color: Colors.deepOrange,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendly(Object error) {
    if (error is AuthException) return error.message;
    if (error is PlatformException) {
      return switch (error.code) {
        'sign_in_failed' ||
        'google_sign_in' =>
          'Google no pudo iniciar sesión. Revisa la configuración OAuth y la huella SHA-1.',
        'network_error' => 'No hay conexión. Comprueba tu internet.',
        _ =>
          'El servicio de autenticación no respondió correctamente. Inténtalo otra vez.',
      };
    }
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Correo o contraseña incorrectos.',
        'email-already-in-use' => 'Ese correo ya tiene una cuenta.',
        'weak-password' => 'La contraseña debe tener al menos 6 caracteres.',
        'invalid-email' => 'El correo no tiene un formato válido.',
        'network-request-failed' => 'No hay conexión. Comprueba tu internet.',
        'operation-not-allowed' =>
          'Habilita este método en Firebase Console → Authentication.',
        _ => 'No se pudo completar la autenticación. (${error.code})',
      };
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _openRegistration() async {
    final email = await Navigator.of(context).push<String>(
      buildSmoothRoute(const RegistrationFlow()),
    );
    if (email != null && mounted) {
      final l10n = context.l10n;
      _email.text = email;
      setState(() => _method = LoginMethod.email);
      await showFloatingNotice(
        context,
        title: l10n.requestSubmittedTitle,
        message: l10n.requestSubmittedMessage,
        icon: Icons.hourglass_top_rounded,
      );
    }
  }

  Future<void> _emailAction() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await _run(() async {
      final credential = await AuthService.instance.signInEmail(
        _email.text,
        _password.text,
      );
      await widget.onSignedIn(credential.user!);
    });
  }

  Future<void> _googleAction() => _run(() async {
        final credential = await AuthService.instance.signInGoogle();
        await widget.onSignedIn(credential.user!);
      });

  Future<void> _sendCode() => _run(() async {
        _validatePhone();
        if (_method == LoginMethod.sms) {
          await AuthService.instance.sendSms(_phone.text);
        } else {
          await AuthService.instance.beginWhatsApp(_name.text, _phone.text);
        }
        if (mounted) {
          final l10n = context.l10n;
          setState(() => _codeSent = true);
          await showFloatingNotice(
            context,
            title: l10n.codeSentTitle,
            message: l10n.codeSentMessage,
            icon: Icons.mark_email_read_outlined,
          );
        }
      });

  void _validatePhone() {
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(_phone.text.trim())) {
      throw AuthException(context.l10n.phoneIntlError);
    }
  }

  Future<void> _verifyCode() => _run(() async {
        _validatePhone();
        if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
          throw AuthException(context.l10n.code6DigitsError);
        }
        if (_method == LoginMethod.sms) {
          final credential = await AuthService.instance.verifySms(
            _phone.text,
            _code.text,
          );
          await widget.onSignedIn(credential.user!);
        } else {
          final credential = await AuthService.instance.verifyWhatsApp(
            _phone.text,
            _code.text,
          );
          await widget.onSignedIn(credential.user!);
        }
      });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 880;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    Color(0xFFC4E7E2),
                    Color(0xFFE7EFF4),
                    Color(0xFFCFE2F5),
                  ],
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _ambient,
            builder: (context, _) {
              final t = Curves.easeInOutSine.transform(_ambient.value);
              return Stack(
                children: [
                  PositionedDirectional(
                    top: -70 + (t * 18),
                    start: -60 + (t * 14),
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0D6E66).withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: -90 + ((1 - t) * 18),
                    end: -50 + (t * 12),
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0284C7).withValues(alpha: 0.11),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 140 + ((1 - t) * 14),
                    end: 40,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 58, 20, 20),
                    child: FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _intro,
                        curve: Curves.easeOut,
                      ),
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.035),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _intro,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wide ? 1020 : 460,
                          ),
                          child: wide ? _wideLayout() : _card(),
                        ),
                      ),
                    ),
                  ),
                ),
                const PositionedDirectional(
                  top: 10,
                  end: 16,
                  child: LanguageSelectorPill(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _wideLayout() => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 42),
              child: _brandPanel(),
            ),
          ),
          SizedBox(width: 465, child: _card()),
        ],
      );

  Widget _brandPanel() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF094D47), Color(0xFF0D6E66)],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x280D6E66),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_hospital_rounded,
                size: 17,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.brandBadge,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.loginHeadline,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.06,
                color: const Color(0xFF0F172A),
              ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.loginDescription,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF334155),
                height: 1.48,
              ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _organicSpecialtyPill(
              Icons.favorite_outline_rounded,
              l10n.specialtySelectLabel('cardiologia'),
              const Color(0xFFE11D48),
            ),
            _organicSpecialtyPill(
              Icons.child_care_rounded,
              l10n.specialtySelectLabel('pediatria'),
              const Color(0xFF0284C7),
            ),
            _organicSpecialtyPill(
              Icons.spa_outlined,
              l10n.specialtySelectLabel('dermatologia'),
              const Color(0xFFD97706),
            ),
            _organicSpecialtyPill(
              Icons.videocam_outlined,
              l10n.modalitySelectLabel('teleconsulta'),
              const Color(0xFF0D6E66),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 22),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFD1DFE2)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x160F172A),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _feature(
                  Icons.medical_services_outlined,
                  const Color(0xFF0D6E66),
                  l10n.loginFeatureSpecialties,
                ),
                _feature(
                  Icons.event_available_outlined,
                  const Color(0xFF0284C7),
                  l10n.loginFeatureWeather,
                ),
                _feature(
                  Icons.cloud_done_outlined,
                  const Color(0xFF059669),
                  l10n.loginFeatureSync,
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        AnimatedBuilder(
          animation: _ambient,
          builder: (context, child) {
            final floatOffset =
                (Curves.easeInOutSine.transform(_ambient.value) - 0.5) * 6;
            return Transform.translate(
              offset: Offset(0, floatOffset),
              child: child,
            );
          },
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 22),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFD1DFE2)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x180F172A),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ClipPath(
                    clipper: const OrganicWaveClipper(waveDepth: 12),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF094D47), Color(0xFF0D6E66)],
                        ),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(23)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.loginPreviewPass,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          Text(
                            l10n.statusSelectLabel('confirmada'),
                            style: const TextStyle(
                              color: Color(0xFF6EE7B7),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE4E6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.favorite_outline_rounded,
                            color: Color(0xFFE11D48),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.loginPreviewBranch,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.loginPreviewSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blueGrey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _organicSpecialtyPill(IconData icon, String label, Color color) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.28)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0E0F172A),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      );

  Widget _feature(
    IconData icon,
    Color color,
    String label, {
    bool isLast = false,
  }) =>
      Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _card() {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220F172A),
            blurRadius: 32,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipPath(
            clipper: const OrganicWaveClipper(waveDepth: 22),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 34),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    Color(0xFF084843),
                    Color(0xFF0D6E66),
                    Color(0xFF14B8A6),
                  ],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PositionedDirectional(
                    end: -14,
                    top: -12,
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: -18,
                    bottom: -8,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      ScaleTransition(
                        scale: Tween<double>(begin: 0.97, end: 1.04).animate(
                          CurvedAnimation(
                            parent: _ambient,
                            curve: Curves.easeInOutSine,
                          ),
                        ),
                        child: _logo(size: 56),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          l10n.brandTagline,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: Color(0xFFCCFBF1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.portalTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.portalSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
            child: Form(
              key: _formKey,
              child: AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _methodSelector(l10n),
                    const SizedBox(height: 18),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      child: _fields(
                        key: ValueKey('$_method-$_codeSent'),
                        l10n: l10n,
                      ),
                    ),
                    if (_method == LoginMethod.email) ...[
                      const SizedBox(height: 16),
                      _primaryButton(l10n.signInBtn, _emailAction),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _openRegistration,
                        child: Text(l10n.noAccountRegisterBtn),
                      ),
                      _googleButton(l10n),
                    ],
                    if (_method == LoginMethod.sms ||
                        _method == LoginMethod.whatsapp) ...[
                      const SizedBox(height: 16),
                      _primaryButton(
                        _codeSent
                            ? l10n.verifyCodeBtn
                            : _method == LoginMethod.sms
                                ? l10n.sendSmsBtn
                                : l10n.sendWhatsappBtn,
                        _codeSent ? _verifyCode : _sendCode,
                      ),
                      if (_codeSent)
                        TextButton(
                          onPressed: _busy ? null : _sendCode,
                          child: Text(l10n.resendCodeBtn),
                        ),
                    ],
                    if (widget.keepWhatsAppSession && widget.onLogout != null)
                      Column(
                        children: [
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _run(() async {
                                      final current =
                                          AuthService.instance.auth.currentUser;
                                      if (current != null) {
                                        await widget.onSignedIn(
                                          current,
                                          keepPendingSession: true,
                                        );
                                      }
                                    }),
                            child: Text(l10n.checkApprovalBtn),
                          ),
                          TextButton(
                            onPressed: widget.onLogout,
                            child: Text(l10n.switchMethodBtn),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _methodSelector(AppLocalizations l10n) {
    final methods = [
      (LoginMethod.email, l10n.methodEmail, Icons.mail_outline_rounded),
      (LoginMethod.sms, l10n.methodSms, Icons.sms_outlined),
      (
        LoginMethod.whatsapp,
        l10n.methodWhatsapp,
        Icons.chat_bubble_outline_rounded,
      ),
    ];
    final selectedIdx =
        methods.indexWhere((m) => m.$1 == _method).clamp(0, methods.length - 1);

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE5EEF1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD1DFE2)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / methods.length;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                start: slotWidth * selectedIdx,
                top: 0,
                bottom: 0,
                width: slotWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A0D6E66),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: methods.map((item) {
                  final active = item.$1 == _method;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: _busy
                          ? null
                          : () => setState(() {
                                _method = item.$1;
                                _codeSent = false;
                              }),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  item.$3,
                                  size: 16,
                                  color: active
                                      ? const Color(0xFF0D6E66)
                                      : Colors.blueGrey.shade600,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  item.$2,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? const Color(0xFF0D6E66)
                                        : Colors.blueGrey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _fields({required Key key, required AppLocalizations l10n}) => Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_method == LoginMethod.email) ...[
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                labelText: l10n.emailLabel,
                prefixIcon: const Icon(Icons.alternate_email_rounded),
              ),
              validator: (v) => v == null ||
                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())
                  ? l10n.invalidEmailError
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: !_showPassword,
              autofillHints: const [AutofillHints.password],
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
              validator: (v) => v == null || v.length < 6
                  ? l10n.shortPasswordError
                  : null,
            ),
          ] else ...[
            if (_method == LoginMethod.whatsapp && !_codeSent) ...[
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.nameLabel,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phoneIntlLabel,
                hintText: '+51987654321',
                prefixIcon: const Icon(Icons.phone_iphone_rounded),
              ),
            ),
            if (_codeSent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: l10n.otpCode6Label,
                  counterText: '',
                  prefixIcon: const Icon(Icons.password_rounded),
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              _method == LoginMethod.sms ? l10n.smsHint : l10n.whatsappHint,
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
            ),
          ],
        ],
      );

  Widget _googleButton(AppLocalizations l10n) => OutlinedButton.icon(
        onPressed: _busy ? null : _googleAction,
        icon: const Icon(
          Icons.g_mobiledata_rounded,
          size: 26,
          color: Color(0xFF4285F4),
        ),
        label: Text(l10n.continueGoogleBtn),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      );

  Widget _primaryButton(String text, Future<void> Function() action) =>
      FilledButton(
        onPressed: _busy ? null : action,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: _busy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  Widget _logo({required double size}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(size * .32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        ),
        child: Icon(
          Icons.local_hospital_rounded,
          color: Colors.white,
          size: size * .54,
        ),
      );
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key, required this.user, required this.onLogout});
  final User user;
  final Future<void> Function() onLogout;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l10n = context.l10n;
      final displayName = widget.user.displayName?.trim();
      showFloatingNotice(
        context,
        title: l10n.welcomeSystemTitle,
        message: displayName?.isNotEmpty == true
            ? l10n.welcomeUserMessage(displayName!)
            : l10n.welcomeGuestMessage,
        icon: Icons.waving_hand_rounded,
        color: const Color(0xFF0F766E),
        autoDismiss: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final admin = user.email?.toLowerCase() == principalAdminEmail;
    return AppointmentsHome(
      user: user,
      isAdmin: admin,
      onLogout: widget.onLogout,
      adminRequestsWidget: admin ? const _AdminRequests() : null,
    );
  }
}

class _AdminRequests extends StatelessWidget {
  const _AdminRequests();
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('access_requests')
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(l10n.requestsLoadError);
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.docs.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(l10n.noPendingRequests),
            ),
          );
        }
        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data();
            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person_outline_rounded),
                ),
                title: Text(data['name']?.toString() ?? 'Usuario'),
                subtitle: Text(
                  '${data['email'] ?? data['phone'] ?? 'Sin contacto'} · ${data['provider'] ?? 'acceso'}',
                ),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      tooltip: l10n.denyTooltip,
                      color: Colors.redAccent,
                      onPressed: () => _review(context, doc.id, 'denied'),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    IconButton(
                      tooltip: l10n.allowTooltip,
                      color: Colors.green,
                      onPressed: () => _review(context, doc.id, 'approved'),
                      icon: const Icon(Icons.check_rounded),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _review(BuildContext context, String uid, String status) async {
    final l10n = context.l10n;
    try {
      await FirebaseFirestore.instance
          .collection('access_requests')
          .doc(uid)
          .update({
        'status': status,
        'reviewedBy': principalAdminEmail,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
      if (context.mounted) {
        await showFloatingNotice(
          context,
          title: status == 'approved'
              ? l10n.accessApprovedTitle
              : l10n.accessDeniedTitle,
          message: status == 'approved'
              ? l10n.accessApprovedMsg
              : l10n.accessDeniedMsg,
          icon: status == 'approved'
              ? Icons.check_circle_outline_rounded
              : Icons.block_rounded,
          color: status == 'approved'
              ? const Color(0xFF10B981)
              : Colors.deepOrange,
        );
      }
    } catch (_) {
      if (context.mounted) {
        await showFloatingNotice(
          context,
          title: l10n.decisionNotSavedTitle,
          message: l10n.decisionNotSavedMsg,
          icon: Icons.error_outline_rounded,
          color: Colors.deepOrange,
        );
      }
    }
  }
}
