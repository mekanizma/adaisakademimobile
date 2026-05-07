import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/providers/mock_data.dart';
import '../../../l10n/app_strings.dart';

@immutable
class JobsFilter {
  const JobsFilter({
    this.types = const {},
    this.tags = const {},
    this.location = '',
    this.featuredOnly = false,
  });

  final Set<String> types;
  final Set<String> tags;
  final String location;
  final bool featuredOnly;

  bool get isEmpty =>
      types.isEmpty && tags.isEmpty && location.trim().isEmpty && !featuredOnly;

  JobsFilter copyWith({
    Set<String>? types,
    Set<String>? tags,
    String? location,
    bool? featuredOnly,
  }) {
    return JobsFilter(
      types: types ?? this.types,
      tags: tags ?? this.tags,
      location: location ?? this.location,
      featuredOnly: featuredOnly ?? this.featuredOnly,
    );
  }
}

Future<JobsFilter?> showJobsFilterSheet(
  BuildContext context, {
  required JobsFilter initial,
}) {
  return showProfileSheet<JobsFilter>(
    context: context,
    child: _JobsFilterSheet(initial: initial),
  );
}

class _JobsFilterSheet extends ConsumerStatefulWidget {
  const _JobsFilterSheet({required this.initial});
  final JobsFilter initial;

  @override
  ConsumerState<_JobsFilterSheet> createState() => _JobsFilterSheetState();
}

class _JobsFilterSheetState extends ConsumerState<_JobsFilterSheet> {
  late Set<String> _types = {...widget.initial.types};
  late Set<String> _tags = {...widget.initial.tags};
  late final TextEditingController _locController = TextEditingController(
    text: widget.initial.location,
  );
  late bool _featuredOnly = widget.initial.featuredOnly;

  @override
  void dispose() {
    _locController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(context);
    final c = context.c;
    final jobs = ref.watch(jobsProvider);
    final allTags = <String>{for (final j in jobs) ...j.tags}.toList()..sort();

    final typeOptions = <(String, String)>[
      (t.jobTypeFullTime, 'Tam Zamanlı'),
      (t.jobTypePartTime, 'Yarı Zamanlı'),
      (t.jobTypeRemote, 'Uzaktan'),
      (t.jobTypeIntern, 'Stajyer'),
      (t.jobTypeContract, 'Sözleşmeli'),
    ];

    return SheetScaffold(
      title: t.filtersTitle,
      subtitle: t.filtersSubtitle,
      heightFactor: 0.86,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionLabel(t.filtersWorkType),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: typeOptions
                  .map(
                    (opt) => _ChoiceChip(
                      label: opt.$1,
                      selected: _types.contains(opt.$2),
                      onTap: () => setState(() {
                        if (_types.contains(opt.$2)) {
                          _types.remove(opt.$2);
                        } else {
                          _types.add(opt.$2);
                        }
                      }),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 22),
            _SectionLabel(t.filtersLocation),
            const SizedBox(height: 10),
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: c.background,
                border: Border.all(color: c.border),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.mapPin, size: 16, color: c.mutedForeground),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _locController,
                      cursorColor: c.primary,
                      style: TextStyle(color: c.foreground, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'İstanbul, Ankara, ...',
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
            const SizedBox(height: 22),
            if (allTags.isNotEmpty) ...[
              _SectionLabel(t.filtersTags),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: allTags
                    .map(
                      (tag) => _ChoiceChip(
                        label: tag,
                        selected: _tags.contains(tag),
                        onTap: () => setState(() {
                          if (_tags.contains(tag)) {
                            _tags.remove(tag);
                          } else {
                            _tags.add(tag);
                          }
                        }),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
            ],
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _featuredOnly = !_featuredOnly),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                decoration: BoxDecoration(
                  color: c.background,
                  border: Border.all(color: c.border),
                  borderRadius: BorderRadius.circular(14),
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
                        LucideIcons.sparkles,
                        size: 16,
                        color: c.foreground,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t.filtersFeaturedOnly,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Switch.adaptive(
                      value: _featuredOnly,
                      activeThumbColor: Colors.white,
                      activeTrackColor: c.primary,
                      onChanged: (v) => setState(() => _featuredOnly = v),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 420;

          final clearButton = AppButton(
            label: t.filtersClear,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.defaultV,
            onPressed: () {
              setState(() {
                _types = {};
                _tags = {};
                _locController.clear();
                _featuredOnly = false;
              });
            },
          );
          final applyButton = AppButton(
            label: t.filtersApply,
            variant: AppButtonVariant.hero,
            size: AppButtonSize.defaultV,
            onPressed: () {
              Navigator.of(context).pop(
                JobsFilter(
                  types: _types,
                  tags: _tags,
                  location: _locController.text.trim(),
                  featuredOnly: _featuredOnly,
                ),
              );
            },
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                clearButton,
                const SizedBox(height: 10),
                applyButton,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: clearButton),
              const SizedBox(width: 12),
              Expanded(child: applyButton),
            ],
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Text(
      text,
      style: TextStyle(
        color: c.mutedForeground,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.secondary,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? c.primaryForeground : c.foreground,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
