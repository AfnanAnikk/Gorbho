import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'onboarding/goals_screen.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen>
    with TickerProviderStateMixin {
  static const Color _brandPurple = Color(0xFFA783D4);

  late final AnimationController _contentController;
  late final AnimationController _orbitController;
  late final AnimationController _pulseController;

  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();

    // Entry animation for the copy & button.
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _fadeIn = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeOut,
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Continuous slow rotation for the protective orbital arcs & dots.
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    // Continuous gentle breathing pulse for the aura and logo float.
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _contentController.forward();
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const GoalsScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openLoginDirect() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _contentController.dispose();
    _orbitController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final palette = AppPalette.of(context);
    final overlay = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.background,
        body: Column(
          children: [
            // Top hero section with animated protective aura & orbital rings.
            Container(
              width: double.infinity,
              height: screenHeight * 0.46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.brandPurple
                        .withValues(alpha: palette.isDark ? 0.24 : 0.28),
                    palette.brandPurple
                        .withValues(alpha: palette.isDark ? 0.08 : 0.10),
                    palette.background,
                  ],
                  stops: const [0.0, 0.65, 1.0],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Positioned(
                      top: 8,
                      right: 12,
                      height: 44,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _openLoginDirect,
                          style: TextButton.styleFrom(
                            foregroundColor: palette.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Log in',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color:
                                  palette.textSecondary.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: SizedBox(
                    width: 280,
                    height: 280,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _orbitController,
                        _pulseController,
                      ]),
                      builder: (context, child) {
                        final pulse = Curves.easeInOut
                            .transform(_pulseController.value);
                        final angle = _orbitController.value * 2 * math.pi;

                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer breathing radial aura.
                            Transform.scale(
                              scale: 0.94 + (pulse * 0.12),
                              child: Container(
                                width: 250,
                                height: 250,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      _brandPurple.withValues(alpha: 0.24),
                                      _brandPurple.withValues(alpha: 0.07),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.25, 0.68, 1.0],
                                  ),
                                ),
                              ),
                            ),

                            // Counter-rotating dashed orbital arcs.
                            CustomPaint(
                              size: const Size(240, 240),
                              painter: _PrivacyOrbitPainter(
                                angle: angle,
                                color: _brandPurple,
                              ),
                            ),

                            // Three subtle orbiting accent dots.
                            _OrbitDot(
                              radius: 108,
                              angle: angle,
                              size: 9,
                              opacity: 0.85,
                            ),
                            _OrbitDot(
                              radius: 108,
                              angle: angle + (2 * math.pi / 3),
                              size: 6,
                              opacity: 0.50,
                            ),
                            _OrbitDot(
                              radius: 88,
                              angle: -angle * 1.4 + 0.8,
                              size: 5,
                              opacity: 0.65,
                            ),

                            // Gently floating logo badge.
                            Transform.translate(
                              offset: Offset(0, (pulse - 0.5) * -8),
                              child: child,
                            ),
                          ],
                        );
                      },
                      child: Hero(
                        tag: 'gorbho-logo',
                        child: Container(
                          width: 138,
                          height: 138,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _brandPurple,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _brandPurple.withValues(alpha: 0.36),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/Gorbho_Logo2.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    ),
                    ),
                  ],
                ),
              ),
            ),

            // Middle branding copy + proportional pill button.
            Expanded(
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      FadeTransition(
                        opacity: _fadeIn,
                        child: SlideTransition(
                          position: _slideUp,
                          child: Column(
                            children: [
                              Text(
                                'Your data is private',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                  letterSpacing: -1.0,
                                  height: 1.12,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Your information is protected, and whatever you share stays with you.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w400,
                                  color: palette.textSecondary,
                                  height: 1.55,
                                  letterSpacing: -0.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeTransition(
                        opacity: _fadeIn,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 14,
                              color: _brandPurple.withValues(alpha: 0.85),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Never collected. Always yours.',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w400,
                                  color: palette.textSecondary
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      FadeTransition(
                        opacity: _fadeIn,
                        child: Container(
                          width: 180,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: _brandPurple.withValues(alpha: 0.28),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _goToLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _brandPurple,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              'Next',
                              style: GoogleFonts.inter(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small violet dot positioned on an orbital path around the center.
class _OrbitDot extends StatelessWidget {
  const _OrbitDot({
    required this.radius,
    required this.angle,
    required this.size,
    required this.opacity,
  });

  final double radius;
  final double angle;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(
        radius * math.cos(angle),
        radius * math.sin(angle),
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFA783D4).withValues(alpha: opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Draws two thin, counter-rotating protective arcs around the logo badge.
class _PrivacyOrbitPainter extends CustomPainter {
  _PrivacyOrbitPainter({
    required this.angle,
    required this.color,
  });

  final double angle;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer thin orbital arcs (clockwise).
    final outerRect = Rect.fromCircle(center: center, radius: 108);
    final outerPaint = Paint()
      ..color = color.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(outerRect, angle, math.pi * 0.55, false, outerPaint);
    canvas.drawArc(
      outerRect,
      angle + math.pi,
      math.pi * 0.55,
      false,
      outerPaint,
    );

    // Inner delicate orbital arcs (counter-clockwise).
    final innerRect = Rect.fromCircle(center: center, radius: 88);
    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(innerRect, -angle * 1.4, math.pi * 0.42, false, innerPaint);
    canvas.drawArc(
      innerRect,
      -angle * 1.4 + math.pi,
      math.pi * 0.42,
      false,
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PrivacyOrbitPainter oldDelegate) =>
      oldDelegate.angle != angle;
}