import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/login_registation/presentation/ui/login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _drawingAnimation;
  late Animation<double> _fillAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _backgroundGlowAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 3200),
      vsync: this,
    );

    // Outline path drawing (first 45%)
    _drawingAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeInOut),
      ),
    );

    // Gold fill animation (40% to 75%)
    _fillAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.40, 0.75, curve: Curves.easeInOut),
      ),
    );

    // Text fade and slide-up (65% to 90%)
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.90, curve: Curves.easeOut),
      ),
    );

    // Elegant zoom/scaling animation (0% to 80%)
    _logoScaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    // Radial background glow pulsating/fading in
    _backgroundGlowAnimation = Tween<double>(begin: 0.2, end: 0.85).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.forward().then((_) => _checkSessionAndNavigate());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkSessionAndNavigate() {
    if (!mounted) return;
    
    // Check if user session is active in Firebase
    User? currentUser = FirebaseAuth.instance.currentUser;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            currentUser != null ? HomeScreen() : login_page(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF030914), // Premium deep dark obsidian
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              // Radial Luxury Background Glow
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.2,
                      colors: [
                        const Color(0xFF071B36).withOpacity(_backgroundGlowAnimation.value * 0.45),
                        const Color(0xFF030914),
                      ],
                    ),
                  ),
                ),
              ),

              // Animated Elements Center Layout
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Scaling Villa Logo
                    ScaleTransition(
                      scale: _logoScaleAnimation,
                      child: SizedBox(
                        width: screenSize.width * 0.45,
                        height: screenSize.width * 0.45,
                        child: CustomPaint(
                          painter: PenthouseLogoPainter(
                            drawingProgress: _drawingAnimation.value,
                            fillProgress: _fillAnimation.value,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Fading and Sliding Text Section
                    Opacity(
                      opacity: _textFadeAnimation.value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - _textFadeAnimation.value)),
                        child: Column(
                          children: [
                            Text(
                              "AVENUE ELITE",
                              style: GoogleFonts.newsreader(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 6.0,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "CURATED LIVING",
                              style: GoogleFonts.inter(
                                color: const Color(0xFFD4AF37).withOpacity(0.85), // Soft Gold
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 5.0 + (5.0 * (1 - _textFadeAnimation.value)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class PenthouseLogoPainter extends CustomPainter {
  final double drawingProgress;
  final double fillProgress;

  PenthouseLogoPainter({
    required this.drawingProgress,
    required this.fillProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path();

    // 1. Draw outer villa/penthouse silhouette path
    path.moveTo(size.width * 0.25, size.height * 0.75);
    path.lineTo(size.width * 0.25, size.height * 0.42);
    path.lineTo(size.width * 0.50, size.height * 0.18);
    path.lineTo(size.width * 0.75, size.height * 0.42);
    path.lineTo(size.width * 0.75, size.height * 0.75);
    path.close();

    // 2. Draw modern abstract architectural diagonal dividing pillars
    path.moveTo(size.width * 0.50, size.height * 0.18);
    path.lineTo(size.width * 0.50, size.height * 0.75);

    // 3. Nested premium second-tier roof layout
    path.moveTo(size.width * 0.38, size.height * 0.30);
    path.lineTo(size.width * 0.50, size.height * 0.42);
    path.lineTo(size.width * 0.62, size.height * 0.30);

    // Extract path up to drawingProgress metric
    final Path animatedPath = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      final double segmentLength = metric.length * drawingProgress;
      animatedPath.addPath(
        metric.extractPath(0.0, segmentLength),
        Offset.zero,
      );
    }

    // Paint configuration for base outline
    final Paint linePaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Draw the outline path
    canvas.drawPath(animatedPath, linePaint);

    // 4. Fill with luxury metallic gold gradient when fillProgress begins
    if (fillProgress > 0) {
      final Paint fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFD4AF37).withOpacity(fillProgress * 0.40), // Premium Gold
            const Color(0xFFFFEFA6).withOpacity(fillProgress * 0.20), // Gold highlight
            const Color(0xFFAA771C).withOpacity(fillProgress * 0.40), // Dark Gold
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      // Closed outer container path for filling
      final Path fillContainerPath = Path()
        ..moveTo(size.width * 0.25, size.height * 0.75)
        ..lineTo(size.width * 0.25, size.height * 0.42)
        ..lineTo(size.width * 0.50, size.height * 0.18)
        ..lineTo(size.width * 0.75, size.height * 0.42)
        ..lineTo(size.width * 0.75, size.height * 0.75)
        ..close();

      canvas.drawPath(fillContainerPath, fillPaint);

      // Gold highlight stroke outline overlay
      final Paint goldOutlinePaint = Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFD4AF37).withOpacity(fillProgress),
            const Color(0xFFFFDF73).withOpacity(fillProgress),
            const Color(0xFFAA771C).withOpacity(fillProgress),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(animatedPath, goldOutlinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant PenthouseLogoPainter oldDelegate) {
    return oldDelegate.drawingProgress != drawingProgress ||
        oldDelegate.fillProgress != fillProgress;
  }
}
