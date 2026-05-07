import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../data/providers/profile_provider.dart';
import 'edit_profile_sheet.dart';
import 'sheets/avatar_picker_sheet.dart';
import 'sheets/cvs_sheet.dart';
import 'sheets/experiences_sheet.dart';
import 'sheets/privacy_sheet.dart';
import 'sheets/settings_sheet.dart';
import 'sheets/skills_sheet.dart';

class _Menu {
  const _Menu(this.icon, this.label, this.onTap, {this.trailing});
  final IconData icon;
  final String label;
  final void Function(BuildContext) onTap;
  final String? trailing;
}

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final profile = ref.watch(profileProvider);
    final stats = [
      ('Başvuru', profile.applications),
      ('Görüntülenme', profile.views),
      ('Kayıtlı', profile.saved),
    ];
    final menu = <_Menu>[
      _Menu(
        LucideIcons.fileText,
        "CV'lerim",
        showCvsSheet,
        trailing: '${profile.cvs.length}',
      ),
      _Menu(
        LucideIcons.award,
        'Yeteneklerim',
        showSkillsSheet,
        trailing: '${profile.skills.length}',
      ),
      _Menu(
        LucideIcons.briefcase,
        'Deneyim',
        showExperiencesSheet,
        trailing: '${profile.experiences.length}',
      ),
      _Menu(LucideIcons.shield, 'Gizlilik', showPrivacySheet),
      _Menu(LucideIcons.settings, 'Ayarlar', showSettingsSheet),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 128,
                decoration: BoxDecoration(gradient: AppGradients.primary(c)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: c.border),
                    boxShadow: AppShadows.soft(c),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -48),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _AvatarWithBadge(
                                letter: profile.avatarLetter,
                                path: profile.avatarPath,
                              ),
                              const Spacer(),
                              const _EditProfileButton(),
                            ],
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: TextStyle(
                                color: c.foreground,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.title,
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.location,
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: List.generate(stats.length, (i) {
                                final s = stats[i];
                                final isLast = i == stats.length - 1;
                                return Expanded(
                                  child: Container(
                                    margin: EdgeInsets.only(
                                      right: isLast ? 0 : 8,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: c.secondary,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          '${s.$2}',
                                          style: TextStyle(
                                            color: c.foreground,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          s.$1,
                                          style: TextStyle(
                                            color: c.mutedForeground,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 16),
                            _CvDownloadButton(
                              hasCv: profile.cvs.isNotEmpty,
                              onTap: () {
                                if (profile.cvs.isEmpty) {
                                  showCvsSheet(context);
                                } else {
                                  final primary = profile.cvs.firstWhere(
                                    (cv) => cv.isPrimary,
                                    orElse: () => profile.cvs.first,
                                  );
                                  AppToast.success(
                                    context,
                                    '${primary.name} indiriliyor…',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Card içerisindeki transform translate kart yüksekliğini eksiltiyor; düzeltme:
          Transform.translate(
            offset: const Offset(0, -56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      children: List.generate(menu.length, (i) {
                        final m = menu[i];
                        final isLast = i == menu.length - 1;
                        return Container(
                          decoration: BoxDecoration(
                            border: isLast
                                ? null
                                : Border(bottom: BorderSide(color: c.border)),
                          ),
                          child: _MenuRow(menu: m, isLast: isLast),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.go('/login'),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: c.destructive.withValues(alpha: 0.2),
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.logOut,
                            size: 16,
                            color: c.destructive,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Çıkış Yap',
                            style: TextStyle(
                              color: c.destructive,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppLogo(size: 14, color: c.mutedForeground),
                        const SizedBox(width: 6),
                        Text(
                          'Ada İş Akademi • v1.0.0',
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
        ],
      ),
    );
  }
}

class _AvatarWithBadge extends ConsumerStatefulWidget {
  const _AvatarWithBadge({required this.letter, required this.path});
  final String letter;
  final String? path;

  @override
  ConsumerState<_AvatarWithBadge> createState() => _AvatarWithBadgeState();
}

class _AvatarWithBadgeState extends ConsumerState<_AvatarWithBadge> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () => showAvatarPickerSheet(context, ref),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        scale: _pressed ? 0.96 : 1,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppShadows.elegant(c),
              ),
              child: ProfileAvatar(
                size: 80,
                letter: widget.letter,
                path: widget.path,
                borderRadius: BorderRadius.circular(20),
                fontSize: 28,
                borderColor: c.card,
                borderWidth: 4,
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.card, width: 3),
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.camera,
                  size: 12,
                  color: c.primaryForeground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatefulWidget {
  const _MenuRow({required this.menu, required this.isLast});
  final _Menu menu;
  final bool isLast;

  @override
  State<_MenuRow> createState() => _MenuRowState();
}

class _MenuRowState extends State<_MenuRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () => widget.menu.onTap(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _pressed ? c.secondary : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.menu.icon, size: 16, color: c.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.menu.label,
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.menu.trailing != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: c.secondary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  widget.menu.trailing!,
                  style: TextStyle(
                    color: c.mutedForeground,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(LucideIcons.chevronRight, size: 16, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}

class _CvDownloadButton extends StatefulWidget {
  const _CvDownloadButton({required this.hasCv, required this.onTap});
  final bool hasCv;
  final VoidCallback onTap;

  @override
  State<_CvDownloadButton> createState() => _CvDownloadButtonState();
}

class _CvDownloadButtonState extends State<_CvDownloadButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        scale: _pressed ? 0.97 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 44,
          decoration: BoxDecoration(
            color: c.accent.withValues(alpha: _pressed ? 0.18 : 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.hasCv ? LucideIcons.download : LucideIcons.upload,
                size: 16,
                color: c.accent,
              ),
              const SizedBox(width: 8),
              Text(
                widget.hasCv ? 'CV İndir (PDF)' : 'CV Yükle',
                style: TextStyle(
                  color: c.accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileButton extends StatefulWidget {
  const _EditProfileButton();

  @override
  State<_EditProfileButton> createState() => _EditProfileButtonState();
}

class _EditProfileButtonState extends State<_EditProfileButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () => showEditProfileSheet(context),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        curve: const Cubic(0.4, 0, 0.2, 1),
        scale: _pressed ? 0.97 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _pressed ? c.secondary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.pen, size: 12, color: c.foreground),
              const SizedBox(width: 6),
              Text(
                'Profili Düzenle',
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
