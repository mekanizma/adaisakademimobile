import 'package:flutter/material.dart';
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

Future<void> showTeamMembersSheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _TeamMembersSheet());

class _TeamMembersSheet extends ConsumerWidget {
  const _TeamMembersSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings.of(context);
    final team = ref.watch(companyProfileProvider).team;
    return SheetScaffold(
      title: s.companyMenuTeam,
      subtitle: s.companyMenuTeamDesc(team.length),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        itemCount: team.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _TeamCard(
          member: team[i],
          onEdit: () => _openForm(context, ref, member: team[i]),
          onRemove: team[i].isOwner
              ? null
              : () => _confirmRemove(context, ref, team[i]),
        ),
      ),
      actions: AppButton(
        variant: AppButtonVariant.hero,
        size: AppButtonSize.lg,
        label: 'Yeni Üye Davet Et',
        icon: const Icon(LucideIcons.userPlus, size: 18, color: Colors.white),
        onPressed: () => _openForm(context, ref),
      ),
    );
  }

  void _openForm(BuildContext context, WidgetRef ref, {TeamMember? member}) {
    showProfileSheet<void>(
      context: context,
      child: _TeamFormSheet(
        existing: member,
        onSubmit: (saved) {
          final n = ref.read(companyProfileProvider.notifier);
          if (member == null) {
            n.addTeamMember(saved);
            AppToast.success(context, '${saved.name} eklendi');
          } else {
            n.updateTeamMember(saved);
            AppToast.success(context, 'Üye güncellendi');
          }
        },
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    TeamMember m,
  ) async {
    final c = context.c;
    final ok = await showDialog<bool>(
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
                'Üyeyi kaldır?',
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${m.name} ekipten çıkarılacak ve erişimi sonlandırılacak.',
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
                      label: 'Kaldır',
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
    if (ok == true) {
      ref.read(companyProfileProvider.notifier).removeTeamMember(m.id);
      if (context.mounted) AppToast.info(context, 'Üye kaldırıldı');
    }
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({
    required this.member,
    required this.onEdit,
    required this.onRemove,
  });
  final TeamMember member;
  final VoidCallback onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppGradients.accent(c),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              member.avatarLetter,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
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
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (member.isOwner) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'SAHİP',
                          style: TextStyle(
                            color: c.primary,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  member.role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.mutedForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  member.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.mutedForeground, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onEdit,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(LucideIcons.pen, size: 14, color: c.foreground),
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.destructive.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(LucideIcons.trash2, size: 14, color: c.destructive),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TeamFormSheet extends StatefulWidget {
  const _TeamFormSheet({required this.onSubmit, this.existing});
  final TeamMember? existing;
  final ValueChanged<TeamMember> onSubmit;

  @override
  State<_TeamFormSheet> createState() => _TeamFormSheetState();
}

class _TeamFormSheetState extends State<_TeamFormSheet> {
  late String _name;
  late String _role;
  late String _email;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = e?.name ?? '';
    _role = e?.role ?? '';
    _email = e?.email ?? '';
  }

  bool get _valid =>
      _name.trim().isNotEmpty &&
      _role.trim().isNotEmpty &&
      _email.trim().contains('@');

  void _save() {
    final saved = TeamMember(
      id: widget.existing?.id ?? 't-${DateTime.now().millisecondsSinceEpoch}',
      name: _name.trim(),
      role: _role.trim(),
      email: _email.trim(),
      isOwner: widget.existing?.isOwner ?? false,
    );
    Navigator.of(context).pop();
    widget.onSubmit(saved);
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: widget.existing == null ? 'Yeni Üye Davet Et' : 'Üyeyi Düzenle',
      subtitle: 'Pozisyon ve iletişim bilgilerini gir',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          children: [
            FloatingInput(
              label: 'Ad Soyad',
              value: _name,
              onChanged: (v) => setState(() => _name = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Pozisyon / Unvan',
              value: _role,
              onChanged: (v) => setState(() => _role = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'E-posta',
              value: _email,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) => setState(() => _email = v),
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
              label: widget.existing == null ? 'Davet Gönder' : 'Kaydet',
              onPressed: _valid ? _save : null,
              disabled: !_valid,
            ),
          ),
        ],
      ),
    );
  }
}
