import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// CalmCampus brand mark: a soft white squircle holding a lavender-to-blue
/// bloom, a white spa emblem and a mint sparkle accent.
class CalmCampusLogo extends StatelessWidget {
  const CalmCampusLogo({super.key, this.size = 116});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(size * 0.3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.14),
                  blurRadius: size * 0.28,
                  offset: Offset(0, size * 0.12),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: size * 0.76,
                height: size * 0.76,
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
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.spa_rounded,
                  size: size * 0.42,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          Positioned(
            right: -size * 0.04,
            top: -size * 0.04,
            child: Container(
              width: size * 0.32,
              height: size * 0.32,
              decoration: BoxDecoration(
                color: AppColors.mint,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2.5),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: size * 0.18,
                color: AppColors.mintDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
