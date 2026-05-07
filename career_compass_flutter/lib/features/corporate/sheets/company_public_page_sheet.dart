import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/floating_input.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/providers/company_profile_provider.dart';
import '../../../l10n/app_strings.dart';

Future<void> showCompanyPublicPageSheet(BuildContext context) =>
    showProfileSheet<void>(
      context: context,
      child: const _CompanyPublicPageSheet(),
    );

class _CompanyPublicPageSheet extends ConsumerStatefulWidget {
  const _CompanyPublicPageSheet();

  @override
  ConsumerState<_CompanyPublicPageSheet> createState() =>
      _CompanyPublicPageSheetState();
}

class _CompanyPublicPageSheetState
    extends ConsumerState<_CompanyPublicPageSheet> {
  late String _description;
  late String _website;
  late String _linkedin;
  late String _twitter;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(companyProfileProvider);
    _description = p.description;
    _website = p.website;
    _linkedin = p.linkedin;
    _twitter = p.twitter;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    ref
        .read(companyProfileProvider.notifier)
        .updatePublicPage(
          description: _description,
          website: _website,
          linkedin: _linkedin,
          twitter: _twitter,
        );
    setState(() => _saving = false);
    Navigator.of(context).pop();
    AppToast.success(context, 'Şirket sayfası güncellendi');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    return SheetScaffold(
      title: s.companyMenuPage,
      subtitle: s.companyMenuPageDesc,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.eye, size: 16, color: c.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Bu bilgiler şirket sayfanda herkese açık görünür',
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'HAKKINDA',
              style: TextStyle(
                color: c.mutedForeground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            _MultilineInput(
              label: 'Açıklama',
              value: _description,
              onChanged: (v) => setState(() => _description = v),
            ),
            const SizedBox(height: 20),
            Text(
              'BAĞLANTILAR',
              style: TextStyle(
                color: c.mutedForeground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            FloatingInput(
              label: 'Web Sitesi',
              value: _website,
              keyboardType: TextInputType.url,
              onChanged: (v) => setState(() => _website = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'LinkedIn',
              value: _linkedin,
              keyboardType: TextInputType.url,
              onChanged: (v) => setState(() => _linkedin = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Twitter / X',
              value: _twitter,
              onChanged: (v) => setState(() => _twitter = v),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                showDialog<void>(
                  context: context,
                  builder: (ctx) {
                    final loc = AppStrings.of(ctx);
                    final bg = ctx.c;
                    return AlertDialog(
                      backgroundColor: bg.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: bg.border),
                      ),
                      title: Text(
                        loc.corpPreviewTitle,
                        style: TextStyle(
                          color: bg.foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      content: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _description.isEmpty ? '—' : _description,
                              style: TextStyle(
                                color: bg.foreground,
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                            if (_website.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                _website,
                                style: TextStyle(
                                  color: bg.primary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            if (_linkedin.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                _linkedin,
                                style: TextStyle(
                                  color: bg.mutedForeground,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            if (_twitter.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                _twitter,
                                style: TextStyle(
                                  color: bg.mutedForeground,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(loc.close),
                        ),
                      ],
                    );
                  },
                );
              },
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
                      child: Icon(
                        LucideIcons.externalLink,
                        size: 16,
                        color: c.foreground,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Halka açık sayfayı önizle',
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: c.mutedForeground,
                    ),
                  ],
                ),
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
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
              disabled: _saving,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              variant: AppButtonVariant.hero,
              size: AppButtonSize.lg,
              label: _saving ? 'Kaydediliyor…' : 'Kaydet',
              onPressed: _saving ? null : _save,
              disabled: _saving,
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
            maxLines: 6,
            minLines: 4,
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
