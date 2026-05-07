import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/widgets/job_card.dart';
import '../../data/providers/mock_data.dart';
import '../../l10n/app_strings.dart';
import 'sheets/jobs_filter_sheet.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String _q = '';
  JobsFilter _filter = const JobsFilter();
  static const int _pageSize = 10;
  int _page = 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openFilter() async {
    final result = await showJobsFilterSheet(context, initial: _filter);
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _filter = result;
        _page = 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(context);
    final c = context.c;
    final showAll = GoRouterState.of(context).uri.queryParameters['showAll'] == '1';
    final jobs = ref.watch(jobsProvider);
    final results = jobs.where((j) {
      final qOk =
          _q.isEmpty ||
          (j.title + j.company + j.tags.join(' ')).toLowerCase().contains(
            _q.toLowerCase(),
          );
      final typeOk = _filter.types.isEmpty || _filter.types.contains(j.type);
      final tagOk =
          _filter.tags.isEmpty || _filter.tags.any((t) => j.tags.contains(t));
      final locOk =
          _filter.location.isEmpty ||
          j.location.toLowerCase().contains(_filter.location.toLowerCase());
      final featOk = !_filter.featuredOnly || j.featured;
      return qOk && typeOk && tagOk && locOk && featOk;
    }).toList();
    final visibleCount = showAll
        ? results.length
        : (_page * _pageSize).clamp(0, results.length);
    final pagedResults = results.take(visibleCount).toList();
    final hasMore = !showAll && pagedResults.length < results.length;

    final activeFilters =
        (_filter.types.length) +
        (_filter.tags.length) +
        (_filter.location.isNotEmpty ? 1 : 0) +
        (_filter.featuredOnly ? 1 : 0);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: c.background.withValues(alpha: 0.9),
              border: Border(
                bottom: BorderSide(color: c.border.withValues(alpha: 0.6)),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.canPop()
                          ? context.pop()
                          : context.go('/home'),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(color: c.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          LucideIcons.arrowLeft,
                          size: 16,
                          color: c.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: c.card,
                          border: Border.all(color: c.border),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.search,
                              size: 20,
                              color: c.mutedForeground,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                autofocus: false,
                                onChanged: (v) => setState(() {
                                  _q = v;
                                  _page = 1;
                                }),
                                cursorColor: c.primary,
                                style: TextStyle(
                                  color: c.foreground,
                                  fontSize: 14,
                                ),
                                decoration: InputDecoration(
                                  hintText: t.searchPlaceholder,
                                  hintStyle: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 14,
                                  ),
                                  border: InputBorder.none,
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            if (_q.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _controller.clear();
                                  setState(() => _q = '');
                                },
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: c.muted,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    LucideIcons.x,
                                    size: 12,
                                    color: c.foreground,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _openFilter,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: AppShadows.soft(c),
                            ),
                            child: Icon(
                              LucideIcons.slidersHorizontal,
                              size: 16,
                              color: c.primaryForeground,
                            ),
                          ),
                          if (activeFilters > 0)
                            Positioned(
                              right: -4,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                decoration: BoxDecoration(
                                  color: c.accent,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: c.background,
                                    width: 2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$activeFilters',
                                  style: TextStyle(
                                    color: c.accentForeground,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text(
              t.resultsCount(results.length),
              style: TextStyle(color: c.mutedForeground, fontSize: 12),
            ),
          ),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: c.muted,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🔍', style: TextStyle(fontSize: 32)),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t.noResults,
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.noResultsHint,
                      style: TextStyle(color: c.mutedForeground, fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: pagedResults
                    .map(
                      (j) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: JobCard(job: j),
                      ),
                    )
                    .toList(),
              ),
            ),
          if (hasMore)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Center(
                child: TextButton(
                  onPressed: () => setState(() => _page += 1),
                  child: const Text('Daha fazla yukle'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
