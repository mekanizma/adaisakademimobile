import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_shadows.dart';
import '../../data/models/corporate.dart';
import '../../data/providers/auth_session_provider.dart';
import '../../data/providers/company_profile_provider.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/status_meta.dart';
import '../../l10n/app_strings.dart';
import '../individual/sheets/notifications_sheet.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final postings = ref.watch(postingsProvider);
    final candidates = ref.watch(candidatesProvider);
    final stats = ref.watch(weeklyStatsProvider);
    final session = ref.watch(authSessionProvider);
    final greetingName = (session.firstName ?? '').trim().isEmpty
        ? '—'
        : session.firstName!.trim();
    final companyProfile = ref.watch(companyProfileProvider);
    final companyName = companyProfile.name.trim().isEmpty
        ? '—'
        : companyProfile.name.trim();
    final companyInitial = companyName == '—' ? '?' : companyName[0].toUpperCase();
    final totalApplicants = postings.fold<int>(0, (s, p) => s + p.applicants);
    final totalViews = postings.fold<int>(0, (s, p) => s + p.views);
    final activePostings = postings
        .where((p) => p.status.name == 'active')
        .length;
    final maxV = stats.map((s) => s.value).reduce((a, b) => a > b ? a : b);
    final recentCandidates = candidates.take(4).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 80),
            decoration: BoxDecoration(
              gradient: AppGradients.primary(c),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        companyInitial,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.dashTitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          companyName,
                          style: TextStyle(
                            color: c.primaryForeground,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _hdrIcon(
                      LucideIcons.messageSquare,
                      c.accent,
                      c,
                      onTap: () => _openCorpInbox(context),
                    ),
                    const SizedBox(width: 8),
                    _hdrIcon(
                      LucideIcons.bell,
                      c.warning,
                      c,
                      onTap: () => showNotificationsSheet(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  '${s.dashGreeting}, $greetingName',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.dashSubtitle,
                  style: TextStyle(
                    color: c.primaryForeground,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          c,
                          LucideIcons.users,
                          '$totalApplicants',
                          s.dashKpiApplicants,
                          '+18%',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _statCard(
                          c,
                          LucideIcons.eye,
                          _formatNumber(totalViews),
                          s.dashKpiViews,
                          '+24%',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _statCard(
                          c,
                          LucideIcons.trendingUp,
                          '$activePostings',
                          s.dashKpiActive,
                          '+2',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.card,
                      border: Border.all(color: c.border),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppShadows.soft(c),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.dashWeeklyTitle,
                                  style: TextStyle(
                                    color: c.foreground,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.dashWeeklyRange,
                                  style: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _openWeeklyDetail(
                                context,
                                ref,
                                stats,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    s.dashDetail,
                                    style: TextStyle(
                                      color: c.accent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    LucideIcons.arrowUpRight,
                                    size: 12,
                                    color: c.accent,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 128,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(stats.length, (i) {
                              final st = stats[i];
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: i == 0 || i == stats.length - 1
                                        ? 0
                                        : 4,
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.bottomCenter,
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 480,
                                            ),
                                            curve: const Cubic(0.4, 0, 0.2, 1),
                                            height: (st.value / maxV) * 110,
                                            decoration: BoxDecoration(
                                              gradient: i == 3
                                                  ? AppGradients.accent(c)
                                                  : null,
                                              color: i == 3
                                                  ? null
                                                  : c.secondary,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        st.day,
                                        style: TextStyle(
                                          color: c.mutedForeground,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    s.dashQuick,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push('/corporate/postings/new'),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: AppGradients.accent(c),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: AppShadows.soft(c),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  LucideIcons.plus,
                                  size: 20,
                                  color: c.accentForeground,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  s.dashQuickNew,
                                  style: TextStyle(
                                    color: c.accentForeground,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  s.dashQuickNewDesc,
                                  style: TextStyle(
                                    color: c.accentForeground.withValues(
                                      alpha: 0.8,
                                    ),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.go(
                            '/corporate/operations',
                            extra: const {'tab': 'candidates'},
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: c.card,
                              border: Border.all(color: c.border),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  LucideIcons.users,
                                  size: 20,
                                  color: c.primary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  s.dashQuickCandidates,
                                  style: TextStyle(
                                    color: c.foreground,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  s.dashQuickCandidatesDesc,
                                  style: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        s.dashRecentCandidates,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => context.go(
                          '/corporate/operations',
                          extra: const {'tab': 'candidates'},
                        ),
                        child: Text(
                          s.all,
                          style: TextStyle(
                            color: c.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...recentCandidates.map((cand) {
                    final p = postings
                        .where((x) => x.id == cand.postingId)
                        .firstOrNull;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () =>
                            context.push('/corporate/candidates/${cand.id}'),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.card,
                            border: Border.all(color: c.border),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: AppShadows.sm(c),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: cand.bg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  cand.avatar,
                                  style: TextStyle(
                                    color: cand.fg,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cand.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: c.foreground,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      p?.title ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: c.mutedForeground,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.accent.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '%${cand.matchScore}',
                                      style: TextStyle(
                                        color: c.accent,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    cand.appliedAt,
                                    style: TextStyle(
                                      color: c.mutedForeground,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        s.dashActivePostings,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => context.go('/corporate/postings'),
                        child: Text(
                          s.all,
                          style: TextStyle(
                            color: c.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...postings.where((p) => p.status.name == 'active').map((p) {
                    final meta = postingStatusMeta(context, p.status);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () =>
                            context.push('/corporate/postings/${p.id}'),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.title,
                                          style: TextStyle(
                                            color: c.foreground,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${p.department} • ${p.location}',
                                          style: TextStyle(
                                            color: c.mutedForeground,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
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
                                      const SizedBox(width: 6),
                                      Text(
                                        meta.label,
                                        style: TextStyle(
                                          color: c.foreground,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '${p.applicants}',
                                          style: TextStyle(
                                            color: c.foreground,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' ${s.jobApplicantsSuffix}',
                                          style: TextStyle(
                                            color: c.mutedForeground,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '${p.views}',
                                          style: TextStyle(
                                            color: c.foreground,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' ${s.dashViewsSuffix}',
                                          style: TextStyle(
                                            color: c.mutedForeground,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  if (p.newToday > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.success.withValues(
                                          alpha: 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        s.dashNewSuffix(p.newToday),
                                        style: TextStyle(
                                          color: c.success,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    AppColors c,
    IconData icon,
    String value,
    String label,
    String trend,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: c.accent),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: c.foreground,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: c.mutedForeground, fontSize: 10),
                ),
              ),
              Text(
                trend,
                style: TextStyle(
                  color: c.success,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hdrIcon(
    IconData icon,
    Color dotColor,
    AppColors c, {
    VoidCallback? onTap,
  }) {
    final child = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: c.primaryForeground),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              border: Border.all(color: c.primary, width: 2),
            ),
          ),
        ),
      ],
    );
    if (onTap == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: child,
    );
  }

  void _openCorpInbox(BuildContext context) {
    final loc = AppStrings.of(context);
    final col = context.c;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: col.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.corpInboxTitle,
                style: TextStyle(
                  color: col.foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                dense: true,
                title: Text(
                  loc.corpInboxMock1,
                  style: TextStyle(color: col.foreground, fontSize: 14),
                ),
              ),
              ListTile(
                dense: true,
                title: Text(
                  loc.corpInboxMock2,
                  style: TextStyle(color: col.foreground, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openWeeklyDetail(
    BuildContext context,
    WidgetRef ref,
    List<WeeklyStat> stats,
  ) {
    final loc = AppStrings.of(context);
    final c = context.c;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                loc.corpWeeklyDetailTitle,
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ...stats.map(
                (st) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    loc.corpWeeklyLine(st.day, st.value),
                    style: TextStyle(color: c.mutedForeground, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.go('/corporate/postings');
                  },
                  child: Text(loc.postingsTitle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatNumber(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i != 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
