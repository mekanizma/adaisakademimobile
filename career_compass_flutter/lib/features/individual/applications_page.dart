import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/widgets/job_card.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/saved_jobs_provider.dart';
import '../../data/providers/status_meta.dart';
import '../../l10n/app_strings.dart';

enum _Tab { active, saved }

class ApplicationsPage extends ConsumerStatefulWidget {
  const ApplicationsPage({super.key});
  @override
  ConsumerState<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends ConsumerState<ApplicationsPage> {
  _Tab _tab = _Tab.active;
  static const int _pageSize = 8;
  int _activePage = 1;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = context.c;
    final apps = ref.watch(applicationsProvider);
    final jobs = ref.watch(jobsProvider);
    final savedJobs = ref.watch(savedJobsProvider);
    final visibleCount = (_activePage * _pageSize).clamp(0, apps.length);
    final pagedApps = apps.take(visibleCount).toList();
    final hasMoreActive = pagedApps.length < apps.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.applicationsTitle,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.applicationsSubtitle,
                  style: TextStyle(color: c.mutedForeground, fontSize: 14),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: _Tab.values.map((tab) {
                  final active = _tab == tab;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() {
                        _tab = tab;
                        if (tab == _Tab.active) _activePage = 1;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 40,
                        decoration: BoxDecoration(
                          color: active ? c.card : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: active ? AppShadows.sm(c) : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          switch (tab) {
                            _Tab.active => s.applicationsTabActive,
                            _Tab.saved => s.applicationsTabSaved,
                          },
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: active ? c.foreground : c.mutedForeground,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_tab == _Tab.active)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  ...pagedApps.map((a) {
                    final job = jobs.where((j) => j.id == a.jobId).firstOrNull;
                    final meta = appStatusMeta(context, a.status);
                    final title = job?.title ?? 'Ilan #${a.jobId}';
                    final subtitle = job == null
                        ? 'Ilan detayi su an alinamiyor'
                        : '${job.company} • ${job.location}';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: job == null
                            ? null
                            : () => context.push('/job/${job.id}'),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: c.card,
                            border: Border.all(color: c.border),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: AppShadows.sm(c),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: job?.logoBg ?? c.muted,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  job?.logo ?? '•',
                                  style: TextStyle(
                                    color: job?.logoFg ?? c.mutedForeground,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: c.foreground,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      style: TextStyle(
                                        color: c.mutedForeground,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: meta.bg,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            meta.label,
                                            style: TextStyle(
                                              color: meta.fg,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          a.appliedAt,
                                          style: TextStyle(
                                            color: c.mutedForeground,
                                            fontSize: 12,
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
                    );
                  }),
                  if (hasMoreActive)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: TextButton(
                        onPressed: () => setState(() => _activePage += 1),
                        child: const Text('Daha fazla yukle'),
                      ),
                    ),
                ],
              ),
            )
          else if (_tab == _Tab.saved && savedJobs.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: savedJobs
                    .map(
                      (j) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: JobCard(job: j),
                      ),
                    )
                    .toList(),
              ),
            )
          else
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
                      child: Text(
                        '🔖',
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.applicationsEmptySaved,
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.applicationsEmptyHint,
                      style: TextStyle(color: c.mutedForeground, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
