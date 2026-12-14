import 'package:flutter/material.dart';

import 'models.dart';

/// Transición suave de ruta (deslizamiento vertical sutil + escala + desvanecimiento).
Route<T> buildSmoothRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.045),
              end: Offset.zero,
            ).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );

/// Recorte orgánico curvo para romper líneas rectas rígidas en cabeceras.
class OrganicWaveClipper extends CustomClipper<Path> {
  const OrganicWaveClipper({this.waveDepth = 26});

  final double waveDepth;

  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - waveDepth);
    path.cubicTo(
      size.width * 0.28,
      size.height + waveDepth * 0.35,
      size.width * 0.68,
      size.height - waveDepth * 1.35,
      size.width,
      size.height - waveDepth * 0.45,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant OrganicWaveClipper oldClipper) =>
      oldClipper.waveDepth != waveDepth;
}

/// Animación ligera de entrada escalonada con escala y desplazamiento suave.
class AnimatedEntryCard extends StatelessWidget {
  const AnimatedEntryCard({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delayMs = (index.clamp(0, 8)) * 55;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, widgetChild) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 18),
          child: Transform.scale(
            scale: 0.965 + (0.035 * value),
            child: widgetChild,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Contador numérico animado para tarjetas KPI y métricas.
class AnimatedCountText extends StatelessWidget {
  const AnimatedCountText({
    super.key,
    required this.value,
    this.style,
  });

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: value),
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
        builder: (context, current, _) => Text(
          '$current',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      );
}

/// Indicador pulsante sutil para APIs en vivo y estados activos.
class PulsingDot extends StatefulWidget {
  const PulsingDot({
    super.key,
    this.color = const Color(0xFF10B981),
    this.size = 9,
  });

  final Color color;
  final double size;

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.45 * t),
                  blurRadius: 6 + (6 * t),
                  spreadRadius: 1 + (2.5 * t),
                ),
              ],
            ),
          );
        },
      );
}

/// Esqueleto animado tipo shimmer para cargas iniciales elegantes.
class ShimmerSkeletonList extends StatefulWidget {
  const ShimmerSkeletonList({super.key});

  @override
  State<ShimmerSkeletonList> createState() => _ShimmerSkeletonListState();
}

class _ShimmerSkeletonListState extends State<ShimmerSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final shift = _controller.value * 2 - 1;
          final gradient = LinearGradient(
            begin: Alignment(-1 + shift, -0.3),
            end: Alignment(1 + shift, 0.3),
            colors: const [
              Color(0xFFE2EAEE),
              Color(0xFFF6FAFC),
              Color(0xFFE2EAEE),
            ],
          );
          Widget box(double height, {double radius = 22}) => Container(
                height: height,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(radius),
                ),
              );
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              box(170, radius: 28),
              const SizedBox(height: 16),
              box(150, radius: 26),
              const SizedBox(height: 16),
              box(135, radius: 26),
              const SizedBox(height: 16),
              box(160, radius: 26),
            ],
          );
        },
      );
}

/// Divisor perforado estilo pase digital médico.
class TicketPerforationDivider extends StatelessWidget {
  const TicketPerforationDivider({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 24,
        child: Row(
          children: [
            Container(
              width: 12,
              height: 24,
              decoration: const BoxDecoration(
                color: ClinicPalette.canvas,
                borderRadius: BorderRadiusDirectional.horizontal(
                  end: Radius.circular(12),
                ),
              ),
            ),
            Expanded(
              child: CustomPaint(
                painter: _DashedLinePainter(),
                size: const Size(double.infinity, 2),
              ),
            ),
            Container(
              width: 12,
              height: 24,
              decoration: const BoxDecoration(
                color: ClinicPalette.canvas,
                borderRadius: BorderRadiusDirectional.horizontal(
                  start: Radius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ClinicPalette.border
      ..strokeWidth = 1.4;
    const dashWidth = 6.0;
    const dashSpace = 5.0;
    var x = 8.0;
    while (x < size.width - 8) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + dashWidth).clamp(0, size.width - 8), size.height / 2),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Contenedor interactivo con micro-animación elástica al presionar.
class BouncyTapCard extends StatefulWidget {
  const BouncyTapCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  @override
  State<BouncyTapCard> createState() => _BouncyTapCardState();
}

class _BouncyTapCardState extends State<BouncyTapCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius,
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (mounted) setState(() => _pressed = v);
            },
            child: widget.child,
          ),
        ),
      );
}

/// Avatar seguro para médicos con respaldo por iniciales si no hay red.
class DoctorAvatar extends StatelessWidget {
  const DoctorAvatar({
    super.key,
    required this.name,
    required this.avatarUrl,
    this.radius = 26,
    this.heroTag,
  });

  final String name;
  final String avatarUrl;
  final double radius;
  final String? heroTag;

  String get _initials {
    final cleaned = name
        .replaceAll('Dr.', '')
        .replaceAll('Dra.', '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (cleaned.isEmpty) return 'MD';
    if (cleaned.length == 1) return cleaned.first.substring(0, 1).toUpperCase();
    return '${cleaned.first[0]}${cleaned.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: ClinicPalette.primarySoft,
      child: avatarUrl.isNotEmpty
          ? ClipOval(
              child: Image.network(
                avatarUrl,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _InitialsText(
                  initials: _initials,
                  fontSize: radius * 0.62,
                ),
              ),
            )
          : _InitialsText(initials: _initials, fontSize: radius * 0.62),
    );
    if (heroTag == null) return avatar;
    return Hero(tag: heroTag!, child: avatar);
  }
}

class _InitialsText extends StatelessWidget {
  const _InitialsText({required this.initials, required this.fontSize});
  final String initials;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Text(
        initials,
        style: TextStyle(
          color: ClinicPalette.primary,
          fontWeight: FontWeight.w800,
          fontSize: fontSize,
        ),
      );
}

/// Tarjeta flotante con cabecera orgánica diferenciada y soporte RTL/LTR.
class FloatingSectionCard extends StatelessWidget {
  const FloatingSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.subtitle,
    this.accent = ClinicPalette.primary,
    this.trailing,
    this.padding = const EdgeInsets.all(18),
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accent;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: ClinicPalette.border),
          boxShadow: const [
            BoxShadow(
              color: ClinicPalette.cardShadow,
              blurRadius: 22,
              offset: Offset(0, 9),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    accent.withValues(alpha: 0.08),
                    ClinicPalette.surfaceSoft,
                  ],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(25)),
                border: const Border(
                  bottom: BorderSide(color: ClinicPalette.border),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: accent, size: 20),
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
                            fontSize: 15.5,
                            color: ClinicPalette.ink,
                            height: 1.2,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blueGrey.shade600,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      );
}
