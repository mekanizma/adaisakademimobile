import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';

class _NavTab {
  const _NavTab({
    required this.path,
    required this.icon,
    required this.label,
    this.exact = false,
  });
  final String path;
  final IconData icon;
  final String label;
  final bool exact;
}

List<_NavTab> _individualTabsFor(BuildContext context) {
  final t = AppStrings.of(context);
  return [
    _NavTab(path: '/home', icon: LucideIcons.house, label: t.navHome),
    _NavTab(path: '/search', icon: LucideIcons.briefcase, label: t.navJobs),
    _NavTab(
      path: '/applications',
      icon: LucideIcons.fileText,
      label: t.navApplications,
    ),
    _NavTab(path: '/checkin', icon: LucideIcons.qrCode, label: t.navCheckIn),
  ];
}

List<_NavTab> _corporateTabsFor(BuildContext context) {
  final t = AppStrings.of(context);
  return [
    _NavTab(
      path: '/corporate',
      icon: LucideIcons.layoutDashboard,
      label: t.navPanel,
      exact: true,
    ),
    _NavTab(
      path: '/corporate/postings',
      icon: LucideIcons.briefcase,
      label: t.navPostings,
    ),
    _NavTab(
      path: '/corporate/operations',
      icon: LucideIcons.scanQrCode,
      label: t.navOperations,
    ),
    _NavTab(
      path: '/corporate/company',
      icon: LucideIcons.building2,
      label: t.navCompany,
    ),
  ];
}

class IndividualBottomNav extends StatelessWidget {
  const IndividualBottomNav({super.key});
  @override
  Widget build(BuildContext context) =>
      _BottomNav(tabs: _individualTabsFor(context));
}

class CorporateBottomNav extends StatelessWidget {
  const CorporateBottomNav({super.key});
  @override
  Widget build(BuildContext context) =>
      _BottomNav(tabs: _corporateTabsFor(context));
}

class _BottomNav extends StatefulWidget {
  const _BottomNav({required this.tabs});
  final List<_NavTab> tabs;

  @override
  State<_BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<_BottomNav> {
  DateTime? _lastTapAt;

  bool _canNavigateNow() {
    final now = DateTime.now();
    final last = _lastTapAt;
    if (last != null && now.difference(last).inMilliseconds < 280) {
      return false;
    }
    _lastTapAt = now;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final pathname = GoRouterState.of(context).uri.path;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: c.card.withValues(alpha: 0.9),
        border: Border(top: BorderSide(color: c.border)),
      ),
      padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + bottomInset),
      child: Row(
        children: widget.tabs.map((t) {
          final active = t.exact
              ? pathname == t.path
              : pathname.startsWith(t.path);
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (active) return;
                if (!_canNavigateNow()) return;
                context.go(t.path);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 36,
                      width: 48,
                      decoration: BoxDecoration(
                        color: active
                            ? c.accent.withValues(alpha: 0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 220),
                        scale: active ? 1.1 : 1,
                        child: Icon(
                          t.icon,
                          size: 20,
                          color: active ? c.accent : c.mutedForeground,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: active ? c.foreground : c.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
