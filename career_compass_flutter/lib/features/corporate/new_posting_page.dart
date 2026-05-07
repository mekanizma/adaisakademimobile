import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/animations/app_animations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_shell.dart';
import '../../data/providers/company_profile_provider.dart';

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
const _seniorityLevels = ['Junior', 'Mid', 'Senior', 'Lead', 'Director'];
const _suggestedSkills = [
  'React',
  'TypeScript',
  'Figma',
  'Node.js',
  'Python',
  'SQL',
  'Product Strategy',
  'UX Research',
];

class NewPostingPage extends ConsumerStatefulWidget {
  const NewPostingPage({super.key});

  @override
  ConsumerState<NewPostingPage> createState() => _NewPostingPageState();
}

class _NewPostingPageState extends ConsumerState<NewPostingPage> {
  bool _success = false;
  int _step = 1;
  bool _publishing = false;

  final _titleCtrl = TextEditingController();
  String _department = _departments.first;
  final _locationCtrl = TextEditingController();
  bool _remote = false;
  String _type = _types.first;
  String _seniority = 'Mid';

  final _salaryMinCtrl = TextEditingController();
  final _salaryMaxCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  List<String> _skills = ['React'];
  final _skillCtrl = TextEditingController();
  String _deadline = '';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _salaryMinCtrl.dispose();
    _salaryMaxCtrl.dispose();
    _descCtrl.dispose();
    _skillCtrl.dispose();
    super.dispose();
  }

  void _toggleSkill(String s) {
    setState(() {
      if (_skills.contains(s)) {
        _skills = [..._skills.where((x) => x != s)];
      } else {
        _skills = [..._skills, s];
      }
    });
  }

  void _addCustomSkill() {
    final v = _skillCtrl.text.trim();
    if (v.isEmpty || _skills.contains(v)) {
      _skillCtrl.clear();
      return;
    }
    setState(() {
      _skills = [..._skills, v];
      _skillCtrl.clear();
    });
  }

  String? _validateStep(int s) {
    if (s == 1) {
      if (_titleCtrl.text.trim().isEmpty) return 'İlan başlığı zorunlu';
      if (_locationCtrl.text.trim().isEmpty && !_remote) {
        return 'Konum gir veya uzaktan çalışmayı işaretle';
      }
    }
    if (s == 2) {
      if (_descCtrl.text.trim().length < 30) {
        return 'Görev tanımı en az 30 karakter olmalı';
      }
      if (_skills.isEmpty) return 'En az bir yetenek ekle';
    }
    return null;
  }

  Future<void> _next() async {
    final err = _validateStep(_step);
    if (err != null) {
      AppToast.error(context, err);
      return;
    }
    if (_step < 3) {
      setState(() => _step++);
      return;
    }
    setState(() => _publishing = true);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() {
      _publishing = false;
      _success = true;
    });
  }

  String get _salaryLabel {
    final mn = _salaryMinCtrl.text.trim();
    final mx = _salaryMaxCtrl.text.trim();
    if (mn.isNotEmpty && mx.isNotEmpty) return '$mn – $mx';
    if (mn.isNotEmpty) return mn;
    if (mx.isNotEmpty) return mx;
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return _success ? _SuccessView(parent: this) : _formView(context);
  }

  Widget _formView(BuildContext context) {
    final c = context.c;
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
            if (_step > 1) ...[
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.lg,
                  label: 'Geri',
                  onPressed: () => setState(() => _step--),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              flex: 2,
              child: AppButton(
                variant: AppButtonVariant.hero,
                size: AppButtonSize.lg,
                label: _publishing
                    ? 'Yayınlanıyor…'
                    : (_step < 3 ? 'Devam Et' : 'İlanı Yayınla 🚀'),
                onPressed: _publishing ? null : _next,
                disabled: _publishing,
              ),
            ),
          ],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _step == 1
                      ? (context.canPop()
                            ? context.pop()
                            : context.go('/corporate'))
                      : setState(() => _step--),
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
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Adım $_step / 3',
                      style: TextStyle(color: c.mutedForeground, fontSize: 11),
                    ),
                    Text(
                      'Yeni İlan Oluştur',
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _StepIndicator(step: _step),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
              child: switch (_step) {
                1 => _step1(),
                2 => _step2(),
                _ => _step3(),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _step1() {
    final c = context.c;
    return Column(
      key: const ValueKey('step1'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pozisyon bilgileri',
          style: TextStyle(
            color: c.foreground,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Adayların ilk göreceği temel detaylar',
          style: TextStyle(color: c.mutedForeground, fontSize: 14),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'İlan başlığı',
          hint: '${_titleCtrl.text.length}/80',
          child: _input(
            controller: _titleCtrl,
            hintText: 'ör. Senior Frontend Engineer',
            maxLength: 80,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Departman',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _departments
                .map(
                  (d) => _chip(
                    d,
                    _department == d,
                    () => setState(() => _department = d),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Seniorite',
          child: Row(
            children: List.generate(_seniorityLevels.length, (i) {
              final l = _seniorityLevels[i];
              final active = _seniority == l;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: i == 0 ? 0 : 4,
                    right: i == _seniorityLevels.length - 1 ? 0 : 4,
                  ),
                  child: GestureDetector(
                    onTap: () => setState(() => _seniority = l),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 40,
                      decoration: BoxDecoration(
                        color: active ? c.accent : c.card,
                        border: Border.all(color: active ? c.accent : c.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        l,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? c.accentForeground
                              : c.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Konum',
          child: Column(
            children: [
              Stack(
                children: [
                  _input(
                    controller: _locationCtrl,
                    hintText: 'ör. İstanbul, Maslak',
                    enabled: !_remote,
                    paddingLeft: 44,
                  ),
                  Positioned(
                    left: 16,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Icon(
                        LucideIcons.mapPin,
                        size: 16,
                        color: c.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _remote = !_remote),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: c.secondary.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '🌍 Tamamen uzaktan',
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      _Switch(value: _remote, color: c.accent),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Çalışma şekli',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _types
                .map(
                  (t) => _chip(t, _type == t, () => setState(() => _type = t)),
                )
                .toList(),
          ),
        ),
      ],
    ).appFadeIn();
  }

  Widget _step2() {
    final c = context.c;
    return Column(
      key: const ValueKey('step2'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detaylar',
          style: TextStyle(
            color: c.foreground,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Maaş, görev tanımı ve aranan yetenekler',
          style: TextStyle(color: c.mutedForeground, fontSize: 14),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Maaş aralığı (opsiyonel)',
          child: Row(
            children: [
              Expanded(child: _money(c, _salaryMinCtrl, 'Min')),
              const SizedBox(width: 8),
              Expanded(child: _money(c, _salaryMaxCtrl, 'Max')),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Görev tanımı',
          hint: '${_descCtrl.text.length} karakter',
          child: Container(
            decoration: BoxDecoration(
              color: c.card,
              border: Border.all(color: c.input),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: _descCtrl,
              maxLines: 6,
              cursorColor: c.primary,
              style: TextStyle(color: c.foreground, fontSize: 14, height: 1.5),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Pozisyon, sorumluluklar, aranan nitelikler...',
                hintStyle: TextStyle(color: c.mutedForeground, fontSize: 14),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Aranan yetenekler',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _input(
                      controller: _skillCtrl,
                      hintText: 'Yetenek ekle...',
                      onSubmitted: (_) => _addCustomSkill(),
                      height: 44,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _addCustomSkill,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LucideIcons.plus,
                        size: 16,
                        color: c.primaryForeground,
                      ),
                    ),
                  ),
                ],
              ),
              if (_skills.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _skills
                      .map(
                        (s) => Container(
                          height: 32,
                          padding: const EdgeInsets.fromLTRB(12, 0, 4, 0),
                          decoration: BoxDecoration(
                            color: c.accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s,
                                style: TextStyle(
                                  color: c.accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => _toggleSkill(s),
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: c.accent.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    LucideIcons.x,
                                    size: 12,
                                    color: c.accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Önerilenler',
                style: TextStyle(color: c.mutedForeground, fontSize: 11),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _suggestedSkills
                    .where((s) => !_skills.contains(s))
                    .map(
                      (s) => GestureDetector(
                        onTap: () => _toggleSkill(s),
                        child: Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: c.border,
                              style: BorderStyle.solid,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '+ $s',
                            style: TextStyle(
                              color: c.mutedForeground,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'Son başvuru tarihi (opsiyonel)',
          child: GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) {
                setState(
                  () => _deadline =
                      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}',
                );
              }
            },
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: c.card,
                border: Border.all(color: c.input),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                _deadline.isEmpty ? 'gg/aa/yyyy' : _deadline,
                style: TextStyle(
                  color: _deadline.isEmpty ? c.mutedForeground : c.foreground,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ],
    ).appFadeIn();
  }

  Widget _step3() {
    final c = context.c;
    final companyName = ref.watch(companyProfileProvider).name.trim();
    final companyInitial = companyName.isEmpty ? '?' : companyName[0].toUpperCase();
    return Column(
      key: const ValueKey('step3'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Önizleme',
          style: TextStyle(
            color: c.foreground,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Adayların göreceği şekilde son bir kontrol',
          style: TextStyle(color: c.mutedForeground, fontSize: 14),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.card,
            border: Border.all(color: c.border),
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.soft(c),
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
                      color: const Color(0xFF18181B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      companyInitial,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: c.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Hazır',
                        style: TextStyle(
                          color: c.success,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _titleCtrl.text.isEmpty ? 'İlan başlığı' : _titleCtrl.text,
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                companyName.isEmpty ? '—' : companyName,
                style: TextStyle(color: c.mutedForeground, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _previewPill(_seniority),
                  _previewPill(_department),
                  _previewPill(_type),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(LucideIcons.mapPin, size: 14, color: c.mutedForeground),
                  const SizedBox(width: 6),
                  Text(
                    _remote
                        ? 'Uzaktan'
                        : (_locationCtrl.text.isEmpty
                              ? '—'
                              : _locationCtrl.text),
                    style: TextStyle(color: c.mutedForeground, fontSize: 12),
                  ),
                  const Spacer(),
                  if (_salaryLabel.isNotEmpty)
                    Text(
                      _salaryLabel,
                      style: TextStyle(
                        color: c.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (_descCtrl.text.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  _descCtrl.text,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.mutedForeground,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
              if (_skills.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 16),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.border)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YETENEKLER',
                        style: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _skills
                            .map(
                              (s) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: c.accent.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  s,
                                  style: TextStyle(
                                    color: c.accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.accent.withValues(alpha: 0.10),
            border: Border.all(color: c.accent.withValues(alpha: 0.20)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.sparkles, size: 20, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Yayınladıktan sonra ilan dakikalar içinde adaylar tarafından görülmeye başlar. Dilediğin zaman düzenleyebilir veya durdurabilirsin.',
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).appFadeIn();
  }

  Widget _previewPill(String text) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.secondary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: c.foreground,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    final c = context.c;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? c.primary : c.card,
          border: Border.all(color: active ? c.primary : c.border),
          borderRadius: BorderRadius.circular(999),
          boxShadow: active ? AppShadows.soft(c) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: active ? c.primaryForeground : c.foreground,
          ),
        ),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hintText,
    int? maxLength,
    bool enabled = true,
    double paddingLeft = 16,
    void Function(String)? onChanged,
    void Function(String)? onSubmitted,
    double height = 48,
  }) {
    final c = context.c;
    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        enabled: enabled,
        maxLength: maxLength,
        cursorColor: c.primary,
        onChanged: onChanged ?? (_) => setState(() {}),
        onSubmitted: onSubmitted,
        style: TextStyle(color: c.foreground, fontSize: 14),
        decoration: InputDecoration(
          counterText: '',
          hintText: hintText,
          hintStyle: TextStyle(color: c.mutedForeground, fontSize: 14),
          contentPadding: EdgeInsets.fromLTRB(paddingLeft, 0, 16, 0),
          filled: true,
          fillColor: c.card,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.input),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.primary),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.input),
          ),
        ),
      ),
    );
  }

  Widget _money(AppColors c, TextEditingController ctrl, String hint) {
    return Stack(
      children: [
        SizedBox(
          height: 48,
          child: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            cursorColor: c.primary,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: c.foreground, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: c.mutedForeground, fontSize: 14),
              contentPadding: const EdgeInsets.fromLTRB(36, 0, 16, 0),
              filled: true,
              fillColor: c.card,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.input),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.primary),
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          top: 0,
          bottom: 0,
          child: Center(
            child: Text(
              '₺',
              style: TextStyle(color: c.mutedForeground, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child, this.hint});
  final String label;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: c.foreground,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (hint != null)
              Text(
                hint!,
                style: TextStyle(color: c.mutedForeground, fontSize: 10),
              ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.value, required this.color});
  final bool value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 44,
      height: 24,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: value ? color : c.muted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 220),
        curve: const Cubic(0.34, 1.56, 0.64, 1),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});
  final int step;

  static const _meta = [(1, 'Pozisyon'), (2, 'Detaylar'), (3, 'Önizleme')];

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: List.generate(_meta.length, (i) {
        final n = _meta[i].$1;
        final label = _meta[i].$2;
        final done = step > n;
        final active = step == n;
        return Expanded(
          flex: i == _meta.length - 1 ? 1 : 1,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      height: 6,
                      decoration: BoxDecoration(
                        gradient: done || active
                            ? AppGradients.accent(c)
                            : null,
                        color: done || active ? null : c.secondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: active ? c.foreground : c.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (i < _meta.length - 1)
                Padding(
                  padding: const EdgeInsets.only(left: 8, right: 8),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: done ? c.accent : c.secondary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: done
                        ? Icon(
                            LucideIcons.check,
                            size: 12,
                            color: c.accentForeground,
                          )
                        : Text(
                            '${n + 1}',
                            style: TextStyle(
                              color: c.mutedForeground,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.parent});
  final _NewPostingPageState parent;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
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
            Expanded(
              child: AppButton(
                variant: AppButtonVariant.outline,
                size: AppButtonSize.lg,
                label: 'Panele Dön',
                onPressed: () => context.go('/corporate'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                variant: AppButtonVariant.hero,
                size: AppButtonSize.lg,
                label: 'İlanları Gör',
                onPressed: () => context.go('/corporate/postings'),
              ),
            ),
          ],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(gradient: AppGradients.hero(c)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 140),
          child: Column(
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PulseGlow(
                      color: c.accent,
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppGradients.accent(c),
                          boxShadow: AppShadows.elegant(c),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          LucideIcons.circleCheckBig,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ).appFadeIn(),
              const SizedBox(height: 32),
              Text(
                'İlanın Yayında 🎉',
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  "İlanın Ada İş Akademi'de yayınlandı. Adaylar dakikalar içinde başvurmaya başlayacak.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.mutedForeground,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.card,
                  border: Border.all(color: c.border),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppShadows.soft(c),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: c.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Aktif',
                          style: TextStyle(
                            color: c.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      parent._titleCtrl.text,
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${parent._department} • ${parent._remote ? "Uzaktan" : parent._locationCtrl.text} • ${parent._type}',
                      style: TextStyle(color: c.mutedForeground, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _miniStat(
                            c,
                            LucideIcons.eye,
                            'Görüntülenme',
                            '0',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _miniStat(
                            c,
                            LucideIcons.building2,
                            'Başvuru',
                            '0',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _miniStat(
                            c,
                            LucideIcons.calendar,
                            'Süre',
                            parent._deadline.isEmpty ? '∞' : '30g',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).appFadeIn(),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'SIRADAKİ ADIMLAR',
                    style: TextStyle(
                      color: c.mutedForeground,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ..._nextSteps.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.card,
                      border: Border.all(color: c.border),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.accent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(s.$1, size: 16, color: c.accent),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.$2,
                                style: TextStyle(
                                  color: c.foreground,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                s.$3,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniStat(AppColors c, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: c.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 14, color: c.mutedForeground),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: c.foreground,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: TextStyle(color: c.mutedForeground, fontSize: 10)),
        ],
      ),
    );
  }
}

const _nextSteps = [
  (LucideIcons.sparkles, 'İlanı boost et', '%4x daha fazla görüntülenme al'),
  (
    LucideIcons.building2,
    'Şirket profilini güçlendir',
    'Adayların güvenini kazan',
  ),
  (LucideIcons.eye, 'Performansı izle', 'Panelden istatistikleri takip et'),
];
