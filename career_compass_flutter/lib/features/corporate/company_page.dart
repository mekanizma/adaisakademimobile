import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../data/models/company_profile.dart';
import '../../data/providers/company_profile_provider.dart';
import '../../l10n/app_strings.dart';
import '../../data/models/check_in.dart';
import '../../data/providers/check_ins_provider.dart';
import 'sheets/billing_sheet.dart';
import 'sheets/company_public_page_sheet.dart';
import 'sheets/corporate_settings_sheet.dart';
import 'sheets/edit_company_profile_sheet.dart';
import 'sheets/reports_sheet.dart';
import 'sheets/security_sheet.dart';
import 'sheets/team_members_sheet.dart';

int _activeCheckInCount(List<CheckInRecord> records) {
  final lastByApp = <String, CheckInRecord>{};
  for (final r in records) {
    final prev = lastByApp[r.applicationId];
    if (prev == null || r.timestamp.isAfter(prev.timestamp)) {
      lastByApp[r.applicationId] = r;
    }
  }
  return lastByApp.values.where((r) => r.type == CheckType.checkIn).length;
}

class _Menu {
  const _Menu({
    required this.icon,
    required this.label,
    required this.desc,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String desc;
  final void Function(BuildContext) onTap;
}

class CompanyPage extends ConsumerWidget {
  const CompanyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final profile = ref.watch(companyProfileProvider);
    final billing = profile.billing;
    final stats = [
      (s.companyStatsActive, '${profile.activeListings}'),
      (s.companyStatsTotal, profile.totalCandidates),
      (s.companyStatsEmployees, '${profile.employeeCount}'),
    ];
    final now = DateTime.now();
    final periodCount = billing.acceptedCandidates.where((ac) {
      if (billing.period == BillingPeriod.monthly) {
        return ac.acceptedAt.year == now.year &&
            ac.acceptedAt.month == now.month;
      }
      return ac.acceptedAt.year == now.year &&
          ac.acceptedAt.month == now.month &&
          ac.acceptedAt.day == now.day;
    }).length;
    final periodLabel = billing.period == BillingPeriod.monthly
        ? s.companyPeriodMonthly
        : s.companyPeriodDaily;
    final checkInRecords = ref.watch(checkInsProvider);
    final activeCheckInCount = _activeCheckInCount(checkInRecords);

    final menu = <_Menu>[
      _Menu(
        icon: LucideIcons.users,
        label: s.companyMenuTeam,
        desc: s.companyMenuTeamDesc(profile.team.length),
        onTap: showTeamMembersSheet,
      ),
      _Menu(
        icon: LucideIcons.creditCard,
        label: s.companyMenuBilling,
        desc: s.companyMenuBillingDesc(periodCount, periodLabel),
        onTap: showBillingSheet,
      ),
      _Menu(
        icon: LucideIcons.fileChartColumn,
        label: s.companyMenuReports,
        desc: s.companyMenuReportsDesc(
          checkInRecords.length,
          activeCheckInCount,
        ),
        onTap: showReportsSheet,
      ),
      _Menu(
        icon: LucideIcons.globe,
        label: s.companyMenuPage,
        desc: s.companyMenuPageDesc,
        onTap: showCompanyPublicPageSheet,
      ),
      _Menu(
        icon: LucideIcons.shield,
        label: s.companyMenuSecurity,
        desc: profile.security.twoFactorEnabled
            ? s.companyMenuSecurityOn
            : s.companyMenuSecurityOff,
        onTap: showSecuritySheet,
      ),
      _Menu(
        icon: LucideIcons.settings,
        label: s.companyMenuSettings,
        desc: s.companyMenuSettingsDesc,
        onTap: showCorporateSettingsSheet,
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 128,
                decoration: BoxDecoration(gradient: AppGradients.primary(c)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: c.border),
                    boxShadow: AppShadows.soft(c),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -48),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _LogoWithBadge(
                              letter: profile.logoLetter,
                              path: profile.logoPath,
                            ),
                            const Spacer(),
                            const _EditCompanyButton(),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: TextStyle(
                                color: c.foreground,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${profile.industry} · ${profile.employeeRange}',
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.building2,
                                  size: 12,
                                  color: c.mutedForeground,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    profile.locations,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: c.mutedForeground,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: List.generate(stats.length, (i) {
                                final s = stats[i];
                                final isLast = i == stats.length - 1;
                                return Expanded(
                                  child: Container(
                                    margin: EdgeInsets.only(
                                      right: isLast ? 0 : 8,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: c.secondary,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          s.$2,
                                          style: TextStyle(
                                            color: c.foreground,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          s.$1,
                                          style: TextStyle(
                                            color: c.mutedForeground,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Transform.translate(
            offset: const Offset(0, -56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      children: List.generate(menu.length, (i) {
                        final m = menu[i];
                        final isLast = i == menu.length - 1;
                        return Container(
                          decoration: BoxDecoration(
                            border: isLast
                                ? null
                                : Border(bottom: BorderSide(color: c.border)),
                          ),
                          child: _MenuRow(menu: m),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.go('/login'),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: c.destructive.withValues(alpha: 0.2),
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.logOut,
                            size: 16,
                            color: c.destructive,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s.companyLogout,
                            style: TextStyle(
                              color: c.destructive,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppLogo(size: 14, color: c.mutedForeground),
                        const SizedBox(width: 6),
                        Text(
                          'Ada İş Akademi Business · v1.0.0',
                          style: TextStyle(
                            color: c.mutedForeground,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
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

class _LogoWithBadge extends StatefulWidget {
  const _LogoWithBadge({required this.letter, required this.path});
  final String letter;
  final String? path;

  @override
  State<_LogoWithBadge> createState() => _LogoWithBadgeState();
}

class _LogoWithBadgeState extends State<_LogoWithBadge> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () => showEditCompanyProfileSheet(context),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        scale: _pressed ? 0.96 : 1,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppShadows.elegant(c),
              ),
              child: ProfileAvatar(
                size: 80,
                letter: widget.letter,
                path: widget.path,
                borderRadius: BorderRadius.circular(20),
                fontSize: 28,
                borderColor: c.card,
                borderWidth: 4,
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.card, width: 3),
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.camera,
                  size: 12,
                  color: c.primaryForeground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditCompanyButton extends StatefulWidget {
  const _EditCompanyButton();

  @override
  State<_EditCompanyButton> createState() => _EditCompanyButtonState();
}

class _EditCompanyButtonState extends State<_EditCompanyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () => showEditCompanyProfileSheet(context),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        curve: const Cubic(0.4, 0, 0.2, 1),
        scale: _pressed ? 0.97 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _pressed ? c.secondary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.pen, size: 12, color: c.foreground),
              const SizedBox(width: 6),
              Text(
                s.companyEditProfile,
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatefulWidget {
  const _MenuRow({required this.menu});
  final _Menu menu;

  @override
  State<_MenuRow> createState() => _MenuRowState();
}

class _MenuRowState extends State<_MenuRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () => widget.menu.onTap(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _pressed ? c.secondary : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.menu.icon, size: 16, color: c.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.menu.label,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    widget.menu.desc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.mutedForeground, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 16, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}
