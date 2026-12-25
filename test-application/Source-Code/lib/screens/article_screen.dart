import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wellness_resources.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

/// Full, readable article view. No login or personal information required.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final WellnessArticle article;

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/resources');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final category = article.category;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => _goBack(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 4),
                  Expanded(child: Text('Library', style: textTheme.titleLarge)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: category.soft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      category.label,
                      style: textTheme.labelMedium?.copyWith(
                        color: category.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              IconBadge(
                icon: category.icon,
                background: category.soft,
                foreground: category.color,
                size: 64,
                iconSize: 30,
                radius: 20,
              ),
              const SizedBox(height: 16),
              Text(
                article.title,
                key: const Key('article-title'),
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${article.readMinutes} min read',
                    style: textTheme.labelMedium,
                  ),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 15,
                    color: AppColors.mintDeep,
                  ),
                  const SizedBox(width: 6),
                  Text('No login required', style: textTheme.labelMedium),
                ],
              ),
              const SizedBox(height: 14),
              AppCard(
                color: category.soft.withValues(alpha: 0.55),
                borderColor: category.color.withValues(alpha: 0.25),
                padding: const EdgeInsets.all(16),
                child: Text(
                  article.summary,
                  style: textTheme.bodyLarge?.copyWith(color: AppColors.ink),
                ),
              ),
              const SizedBox(height: 22),
              for (final section in article.sections) ...[
                Text(section.heading, style: textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(section.body, style: textTheme.bodyLarge),
                const SizedBox(height: 18),
              ],
              AppCard(
                key: const Key('article-try-this'),
                color: AppColors.mintSoft.withValues(alpha: 0.55),
                borderColor: AppColors.mint,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.spa_rounded,
                          size: 18,
                          color: AppColors.mintDeep,
                        ),
                        const SizedBox(width: 8),
                        Text('Try this today', style: textTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < article.tryThis.length; i++) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i + 1}.',
                            style: textTheme.bodyLarge?.copyWith(
                              color: AppColors.mintDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              article.tryThis[i],
                              style: textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                      if (i != article.tryThis.length - 1)
                        const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppCard(
                color: AppColors.lavenderSoft,
                borderColor: AppColors.lavender.withValues(alpha: 0.4),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Want to talk it through?',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Anonymous counselling is available without sharing your identity.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const Key('article-book-counselling'),
                      onPressed: () => context.push('/booking'),
                      icon: const Icon(Icons.lock_rounded, size: 18),
                      label: const Text('Book anonymous counselling'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: () => _goBack(context),
                  child: const Text('Back to library'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
