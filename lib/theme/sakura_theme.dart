import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SakuraColors {
  static const canvas = Color(0xFFFBF7F5);
  static const plum = Color(0xFF34232D);
  static const muted = Color(0xFF6D5E69);
  static const secondary = Color(0xFF897985);
  static const rose = Color(0xFFA83D61);
  static const roseDark = Color(0xFF882C4C);
  static const primaryPink = Color(0xFFE9A7BE);
  static const roseSoft = Color(0xFFFCECF2);
  static const sage = Color(0xFF4E775B);
  static const sageSoft = Color(0xFFA5C8AE);
  static const sageSurface = Color(0xFFE7F2EA);
  static const lavender = Color(0xFFEDE4F5);
  static const lavenderDeep = Color(0xFF654784);
  static const peach = Color(0xFFC96B42);
  static const peachSoft = Color(0xFFF4C5A3);
  static const peachSurface = Color(0xFFFFF2E9);
  static const line = Color(0xFFEADCE1);

  static Color toneForeground(String tone) {
    switch (tone) {
      case 'sage':
        return sage;
      case 'lavender':
        return lavenderDeep;
      case 'peach':
        return peach;
      case 'rose':
      default:
        return rose;
    }
  }

  static Color toneBackground(String tone) {
    switch (tone) {
      case 'sage':
        return sageSurface;
      case 'lavender':
        return lavender;
      case 'peach':
        return peachSurface;
      case 'rose':
      default:
        return roseSoft;
    }
  }
}

TextStyle sakuraDisplayStyle({
  double fontSize = 24,
  FontWeight fontWeight = FontWeight.w600,
  Color color = SakuraColors.plum,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.fraunces(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing ?? -0.4,
  );
}

ThemeData buildSakuraTheme() {
  final baseText = GoogleFonts.plusJakartaSansTextTheme().apply(
    bodyColor: SakuraColors.plum,
    displayColor: SakuraColors.plum,
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: SakuraColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: SakuraColors.rose,
      primary: SakuraColors.rose,
      secondary: SakuraColors.sage,
      tertiary: SakuraColors.lavenderDeep,
      surface: SakuraColors.canvas,
      onPrimary: Colors.white,
      onSurface: SakuraColors.plum,
    ),
    textTheme: baseText.copyWith(
      headlineLarge: sakuraDisplayStyle(fontSize: 28),
      headlineMedium: sakuraDisplayStyle(fontSize: 22),
      titleLarge: sakuraDisplayStyle(fontSize: 19),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: SakuraColors.plum,
      titleTextStyle: sakuraDisplayStyle(fontSize: 20),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.78),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: SakuraColors.primaryPink.withValues(alpha: 0.45)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: SakuraColors.primaryPink.withValues(alpha: 0.4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: SakuraColors.rose, width: 1.5),
      ),
      labelStyle: const TextStyle(color: SakuraColors.muted, fontSize: 13),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SakuraColors.rose,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: SakuraColors.plum,
        backgroundColor: Colors.white.withValues(alpha: 0.65),
        side: BorderSide(color: SakuraColors.primaryPink.withValues(alpha: 0.45)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: SakuraColors.rose,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
      ),
    ),
    dividerColor: SakuraColors.line,
  );
}

enum GlassVariant { standard, sakura, lavender, highlight }

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.variant = GlassVariant.standard,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 22,
    this.onTap,
  });

  final Widget child;
  final GlassVariant variant;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  Gradient _gradientFor(GlassVariant v) {
    switch (v) {
      case GlassVariant.sakura:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.84),
            SakuraColors.roseSoft.withValues(alpha: 0.72),
            SakuraColors.lavender.withValues(alpha: 0.48),
          ],
        );
      case GlassVariant.lavender:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.82),
            SakuraColors.lavender.withValues(alpha: 0.58),
            SakuraColors.roseSoft.withValues(alpha: 0.35),
          ],
        );
      case GlassVariant.highlight:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.88),
            const Color(0xFFFAF1F4).withValues(alpha: 0.78),
          ],
        );
      case GlassVariant.standard:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.8),
            Colors.white.withValues(alpha: 0.65),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final box = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            gradient: _gradientFor(variant),
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6E4155).withValues(alpha: 0.065),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: padding,
          child: child,
        ),
      ),
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: box,
      ),
    );
  }
}

