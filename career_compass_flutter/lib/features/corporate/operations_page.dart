import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_shadows.dart';
import '../../data/models/corporate.dart';
import '../../data/models/shift.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/shifts_provider.dart';
import '../../l10n/app_strings.dart';
import 'candidates_page.dart';

class OperationsPage extends ConsumerStatefulWidget {
  const OperationsPage({super.key, this.initialTab});

  /// 'qr' veya 'candidates'. Null ise 'qr'.
  final String? initialTab;

  @override
  ConsumerState<OperationsPage> createState() => _OperationsPageState();
}

class _OperationsPageState extends ConsumerState<OperationsPage> {
  late String _tab;
  String? _postingId;
  String? _shiftId;
  late int _tokenSeed;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab == 'candidates' ? 'candidates' : 'qr';
    _tokenSeed = DateTime.now().hour;
  }

  void _refreshToken() => setState(() => _tokenSeed += 1);

  void _selectPosting(String id) {
    final shifts = ref.read(shiftsProvider.notifier).forPosting(id);
    final active = ref.read(shiftsProvider.notifier).activeShiftFor(id);
    setState(() {
      _postingId = id;
      _shiftId = active?.id ?? (shifts.isNotEmpty ? shifts.first.id : null);
    });
  }

  String _qrPayload(String postingId, String shiftId) =>
      'ADA-OPS-$postingId-$shiftId-${_tokenSeed.toRadixString(36).toUpperCase()}';

  void _openFullscreenQr(String payload) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) {
        final loc = AppStrings.of(ctx);
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrImageView(
                  data: payload,
                  version: QrVersions.auto,
                  size: 320,
                  gapless: false,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 12),
                Text(
                  payload,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: Container(
                    height: 44,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      loc.close,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    final postings = ref.watch(postingsProvider);
    final shifts = ref.watch(shiftsProvider);
    final activePostings = postings
        .where((p) => p.status == PostingStatus.active)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.opsTitle,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.opsSubtitle,
                  style: TextStyle(color: c.mutedForeground, fontSize: 14),
                ),
                const SizedBox(height: 16),
                _SegmentControl(
                  value: _tab,
                  options: [
                    ('qr', s.opsTabQr),
                    ('candidates', s.opsTabCandidates),
                  ],
                  onChanged: (v) => setState(() => _tab = v),
                ),
              ],
            ),
          ),
          if (_tab == 'qr')
            _QrPanel(
              c: c,
              s: s,
              postings: activePostings,
              shifts: shifts,
              postingId: _postingId,
              shiftId: _shiftId,
              onSelectPosting: _selectPosting,
              onSelectShift: (id) => setState(() => _shiftId = id),
              onRefresh: _refreshToken,
              onFullscreen: _openFullscreenQr,
              payloadBuilder: _qrPayload,
            )
          else
            const CandidatesPage(embedded: true),
        ],
      ),
    );
  }
}

