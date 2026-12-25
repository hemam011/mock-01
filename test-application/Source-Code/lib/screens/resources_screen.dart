import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wellness_resources.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

/// Mental wellness reading library. Open to everyone without logging in;
/// browsing and reading are entirely local and never collect identity.
class ResourcesScreen extends ConsumerStatefulWidget {
  const ResourcesScreen({super.key});

  @override
  ConsumerState<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends ConsumerState<ResourcesScreen> {
  final _searchController = TextEditingController();
  ResourceCategory? _category;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = wellnessArticles.where((article) {
      final matchesCategory =
          _category == null || article.category == _category;
      final q = _query.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          article.title.toLowerCase().contains(q) ||
          article.summary.toLowerCase().contains(q) ||
          article.category.label.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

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
                    onPressed: _goBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Wellness library',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Read at your own pace — no login, no personal details.',
                  style: textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                color: AppColors.mintSoft.withValues(alpha: 0.55),
                borderColor: AppColors.mint,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      size: 18,
                      color: AppColors.mintDeep,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Open to everyone. Reading never asks for your name, email, or student ID.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                key: const Key('resource-search'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search articles or topics',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Clear search',
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    key: const Key('resource-category-all'),
                    label: const Text('All'),
                    selected: _category == null,
                    selectedColor: AppColors.lavenderSoft,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                  for (final category in ResourceCategory.values)
                    ChoiceChip(
                      key: Key('resource-category-${category.name}'),
                      label: Text(category.label),
                      selected: _category == category,
                      selectedColor: category.soft,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SectionHeading(
                title: _category == null
                    ? 'Articles for you'
                    : '${_category!.label} articles',
                subtitle:
                    '${results.length} ${results.length == 1 ? 'article' : 'articles'} • calm, short, practical',
              ),
              const SizedBox(height: 14),
              if (results.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const IconBadge(
                        icon: Icons.search_off_rounded,
                        background: AppColors.blueSoft,
                        foreground: AppColors.blueAccent,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No articles match that search',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try another topic, or explore all categories.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        key: const Key('resource-clear-filters'),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _category = null;
                          });
                        },
                        child: const Text('Show all articles'),
                      ),
                    ],
                  ),
                )
              else
                for (final article in results) ...[
                  _ArticleCard(
                    article: article,
                    onTap: () =>
                        context.push('/resources/article/${article.id}'),
                  ),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 18),
              SectionHeading(
                title: 'Explore more tools',
                subtitle: 'Everything here works without signing in.',
              ),
              const SizedBox(height: 12),
              for (final tool in _quickTools) ...[
                _QuickToolTile(
                  title: tool.title,
                  subtitle: tool.subtitle,
                  icon: tool.icon,
                  background: tool.background,
                  foreground: tool.foreground,
                  onTap: () => context.push(tool.route),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const _quickTools = [
  (
    title: 'Guided breathing',
    subtitle: 'A two-minute pause whenever you need one',
    icon: Icons.air_rounded,
    background: AppColors.mintSoft,
    foreground: AppColors.mintDeep,
    route: '/breathe',
  ),
  (
    title: 'Private mood check-in',
    subtitle: 'Notice how you feel — saved only on this device',
    icon: Icons.mood_rounded,
    background: AppColors.blueSoft,
    foreground: AppColors.blueAccent,
    route: '/mood-checkin',
  ),
  (
    title: 'Anonymous counselling',
    subtitle: 'Book a conversation with a private booking ID',
    icon: Icons.lock_rounded,
    background: AppColors.lavenderSoft,
    foreground: AppColors.lavenderDeep,
    route: '/booking',
  ),
];

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article, required this.onTap});

  final WellnessArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final category = article.category;
    return AppCard(
      key: Key('article-card-${article.id}'),
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: category.icon,
                background: category.soft,
                foreground: category.color,
                size: 44,
                iconSize: 22,
                radius: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: category.soft,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        category.label,
                        style: textTheme.labelMedium?.copyWith(
                          color: category.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${article.readMinutes} min read',
                      style: textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
          const SizedBox(height: 12),
          Text(article.title, style: textTheme.titleMedium),
          const SizedBox(height: 5),
          Text(article.summary, style: textTheme.bodyMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Read article',
                style: textTheme.labelMedium?.copyWith(color: category.color),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: category.color,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickToolTile extends StatelessWidget {
  const _QuickToolTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            background: background,
            foreground: foreground,
            size: 42,
            iconSize: 20,
            radius: 13,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}
