import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/providers/profile_provider.dart';

Future<void> showSkillsSheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _SkillsSheet());

class _SkillsSheet extends ConsumerStatefulWidget {
  const _SkillsSheet();

  @override
  ConsumerState<_SkillsSheet> createState() => _SkillsSheetState();
}

class _SkillsSheetState extends ConsumerState<_SkillsSheet> {
  final _controller = TextEditingController();
  String _draft = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final value = _draft.trim();
    if (value.isEmpty) return;
    final notifier = ref.read(profileProvider.notifier);
    final exists = ref
        .read(profileProvider)
        .skills
        .any((s) => s.name.toLowerCase() == value.toLowerCase());
    if (exists) {
      AppToast.error(context, 'Bu yetenek zaten ekli');
      return;
    }
    notifier.addSkill(name: value);
    _controller.clear();
    setState(() => _draft = '');
    AppToast.success(context, 'Yetenek eklendi');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final skills = ref.watch(profileProvider).skills;

    return SheetScaffold(
      title: 'Yeteneklerim',
      subtitle: '${skills.length} yetenek · seviyeyi ayarla, sil, ekle',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: c.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: TextField(
                      controller: _controller,
                      onChanged: (v) => setState(() => _draft = v),
                      onSubmitted: (_) => _add(),
                      textInputAction: TextInputAction.done,
                      inputFormatters: [LengthLimitingTextInputFormatter(40)],
                      style: TextStyle(color: c.foreground, fontSize: 14),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintText: 'Yetenek adı (örn. Figma)',
                        hintStyle: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AppButton(
                  variant: AppButtonVariant.hero,
                  size: AppButtonSize.defaultV,
                  expand: false,
                  label: 'Ekle',
                  icon: const Icon(
                    LucideIcons.plus,
                    size: 16,
                    color: Colors.white,
                  ),
                  onPressed: _draft.trim().isEmpty ? null : _add,
                  disabled: _draft.trim().isEmpty,
                ),
              ],
            ),
          ),
          if (skills.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: c.secondary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      LucideIcons.award,
                      size: 32,
                      color: c.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Henüz yetenek eklemedin',
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                itemCount: skills.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _SkillRow(
                  skill: skills[i],
                  onLevel: (lv) => ref
                      .read(profileProvider.notifier)
                      .updateSkillLevel(skills[i].id, lv),
                  onDelete: () => ref
                      .read(profileProvider.notifier)
                      .removeSkill(skills[i].id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({
    required this.skill,
    required this.onLevel,
    required this.onDelete,
  });

  final Skill skill;
  final ValueChanged<int> onLevel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skill.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(5, (i) {
                    final lv = i + 1;
                    final filled = lv <= skill.level;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onLevel(lv),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 22,
                          height: 8,
                          decoration: BoxDecoration(
                            color: filled
                                ? c.primary
                                : c.mutedForeground.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDelete,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: Icon(LucideIcons.x, size: 16, color: c.mutedForeground),
            ),
          ),
        ],
      ),
    );
  }
}
