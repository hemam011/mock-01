import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Hand-composed vector illustrations for the three CalmCampus onboarding pages.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key, required this.page, this.size = 252});

  /// 0 = anonymous counselling, 1 = mood tracking, 2 = wellness resources.
  final int page;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Compose at a fixed design size and scale proportionally with FittedBox,
    // so every illustration stays crisp and overflow-free on any viewport.
    const base = 252.0;
    final backdrops = [
      AppColors.lavenderSoft,
      AppColors.blueSoft,
      AppColors.mintSoft,
    ];
    final accentDots = [
      AppColors.mint,
      AppColors.lavender,
      AppColors.lightBlue,
    ];

    return SizedBox(
      width: size,
      height: size,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: base,
          height: base,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: base,
                height: base,
                decoration: BoxDecoration(
                  color: backdrops[page % 3],
                  shape: BoxShape.circle,
                ),
              ),
              Positioned(
                right: base * 0.08,
                top: base * 0.10,
                child: Container(
                  width: base * 0.10,
                  height: base * 0.10,
                  decoration: BoxDecoration(
                    color: accentDots[page % 3],
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: base * 0.06,
                bottom: base * 0.14,
                child: Container(
                  width: base * 0.07,
                  height: base * 0.07,
                  decoration: const BoxDecoration(
                    color: AppColors.mint,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              switch (page) {
                0 => const _CounsellingIllustration(size: base),
                1 => _MoodIllustration(size: base),
                _ => const _ResourcesIllustration(size: base),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _CounsellingIllustration extends StatelessWidget {
  const _CounsellingIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Main private chat bubble
        Positioned(
          top: size * 0.17,
          left: size * 0.10,
          child: Container(
            width: size * 0.72,
            height: size * 0.44,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.lavender, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.lavenderDeep.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.lavenderSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 20,
                    color: AppColors.lavenderDeep,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Container(
                        height: 8,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.lavenderSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 8,
                        width: size * 0.24,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.lock_rounded,
                            size: 14,
                            color: AppColors.mintDeep,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Private',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mintDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: size * 0.06,
          bottom: size * 0.16,
          child: Container(
            width: size * 0.34,
            height: size * 0.25,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mintDeep.withValues(alpha: 0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.chat_bubble_rounded,
              size: 32,
              color: AppColors.mintDeep,
            ),
          ),
        ),
        Positioned(
          left: size * 0.14,
          bottom: size * 0.13,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.white, width: 2),
            ),
            child: const Icon(
              Icons.shield_rounded,
              size: 23,
              color: AppColors.blueAccent,
            ),
          ),
        ),
      ],
    );
  }
}

class _MoodIllustration extends StatelessWidget {
  const _MoodIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final moods = [
      (Icons.sentiment_very_satisfied_rounded, AppColors.mintSoft, AppColors.mintDeep),
      (Icons.mood_rounded, AppColors.lavenderSoft, AppColors.lavenderDeep),
      (Icons.sentiment_neutral_rounded, AppColors.blueSoft, AppColors.blueAccent),
      (Icons.cloud_rounded, AppColors.canvas, AppColors.muted),
    ];
    final bars = [0.40, 0.72, 0.56, 0.92, 0.66];

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: size * 0.16,
          child: Container(
            width: size * 0.72,
            height: size * 0.68,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.lightBlue, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blueAccent.withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < moods.length; i++)
                      Container(
                        width: 33,
                        height: 33,
                        decoration: BoxDecoration(
                          color: moods[i].$2,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i == 1
                                ? AppColors.lavenderDeep
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          moods[i].$1,
                          size: 18,
                          color: moods[i].$3,
                        ),
                      ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < bars.length; i++)
                      Container(
                        width: 22,
                        height: 58 * bars[i],
                        decoration: BoxDecoration(
                          color: i == 3
                              ? AppColors.mintDeep
                              : i.isEven
                                  ? AppColors.lavender
                                  : AppColors.lightBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: size * 0.06,
          bottom: size * 0.14,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.lavenderDeep,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.white, width: 2),
            ),
            child: const Icon(
              Icons.insights_rounded,
              size: 24,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _ResourcesIllustration extends StatelessWidget {
  const _ResourcesIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: size * 0.14,
          left: size * 0.12,
          child: Transform.rotate(
            angle: -0.10,
            child: Container(
              width: size * 0.64,
              height: size * 0.46,
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.white, width: 1.5),
              ),
              child: const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 28,
                    color: AppColors.blueAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: size * 0.24,
          right: size * 0.10,
          child: Transform.rotate(
            angle: 0.08,
            child: Container(
              width: size * 0.62,
              height: size * 0.42,
              decoration: BoxDecoration(
                color: AppColors.lavenderSoft,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.white, width: 1.5),
              ),
              child: const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 14),
                  child: Icon(
                    Icons.self_improvement_rounded,
                    size: 28,
                    color: AppColors.lavenderDeep,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: size * 0.13,
          child: Container(
            width: size * 0.66,
            height: size * 0.36,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.mint, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mintDeep.withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    size: 24,
                    color: AppColors.mintDeep,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 8,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.mintSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Container(
                        height: 7,
                        width: size * 0.22,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: size * 0.09,
          top: size * 0.15,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.white, width: 2),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 22,
              color: AppColors.mintDeep,
            ),
          ),
        ),
      ],
    );
  }
}
