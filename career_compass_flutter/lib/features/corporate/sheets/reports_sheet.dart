import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/check_in.dart';
import '../../../data/models/job.dart';
import '../../../data/providers/check_ins_provider.dart';
import '../../../data/providers/mock_data.dart';
import '../../../data/providers/profile_provider.dart';
import '../../../l10n/app_strings.dart';

Future<void> showReportsSheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _ReportsSheet());

enum _RepTab { all, checkIn, checkOut, active }

class _ReportEntry {
  const _ReportEntry({
    required this.record,
    required this.application,
    required this.job,
    required this.candidateName,
    required this.candidateLetter,
    required this.isInside,
  });

  final CheckInRecord record;
  final Application? application;
  final Job? job;
  final String candidateName;
  final String candidateLetter;
  final bool isInside;
}

class _ReportsSheet extends ConsumerStatefulWidget {
  const _ReportsSheet();

  @override
  ConsumerState<_ReportsSheet> createState() => _ReportsSheetState();
}

class _ReportsSheetState extends ConsumerState<_ReportsSheet> {
  _RepTab _tab = _RepTab.all;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final records = ref.watch(checkInsProvider);
    final apps = ref.watch(applicationsProvider);
    final jobs = ref.watch(jobsProvider);
    final me = ref.watch(profileProvider);

    final sortedRecords = [...records]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final lastTypeByApp = <String, CheckType>{};
    for (final r in records) {
      final prev = lastTypeByApp[r.applicationId];
      // checkInsProvider zaten sıralı eklendiği varsayılıyor; yine de
      // en son timestamp'e göre güncelliyoruz.
      if (prev == null) {
        lastTypeByApp[r.applicationId] = r.type;
      } else {
        final last = records
            .where((x) => x.applicationId == r.applicationId)
            .reduce((a, b) => a.timestamp.isAfter(b.timestamp) ? a : b);
        lastTypeByApp[r.applicationId] = last.type;
      }
    }

    final entries = sortedRecords.map((r) {
      final app = apps.where((a) => a.id == r.applicationId).firstOrNull;
      final job = app == null
          ? null
          : jobs.where((j) => j.id == app.jobId).firstOrNull;
      final isInside = lastTypeByApp[r.applicationId] == CheckType.checkIn;
      return _ReportEntry(
        record: r,
        application: app,
        job: job,
        candidateName: me.name,
        candidateLetter: me.avatarLetter,
        isInside: isInside,
      );
    }).toList();

    final totalCount = records.length;
    final today = DateTime.now();
    final todayCount = records
        .where(
          (r) =>
              r.timestamp.year == today.year &&
              r.timestamp.month == today.month &&
              r.timestamp.day == today.day,
        )
        .length;
    final activeCount = lastTypeByApp.values
        .where((t) => t == CheckType.checkIn)
        .length;

    final filtered = entries.where((e) {
      switch (_tab) {
        case _RepTab.all:
          return true;
        case _RepTab.checkIn:
          return e.record.type == CheckType.checkIn;
        case _RepTab.checkOut:
          return e.record.type == CheckType.checkOut;
        case _RepTab.active:
          return e.isInside && e.record.type == CheckType.checkIn;
      }
    }).toList();

    // Active sekmesinde her başvurunun yalnızca en son check-in kaydı kalsın.
    final List<_ReportEntry> visible;
    if (_tab == _RepTab.active) {
      final seen = <String>{};
      visible = [
        for (final e in filtered)
          if (seen.add(e.record.applicationId)) e,
      ];
    } else {
      visible = filtered;
    }

    return SheetScaffold(
      title: s.reportsTitle,
      subtitle: s.reportsSubtitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SummaryCard(
              total: totalCount,
              active: activeCount,
              today: todayCount,
            ),
            const SizedBox(height: 18),
            _TabBar(value: _tab, onChanged: (v) => setState(() => _tab = v)),
            const SizedBox(height: 16),
            if (visible.isEmpty)
              _Empty(title: s.reportsEmpty, hint: s.reportsEmptyHint)
            else
              ...visible.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ReportRow(entry: e),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.active,
    required this.today,
  });

  final int total;
  final int active;
  final int today;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.primary(c),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  s.reportsTitle.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(
                LucideIcons.fileChartColumn,
                size: 18,
                color: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(value: total, label: s.reportsSummaryTotal),
              ),
              _Divider(),
              Expanded(
                child: _SummaryItem(
                  value: active,
                  label: s.reportsSummaryActive,
                ),
              ),
              _Divider(),
              Expanded(
                child: _SummaryItem(value: today, label: s.reportsSummaryToday),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: Colors.white.withValues(alpha: 0.18),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.value, required this.onChanged});
  final _RepTab value;
  final ValueChanged<_RepTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    final tabs = <(_RepTab, String)>[
      (_RepTab.all, s.reportsTabAll),
      (_RepTab.checkIn, s.reportsTabIn),
      (_RepTab.checkOut, s.reportsTabOut),
      (_RepTab.active, s.reportsTabActive),
    ];
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final t = tabs[i];
          final active = t.$1 == value;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(t.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? c.primary : c.secondary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                t.$2,
                style: TextStyle(
                  color: active ? c.primaryForeground : c.secondaryForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.entry});
  final _ReportEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    final isIn = entry.record.type == CheckType.checkIn;
    final tagColor = isIn ? c.success : c.warning;
    final tagBg = tagColor.withValues(alpha: 0.12);
    final tagLabel = isIn ? s.reportsRowIn : s.reportsRowOut;
    final secondary = entry.job != null
        ? '${entry.job!.title} · ${entry.job!.company}'
        : (entry.application?.qrCode ?? s.reportsRowUnknownApp);
    final ts = entry.record.timestamp;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppGradients.primary(c),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              entry.candidateLetter.isEmpty
                  ? '?'
                  : entry.candidateLetter.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.candidateName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (entry.isInside && isIn)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          s.reportsRowInActive,
                          style: TextStyle(
                            color: c.success,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  secondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.mutedForeground, fontSize: 11.5),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(LucideIcons.clock, size: 11, color: c.mutedForeground),
                    const SizedBox(width: 4),
                    Text(
                      _formatTimestamp(ts),
                      style: TextStyle(color: c.mutedForeground, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: tagBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isIn ? LucideIcons.logIn : LucideIcons.logOut,
                  size: 11,
                  color: tagColor,
                ),
                const SizedBox(width: 4),
                Text(
                  tagLabel,
                  style: TextStyle(
                    color: tagColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.hint});
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.muted,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(
              LucideIcons.fileChartColumn,
              size: 18,
              color: c.mutedForeground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: TextStyle(
                    color: c.mutedForeground,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatTimestamp(DateTime t) {
  final now = DateTime.now();
  final isSameDay =
      t.year == now.year && t.month == now.month && t.day == now.day;
  String two(int v) => v.toString().padLeft(2, '0');
  final hh = two(t.hour);
  final mm = two(t.minute);
  if (isSameDay) {
    return '$hh:$mm';
  }
  return '${two(t.day)}.${two(t.month)}.${t.year} · $hh:$mm';
}
