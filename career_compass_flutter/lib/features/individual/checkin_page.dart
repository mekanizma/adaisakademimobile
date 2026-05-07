import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_button.dart';
import '../../data/models/check_in.dart';
import '../../data/providers/check_ins_provider.dart';
import '../../data/providers/mock_data.dart';
import '../../l10n/app_strings.dart';

class CheckInPage extends ConsumerStatefulWidget {
  const CheckInPage({super.key});

  @override
  ConsumerState<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends ConsumerState<CheckInPage> {
  bool _scanning = false;
  bool _torch = false;
  MobileScannerController? _controller;
  DateTime? _lastHandledAt;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _openScanner() {
    setState(() {
      _scanning = true;
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        formats: const [BarcodeFormat.qrCode],
      );
    });
  }

  void _closeScanner() {
    _controller?.dispose();
    setState(() {
      _scanning = false;
      _controller = null;
      _torch = false;
    });
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty) return;

    final now = DateTime.now();
    if (_lastHandledAt != null &&
        now.difference(_lastHandledAt!).inMilliseconds < 1500) {
      return;
    }
    _lastHandledAt = now;

    final result = ref.read(checkInsProvider.notifier).toggleByQrCode(code);
    if (result == null) {
      HapticFeedback.lightImpact();
      AppToast.error(context, AppStrings.of(context).checkinUnknownCode);
      return;
    }
    HapticFeedback.mediumImpact();
    final jobs = ref.read(jobsProvider);
    final job = jobs.where((j) => j.id == result.application.jobId).firstOrNull;
    final name = job?.title ?? '';
    final isIn = result.record.type == CheckType.checkIn;
    AppToast.success(
      context,
      AppStrings.of(context).checkinSuccess(name, isIn),
    );
    _closeScanner();
  }

  String _fmtTime(DateTime t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _fmtDate(DateTime t) {
    final today = DateTime.now();
    final isToday =
        t.year == today.year && t.month == today.month && t.day == today.day;
    if (isToday) return AppStrings.of(context).checkinToday;
    final dd = t.day.toString().padLeft(2, '0');
    final mo = t.month.toString().padLeft(2, '0');
    return '$dd.$mo.${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(context);
    final c = context.c;
    final apps = ref.watch(applicationsProvider);
    final jobs = ref.watch(jobsProvider);
    final records = ref.watch(checkInsProvider);
    final history = [...records]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.checkinTitle,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t.checkinSubtitle,
                  style: TextStyle(color: c.mutedForeground, fontSize: 14),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: c.card,
                  border: Border.all(color: c.border),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppShadows.sm(c),
                ),
                clipBehavior: Clip.antiAlias,
                child: _scanning && _controller != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          MobileScanner(
                            controller: _controller!,
                            onDetect: _onDetect,
                            errorBuilder: (ctx, err) => Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  t.checkinNoCamera,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: c.foreground,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 12,
                            top: 12,
                            child: _RoundIconButton(
                              icon: LucideIcons.x,
                              onTap: _closeScanner,
                            ),
                          ),
                          Positioned(
                            right: 12,
                            top: 12,
                            child: _RoundIconButton(
                              icon: _torch
                                  ? LucideIcons.flashlightOff
                                  : LucideIcons.flashlight,
                              onTap: () async {
                                await _controller?.toggleTorch();
                                if (mounted) setState(() => _torch = !_torch);
                              },
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 16,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  t.checkinScanHint,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: c.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                LucideIcons.qrCode,
                                size: 44,
                                color: c.accent,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              t.checkinScanCta,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: c.foreground,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t.checkinScanHint,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 18),
                            AppButton(
                              variant: AppButtonVariant.hero,
                              size: AppButtonSize.lg,
                              icon: const Icon(LucideIcons.scanLine),
                              label: t.checkinScanCta,
                              onPressed: _openScanner,
                              expand: false,
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (apps.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                t.checkinToday,
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: apps.map((a) {
                  final job = jobs.where((j) => j.id == a.jobId).firstOrNull;
                  if (job == null) return const SizedBox.shrink();
                  final last = ref
                      .read(checkInsProvider.notifier)
                      .lastFor(a.id);
                  final isIn = last != null && last.type == CheckType.checkIn;
                  return Padding(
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
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: job.logoBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              job.logo,
                              style: TextStyle(
                                color: job.logoFg,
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
                                Text(
                                  job.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.foreground,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  job.company,
                                  style: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isIn
                                  ? c.success.withValues(alpha: 0.15)
                                  : c.muted,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isIn ? t.checkinIn : t.checkinOut,
                              style: TextStyle(
                                color: isIn ? c.success : c.mutedForeground,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 22),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              t.checkinHistory,
              style: TextStyle(
                color: c.foreground,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: c.background,
                  border: Border.all(color: c.border),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.history,
                      size: 18,
                      color: c.mutedForeground,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      t.checkinNoHistory,
                      style: TextStyle(color: c.mutedForeground, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: history.map((r) {
                  final app = apps
                      .where((a) => a.id == r.applicationId)
                      .firstOrNull;
                  final job = app == null
                      ? null
                      : jobs.where((j) => j.id == app.jobId).firstOrNull;
                  final isIn = r.type == CheckType.checkIn;
                  return Padding(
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
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isIn
                                  ? c.success.withValues(alpha: 0.15)
                                  : c.destructive.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              isIn ? LucideIcons.logIn : LucideIcons.logOut,
                              size: 18,
                              color: isIn ? c.success : c.destructive,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${isIn ? t.checkinIn : t.checkinOut}'
                                  '${job != null ? ' · ${job.title}' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.foreground,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${_fmtDate(r.timestamp)} • ${_fmtTime(r.timestamp)}',
                                  style: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}
