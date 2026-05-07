import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'main_menu.dart'; // Pastikan file main_menu.dart lu aman

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _rotateController;
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _shimmerController;
  late AnimationController _pulseController;

  late Animation<double> _rotateAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _shimmerAnim;
  late Animation<double> _pulseAnim;

  static const Color kTealDark   = Color(0xFF0B3D3A);
  static const Color kTealMid    = Color(0xFF0D4A47);
  static const Color kTealLight  = Color(0xFF1A6B5A);
  static const Color kGold       = Color(0xFFE8C547);
  static const Color kGoldLight  = Color(0xFFF5D97A);

  @override
  void initState() {
    super.initState();

    _rotateController = AnimationController(
      vsync: this, duration: const Duration(seconds: 24),
    )..repeat();

    _fadeController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600),
    );

    _scaleController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300),
    );

    _slideController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100),
    );

    _shimmerController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _rotateAnim = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _rotateController, curve: Curves.linear),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController,
          curve: const Interval(0.0, 0.75, curve: Curves.easeOut)),
    );
    _scaleAnim = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.45), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _shimmerAnim = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
    _pulseAnim = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(milliseconds: 150), () {
      _fadeController.forward();
      _scaleController.forward();
    });
    Future.delayed(const Duration(milliseconds: 420), () {
      _slideController.forward();
    });

    // ── DELAY SPLASH SCREEN 4 DETIK ──
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainMenu()),
        );
      }
    });
  }

  @override
  void dispose() {
    _rotateController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    _shimmerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0B3D3A),
              Color(0xFF0D4A47),
              Color(0xFF1A6B5A),
              Color(0xFF0C4240),
            ],
            stops: [0.0, 0.3, 0.65, 1.0],
          ),
        ),
        child: Stack(
          children: [
            CustomPaint(
              size: size,
              painter: _DotPatternPainter(color: Colors.white.withOpacity(0.045)),
            ),
            Positioned(top: -90, left: -70,
              child: _glowOrb(230, const Color(0xFF2FA89A), 0.20)),
            Positioned(bottom: -110, right: -90,
              child: _glowOrb(300, kGold, 0.09)),
            Positioned(top: size.height * 0.38, right: -50,
              child: _glowOrb(180, const Color(0xFF3DB89A), 0.12)),

            Align(
              alignment: Alignment.center,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: CustomPaint(
                  size: Size(size.width * 0.70, size.height * 0.60),
                  painter: _ArchPainter(
                    fill: Colors.white.withOpacity(0.03),
                    stroke: Colors.white.withOpacity(0.06),
                  ),
                ),
              ),
            ),

            Center(
              child: AnimatedBuilder(
                animation: _rotateAnim,
                builder: (_, __) => Transform.rotate(
                  angle: _rotateAnim.value,
                  child: CustomPaint(
                    size: const Size(308, 308),
                    painter: _GeometricRingPainter(
                        color: kGold.withOpacity(0.11), points: 8),
                  ),
                ),
              ),
            ),

            Center(
              child: AnimatedBuilder(
                animation: _rotateAnim,
                builder: (_, __) => Transform.rotate(
                  angle: -_rotateAnim.value * 0.55,
                  child: CustomPaint(
                    size: const Size(208, 208),
                    painter: _GeometricRingPainter(
                        color: Colors.white.withOpacity(0.07), points: 6),
                  ),
                ),
              ),
            ),

            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: ScaleTransition(
                        scale: _scaleAnim, child: _buildMedallion()),
                  ),
                  const SizedBox(height: 34),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                        position: _slideAnim, child: _buildDivider()),
                  ),
                  const SizedBox(height: 16),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                        position: _slideAnim, child: _buildTitle()),
                  ),
                  const SizedBox(height: 6),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Text(
                        '& Jurnal Ibadah Harian',
                        style: TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 1.4,
                          color: Colors.white.withOpacity(0.65),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Text(
                        'بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيْمِ',
                        style: TextStyle(
                          fontSize: 15,
                          color: kGold.withOpacity(0.48),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  FadeTransition(opacity: _fadeAnim, child: _buildDots()),
                ],
              ),
            ),

            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _thinLine(false),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          width: 4, height: 4,
                          decoration: BoxDecoration(
                            color: kGold.withOpacity(0.50),
                            shape: BoxShape.circle,
                          ),
                        ),
                        _thinLine(true),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      'POLITEKNIK MANUFAKTUR BANDUNG',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 2.8,
                        color: Colors.white.withOpacity(0.28),
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedallion() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, child) => Transform.scale(scale: _pulseAnim.value, child: child),
      child: Container(
        width: 136,
        height: 136,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: [Color(0xFF25806B), Color(0xFF0D4A47)],
          ),
          boxShadow: [
            BoxShadow(color: kGold.withOpacity(0.28), blurRadius: 36, spreadRadius: 4),
            BoxShadow(color: const Color(0xFF2FA89A).withOpacity(0.22), blurRadius: 60, spreadRadius: 10),
          ],
          border: Border.all(color: kGold.withOpacity(0.50), width: 1.5),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 108, height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kGold.withOpacity(0.18), width: 1),
              ),
            ),
            CustomPaint(
              size: const Size(70, 70),
              painter: _MosquePainter(
                gold: kGold,
                goldLight: kGoldLight,
                bgColor: const Color(0xFF0D4A47),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ornamentLine(false),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text('☽', style: TextStyle(fontSize: 13, color: kGold.withOpacity(0.65))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Container(
                  width: 5, height: 5,
                  decoration: BoxDecoration(
                    color: kGold.withOpacity(0.55), shape: BoxShape.circle),
                ),
              ),
              Text('☾', style: TextStyle(fontSize: 13, color: kGold.withOpacity(0.65))),
            ],
          ),
        ),
        _ornamentLine(true),
      ],
    );
  }

  Widget _ornamentLine(bool flip) {
    return Container(
      width: 55, height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: flip
              ? [kGold.withOpacity(0.55), Colors.transparent]
              : [Colors.transparent, kGold.withOpacity(0.55)],
        ),
      ),
    );
  }

  Widget _thinLine(bool flip) {
    return Container(
      width: 42, height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: flip
              ? [kGold.withOpacity(0.45), Colors.transparent]
              : [Colors.transparent, kGold.withOpacity(0.45)],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _shimmerAnim,
      builder: (_, child) => ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: const [
            Color(0xFFB8920A), Color(0xFFE8C547),
            Color(0xFFFFF3B0),
            Color(0xFFE8C547), Color(0xFFB8920A),
          ],
          stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
          transform: _ShimmerTransform(_shimmerAnim.value),
        ).createShader(bounds),
        child: child,
      ),
      child: const Text(
        'JADWAL SHOLAT',
        style: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          letterSpacing: 5.5,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _shimmerController,
          builder: (_, __) {
            final phase = (_shimmerController.value + i * 0.22) % 1.0;
            final t = math.sin(phase * math.pi).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: 7, height: 7,
              decoration: BoxDecoration(
                color: kGold.withOpacity(0.25 + t * 0.75),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: kGold.withOpacity(t * 0.55), blurRadius: 10),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  Widget _glowOrb(double size, Color color, double opacity) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(opacity), color.withOpacity(0)],
        ),
      ),
    );
  }
} // <--- INI PENUTUP CLASS _SplashScreenState (JANGAN SAMPAI ILANG/DOBEL)

