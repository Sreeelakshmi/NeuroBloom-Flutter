import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../theme/sakura_theme.dart';

enum GardenAtmosphere {
  morning('Morning Blossom'),
  sunset('Golden Sunset'),
  night('Yozakura Night');

  const GardenAtmosphere(this.label);
  final String label;
}

enum GardenBreeze {
  calm('Calm', 1.0, 12),
  breezy('Breezy', 2.0, 22),
  storm('Petal Storm', 3.4, 38);

  const GardenBreeze(this.label, this.speed, this.petalCount);
  final String label;
  final double speed;
  final int petalCount;
}

class GardenCourseNode {
  const GardenCourseNode({
    required this.id,
    required this.title,
    required this.phase,
    required this.progress,
  });

  final String id;
  final String title;
  final int phase;
  final int progress;
}

class _FallingPetal {
  _FallingPetal({
    required this.x,
    required this.y,
    required this.size,
    required this.phase,
    required this.drift,
  });

  final double x;
  final double y;
  final double size;
  final double phase;
  final double drift;
}

class SakuraGardenCanvas extends StatefulWidget {
  const SakuraGardenCanvas({
    super.key,
    required this.progress,
    required this.lit,
    this.atmosphere = GardenAtmosphere.morning,
    this.breeze = GardenBreeze.calm,
    this.tiltX = 0,
    this.tiltY = 0,
  });

  final double progress;
  final bool lit;
  final GardenAtmosphere atmosphere;
  final GardenBreeze breeze;
  final double tiltX;
  final double tiltY;

  @override
  State<SakuraGardenCanvas> createState() => _SakuraGardenCanvasState();
}

