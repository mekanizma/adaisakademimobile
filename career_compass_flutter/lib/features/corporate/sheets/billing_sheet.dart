import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/floating_input.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/company_profile.dart';
import '../../../data/providers/company_profile_provider.dart';
import '../../../l10n/app_strings.dart';

const _trMonths = <String>[
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

String _formatAmount(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i != 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${buf.toString()}₺';
}

String _periodKey(DateTime d, BillingPeriod p) => p == BillingPeriod.monthly
    ? '${d.year}-${d.month.toString().padLeft(2, '0')}'
    : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _periodLabel(DateTime d, BillingPeriod p) => p == BillingPeriod.monthly
    ? '${_trMonths[d.month - 1]} ${d.year}'
    : '${d.day} ${_trMonths[d.month - 1]} ${d.year}';

String _shortDate(DateTime d) =>
    '${d.day} ${_trMonths[d.month - 1].substring(0, 3)}';

Future<void> showBillingSheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _BillingSheet());

class _BillingSheet extends ConsumerWidget {
  const _BillingSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final billing = ref.watch(companyProfileProvider).billing;
    final now = DateTime.now();
    final currentKey = _periodKey(now, billing.period);

    final candidatesByPeriod = <String, List<AcceptedCandidate>>{};
    for (final ac in billing.acceptedCandidates) {
      candidatesByPeriod
          .putIfAbsent(_periodKey(ac.acceptedAt, billing.period), () => [])
          .add(ac);
    }
    final currentList = candidatesByPeriod[currentKey] ?? const [];
    final currentTotal = currentList.fold<int>(0, (s, x) => s + x.fee);

    final pastKeys =
        candidatesByPeriod.keys.where((k) => k != currentKey).toList()
          ..sort((a, b) => b.compareTo(a));