class _ShimmerTransform extends GradientTransform {
  final double value;
  const _ShimmerTransform(this.value);
  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * value, 0, 0);
}

class _ArchPainter extends CustomPainter {
  final Color fill;
  final Color stroke;
  _ArchPainter({required this.fill, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.38)
      ..quadraticBezierTo(0, 0, cx, 0)
      ..quadraticBezierTo(size.width, 0, size.width, size.height * 0.38)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(path, Paint()..color = stroke..style = PaintingStyle.stroke..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _GeometricRingPainter extends CustomPainter {
  final Color color;
  final int points;
  _GeometricRingPainter({required this.color, required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final offset = math.pi / points;

    for (int ring = 0; ring < 3; ring++) {
      final r = radius * (0.55 + ring * 0.15);
      for (int rot = 0; rot < 2; rot++) {
        final path = Path();
        for (int i = 0; i < points; i++) {
          final angle = (2 * math.pi * i / points) - math.pi / 2 + (rot * offset);
          final x = center.dx + r * math.cos(angle);
          final y = center.dy + r * math.sin(angle);
          i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }

    final spokePaint = Paint()..color = color.withOpacity(0.5)..strokeWidth = 0.5;
    for (int i = 0; i < points * 2; i++) {
      final angle = (2 * math.pi * i / (points * 2));
      canvas.drawLine(center,
        Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle)),
        spokePaint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _MosquePainter extends CustomPainter {
  final Color gold;
  final Color goldLight;
  final Color bgColor;
  _MosquePainter({required this.gold, required this.goldLight, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9..strokeCap = StrokeCap.round;

    fill.color = gold.withOpacity(0.92);
    final dome = Path()
      ..moveTo(cx - w * 0.29, h * 0.44)
      ..arcToPoint(Offset(cx + w * 0.29, h * 0.44),
          radius: Radius.elliptical(w * 0.31, h * 0.29), clockwise: false)
      ..close();
    canvas.drawPath(dome, fill);
    stroke.color = goldLight.withOpacity(0.45);
    canvas.drawPath(dome, stroke);

    fill.color = gold.withOpacity(0.72);
    canvas.drawRRect(RRect.fromRectAndCorners(
      Rect.fromLTWH(cx - w * 0.44, h * 0.27, w * 0.105, h * 0.47),
      topLeft: const Radius.circular(3), topRight: const Radius.circular(3),
    ), fill);
    fill.color = gold;
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx - w * 0.385, h * 0.25), width: w * 0.14, height: h * 0.10), fill);

    fill.color = gold.withOpacity(0.72);
    canvas.drawRRect(RRect.fromRectAndCorners(
      Rect.fromLTWH(cx + w * 0.335, h * 0.27, w * 0.105, h * 0.47),
      topLeft: const Radius.circular(3), topRight: const Radius.circular(3),
    ), fill);
    fill.color = gold;
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx + w * 0.39, h * 0.25), width: w * 0.14, height: h * 0.10), fill);

    fill.color = gold.withOpacity(0.60);
    canvas.drawRect(Rect.fromLTWH(cx - w * 0.31, h * 0.44, w * 0.62, h * 0.38), fill);

    fill.color = bgColor.withOpacity(0.75);
    for (final dx in [-1.0, 1.0]) {
      final lx = cx + dx * w * 0.19 - w * 0.06;
      final archW = w * 0.12;
      final winPath = Path()
        ..moveTo(lx, h * 0.82)
        ..lineTo(lx, h * 0.68)
        ..arcToPoint(Offset(lx + archW, h * 0.68),
            radius: Radius.circular(archW / 2), clockwise: false)
        ..lineTo(lx + archW, h * 0.82)
        ..close();
      canvas.drawPath(winPath, fill);
    }

    fill.color = bgColor.withOpacity(0.80);
    final door = Path()
      ..moveTo(cx - w * 0.11, h * 0.82)
      ..lineTo(cx - w * 0.11, h * 0.60)
      ..arcToPoint(Offset(cx + w * 0.11, h * 0.60),
          radius: Radius.circular(w * 0.11), clockwise: false)
      ..lineTo(cx + w * 0.11, h * 0.82)
      ..close();
    canvas.drawPath(door, fill);
    stroke.color = goldLight.withOpacity(0.30);
    canvas.drawPath(door, stroke);

    fill.color = gold;
    canvas.drawCircle(Offset(cx, h * 0.12), w * 0.078, fill);
    fill.color = const Color(0xFF1A6B5A);
    canvas.drawCircle(Offset(cx + w * 0.042, h * 0.105), w * 0.060, fill);

    _drawStar(canvas, Offset(cx + w * 0.16, h * 0.085), w * 0.040, gold);

    fill.color = gold.withOpacity(0.75);
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - w * 0.47, h * 0.82, w * 0.94, h * 0.09),
      const Radius.circular(2),
    ), fill);
  }

  void _drawStar(Canvas canvas, Offset c, double r, Color color) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final o = (2 * math.pi * i / 5) - math.pi / 2;
      final n = o + math.pi / 5;
      final op = Offset(c.dx + r * math.cos(o), c.dy + r * math.sin(o));
      final ip = Offset(c.dx + r * 0.4 * math.cos(n), c.dy + r * 0.4 * math.sin(n));
      i == 0 ? path.moveTo(op.dx, op.dy) : path.lineTo(op.dx, op.dy);
      path.lineTo(ip.dx, ip.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _DotPatternPainter extends CustomPainter {
  final Color color;
  _DotPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}