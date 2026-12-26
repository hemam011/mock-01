import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/calm_campus_logo.dart';
import '../widgets/onboarding_illustration.dart';

/// Three-step introduction to CalmCampus with illustrations, animated page
/// indicators and a functional Get Started action.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.initialPage = 0,
    this.onComplete,
  });

  final int initialPage;
  final Future<void> Function()? onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    (
      title: 'Anonymous counselling',
      body: 'Explore anonymous support without entering a name. This demo stores appointment details on your device and is not connected to a live counselling service.',
      tag: 'Private support',
      icon: Icons.shield_rounded,
    ),
    (
      title: 'Mood tracking',
      body: 'Save mood check-ins on this device and notice gentle patterns over time, so you learn what helps you reset.',
      tag: 'Know yourself',
      icon: Icons.mood_rounded,
    ),
    (
      title: 'Wellness resources',
      body: 'Find breathing exercises, quiet campus spaces and practical guides whenever you need a calmer moment.',
      tag: 'Calm toolkit',
      icon: Icons.eco_rounded,
    ),
  ];

  late final PageController _controller;
  late int _currentPage;
  bool _completing = false;

  bool get _isLast => _currentPage == _pages.length - 1;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(0, _pages.length - 1);
    _controller = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final target = index.clamp(0, _pages.length - 1);
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _complete() async {
    if (_completing || !mounted) return;
    setState(() => _completing = true);
    await widget.onComplete?.call();
    if (mounted) {
      context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_currentPage > 0) {
          _goToPage(_currentPage - 1);
        } else {
          _complete();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
                child: Row(
                  children: [
                    const CalmCampusLogo(size: 38),
                    const SizedBox(width: 10),
                    Text('CalmCampus', style: textTheme.titleMedium),
                    const Spacer(),
                    TextButton(
                      onPressed: _completing ? null : _complete,
                      child: Text(
                        'Skip',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final illustrationSize =
                            (constraints.maxHeight * 0.44).clamp(150.0, 252.0);
                        final gap = constraints.maxHeight < 520 ? 16.0 : 28.0;
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 28),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  OnboardingIllustration(
                                    page: index,
                                    size: illustrationSize,
                                  ),
                                  SizedBox(height: gap),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: index == 0
                                          ? AppColors.lavenderSoft
                                          : index == 1
                                              ? AppColors.blueSoft
                                              : AppColors.mintSoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          page.icon,
                                          size: 15,
                                          color: index == 0
                                              ? AppColors.lavenderDeep
                                              : index == 1
                                                  ? AppColors.blueAccent
                                                  : AppColors.mintDeep,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          page.tag,
                                          style: textTheme.labelMedium?.copyWith(
                                            color: index == 0
                                                ? AppColors.lavenderDeep
                                                : index == 1
                                                    ? AppColors.blueAccent
                                                    : AppColors.mintDeep,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    page.title,
                                    style: textTheme.headlineMedium?.copyWith(
                                      fontSize: 25,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    page.body,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: AppColors.muted,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              // Animated, tappable page indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    GestureDetector(
                      onTap: () => _goToPage(i),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 10,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          width: _currentPage == i ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == i
                                ? AppColors.lavenderDeep
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      TextButton(
                        onPressed: _completing
                            ? null
                            : () => _goToPage(_currentPage - 1),
                        child: Text(
                          'Back',
                          style: textTheme.labelLarge?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('onboarding-action'),
                        onPressed: _completing
                            ? null
                            : _isLast
                                ? _complete
                                : () => _goToPage(_currentPage + 1),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.lavenderDeep,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        icon: Icon(
                          _isLast
                              ? Icons.spa_rounded
                              : Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                        label: Text(_isLast ? 'Get Started' : 'Next'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
