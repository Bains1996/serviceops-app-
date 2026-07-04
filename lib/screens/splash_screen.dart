import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/particle_background.dart';
import '../widgets/premium_widgets.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _glowController;
  late AnimationController _truckController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _truckController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();

    _navigateToLogin();
  }

  Future<void> _navigateToLogin() async {
    await Future.delayed(const Duration(seconds: 4));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    _glowController.dispose();
    _truckController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ParticleBackground(
        particleCount: 30,
        showOrbs: true,
        child: SafeArea(
          child: Stack(
            children: [
              // Center content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pulsing rings behind logo
                    AnimatedPulseRing(
                      size: 180,
                      color: AppTheme.accentCyan,
                      child: const SizedBox(width: 180, height: 180),
                    ),

                    // Logo
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo container with gradient border
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.accentCyan.withValues(alpha: 0.4),
                                    blurRadius: 40,
                                    spreadRadius: 0,
                                    offset: const Offset(0, 8),
                                  ),
                                  BoxShadow(
                                    color: AppTheme.accentPurple.withValues(alpha: 0.2),
                                    blurRadius: 60,
                                    spreadRadius: 0,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.local_shipping_rounded,
                                size: 52,
                                color: Colors.white,
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 800.ms)
                                .scale(
                                  begin: const Offset(0.3, 0.3),
                                  end: const Offset(1, 1),
                                  curve: Curves.elasticOut,
                                  duration: 1200.ms,
                                )
                                .then(delay: 300.ms)
                                .shimmer(
                                  duration: 2000.ms,
                                  color: Colors.white.withValues(alpha: 0.4),
                                ),

                            const SizedBox(height: 32),

                            // App name - animated letters
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [
                                  Colors.white,
                                  AppTheme.accentCyan,
                                ],
                              ).createShader(bounds),
                              child: Text(
                                'ServiceOps',
                                style: GoogleFonts.outfit(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -2,
                                ),
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 400.ms)
                                .slideY(begin: 0.4, end: 0, curve: Curves.easeOutCubic),

                            const SizedBox(height: 8),

                            // Tagline with typing effect
                            Text(
                              'AI  ·  DISPATCH  ·  TRUCKING',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.accentCyan,
                                letterSpacing: 4,
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 600.ms)
                                .slideY(begin: 0.3, end: 0),

                            const SizedBox(height: 60),

                            // Loading dots
                            _buildLoadingDots(),

                            const SizedBox(height: 16),

                            // Version
                            Text(
                              'v1.0.0',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ).animate().fadeIn(delay: 1200.ms),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom tagline
              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Text(
                      'Approval-First AI for Trucking Carriers',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.2, end: 0),
                    const SizedBox(height: 4),
                    Text(
                      'Built by a trucker, for truckers',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.2, end: 0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: AppTheme.accentCyan,
            shape: BoxShape.circle,
          ),
        )
            .animate(
              onComplete: (controller) => controller.repeat(),
            )
            .fadeIn(
              delay: Duration(milliseconds: 200 * index),
              duration: 600.ms,
            )
            .then(delay: 600.ms)
            .fadeOut(duration: 600.ms);
      }),
    );
  }
}