class _SegmentControl extends StatelessWidget {
  const _SegmentControl({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.secondary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: options.map((o) {
          final selected = value == o.$1;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(o.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? c.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  o.$2,
                  style: TextStyle(
                    color: selected ? c.foreground : c.mutedForeground,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _QrPanel extends StatelessWidget {
  const _QrPanel({
    required this.c,
    required this.s,
    required this.postings,
    required this.shifts,
    required this.postingId,
    required this.shiftId,
    required this.onSelectPosting,
    required this.onSelectShift,
    required this.onRefresh,
    required this.onFullscreen,
    required this.payloadBuilder,
  });

  final AppColors c;
  final AppStrings s;
  final List<Posting> postings;
  final List<Shift> shifts;
  final String? postingId;
  final String? shiftId;
  final ValueChanged<String> onSelectPosting;
  final ValueChanged<String> onSelectShift;
  final VoidCallback onRefresh;
  final ValueChanged<String> onFullscreen;
  final String Function(String, String) payloadBuilder;

  @override
  Widget build(BuildContext context) {
    final selectedPosting = postingId == null
        ? null
        : postings.where((p) => p.id == postingId).firstOrNull;
    final postingShifts = postingId == null
        ? const <Shift>[]
        : shifts.where((sh) => sh.postingId == postingId).toList();
    final selectedShift = shiftId == null
        ? null
        : postingShifts.where((sh) => sh.id == shiftId).firstOrNull;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(s.opsPostingLabel),
          const SizedBox(height: 8),
          if (postings.isEmpty)
            _EmptyHint(text: s.opsPostingEmpty)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: postings
                  .map(
                    (p) => _PostingChip(
                      posting: p,
                      selected: p.id == postingId,
                      onTap: () => onSelectPosting(p.id),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 20),
          _SectionLabel(s.opsShiftLabel),
          const SizedBox(height: 8),
          if (postingId == null)
            _EmptyHint(text: s.opsQrSelectFirst)
          else if (postingShifts.isEmpty)
            _EmptyHint(text: s.opsShiftEmpty)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: postingShifts.map((sh) {
                final isActive = _isLive(sh);
                return _ShiftChip(
                  shift: sh,
                  selected: sh.id == shiftId,
                  active: isActive,
                  activeLabel: s.opsShiftActive,
                  onTap: () => onSelectShift(sh.id),
                );
              }).toList(),
            ),
          const SizedBox(height: 24),
          _QrCard(
            posting: selectedPosting,
            shift: selectedShift,
            onRefresh: onRefresh,
            onFullscreen: onFullscreen,
            payloadBuilder: payloadBuilder,
            refreshLabel: s.opsQrRefresh,
            fullscreenLabel: s.opsQrFullscreen,
            footerLabel: s.opsQrFooter,
            selectFirstLabel: s.opsQrSelectFirst,
          ),
        ],
      ),
    );
  }

  bool _isLive(Shift sh) {
    final now = DateTime.now();
    final m = now.hour * 60 + now.minute;
    return sh.containsMinute(m);
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Text(
      text,
      style: TextStyle(
        color: c.mutedForeground,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.secondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Text(
        text,
        style: TextStyle(color: c.mutedForeground, fontSize: 13),
      ),
    );
  }
}

class _PostingChip extends StatelessWidget {
  const _PostingChip({
    required this.posting,
    required this.selected,
    required this.onTap,
  });
  final Posting posting;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.card,
          border: Border.all(color: selected ? c.primary : c.border),
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected ? AppShadows.soft(c) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.briefcase,
              size: 14,
              color: selected ? c.primaryForeground : c.foreground,
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(
                posting.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? c.primaryForeground : c.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShiftChip extends StatelessWidget {
  const _ShiftChip({
    required this.shift,
    required this.selected,
    required this.active,
    required this.activeLabel,
    required this.onTap,
  });
  final Shift shift;
  final bool selected;
  final bool active;
  final String activeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.card,
          border: Border.all(color: selected ? c.primary : c.border),
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected ? AppShadows.soft(c) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.clock,
              size: 14,
              color: selected ? c.primaryForeground : c.foreground,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  shift.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? c.primaryForeground : c.foreground,
                  ),
                ),
                Text(
                  shift.rangeLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: selected
                        ? c.primaryForeground.withValues(alpha: 0.85)
                        : c.mutedForeground,
                  ),
                ),
              ],
            ),
            if (active) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : c.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  activeLabel,
                  style: TextStyle(
                    color: selected ? Colors.white : c.success,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QrCard extends StatelessWidget {
  const _QrCard({
    required this.posting,
    required this.shift,
    required this.onRefresh,
    required this.onFullscreen,
    required this.payloadBuilder,
    required this.refreshLabel,
    required this.fullscreenLabel,
    required this.footerLabel,
    required this.selectFirstLabel,
  });
  final Posting? posting;
  final Shift? shift;
  final VoidCallback onRefresh;
  final ValueChanged<String> onFullscreen;
  final String Function(String, String) payloadBuilder;
  final String refreshLabel;
  final String fullscreenLabel;
  final String footerLabel;
  final String selectFirstLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final ready = posting != null && shift != null;
    final payload = ready ? payloadBuilder(posting!.id, shift!.id) : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.soft(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!ready)
            Container(
              height: 240,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: AppGradients.accent(c),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.qrCode,
                        color: c.accentForeground,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      selectFirstLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.mutedForeground, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: payload!,
                    version: QrVersions.auto,
                    size: 220,
                    gapless: false,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    payload,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black87,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          if (ready) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.briefcase, size: 14, color: c.foreground),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      posting!.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(LucideIcons.clock, size: 14, color: c.foreground),
                  const SizedBox(width: 6),
                  Text(
                    '${shift!.name} · ${shift!.rangeLabel}',
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: LucideIcons.refreshCcw,
                  label: refreshLabel,
                  onTap: ready ? onRefresh : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: LucideIcons.expand,
                  label: fullscreenLabel,
                  onTap: ready && payload != null
                      ? () => onFullscreen(payload)
                      : null,
                  primary: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            footerLabel,
            style: TextStyle(color: c.mutedForeground, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final disabled = onTap == null;
    final bg = primary ? c.primary : c.card;
    final fg = primary ? c.primaryForeground : c.foreground;
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: primary ? c.primary : c.border),
            borderRadius: BorderRadius.circular(14),
            boxShadow: primary ? AppShadows.soft(c) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
