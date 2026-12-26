import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/session_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

/// Blocks counsellor-only screens unless the local session is authorised.
/// Preview mode is used only for design captures and is never reachable
/// through normal in-app navigation.
class CounsellorGuard extends StatelessWidget {
  const CounsellorGuard({super.key, required this.child, this.preview = false});

  final Widget child;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    if ((preview && kDebugMode) || isAuthorisedCounsellor) return child;

    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(
                    icon: Icons.lock_rounded,
                    background: AppColors.lavenderSoft,
                    foreground: AppColors.lavenderDeep,
                    size: 64,
                    iconSize: 30,
                    radius: 20,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Authorised counsellors only',
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This demo shows anonymous appointment logistics only. '
                    'Counsellor access here is not real staff verification.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const Key('counsellor-gate-signin'),
                    onPressed: () => context.go('/login/counsellor'),
                    icon: const Icon(Icons.key_rounded, size: 18),
                    label: const Text('Counsellor sign in'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/welcome'),
                    child: const Text('Back to welcome'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
