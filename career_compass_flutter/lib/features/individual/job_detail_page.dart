import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_shell.dart';
import '../../data/models/job.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/saved_jobs_provider.dart';
import '../../l10n/app_strings.dart';

enum _JobTab { about, company }

class JobDetailPage extends ConsumerStatefulWidget {
  const JobDetailPage({super.key, required this.id});
  final String id;
  @override
  ConsumerState<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends ConsumerState<JobDetailPage> {
  _JobTab _tab = _JobTab.about;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = context.c;
    final job = ref
        .watch(jobsProvider)
        .where((j) => j.id == widget.id)
        .firstOrNull;

    if (job == null) {
      return AppShell(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.jobNotFound,
                style: TextStyle(
                  color: c.foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => context.go('/home'),
                child: Text(
                  s.jobNotFoundCta,
                  style: TextStyle(color: c.accent, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final apps = ref.watch(applicationsProvider);
    final saved = ref.watch(savedJobIdsProvider).contains(job.id);
    final existing = apps.where((a) => a.jobId == job.id).firstOrNull;
    final hasApplied = existing != null;
    final ctaLabel = hasApplied
        ? _statusLabel(s, existing.status)
        : s.jobApplyCta;

    return AppShell(
      bottomFloating: Container(
        decoration: BoxDecoration(
          color: c.card.withValues(alpha: 0.95),
          border: Border(top: BorderSide(color: c.border)),
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.jobSalaryRange,
                  style: TextStyle(color: c.mutedForeground, fontSize: 11),
                ),
                Text(
                  job.salary,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                variant: hasApplied
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.hero,
                size: AppButtonSize.lg,
                label: ctaLabel,
                disabled: hasApplied,
                onPressed: hasApplied
                    ? null
                    : () {
                        ref.read(applicationsProvider.notifier).add(job.id);
                        AppToast.success(context, s.jobApplyToast);
                      },
              ),
            ),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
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
                  const Spacer(),
                  Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: c.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      LucideIcons.share2,
                      size: 16,
                      color: c.foreground,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => ref.read(savedJobIdsProvider.notifier).toggle(job.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: saved ? c.primary : null,
                        border: Border.all(
                          color: saved ? c.primary : c.border,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LucideIcons.bookmark,
                        size: 16,
                        color: saved ? c.primaryForeground : c.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: job.logoBg,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppShadows.soft(c),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      job.logo,
                      style: TextStyle(
                        color: job.logoFg,
                        fontWeight: FontWeight.w700,
                        fontSize: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    job.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${job.company} • ${job.location}',
                    style: TextStyle(color: c.mutedForeground, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _statBox(Icons.business_outlined, job.type),
                      const SizedBox(width: 8),
                      _statBox2(
                        LucideIcons.users,
                        '${job.applicants} ${s.jobApplicantsSuffix}',
                      ),
                      const SizedBox(width: 8),
                      _statBox2(LucideIcons.calendar, job.postedAt),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.secondary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: _JobTab.values.map((t) {
                    final active = _tab == t;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _tab = t),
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
                            t == _JobTab.about
                                ? AppStrings.of(context).jobTabAbout
                                : AppStrings.of(context).jobTabCompany,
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
            if (_tab == _JobTab.about)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section(c, s.jobAbout),
                    Text(
                      job.description,
                      style: TextStyle(
                        color: c.mutedForeground,
                        fontSize: 14,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _section(c, s.jobResponsibilities),
                    ...job.responsibilities.map((r) => _bullet(c, r)),
                    const SizedBox(height: 24),
                    _section(c, s.jobRequirements),
                    ...job.requirements.map((r) => _bullet(c, r)),
                    const SizedBox(height: 24),
                    _section(c, s.jobSkills),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: job.tags
                          .map(
                            (t) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: c.accent.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                t,
                                style: TextStyle(
                                  color: c.accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: job.logoBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              job.logo,
                              style: TextStyle(
                                color: job.logoFg,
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
                                  job.company,
                                  style: TextStyle(
                                    color: c.foreground,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      LucideIcons.mapPin,
                                      size: 12,
                                      color: c.mutedForeground,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      job.location,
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
                      const SizedBox(height: 12),
                      Text(
                        '${job.company}, alanında lider, kullanıcı odaklı ürünler geliştiren global bir teknoloji şirketidir.',
                        style: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(IconData icon, String label) {
    final c = context.c;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.secondary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: c.mutedForeground),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.foreground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox2(IconData icon, String label) => _statBox(icon, label);

  Widget _section(AppColors c, String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: TextStyle(
        color: c.foreground,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _bullet(AppColors c, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(LucideIcons.check, size: 16, color: c.success),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: c.mutedForeground,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

String _statusLabel(AppStrings s, AppStatus status) {
  switch (status) {
    case AppStatus.pending:
      return s.jobAppliedPending;
    case AppStatus.reviewed:
      return s.jobAppliedReviewed;
    case AppStatus.interview:
      return s.jobAppliedInterview;
    case AppStatus.offer:
      return s.jobAppliedOffer;
    case AppStatus.rejected:
      return s.jobAppliedRejected;
  }
}