class _SakuraGardenCanvasState extends State<SakuraGardenCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_FallingPetal> _petals;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _initPetals();
  }

  @override
  void didUpdateWidget(covariant SakuraGardenCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.breeze != widget.breeze) {
      _initPetals();
    }
  }

  void _initPetals() {
    final rng = math.Random(42);
    _petals = List.generate(
      widget.breeze.petalCount,
      (_) => _FallingPetal(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: 3.5 + rng.nextDouble() * 4.5,
        phase: rng.nextDouble() * math.pi * 2,
        drift: 0.5 + rng.nextDouble() * 0.9,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _SakuraGardenPainter(
            progress: widget.progress.clamp(0, 100),
            lit: widget.lit,
            atmosphere: widget.atmosphere,
            breeze: widget.breeze,
            time: _controller.value * math.pi * 2,
            petals: _petals,
            tiltX: widget.tiltX,
            tiltY: widget.tiltY,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _SakuraGardenPainter extends CustomPainter {
  _SakuraGardenPainter({
    required this.progress,
    required this.lit,
    required this.atmosphere,
    required this.breeze,
    required this.time,
    required this.petals,
    required this.tiltX,
    required this.tiltY,
  });

  final double progress;
  final bool lit;
  final GardenAtmosphere atmosphere;
  final GardenBreeze breeze;
  final double time;
  final List<_FallingPetal> petals;
  final double tiltX;
  final double tiltY;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Atmosphere sky tint
    final skyColors = switch (atmosphere) {
      GardenAtmosphere.morning => [
          const Color(0xFFFFF5F8),
          const Color(0xFFFCE9F0),
          const Color(0xFFF5EAF7),
        ],
      GardenAtmosphere.sunset => [
          const Color(0xFFFFE7D9),
          const Color(0xFFFAD0DF),
          const Color(0xFFE7D3F0),
        ],
      GardenAtmosphere.night => [
          const Color(0xFF23172B),
          const Color(0xFF392341),
          const Color(0xFF4F3153),
        ],
    };

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    if (atmosphere == GardenAtmosphere.night) {
      final starPaint = Paint()..color = const Color(0xFFFFF1D6).withValues(alpha: 0.7);
      final starRng = math.Random(7);
      for (var i = 0; i < 24; i++) {
        final sx = starRng.nextDouble() * w;
        final sy = starRng.nextDouble() * h * 0.55;
        final twinkle = 0.6 + 0.4 * math.sin(time + i);
        canvas.drawCircle(
          Offset(sx, sy),
          1.2 * twinkle,
          starPaint,
        );
      }
      // Moon
      canvas.drawCircle(
        Offset(w * 0.18, h * 0.22),
        18,
        Paint()..color = const Color(0xFFFFF2D6).withValues(alpha: 0.88),
      );
    }

    // Scale coordinate space based on SVG viewBox (60, 0, 315, 218)
    final scale = math.min(w / 315, h / 218);
    final offsetX = (w - 315 * scale) / 2 + tiltX * 14;
    final offsetY = (h - 218 * scale) / 2 + tiltY * 8;

    canvas.save();
    canvas.translate(offsetX - 60 * scale, offsetY);
    canvas.scale(scale);

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(218, 199), width: 248, height: 24),
      Paint()
        ..color = (atmosphere == GardenAtmosphere.night
                ? Colors.black
                : const Color(0xFFBC8C9C))
            .withValues(alpha: 0.16),
    );

    // Stone terrace rim
    final rimPath = Path()
      ..moveTo(89, 179)
      ..quadraticBezierTo(98, 158, 213, 153)
      ..quadraticBezierTo(329, 151, 347, 177)
      ..lineTo(343, 185)
      ..quadraticBezierTo(328, 201, 219, 203)
      ..quadraticBezierTo(109, 203, 93, 187)
      ..close();
    canvas.drawPath(
      rimPath,
      Paint()
        ..color = atmosphere == GardenAtmosphere.night
            ? const Color(0xFF6B5968)
            : const Color(0xFFD8B8AF),
    );

    // Raked zen sand
    final sandRect = Rect.fromCenter(
      center: const Offset(218, 177),
      width: 260,
      height: 44,
    );
    canvas.drawOval(
      sandRect,
      Paint()
        ..shader = LinearGradient(
          colors: atmosphere == GardenAtmosphere.night
              ? const [Color(0xFF7B6978), Color(0xFF5D4D5E)]
              : const [Color(0xFFF9EDE1), Color(0xFFE6CBBE)],
        ).createShader(sandRect),
    );
    final rakePaint = Paint()
      ..color = atmosphere == GardenAtmosphere.night
          ? const Color(0xFF937E90).withValues(alpha: 0.45)
          : const Color(0xFFCDB5A9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    for (final s in [0.58, 0.69, 0.8, 0.91]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(218, 177),
          width: 260 * s,
          height: 44 * s,
        ),
        rakePaint,
      );
    }

    // Garden stones
    final rockPaint1 = Paint()..color = const Color(0xFFB6AC9F);
    final rockPath1 = Path()
      ..moveTo(122, 177)
      ..quadraticBezierTo(128, 164, 141, 169)
      ..lineTo(151, 178)
      ..close();
    canvas.drawPath(rockPath1, rockPaint1);

    final rockPaint2 = Paint()..color = const Color(0xFFBEAEB0);
    final rockPath2 = Path()
      ..moveTo(143, 180)
      ..quadraticBezierTo(151, 170, 159, 179)
      ..close();
    canvas.drawPath(rockPath2, rockPaint2);

    // Gentle tree sway
    final sway = math.sin(time * breeze.speed * 0.5) * 0.015 * breeze.speed;
    canvas.save();
    canvas.translate(192, 178);
    canvas.rotate(sway);
    canvas.translate(-192, -178);

    // Tree trunk
    final trunk = Path()
      ..moveTo(170, 180)
      ..quadraticBezierTo(187, 167, 182, 148)
      ..quadraticBezierTo(177, 128, 188, 110)
      ..quadraticBezierTo(203, 95, 207, 77)
      ..quadraticBezierTo(210, 58, 223, 40)
      ..quadraticBezierTo(222, 63, 218, 78)
      ..quadraticBezierTo(214, 103, 201, 121)
      ..quadraticBezierTo(190, 139, 197, 156)
      ..quadraticBezierTo(202, 169, 214, 177)
      ..quadraticBezierTo(191, 173, 170, 180)
      ..close();
    canvas.drawPath(
      trunk,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF584047), Color(0xFF79575E), Color(0xFF4A333B)],
          stops: [0.0, 0.65, 1.0],
        ).createShader(const Rect.fromLTWH(170, 40, 55, 140)),
    );

    // Main branches
    final branchHeavy = Paint()
      ..color = const Color(0xFF6B4952)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.8;
    final b1 = Path()
      ..moveTo(189, 139)
      ..quadraticBezierTo(181, 118, 162, 116)
      ..quadraticBezierTo(140, 111, 139, 96);
    final b2 = Path()
      ..moveTo(194, 123)
      ..quadraticBezierTo(210, 110, 238, 112)
      ..quadraticBezierTo(266, 113, 301, 98);
    canvas.drawPath(b1, branchHeavy);
    canvas.drawPath(b2, branchHeavy);

    final branchMed = Paint()
      ..color = const Color(0xFF6B4952)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.8;
    for (final p in [
      Path()
        ..moveTo(192, 122)
        ..quadraticBezierTo(174, 105, 180, 89),
      Path()
        ..moveTo(204, 96)
        ..quadraticBezierTo(186, 81, 205, 64),
      Path()
        ..moveTo(212, 86)
        ..quadraticBezierTo(232, 79, 247, 61),
      Path()
        ..moveTo(232, 111)
        ..quadraticBezierTo(258, 103, 279, 78),
      Path()
        ..moveTo(200, 124)
        ..quadraticBezierTo(219, 103, 235, 89),
      Path()
        ..moveTo(151, 112)
        ..lineTo(147, 98),
    ]) {
      canvas.drawPath(p, branchMed);
    }

    // Twig clusters & blossoms
    const clusters = <List<double>>[
      [147, 98, -25, 1.2],
      [180, 89, -9, 1.0],
      [205, 64, 12, 0.93],
      [247, 61, 19, 0.88],
      [279, 78, 31, 0.96],
      [301, 98, 46, 0.85],
      [195, 107, -19, 0.71],
      [235, 89, 10, 0.65],
    ];
    const blossomTips = <List<double>>[
      [-39, -48],
      [-22, -43],
      [-47, -45],
      [-4, -40],
      [42, -44],
      [25, -40],
      [51, -34],
      [-14, -26],
      [19, -24],
    ];

    final twigPaint = Paint()
      ..color = const Color(0xFF79525D)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.3;

    for (var i = 0; i < clusters.length; i++) {
      final c = clusters[i];
      canvas.save();
      canvas.translate(c[0], c[1]);
      canvas.rotate(c[2] * math.pi / 180);
      canvas.scale(c[3]);

      final twig = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-8, -17, -20, -26)
        ..quadraticBezierTo(-29, -35, -39, -48)
        ..moveTo(-17, -24)
        ..quadraticBezierTo(-16, -37, -22, -43)
        ..moveTo(-30, -35)
        ..quadraticBezierTo(-41, -35, -47, -45)
        ..moveTo(-8, -14)
        ..quadraticBezierTo(-1, -28, -4, -40)
        ..moveTo(0, 0)
        ..quadraticBezierTo(12, -20, 25, -25)
        ..quadraticBezierTo(34, -34, 42, -44)
        ..moveTo(19, -22)
        ..quadraticBezierTo(19, -34, 25, -40)
        ..moveTo(30, -30)
        ..quadraticBezierTo(41, -26, 51, -34);
      canvas.drawPath(twig, twigPaint);

      for (var j = 0; j < blossomTips.length; j++) {
        final rank = ((i * 31 + j * 17) % 57) / 57.0;
        final frac = progress / 100.0;
        if (rank > frac + 0.22) continue;
        final tip = blossomTips[j];
        if (progress > 0 && rank < frac) {
          _drawSakuraFlower(canvas, Offset(tip[0], tip[1]));
        } else {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(tip[0], tip[1]),
              width: 3.4,
              height: 5.0,
            ),
            Paint()..color = const Color(0xFFCE849C),
          );
        }
      }
      canvas.restore();
    }
    canvas.restore(); // end sway

    // Stone Lantern (Toro)
    canvas.save();
    canvas.translate(284, 175);
    if (lit) {
      canvas.drawCircle(
        const Offset(0, -25),
        22,
        Paint()
          ..color = const Color(0xFFFFB347).withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    final lanternBase = Path()
      ..moveTo(-11, 1)
      ..lineTo(-10, -3)
      ..lineTo(-5, -3)
      ..lineTo(-3, -17)
      ..lineTo(4, -17)
      ..lineTo(5, -3)
      ..lineTo(10, -3)
      ..lineTo(12, 1)
      ..close();
    canvas.drawPath(lanternBase, Paint()..color = const Color(0xFFB19B9A));

    final fireBox = const Rect.fromLTWH(-8, -32, 16, 14);
    canvas.drawRect(
      fireBox,
      Paint()
        ..color = lit ? const Color(0xFFFFB347) : const Color(0xFFC1ADAB),
    );
    canvas.drawRect(
      fireBox,
      Paint()
        ..color = const Color(0xFF9E8989)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    final roof = Path()
      ..moveTo(-14, -32)
      ..quadraticBezierTo(-7, -34, -2, -39)
      ..lineTo(3, -39)
      ..quadraticBezierTo(7, -34, 15, -32)
      ..lineTo(12, -30)
      ..lineTo(-11, -30)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFA99699));
    canvas.drawCircle(const Offset(0, -41), 3, Paint()..color = const Color(0xFFBAA5A3));
    canvas.restore();

    canvas.restore(); // end SVG scale

    // Falling petals overlay
    if (progress > 0 || breeze != GardenBreeze.calm) {
      final petalPaint = Paint()
        ..color = atmosphere == GardenAtmosphere.night
            ? const Color(0xFFF6C2D4).withValues(alpha: 0.85)
            : const Color(0xFFECADBE).withValues(alpha: 0.85);
      for (final p in petals) {
        final fall = ((p.y + (time / (2 * math.pi)) * breeze.speed * p.drift) % 1.0);
        final px = ((p.x + math.sin(time * breeze.speed + p.phase) * 0.06) % 1.0) * w;
        final py = fall * h;
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(time * breeze.speed + p.phase);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.62),
          petalPaint,
        );
        canvas.restore();
      }
    }
  }

  void _drawSakuraFlower(Canvas canvas, Offset center) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final petalFill = Paint()..color = const Color(0xFFECADBE);
    final petalStroke = Paint()
      ..color = const Color(0xFFD78BA4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.45;
    final p = Path()
      ..moveTo(0, 1)
      ..quadraticBezierTo(-5, -4, -3, -6)
      ..lineTo(-1, -7)
      ..lineTo(0, -5)
      ..lineTo(2, -7)
      ..quadraticBezierTo(7, -4, 0, 1)
      ..close();
    for (var r = 0; r < 5; r++) {
      canvas.save();
      canvas.rotate(r * 72 * math.pi / 180);
      canvas.drawPath(p, petalFill);
      canvas.drawPath(p, petalStroke);
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, 1.25, Paint()..color = const Color(0xFFDCAA68));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SakuraGardenPainter old) => true;
}

