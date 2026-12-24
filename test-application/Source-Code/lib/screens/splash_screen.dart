import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/calm_campus_logo.dart';

/// Branded launch screen shown before the main CalmCampus shell.
/// Set [autoAdvance] to false to hold the screen for design previews.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.autoAdvance = true,
    this.onFinished,
  });

  final bool autoAdvance;
  final VoidCallback? onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _splashDuration = Duration(milliseconds: 2600);

  late final AnimationController _entrance;
  late final AnimationController _pulse;
  late final AnimationController _progress;
  Timer? _advanceTimer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _progress = AnimationController(
      vsync: this,
      duration: _splashDuration,
    )..forward(from: 0);

    if (widget.autoAdvance) {
      _advanceTimer = Timer(_splashDuration, _finish);
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _advanceTimer?.cancel();
    if (widget.onFinished != null) {
      widget.onFinished!.call();
    } else {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _entrance.dispose();
    _pulse.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      // On Android back during launch, move forward into the app rather than
      // closing it or returning to the splash later.
      canPop: !widget.autoAdvance,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.autoAdvance) _finish();
      },
      child: Scaffold(
        body: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              position: DecorationPosition.background,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.lavenderDeep,
                    AppColors.lavender,
                    AppColors.blueAccent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const SizedBox.expand(),
            ),
            // Soft translucent bokeh circles for depth.
            Positioned(
              right: -70,
              top: -60,
              child: _GlowCircle(
                size: 240,
                color: AppColors.white,
                opacity: 0.10,
              ),
            ),
            Positioned(
              left: -90,
              bottom: 90,
              child: _GlowCircle(
                size: 280,
                color: AppColors.mint,
                opacity: 0.22,
              ),
            ),
            Positioned(
              right: 30,
              bottom: -80,
              child: _GlowCircle(
                size: 180,
                color: AppColors.white,
                opacity: 0.09,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _entrance,
                    curve: Curves.easeOutCubic,
                  ),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.06),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _entrance,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, child) {
                            final scale = 1.0 + _pulse.value * 0.12;
                            return Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 186,
                                height: 186,
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(
                                    alpha: 0.10 + _pulse.value * 0.06,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(child: child),
                              ),
                            );
                          },
                          child: const CalmCampusLogo(size: 122),
                        ),
                        const SizedBox(height: 34),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Calm',
                                style: textTheme.displayLarge?.copyWith(
                                  fontSize: 38,
                                  color: AppColors.white,
                                  letterSpacing: -1.2,
                                ),
                              ),
                              TextSpan(
                                text: 'Campus',
                                style: textTheme.displayLarge?.copyWith(
                                  fontSize: 38,
                                  color: AppColors.mint,
                                  letterSpacing: -1.2,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.30),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'Your Space. Your Wellbeing.',
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.white,
                              fontSize: 15,
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 48,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) {
                      final value = Curves.easeInOutCubic.transform(
                        _progress.value,
                      );
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 168,
                          height: 5,
                          color: AppColors.white.withValues(alpha: 0.25),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              key: const Key('splash-progress'),
                              widthFactor: value,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.white,
                                      AppColors.mint,
                                    ],
                                  ),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(10)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            width: i == 1 ? 22 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(
                                alpha: 0.45 + 0.45 * _pulse.value,
                              ),
                              borderRadius: BorderRadius.circular(10),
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
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({
    required this.size,
    required this.color,
    required this.opacity,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}
