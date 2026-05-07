import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_shell.dart';
import '../../data/models/corporate.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/status_meta.dart';
import '../../l10n/app_strings.dart';
import 'sheets/edit_posting_sheet.dart';
import 'sheets/manage_posting_sheet.dart';

class PostingDetailPage extends ConsumerWidget {
  const PostingDetailPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final p = ref.watch(postingsProvider).where((x) => x.id == id).firstOrNull;
    if (p == null) {
      return AppShell(
        child: Center(
          child: Text(
            s.postingsEmptyTitle,
            style: TextStyle(
              color: c.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final list = ref
        .watch(candidatesProvider)
        .where((cand) => cand.postingId == p.id)
        .toList();
    final meta = postingStatusMeta(context, p.status);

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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 380;
            final editButton = AppButton(
              variant: AppButtonVariant.outline,
              size: narrow ? AppButtonSize.defaultV : AppButtonSize.lg,
              icon: const Icon(LucideIcons.pen),
              label: s.postingEdit,
              onPressed: () => showEditPostingSheet(context, postingId: p.id),
            );
            final manageButton = AppButton(
              variant: AppButtonVariant.hero,
              size: narrow ? AppButtonSize.defaultV : AppButtonSize.lg,
              label: s.postingManage,
              onPressed: () async {
                final removed = await showManagePostingSheet(
                  context,
                  postingId: p.id,
                );
                if (removed && context.mounted) {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/corporate/postings');
                  }
                }
              },
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  editButton,
                  const SizedBox(height: 8),
                  manageButton,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: editButton),
                const SizedBox(width: 8),
                Expanded(child: manageButton),
              ],
            );
          },
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.canPop()
                        ? context.pop()
                        : context.go('/corporate/postings'),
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
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      final text =
                          '${p.title}\n${p.department} · ${p.location}\nAda İş Akademi';
                      await Clipboard.setData(ClipboardData(text: text));
                      if (context.mounted) {
                        AppToast.success(context, s.corpClipboardSummary);
                      }
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: c.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LucideIcons.share2,
                        size: 16,
                        color: c.foreground,
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _showPostingActionsMenu(context, ref, p),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        border: Border.all(color: c.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LucideIcons.ellipsisVertical,
                        size: 16,
                        color: c.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: meta.dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        meta.label,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• ${p.postedAt}',
                        style: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.title,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${p.department} • ${p.location} • ${p.type}',
                    style: TextStyle(color: c.mutedForeground, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _statBox(
                      c,
                      LucideIcons.users,
                      '${p.applicants}',
                      s.postingApplicants,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statBox(
                      c,
                      LucideIcons.eye,
                      '${p.views}',
                      s.postingViews,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statBox(
                      c,
                      LucideIcons.users,
                      '+${p.newToday}',
                      s.postingToday,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                s.postingCandidates(list.length),
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          s.postingEmpty,
                          style: TextStyle(
                            color: c.mutedForeground,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      children: list.map((cand) {
                        final cm = candidateStatusMeta(context, cand.status);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => context.push(
                              '/corporate/candidates/${cand.id}',
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: c.card,
                                border: Border.all(color: c.border),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: cand.bg,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      cand.avatar,
                                      style: TextStyle(
                                        color: cand.fg,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cand.name,
                                          style: TextStyle(
                                            color: c.foreground,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cm.bg,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            cm.label,
                                            style: TextStyle(
                                              color: cm.fg,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.accent.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '%${cand.matchScore}',
                                      style: TextStyle(
                                        color: c.accent,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPostingActionsMenu(
    BuildContext context,
    WidgetRef ref,
    Posting p,
  ) async {
    final loc = AppStrings.of(context);
    final c = context.c;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text(
                loc.corpPostingMenuTitle,
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ListTile(
              leading: Icon(LucideIcons.pen, color: c.foreground, size: 20),
              title: Text(loc.corpPostingMenuEdit),
              onTap: () {
                Navigator.of(ctx).pop();
                showEditPostingSheet(context, postingId: p.id);
              },
            ),
            ListTile(
              leading: Icon(LucideIcons.settings, color: c.foreground, size: 20),
              title: Text(loc.corpPostingMenuManage),
              onTap: () async {
                Navigator.of(ctx).pop();
                final removed = await showManagePostingSheet(
                  context,
                  postingId: p.id,
                );
                if (removed && context.mounted) {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/corporate/postings');
                  }
                }
              },
            ),
            ListTile(
              leading: Icon(LucideIcons.share2, color: c.foreground, size: 20),
              title: Text(loc.corpPostingMenuShare),
              onTap: () async {
                Navigator.of(ctx).pop();
                final text =
                    '${p.title}\n${p.department} · ${p.location}\nAda İş Akademi';
                await Clipboard.setData(ClipboardData(text: text));
                if (context.mounted) {
                  AppToast.success(context, loc.corpClipboardSummary);
                }
              },
            ),
            ListTile(
              leading: Icon(LucideIcons.users, color: c.foreground, size: 20),
              title: Text(loc.corpPostingMenuCandidates),
              onTap: () {
                Navigator.of(ctx).pop();
                context.go(
                  '/corporate/operations',
                  extra: const {'tab': 'candidates'},
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _statBox(AppColors c, IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: c.accent),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: c.foreground,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          Text(label, style: TextStyle(color: c.mutedForeground, fontSize: 10)),
        ],
      ),
    );
  }
}