Future<void> showInteractiveSakuraGarden({
  required BuildContext context,
  required double progress,
  required int streak,
  required List<GardenCourseNode> courses,
  required void Function(String courseId) onOpenCourse,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _InteractiveGardenSheet(
      initialProgress: progress,
      streak: streak,
      courses: courses,
      onOpenCourse: (id) {
        Navigator.of(ctx).pop();
        onOpenCourse(id);
      },
    ),
  );
}

class _InteractiveGardenSheet extends StatefulWidget {
  const _InteractiveGardenSheet({
    required this.initialProgress,
    required this.streak,
    required this.courses,
    required this.onOpenCourse,
  });

  final double initialProgress;
  final int streak;
  final List<GardenCourseNode> courses;
  final void Function(String courseId) onOpenCourse;

  @override
  State<_InteractiveGardenSheet> createState() => _InteractiveGardenSheetState();
}

class _InteractiveGardenSheetState extends State<_InteractiveGardenSheet> {
  double? _previewProgress;
  GardenAtmosphere _atmosphere = GardenAtmosphere.morning;
  GardenBreeze _breeze = GardenBreeze.calm;
  late String _selectedCourseId;
  double _tiltX = 0;
  double _tiltY = 0;
  final _transformController = TransformationController();

  @override
  void initState() {
    super.initState();
    final active = widget.courses.where((c) => c.progress < 100).firstOrNull;
    _selectedCourseId =
        active?.id ?? (widget.courses.isNotEmpty ? widget.courses.first.id : '');
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeProgress = _previewProgress ?? widget.initialProgress;
    final selectedCourse = widget.courses
        .where((c) => c.id == _selectedCourseId)
        .firstOrNull;

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: SakuraColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
            child: Row(
              children: [
                const ToneIconBox(icon: Icons.local_florist_rounded, tone: 'rose'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your sakura garden', style: sakuraDisplayStyle(fontSize: 20)),
                      const Text(
                        'Pinch to zoom, drag to tilt, and inspect course milestones.',
                        style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _tiltX = 0;
                      _tiltY = 0;
                      _transformController.value = Matrix4.identity();
                    });
                  },
                  tooltip: 'Reset view',
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      _tiltX = (_tiltX + details.delta.dx * 0.015).clamp(-1.0, 1.0);
                      _tiltY = (_tiltY + details.delta.dy * 0.015).clamp(-1.0, 1.0);
                    });
                  },
                  child: InteractiveViewer(
                    transformationController: _transformController,
                    minScale: 0.9,
                    maxScale: 2.6,
                    child: SakuraGardenCanvas(
                      progress: activeProgress,
                      lit: widget.streak > 0,
                      atmosphere: _atmosphere,
                      breeze: _breeze,
                      tiltX: _tiltX,
                      tiltY: _tiltY,
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 14,
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    borderRadius: 16,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SakuraBlossomGlyph(size: 16),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${growthLabel(activeProgress)} ${_previewProgress == null ? 'overall growth' : 'preview bloom'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              widget.streak > 0
                                  ? 'Lantern lit · ${widget.streak} day streak'
                                  : 'Lantern resting',
                              style: const TextStyle(
                                fontSize: 11,
                                color: SakuraColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              border: Border(
                top: BorderSide(color: SakuraColors.primaryPink.withValues(alpha: 0.25)),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<GardenAtmosphere>(
                        initialValue: _atmosphere,
                        decoration: const InputDecoration(
                          labelText: 'Atmosphere',
                          isDense: true,
                        ),
                        items: GardenAtmosphere.values
                            .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _atmosphere = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<GardenBreeze>(
                        initialValue: _breeze,
                        decoration: const InputDecoration(
                          labelText: 'Breeze',
                          isDense: true,
                        ),
                        items: GardenBreeze.values
                            .map((b) => DropdownMenuItem(value: b, child: Text(b.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _breeze = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'Growth preview: ${activeProgress.round()}%',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    Expanded(
                      child: Slider(
                        value: activeProgress,
                        min: 0,
                        max: 100,
                        activeColor: SakuraColors.rose,
                        onChanged: (v) => setState(() => _previewProgress = v),
                      ),
                    ),
                    if (_previewProgress != null)
                      TextButton(
                        onPressed: () => setState(() => _previewProgress = null),
                        child: const Text('Reset'),
                      ),
                  ],
                ),
                if (selectedCourse != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedCourse.id,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Course milestone',
                            isDense: true,
                          ),
                          items: widget.courses
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    'Phase ${c.phase} · ${c.title} (${c.progress}%)',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedCourseId = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: () => widget.onOpenCourse(selectedCourse.id),
                        icon: const Icon(Icons.menu_book_rounded, size: 16),
                        label: const Text('Open'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
