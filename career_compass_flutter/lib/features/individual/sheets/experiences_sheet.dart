import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/floating_input.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/providers/profile_provider.dart';

Future<void> showExperiencesSheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _ExperiencesSheet());

class _ExperiencesSheet extends ConsumerWidget {
  const _ExperiencesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(profileProvider).experiences;

    return SheetScaffold(
      title: 'Deneyim',
      subtitle: '${list.length} kayıt · profesyonel geçmişin',
      body: list.isEmpty
          ? const _Empty()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _ExperienceCard(
                exp: list[i],
                onEdit: () => _openForm(context, ref, exp: list[i]),
                onDelete: () => _confirmDelete(context, ref, list[i]),
              ),
            ),
      actions: AppButton(
        variant: AppButtonVariant.hero,
        size: AppButtonSize.lg,
        label: 'Yeni Deneyim Ekle',
        icon: const Icon(LucideIcons.plus, size: 18, color: Colors.white),
        onPressed: () => _openForm(context, ref),
      ),
    );
  }

  void _openForm(BuildContext context, WidgetRef ref, {Experience? exp}) {
    showProfileSheet<void>(
      context: context,
      child: _ExperienceFormSheet(
        existing: exp,
        onSubmit: (saved) {
          final n = ref.read(profileProvider.notifier);
          if (exp == null) {
            n.addExperience(saved);
            AppToast.success(context, 'Deneyim eklendi');
          } else {
            n.updateExperience(saved);
            AppToast.success(context, 'Deneyim güncellendi');
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Experience exp,
  ) async {
    final c = context.c;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => Dialog(
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Deneyim silinsin mi?',
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${exp.title} · ${exp.company} kalıcı olarak kaldırılacak.',
                style: TextStyle(color: c.mutedForeground, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.defaultV,
                      label: 'Vazgeç',
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      variant: AppButtonVariant.destructive,
                      size: AppButtonSize.defaultV,
                      label: 'Sil',
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true) {
      ref.read(profileProvider.notifier).removeExperience(exp.id);
      if (context.mounted) AppToast.info(context, 'Deneyim silindi');
    }
  }
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({
    required this.exp,
    required this.onEdit,
    required this.onDelete,
  });

  final Experience exp;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final period = exp.isCurrent
        ? '${exp.startDate} – Devam ediyor'
        : '${exp.startDate} – ${exp.endDate}';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppGradients.primary(c),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  LucideIcons.briefcase,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exp.title,
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      exp.company,
                      style: TextStyle(
                        color: c.mutedForeground,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.calendar,
                          size: 12,
                          color: c.mutedForeground,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            period,
                            style: TextStyle(
                              color: c.mutedForeground,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (exp.isCurrent) ...[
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
                              'AKTİF',
                              style: TextStyle(
                                color: c.success,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (exp.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              exp.description,
              style: TextStyle(
                color: c.foreground.withValues(alpha: 0.85),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.sm,
                  label: 'Düzenle',
                  icon: Icon(LucideIcons.pen, size: 12, color: c.foreground),
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.sm,
                  label: 'Sil',
                  icon: Icon(
                    LucideIcons.trash2,
                    size: 12,
                    color: c.destructive,
                  ),
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: c.secondary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              LucideIcons.briefcase,
              size: 32,
              color: c.mutedForeground,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'İlk deneyimini ekle',
            style: TextStyle(
              color: c.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Çalıştığın şirketleri ve rolleri ekleyerek profilini güçlendir',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.mutedForeground, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ExperienceFormSheet extends StatefulWidget {
  const _ExperienceFormSheet({this.existing, required this.onSubmit});
  final Experience? existing;
  final ValueChanged<Experience> onSubmit;

  @override
  State<_ExperienceFormSheet> createState() => _ExperienceFormSheetState();
}

class _ExperienceFormSheetState extends State<_ExperienceFormSheet> {
  late String _company;
  late String _title;
  late String _start;
  late String _end;
  late bool _isCurrent;
  late String _description;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _company = e?.company ?? '';
    _title = e?.title ?? '';
    _start = e?.startDate ?? '';
    _end = e?.endDate ?? '';
    _isCurrent = e?.isCurrent ?? true;
    _description = e?.description ?? '';
  }

  bool get _valid =>
      _company.trim().isNotEmpty &&
      _title.trim().isNotEmpty &&
      _start.trim().isNotEmpty;

  void _save() {
    if (!_valid) {
      AppToast.error(context, 'Şirket, pozisyon ve başlangıç zorunlu');
      return;
    }
    final saved = Experience(
      id: widget.existing?.id ?? 'e-${DateTime.now().millisecondsSinceEpoch}',
      company: _company.trim(),
      title: _title.trim(),
      startDate: _start.trim(),
      endDate: _isCurrent ? null : _end.trim(),
      description: _description.trim(),
    );
    Navigator.of(context).pop();
    widget.onSubmit(saved);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SheetScaffold(
      title: widget.existing == null ? 'Yeni Deneyim' : 'Deneyimi Düzenle',
      subtitle: 'Pozisyon detaylarını gir',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          children: [
            FloatingInput(
              label: 'Şirket',
              value: _company,
              onChanged: (v) => setState(() => _company = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Pozisyon / Unvan',
              value: _title,
              onChanged: (v) => setState(() => _title = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Başlangıç (örn. Eyl 2023)',
              value: _start,
              onChanged: (v) => setState(() => _start = v),
            ),
            const SizedBox(height: 12),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: const Cubic(0.4, 0, 0.2, 1),
              child: _isCurrent
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FloatingInput(
                        label: 'Bitiş (örn. Şub 2024)',
                        value: _end,
                        onChanged: (v) => setState(() => _end = v),
                      ),
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hâlâ devam ediyor',
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Switch.adaptive(
                    value: _isCurrent,
                    activeThumbColor: Colors.white,
                    activeTrackColor: c.primary,
                    onChanged: (v) => setState(() {
                      _isCurrent = v;
                      if (v) _end = '';
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _MultilineInput(
              label: 'Açıklama',
              value: _description,
              onChanged: (v) => setState(() => _description = v),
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

class _MultilineInput extends StatefulWidget {
  const _MultilineInput({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_MultilineInput> createState() => _MultilineInputState();
}

class _MultilineInputState extends State<_MultilineInput> {
  late final _controller = TextEditingController(text: widget.value);
  late final _focus = FocusNode()..addListener(() => setState(() {}));

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: focused ? c.primary : c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: TextStyle(
              color: focused ? c.primary : c.mutedForeground,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _controller,
            focusNode: _focus,
            onChanged: widget.onChanged,
            maxLines: 4,
            minLines: 3,
            cursorColor: c.primary,
            style: TextStyle(color: c.foreground, fontSize: 14, height: 1.4),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.symmetric(vertical: 4),
            ),
          ),
        ],
      ),
    );
  }
}
