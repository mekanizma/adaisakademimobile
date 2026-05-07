import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../data/models/corporate.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/status_meta.dart';
import '../../l10n/app_strings.dart';
import 'sheets/manage_posting_sheet.dart';

class PostingsPage extends ConsumerStatefulWidget {
  const PostingsPage({super.key});
  @override
  ConsumerState<PostingsPage> createState() => _PostingsPageState();
}

class _PostingsPageState extends ConsumerState<PostingsPage> {
  String _tab = 'all';
  final _controller = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    final tabs = <(String, String)>[
      ('all', s.candsTabAll),
      ('active', s.postingsTabActive),
      ('paused', s.postingsTabPaused),
      ('closed', s.postingsTabClosed),
    ];
    final list = ref.watch(postingsProvider);
    final filtered = list
        .where(
          (p) =>
              (_tab == 'all' || p.status.name == _tab) &&
              (_q.isEmpty || p.title.toLowerCase().contains(_q.toLowerCase())),
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.postingsTitle,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.postingsSubtitle,
                  style: TextStyle(color: c.mutedForeground, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 44,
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
                        size: 16,
                        color: c.mutedForeground,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onChanged: (v) => setState(() => _q = v),
                          cursorColor: c.primary,
                          style: TextStyle(color: c.foreground, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: s.postingsSearchHint,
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
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: tabs.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final t = tabs[i];
                      final active = _tab == t.$1;
                      return GestureDetector(
                        onTap: () => setState(() => _tab = t.$1),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: active ? c.primary : c.secondary,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: active ? AppShadows.soft(c) : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            t.$2,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: active
                                  ? c.primaryForeground
                                  : c.secondaryForeground,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (filtered.isEmpty)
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
                      child: const Text('📭', style: TextStyle(fontSize: 32)),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.postingsEmptyTitle,
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.postingsEmptyHint,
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
                children: filtered.map((p) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PostingCard(posting: p),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _PostingCard extends StatelessWidget {
  const _PostingCard({required this.posting});
  final Posting posting;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    final meta = postingStatusMeta(context, posting.status);
    return GestureDetector(
      onTap: () => context.push('/corporate/postings/${posting.id}'),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.card,
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.sm(c),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: meta.dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            meta.label,
                            style: TextStyle(
                              color: c.foreground,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '• ${posting.postedAt}',
                            style: TextStyle(
                              color: c.mutedForeground,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        posting.title,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${posting.department} • ${posting.location} • ${posting.type}',
                        style: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final removed = await showManagePostingSheet(
                      context,
                      postingId: posting.id,
                    );
                    if (removed && context.mounted) {
                      /* liste provider ile güncellenir */
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      LucideIcons.ellipsisVertical,
                      size: 16,
                      color: c.mutedForeground,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _miniStat(
                    c,
                    s.postingsMiniApplicants,
                    '${posting.applicants}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _miniStat(c, s.postingsMiniViews, '${posting.views}'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _miniStat(
                    c,
                    s.postingsMiniToday,
                    '+${posting.newToday}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  s.postingsViewCandidates,
                  style: TextStyle(
                    color: c.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(LucideIcons.chevronRight, size: 12, color: c.accent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(AppColors c, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: c.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: c.foreground,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: TextStyle(color: c.mutedForeground, fontSize: 10)),
        ],
      ),
    );
  }
}
