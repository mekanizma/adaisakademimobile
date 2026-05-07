import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../data/models/corporate.dart';
import '../../data/providers/mock_data.dart';
import '../../data/providers/status_meta.dart';
import '../../l10n/app_strings.dart';

enum _CandSort { matchDesc, nameAsc }

class CandidatesPage extends ConsumerStatefulWidget {
  const CandidatesPage({super.key, this.embedded = false});

  /// `true` olduğunda sayfa, başlık/altyazı bloğu olmadan; üst scroll'a
  /// bırakılmış halde render edilir. Operasyon sayfasında alt sekme olarak
  /// kullanılır.
  final bool embedded;

  @override
  ConsumerState<CandidatesPage> createState() => _CandidatesPageState();
}

class _CandidatesPageState extends ConsumerState<CandidatesPage> {
  String _tab = 'all';
  final _controller = TextEditingController();
  String _q = '';
  _CandSort _sort = _CandSort.matchDesc;

  void _showSortSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final loc = AppStrings.of(ctx);
        final col = ctx.c;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(ctx).bottom + 16,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: col.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: col.border),
              boxShadow: AppShadows.soft(col),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Text(
                      loc.corpSortTitle,
                      style: TextStyle(
                        color: col.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _sortTile(
                    ctx,
                    loc,
                    col,
                    _CandSort.matchDesc,
                    loc.corpSortMatch,
                  ),
                  _sortTile(ctx, loc, col, _CandSort.nameAsc, loc.corpSortName),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sortTile(
    BuildContext sheetCtx,
    AppStrings loc,
    AppColors col,
    _CandSort mode,
    String label,
  ) {
    final sel = _sort == mode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          setState(() => _sort = mode);
          Navigator.of(sheetCtx).pop();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                sel ? LucideIcons.check : LucideIcons.circle,
                size: 18,
                color: sel ? col.primary : col.mutedForeground,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: col.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    final candidates = ref.watch(candidatesProvider);
    final postings = ref.watch(postingsProvider);
    final tabs = <(String, String)>[
      ('all', s.candsTabAll),
      ('newC', s.candsTabNew),
      ('shortlist', s.candsTabShortlist),
      ('accepted', s.candsTabAccepted),
      ('rejected', s.candsTabRejected),
    ];
    final filtered =
        candidates
            .where(
              (cand) =>
                  (_tab == 'all' || cand.status.name == _tab) &&
                  (_q.isEmpty ||
                      (cand.name + cand.title).toLowerCase().contains(
                        _q.toLowerCase(),
                      )),
            )
            .toList()
          ..sort((a, b) {
            switch (_sort) {
              case _CandSort.matchDesc:
                final m = b.matchScore.compareTo(a.matchScore);
                if (m != 0) return m;
                return a.name.compareTo(b.name);
              case _CandSort.nameAsc:
                return a.name.compareTo(b.name);
            }
          });
    final newCount = candidates
        .where((cand) => cand.status == CandStatus.newC)
        .length;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, widget.embedded ? 8 : 24, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.embedded) ...[
                Text(
                  s.candsTitle,
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.candsSubtitle(candidates.length, newCount),
                  style: TextStyle(color: c.mutedForeground, fontSize: 14),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: c.card,
                        border: Border.all(color: c.border),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.search,
                            size: 16,
                            color: c.mutedForeground,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              onChanged: (v) => setState(() => _q = v),
                              cursorColor: c.primary,
                              style: TextStyle(
                                color: c.foreground,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                hintText: s.candsSearchHint,
                                hintStyle: TextStyle(
                                  color: c.mutedForeground,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                isCollapsed: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _showSortSheet,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppShadows.soft(c),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.slidersHorizontal,
                        size: 16,
                        color: c.primaryForeground,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: tabs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final t = tabs[i];
                    final active = _tab == t.$1;
                    return GestureDetector(
                      onTap: () => setState(() => _tab = t.$1),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: active ? c.primary : c.secondary,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: active ? AppShadows.soft(c) : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          t.$2,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: active
                                ? c.primaryForeground
                                : c.secondaryForeground,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
            child: Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: c.muted,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    alignment: Alignment.center,
                    child: const Text('👥', style: TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.candsEmptyTitle,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.candsEmptyHint,
                    style: TextStyle(color: c.mutedForeground, fontSize: 14),
                  ),
                ],
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: filtered.map((cand) {
                final posting = postings
                    .where((p) => p.id == cand.postingId)
                    .firstOrNull;
                final meta = candidateStatusMeta(context, cand.status);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () =>
                        context.push('/corporate/candidates/${cand.id}'),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: c.card,
                        border: Border.all(color: c.border),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppShadows.sm(c),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            cand.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: c.foreground,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            cand.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: c.mutedForeground,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [c.accent, c.primary],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '%${cand.matchScore}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      LucideIcons.mapPin,
                                      size: 12,
                                      color: c.mutedForeground,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      cand.location,
                                      style: TextStyle(
                                        color: c.mutedForeground,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '•',
                                      style: TextStyle(
                                        color: c.mutedForeground,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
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
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: meta.bg,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        meta.label,
                                        style: TextStyle(
                                          color: meta.fg,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${cand.appliedAt} önce',
                                      style: TextStyle(
                                        color: c.mutedForeground,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
    );

    if (widget.embedded) return body;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: body,
    );
  }
}
