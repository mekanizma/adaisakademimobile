import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/floating_input.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/providers/mock_data.dart';
import '../../../l10n/app_strings.dart';

const _types = [
  'Tam Zamanlı',
  'Yarı Zamanlı',
  'Uzaktan',
  'Stajyer',
  'Sözleşmeli',
];
const _departments = [
  'Engineering',
  'Design',
  'Marketing',
  'Sales',
  'Finance',
  'HR',
];

Future<void> showEditPostingSheet(
  BuildContext context, {
  required String postingId,
}) => showProfileSheet<void>(
  context: context,
  child: _EditPostingSheet(postingId: postingId),
);

class _EditPostingSheet extends ConsumerStatefulWidget {
  const _EditPostingSheet({required this.postingId});
  final String postingId;

  @override
  ConsumerState<_EditPostingSheet> createState() => _EditPostingSheetState();
}

class _EditPostingSheetState extends ConsumerState<_EditPostingSheet> {
  late String _title;
  late String _department;
  late String _location;
  late String _type;
  bool _saving = false;
  bool _initialized = false;

  void _initFromState() {
    final p = ref
        .read(postingsProvider)
        .where((x) => x.id == widget.postingId)
        .firstOrNull;
    if (p == null) return;
    _title = p.title;
    _department = _departments.contains(p.department)
        ? p.department
        : _departments.first;
    _location = p.location;
    _type = _types.contains(p.type) ? p.type : _types.first;
    _initialized = true;
  }

  Future<void> _save() async {
    if (_title.trim().isEmpty) {
      AppToast.error(context, 'Başlık boş olamaz');
      return;
    }
    if (_location.trim().isEmpty) {
      AppToast.error(context, 'Lokasyon boş olamaz');
      return;
    }
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    final current = ref
        .read(postingsProvider)
        .where((x) => x.id == widget.postingId)
        .firstOrNull;
    if (current == null) {
      Navigator.of(context).pop();
      return;
    }
    ref
        .read(postingsProvider.notifier)
        .update(
          current.copyWith(
            title: _title.trim(),
            department: _department,
            location: _location.trim(),
            type: _type,
          ),
        );
    setState(() => _saving = false);
    Navigator.of(context).pop();
    AppToast.success(context, 'İlan güncellendi');
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) _initFromState();
    final c = context.c;
    final p = ref
        .watch(postingsProvider)
        .where((x) => x.id == widget.postingId)
        .firstOrNull;
    final s = AppStrings.of(context);
    if (p == null) {
      return SheetScaffold(
        title: s.postingEdit,
        subtitle: s.postingsEmptyTitle,
        heightFactor: 0.4,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'İlan bulunamadı.',
              style: TextStyle(color: c.mutedForeground, fontSize: 14),
            ),
          ),
        ),
      );
    }

    return SheetScaffold(
      title: s.postingEdit,
      subtitle: 'Pozisyon detaylarını güncelle',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FloatingInput(
              label: 'Pozisyon Başlığı',
              value: _title,
              onChanged: (v) => setState(() => _title = v),
            ),
            const SizedBox(height: 14),
            _Section('DEPARTMAN'),
            const SizedBox(height: 8),
            _ChoiceWrap(
              options: _departments,
              value: _department,
              onChanged: (v) => setState(() => _department = v),
            ),
            const SizedBox(height: 14),
            FloatingInput(
              label: 'Lokasyon',
              value: _location,
              onChanged: (v) => setState(() => _location = v),
            ),
            const SizedBox(height: 14),
            _Section('ÇALIŞMA TİPİ'),
            const SizedBox(height: 8),
            _ChoiceWrap(
              options: _types,
              value: _type,
              onChanged: (v) => setState(() => _type = v),
            ),
            const SizedBox(height: 14),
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
                      'Detaylı açıklama, beceri ve yetkinlik düzenlemeleri için '
                      '"Yeni İlan" akışını kullanabilirsin.',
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
              label: _saving ? 'Kaydediliyor…' : 'Kaydet',
              disabled: _saving,
              onPressed: _saving ? null : _save,
            ),
          ),
        ],
      ),
    );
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

class _ChoiceWrap extends StatelessWidget {
  const _ChoiceWrap({
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final selected = o == value;
        return GestureDetector(
          onTap: () => onChanged(o),
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? c.primary : c.background,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? c.primary : c.border,
                width: 1,
              ),
            ),
            child: Text(
              o,
              style: TextStyle(
                color: selected ? c.primaryForeground : c.foreground,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
