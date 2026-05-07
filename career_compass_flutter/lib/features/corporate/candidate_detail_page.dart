import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_shell.dart';
import '../../data/models/company_profile.dart';
import '../../data/models/corporate.dart';
import '../../data/providers/company_profile_provider.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/status_meta.dart';
import '../../l10n/app_strings.dart';

class CandidateDetailPage extends ConsumerWidget {
  const CandidateDetailPage({super.key, required this.id});
  final String id;

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    Candidate cand,
  ) async {
    final billing = ref.read(companyProfileProvider).billing;
    ref.read(candidatesProvider.notifier).accept(cand.id);
    ref
        .read(companyProfileProvider.notifier)
        .addAcceptedCandidate(
          AcceptedCandidate(
            id: 'ac-${cand.id}-${DateTime.now().millisecondsSinceEpoch}',
            name: cand.name,
            position: cand.title,
            acceptedAt: DateTime.now(),
            fee: billing.feePerCandidate,
          ),
        );
    if (context.mounted) {
      AppToast.success(context, '${cand.name} kabul edildi');
    }
  }

  void _reject(BuildContext context, WidgetRef ref, Candidate cand) {
    ref.read(candidatesProvider.notifier).reject(cand.id);
    AppToast.info(context, '${cand.name} reddedildi');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final cand = ref
        .watch(candidatesProvider)
        .where((x) => x.id == id)
        .firstOrNull;
    if (cand == null) {
      return AppShell(
        child: Center(
          child: Text(
            s.candNotFound,
            style: TextStyle(
              color: c.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
    final posting = ref
        .watch(postingsProvider)
        .where((p) => p.id == cand.postingId)
        .firstOrNull;
    final meta = candidateStatusMeta(context, cand.status);
    final isFinal =
        cand.status == CandStatus.accepted ||
        cand.status == CandStatus.rejected;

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
                icon: const Icon(LucideIcons.x),
                label: 'Reddet',
                disabled: isFinal,
                onPressed: isFinal ? null : () => _reject(context, ref, cand),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                variant: AppButtonVariant.hero,
                size: AppButtonSize.lg,
                icon: const Icon(LucideIcons.check),
                label: 'Kabul Et',
                disabled: isFinal,
                onPressed: isFinal ? null : () => _accept(context, ref, cand),
              ),
            ),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
              decoration: BoxDecoration(
                gradient: AppGradients.primary(c),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.canPop()
                            ? context.pop()
                            : context.go(
                                '/corporate/operations',
                                extra: const {'tab': 'candidates'},
                              ),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            LucideIcons.arrowLeft,
                            size: 16,
                            color: c.primaryForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: cand.bg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 4,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      cand.avatar,
                      style: TextStyle(
                        color: cand.fg,
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    cand.name,
                    style: TextStyle(
                      color: c.primaryForeground,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cand.title,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.mapPin,
                        size: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        cand.location,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: c.card,
                    border: Border.all(color: c.border),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppShadows.soft(c),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Uyum Skoru',
                                style: TextStyle(
                                  color: c.mutedForeground,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ShaderMask(
                                shaderCallback: (rect) =>
                                    AppGradients.accent(c).createShader(rect),
                                child: Text(
                                  '%${cand.matchScore}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: meta.bg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  meta.label,
                                  style: TextStyle(
                                    color: meta.fg,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 140,
                                ),
                                child: Text(
                                  posting?.title ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _circleBtn(c, LucideIcons.mail, () {
                            AppToast.info(context, s.corpContactMail);
                            Clipboard.setData(
                              ClipboardData(
                                text:
                                    '${cand.name.toLowerCase().replaceAll(' ', '.')}@aday.mock',
                              ),
                            );
                          }),
                          const SizedBox(width: 8),
                          _circleBtn(
                            c,
                            LucideIcons.phone,
                            () => AppToast.info(context, s.corpContactPhone),
                          ),
                          const SizedBox(width: 8),
                          _circleBtn(
                            c,
                            LucideIcons.calendar,
                            () => AppToast.info(context, s.corpContactCal),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'CV',
                          style: TextStyle(
                            color: c.foreground,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            final link =
                                'https://adaisakademi.app/cv/${cand.id}.pdf';
                            await Clipboard.setData(ClipboardData(text: link));
                            if (context.mounted) {
                              AppToast.success(context, s.corpCvDownloaded);
                            }
                          },
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.download,
                                size: 12,
                                color: c.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'İndir',
                                style: TextStyle(
                                  color: c.accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "8+ yıllık ürün tasarım deneyimi. Notion, Stripe ve Spotify gibi global SaaS ürünlerinde kullanıcı odaklı arayüzler tasarladı. Tasarım sistemleri, araştırma ve prototipleme konularında uzman.",
                      style: TextStyle(
                        color: c.mutedForeground,
                        fontSize: 14,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Yetenek Eşleşmesi',
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SkillBar(name: 'Figma', level: 95),
                    const SizedBox(height: 12),
                    _SkillBar(name: 'Design Systems', level: 90),
                    const SizedBox(height: 12),
                    _SkillBar(name: 'User Research', level: 82),
                    const SizedBox(height: 12),
                    _SkillBar(name: 'Prototyping', level: 88),
                    const SizedBox(height: 24),
                    Text(
                      'Deneyim',
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _expBox(
                      c,
                      'Senior Product Designer',
                      'Stripe',
                      '2021 — Bugün',
                    ),
                    const SizedBox(height: 10),
                    _expBox(c, 'Product Designer', 'Spotify', '2018 — 2021'),
                    const SizedBox(height: 10),
                    _expBox(c, 'UI/UX Designer', 'Trendyol', '2015 — 2018'),
                    const SizedBox(height: 24),
                    Text(
                      'Notlar',
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: c.card,
                        border: Border.all(color: c.border),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(LucideIcons.star, size: 16, color: c.warning),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Portfolyosu çok güçlü, mülakata çağırmaya değer.',
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 14,
                                height: 1.5,
                              ),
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
      ),
    );
  }

  Widget _circleBtn(AppColors c, IconData icon, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: c.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: c.foreground),
      ),
    ),
  );

  Widget _expBox(AppColors c, String role, String company, String period) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.card,
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role,
              style: TextStyle(
                color: c.foreground,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$company • $period',
              style: TextStyle(color: c.mutedForeground, fontSize: 12),
            ),
          ],
        ),
      );
}

class _SkillBar extends StatelessWidget {
  const _SkillBar({required this.name, required this.level});
  final String name;
  final int level;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              name,
              style: TextStyle(
                color: c.foreground,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              '$level%',
              style: TextStyle(color: c.mutedForeground, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 6,
            color: c.secondary,
            child: FractionallySizedBox(
              widthFactor: level / 100,
              alignment: Alignment.centerLeft,
              child: Container(
                decoration: BoxDecoration(gradient: AppGradients.accent(c)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