    return SheetScaffold(
      title: s.companyMenuBilling,
      subtitle: 'Kabul edilen adaylar üzerinden hesaplanır',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SummaryCard(
              period: billing.period,
              periodLabel: _periodLabel(now, billing.period),
              count: currentList.length,
              total: currentTotal,
            ),
            const SizedBox(height: 18),
            _PeriodSegment(
              value: billing.period,
              onChanged: (p) =>
                  ref.read(companyProfileProvider.notifier).setBillingPeriod(p),
            ),
            const SizedBox(height: 22),
            _Section('AYARLAR'),
            const SizedBox(height: 10),
            _FeeRow(
              fee: billing.feePerCandidate,
              onTap: () => _editFee(context, ref, billing.feePerCandidate),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _Section(
                    billing.period == BillingPeriod.monthly
                        ? 'BU AY KABUL EDİLEN ADAYLAR'
                        : 'BUGÜN KABUL EDİLEN ADAYLAR',
                  ),
                ),
                Text(
                  '${currentList.length} aday',
                  style: TextStyle(
                    color: c.mutedForeground,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (currentList.isEmpty)
              _EmptyCandidates(period: billing.period)
            else
              ...currentList.map(
                (ac) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _CandidateRow(c: ac),
                ),
              ),
            if (pastKeys.isNotEmpty) ...[
              const SizedBox(height: 22),
              _Section('GEÇMİŞ DÖNEMLER'),
              const SizedBox(height: 10),
              ...pastKeys.map((k) {
                final list = candidatesByPeriod[k]!;
                final total = list.fold<int>(0, (s, x) => s + x.fee);
                final any = list.first.acceptedAt;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PeriodInvoiceRow(
                    label: _periodLabel(any, billing.period),
                    count: list.length,
                    total: total,
                    period: billing.period,
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _editFee(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final res = await showProfileSheet<int>(
      context: context,
      child: _FeeFormSheet(initial: current),
    );
    if (res != null) {
      ref.read(companyProfileProvider.notifier).setFeePerCandidate(res);
      if (context.mounted) {
        AppToast.success(context, 'Aday başına ücret güncellendi');
      }
    }
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.period,
    required this.periodLabel,
    required this.count,
    required this.total,
  });

  final BillingPeriod period;
  final String periodLabel;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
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
                  period.label.toUpperCase(),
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
          const SizedBox(height: 14),
          Text(
            _formatAmount(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$count kabul edilen aday · $periodLabel',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodSegment extends StatelessWidget {
  const _PeriodSegment({required this.value, required this.onChanged});
  final BillingPeriod value;
  final ValueChanged<BillingPeriod> onChanged;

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
        children: BillingPeriod.values.map((p) {
          final selected = p == value;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? c.background : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    p.label,
                    style: TextStyle(
                      color: selected ? c.foreground : c.mutedForeground,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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

class _FeeRow extends StatelessWidget {
  const _FeeRow({required this.fee, required this.onTap});
  final int fee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(LucideIcons.banknote, size: 17, color: c.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aday başına ücret',
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kabul edilen her aday için bu tutar fatura edilir',
                    style: TextStyle(color: c.mutedForeground, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Text(
              _formatAmount(fee),
              style: TextStyle(
                color: c.foreground,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            Icon(LucideIcons.chevronRight, size: 16, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}

class _CandidateRow extends StatelessWidget {
  const _CandidateRow({required this.c});
  final AcceptedCandidate c;

  @override
  Widget build(BuildContext context) {
    final cl = context.c;
    final initial = c.name.isNotEmpty ? c.name[0].toUpperCase() : '?';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cl.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cl.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: AppGradients.primary(cl),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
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
                Text(
                  c.name,
                  style: TextStyle(
                    color: cl.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${c.position} · ${_shortDate(c.acceptedAt)}',
                  style: TextStyle(color: cl.mutedForeground, fontSize: 11.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: cl.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              _formatAmount(c.fee),
              style: TextStyle(
                color: cl.success,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCandidates extends StatelessWidget {
  const _EmptyCandidates({required this.period});
  final BillingPeriod period;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final txt = period == BillingPeriod.monthly
        ? 'Bu ay henüz kabul edilen aday yok'
        : 'Bugün henüz kabul edilen aday yok';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.userCheck, size: 18, color: c.mutedForeground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              txt,
              style: TextStyle(color: c.mutedForeground, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodInvoiceRow extends StatelessWidget {
  const _PeriodInvoiceRow({
    required this.label,
    required this.count,
    required this.total,
    required this.period,
  });
  final String label;
  final int count;
  final int total;
  final BillingPeriod period;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => AppToast.info(context, '$label faturası indiriliyor'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(LucideIcons.fileText, size: 16, color: c.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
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
                          'ÖDENDİ',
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
                    '$count aday · ${_formatAmount(total)}',
                    style: TextStyle(color: c.mutedForeground, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.download, size: 14, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}

// ----- Aday başına ücret formu -----

class _FeeFormSheet extends StatefulWidget {
  const _FeeFormSheet({required this.initial});
  final int initial;

  @override
  State<_FeeFormSheet> createState() => _FeeFormSheetState();
}

class _FeeFormSheetState extends State<_FeeFormSheet> {
  late String _value = widget.initial.toString();

  bool get _valid {
    final n = int.tryParse(_value.trim());
    return n != null && n > 0 && n <= 1000000;
  }

  void _save() {
    final n = int.parse(_value.trim());
    Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SheetScaffold(
      title: 'Aday Başına Ücret',
      subtitle: 'Kabul edilen her aday için faturalandırılacak tutar',
      heightFactor: 0.55,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          children: [
            FloatingInput(
              label: 'Tutar (₺)',
              value: _value,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) => setState(() => _value = v),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.info, size: 16, color: c.mutedForeground),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tutar sadece ileride kabul edilecek adaylar için '
                      'geçerlidir; geçmiş kabuller için sabit kalır.',
                      style: TextStyle(
                        color: c.mutedForeground,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: Row(
        children: [
          Expanded(
            child: AppButton(
              variant: AppButtonVariant.outline,
              size: AppButtonSize.lg,
              label: 'Vazgeç',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              variant: AppButtonVariant.hero,
              size: AppButtonSize.lg,
              label: 'Kaydet',
              onPressed: _valid ? _save : null,
              disabled: !_valid,
            ),
          ),
        ],
      ),
    );
  }
}