class SakuraBackdrop extends StatelessWidget {
  const SakuraBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: SakuraColors.canvas),
      child: Stack(
        children: [
          Positioned(
            top: -110,
            left: -80,
            child: _AmbientOrb(
              size: 320,
              color: SakuraColors.primaryPink.withValues(alpha: 0.25),
            ),
          ),
          Positioned(
            top: -40,
            right: -90,
            child: _AmbientOrb(
              size: 300,
              color: SakuraColors.lavender.withValues(alpha: 0.65),
            ),
          ),
          Positioned(
            bottom: -90,
            right: -60,
            child: _AmbientOrb(
              size: 280,
              color: SakuraColors.primaryPink.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -70,
            child: _AmbientOrb(
              size: 260,
              color: SakuraColors.sageSoft.withValues(alpha: 0.18),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class ToneIconBox extends StatelessWidget {
  const ToneIconBox({
    super.key,
    required this.icon,
    this.tone = 'rose',
    this.size = 36,
    this.iconSize = 18,
  });

  final IconData icon;
  final String tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SakuraColors.toneBackground(tone),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
        ),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: SakuraColors.toneForeground(tone),
      ),
    );
  }
}

class PhasePill extends StatelessWidget {
  const PhasePill({
    super.key,
    required this.text,
    this.tone = 'rose',
    this.icon,
  });

  final String text;
  final String tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = SakuraColors.toneForeground(tone);
    final bg = SakuraColors.toneBackground(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BlossomProgressBar extends StatelessWidget {
  const BlossomProgressBar({
    super.key,
    required this.value,
    this.tone = 'rose',
    this.height = 7,
  });

  /// 0..100
  final double value;
  final String tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fraction = (value.clamp(0, 100)) / 100;
    final colors = switch (tone) {
      'sage' => const [Color(0xFF91AD91), Color(0xFF4E775B)],
      'peach' => const [Color(0xFFF4C5A3), Color(0xFFC96B42)],
      'lavender' => const [Color(0xFFC7B2DE), Color(0xFF7B5EA3)],
      _ => const [Color(0xFFE9A7BE), Color(0xFFA83D61)],
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: height,
        width: double.infinity,
        color: SakuraColors.rose.withValues(alpha: 0.1),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          builder: (context, anim, _) => FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: anim,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(colors: colors),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 44,
    this.strokeWidth = 4.5,
    this.center,
  });

  /// 0..100
  final double value;
  final double size;
  final double strokeWidth;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0, 100) / 100),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, anim, _) => CustomPaint(
              size: Size(size, size),
              painter: _RingPainter(
                fraction: anim,
                strokeWidth: strokeWidth,
              ),
            ),
          ),
          ?center,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.fraction, required this.strokeWidth});
  final double fraction;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final track = Paint()
      ..color = SakuraColors.rose.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    if (fraction <= 0) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final active = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [SakuraColors.primaryPink, SakuraColors.rose],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      active,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.strokeWidth != strokeWidth;
}

class SakuraBlossomGlyph extends StatelessWidget {
  const SakuraBlossomGlyph({
    super.key,
    this.size = 20,
    this.fill = const Color(0xFFECADBE),
    this.stroke = const Color(0xFFD78BA4),
    this.centerColor = const Color(0xFFDCAA68),
  });

  final double size;
  final Color fill;
  final Color stroke;
  final Color centerColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _BlossomPainter(
        fill: fill,
        stroke: stroke,
        centerColor: centerColor,
      ),
    );
  }
}

class _BlossomPainter extends CustomPainter {
  _BlossomPainter({
    required this.fill,
    required this.stroke,
    required this.centerColor,
  });

  final Color fill;
  final Color stroke;
  final Color centerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(s);

    final fillPaint = Paint()..color = fill;
    final strokePaint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final petal = Path()
      ..moveTo(0, -0.8)
      ..cubicTo(-3.2, -3.2, -5.5, -7.5, -3.4, -10)
      ..cubicTo(-2.2, -11.2, -0.8, -10.4, 0, -9)
      ..cubicTo(0.8, -10.4, 2.2, -11.2, 3.4, -10)
      ..cubicTo(5.5, -7.5, 3.2, -3.2, 0, -0.8)
      ..close();

    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate((i * 72) * math.pi / 180);
      canvas.drawPath(petal, fillPaint);
      canvas.drawPath(petal, strokePaint);
      canvas.restore();
    }

    canvas.drawCircle(Offset.zero, 2.1, Paint()..color = centerColor);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BlossomPainter old) =>
      old.fill != fill || old.stroke != stroke || old.centerColor != centerColor;
}

class SakuraHeatGlyph extends StatelessWidget {
  const SakuraHeatGlyph({
    super.key,
    required this.minutes,
    required this.isToday,
    this.size = 20,
  });

  final int minutes;
  final bool isToday;
  final double size;

  @override
  Widget build(BuildContext context) {
    final level = minutes >= 60
        ? 3
        : minutes >= 30
            ? 2
            : minutes > 0
                ? 1
                : 0;
    final fill = level == 3
        ? SakuraColors.rose
        : level == 2
            ? SakuraColors.primaryPink
            : level == 1
                ? const Color(0xFFF6D6E3)
                : Colors.white.withValues(alpha: 0.45);
    final stroke = level >= 2
        ? const Color(0xFF8E2F50)
        : level == 1
            ? const Color(0xFFD996B0)
            : SakuraColors.secondary.withValues(alpha: 0.42);
    final centerColor = level >= 2
        ? const Color(0xFFFFF5F8)
        : isToday
            ? SakuraColors.rose
            : const Color(0xFFDFC4D2);

    return SakuraBlossomGlyph(
      size: size,
      fill: fill,
      stroke: stroke,
      centerColor: centerColor,
    );
  }
}

class LearnerAvatar extends StatelessWidget {
  const LearnerAvatar({
    super.key,
    required this.name,
    this.url,
    this.radius = 18,
  });

  final String name;
  final String? url;
  final double radius;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'L';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [SakuraColors.roseSoft, SakuraColors.lavender],
        ),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: SakuraColors.rose.withValues(alpha: 0.14),
            blurRadius: 8,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: (url != null && url!.startsWith('https://'))
          ? Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _Initials(text: _initials, radius: radius),
            )
          : _Initials(text: _initials, radius: radius),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.text, required this.radius});
  final String text;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: TextStyle(
          color: SakuraColors.rose,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.72,
        ),
      ),
    );
  }
}
