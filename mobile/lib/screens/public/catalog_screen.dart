import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_tokens.g.dart';
import '../../data/models/student_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/core_providers.dart';
import '../../presentation/providers/student_providers.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/course_card.dart';

/// What the shell's app bar needs to show the filter button: how many filters are on, and how to open the sheet.
typedef CatalogFilterAction = ({int active, VoidCallback open});

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key, this.embedded = false, this.filterAction});

  /// Inside the student bottom-bar shell: the shell's app bar and bottom bar are used, so no app bar of its own.
  final bool embedded;

  /// Embedded only: set to the filter button's data (null while there is nothing to filter) so the shell can draw it beside search.
  final ValueNotifier<CatalogFilterAction?>? filterAction;

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _search = TextEditingController();
  String _q = '';
  String? _subject; // null = every subject
  String? _lang; // null = every language
  String? _teacher; // null = every teacher

  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _apply(String v) => setState(() => _q = v.trim());

  /// Results follow the typing after a short pause; Enter searches straight away.
  void _onTyping(String v) {
    setState(() {}); // shows or hides the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _apply(v));
  }

  void _clear() {
    _debounce?.cancel();
    _search.clear();
    setState(() {
      _q = '';
      _subject = null;
      _lang = null;
      _teacher = null;
    });
  }

  static OutlineInputBorder _pill(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        borderSide: width == 0 ? BorderSide.none : BorderSide(color: color, width: width),
      );

  static List<String> _distinct(Iterable<String?> values) {
    final seen = <String>{};
    return [
      for (final v in values)
        if (v != null && v.isNotEmpty && seen.add(v)) v,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loggedIn = ref.watch(sessionProvider).isLoggedIn;
    final courses = ref.watch(catalogProvider(_q));
    final all = courses.valueOrNull ?? const <CourseCard>[];
    final subjects = _distinct(all.map((c) => c.subject));
    final languages = _distinct(all.map((c) => c.language)).where((c) => const ['en', 'mr', 'hi'].contains(c)).toList();
    // A filter that no longer matches anything in the current results is ignored, not left stuck on.
    final subject = subjects.contains(_subject) ? _subject : null;
    final lang = languages.contains(_lang) ? _lang : null;
    final teachers = _distinct(all.map((c) => c.teacherName));
    final teacher = teachers.contains(_teacher) ? _teacher : null;
    final activeFilters = (lang != null ? 1 : 0) + (teacher != null ? 1 : 0);
    String langName(String code) => switch (code) { 'en' => l.pLangEn, 'mr' => l.pLangMr, _ => l.pLangHi };
    final filtered = [
      for (final c in all)
        if ((subject == null || c.subject == subject) && (lang == null || c.language == lang) && (teacher == null || c.teacherName == teacher)) c,
    ];
    Future<void> openFilters() async {
      final picked = await showModalBottomSheet<(String?, String?)>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: AppTokens.surface,
        builder: (_) => _FilterSheet(
          courses: [for (final c in all) if (subject == null || c.subject == subject) c],
          languages: [for (final c in languages) (c, langName(c))],
          teachers: teachers,
          lang: lang,
          teacher: teacher,
        ),
      );
      // null = the sheet was dismissed, so nothing changes.
      if (picked != null) {
        setState(() {
          _lang = picked.$1;
          _teacher = picked.$2;
        });
      }
    }

    final canFilter = languages.length > 1 || teachers.length > 1;
    final notifier = widget.filterAction;
    if (widget.embedded && notifier != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) notifier.value = canFilter ? (active: activeFilters, open: openFilters) : null;
      });
    }
    return Scaffold(
      backgroundColor: AppTokens.surface,
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(l.pCourses),
              actions: [if (!loggedIn) TextButton(onPressed: () => context.go('/login'), child: Text(l.loginTitle))],
            ),
      body: Column(
        children: [
          // Search: a soft grey pill with no outline, and a filter button for language beside it.
          // Embedded: search and the filter button both live in the shell's app bar, so there is no row here.
          if (!widget.embedded)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS1, AppTokens.spaceS4, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Row(
                  children: [
                    Expanded(
                      // White pill with a thin border and a soft shadow, so it stands out from the page.
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                          boxShadow: const [BoxShadow(color: AppTokens.shadow, blurRadius: 10, offset: Offset(0, 3))],
                        ),
                        child: TextField(
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: l.pSearch,
                          filled: true,
                          fillColor: AppTokens.surface,
                          contentPadding: const EdgeInsets.symmetric(vertical: AppTokens.spaceS3),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppTokens.brandNavy, size: 24),
                          suffixIcon: _search.text.isEmpty && _q.isEmpty
                              ? null
                              : IconButton(tooltip: l.pClearSearch, icon: const Icon(Icons.close_rounded), onPressed: _clear),
                          border: _pill(AppTokens.border, 1),
                          enabledBorder: _pill(AppTokens.border, 1),
                          focusedBorder: _pill(AppTokens.interactive, 2),
                        ),
                        onChanged: _onTyping,
                        onSubmitted: (v) {
                          _debounce?.cancel();
                          _apply(v);
                        },
                        ),
                      ),
                    ),
                    if (canFilter) ...[
                      const SizedBox(width: AppTokens.spaceS3),
                      Badge(
                        isLabelVisible: activeFilters > 0,
                        backgroundColor: AppTokens.actionPrimary,
                        textColor: AppTokens.actionPrimaryText,
                        label: Text('$activeFilters'),
                        child: IconButton.filled(
                          tooltip: l.fFilters,
                          // Solid navy button so the filter is easy to spot (the orange dot says a filter is on).
                          style: IconButton.styleFrom(backgroundColor: AppTokens.brandNavy, foregroundColor: AppTokens.brandWhite, minimumSize: const Size(46, 46), elevation: 3, shadowColor: AppTokens.shadow),
                          icon: const Icon(Icons.tune_rounded, size: 24),
                          onPressed: openFilters,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (subjects.length > 1)
            _ChipRow(
              allLabel: l.pAll,
              moreLabel: l.pMore,
              options: [for (final s in subjects) (s, s)],
              selected: subject,
              onSelected: (v) => setState(() => _subject = v),
            ),
          // Filters chosen in the sheet stay visible here, and one tap removes each.
          if (lang != null || teacher != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, AppTokens.spaceS2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(spacing: AppTokens.spaceS2, runSpacing: AppTokens.spaceS1, children: [
                  if (lang != null) _ActiveChip(label: langName(lang), clearLabel: l.pClearSearch, onClear: () => setState(() => _lang = null)),
                  if (teacher != null) _ActiveChip(label: teacher, clearLabel: l.pClearSearch, onClear: () => setState(() => _teacher = null)),
                ]),
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: courses.when(
              loading: () => const _Skeletons(),
              error: (e, _) => EmptyState(title: e.toString(), actionLabel: l.tryAgain, onAction: () => ref.invalidate(catalogProvider(_q))),
              data: (_) => RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(catalogProvider(_q));
                  await ref.read(catalogProvider(_q).future);
                },
                child: filtered.isEmpty
                    ? _NoResults(onClear: (_q.isEmpty && subject == null && activeFilters == 0) ? null : _clear)
                    : _CourseList(courses: filtered),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter chip shown under the search bar for a chosen filter; one tap removes it.
class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.clearLabel, required this.onClear});

  final String label;
  final String clearLabel;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, $clearLabel',
      child: InkWell(
        onTap: onClear,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: Container(
          padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, 6, AppTokens.spaceS2, 6),
          decoration: BoxDecoration(color: AppTokens.selectedBg, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(color: AppTokens.text, fontSize: AppTokens.textSm, fontWeight: FontWeight.w700)),
              const SizedBox(width: 4),
              const Icon(Icons.close, size: 16, color: AppTokens.text),
            ],
          ),
        ),
      ),
    );
  }
}

/// The filter sheet: language and teacher as chips, Reset, and one button that shows how many courses match. Pops (language, teacher).
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.courses, required this.languages, required this.teachers, required this.lang, required this.teacher});

  final List<CourseCard> courses; // already narrowed by the subject chip
  final List<(String, String)> languages; // (code, label)
  final List<String> teachers;
  final String? lang;
  final String? teacher;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _lang = widget.lang;
  late String? _teacher = widget.teacher;

  int get _count => widget.courses.where((c) => (_lang == null || c.language == _lang) && (_teacher == null || c.teacherName == _teacher)).length;

  Widget _group(String title, List<(String, String)> options, String? selected, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spaceS4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textBase, fontWeight: FontWeight.w800)),
          const SizedBox(height: AppTokens.spaceS2),
          Wrap(
            spacing: AppTokens.spaceS2,
            runSpacing: AppTokens.spaceS2,
            children: [
              for (final (value, label) in options)
                ChoiceChip(
                  label: Text(label),
                  selected: selected == value,
                  showCheckmark: false,
                  selectedColor: AppTokens.brandNavy,
                  backgroundColor: AppTokens.surface,
                  side: BorderSide(color: selected == value ? AppTokens.brandNavy : AppTokens.border),
                  shape: const StadiumBorder(),
                  labelStyle: TextStyle(color: selected == value ? AppTokens.brandWhite : AppTokens.text, fontSize: AppTokens.textSm, fontWeight: FontWeight.w700),
                  onSelected: (on) => onChanged(on ? value : null),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final any = _lang != null || _teacher != null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, AppTokens.spaceS3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.fFilters, style: Theme.of(context).textTheme.titleLarge)),
                TextButton(onPressed: any ? () => setState(() { _lang = null; _teacher = null; }) : null, child: Text(l.fReset)),
              ],
            ),
            const SizedBox(height: AppTokens.spaceS2),
            if (widget.languages.length > 1) _group(l.sLanguage, widget.languages, _lang, (v) => setState(() => _lang = v)),
            if (widget.teachers.length > 1) _group(l.fTeacher, [for (final t in widget.teachers) (t, t)], _teacher, (v) => setState(() => _teacher = v)),
            AppButton(label: l.fShowResults('$_count'), expand: true, onPressed: _count == 0 ? null : () => Navigator.of(context).pop((_lang, _teacher))),
          ],
        ),
      ),
    );
  }
}

/// One horizontal row of filter chips: "All" first, then the options. Tapping the chosen one again clears it.
/// The chosen chip carries a tick and is scrolled into view, and the right edge fades out so a long list shows it can be swiped.
class _ChipRow extends StatefulWidget {
  const _ChipRow({required this.allLabel, required this.moreLabel, required this.options, required this.selected, required this.onSelected});

  final String allLabel;
  final String moreLabel;
  final List<(String, String)> options; // (value, label)
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  State<_ChipRow> createState() => _ChipRowState();
}

class _ChipRowState extends State<_ChipRow> {
  final _selectedKey = GlobalKey();

  @override
  void didUpdateWidget(_ChipRow old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _selectedKey.currentContext;
        if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.5, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      });
    }
  }

  static const _maxChips = 6;

  Future<void> _openMore() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppTokens.surface,
      builder: (c) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final (value, label) in widget.options)
                ListTile(
                  title: Text(label, style: TextStyle(fontWeight: widget.selected == value ? FontWeight.w800 : FontWeight.w500)),
                  trailing: widget.selected == value ? const Icon(Icons.check_circle_rounded, color: AppTokens.actionPrimary) : null,
                  onTap: () => Navigator.of(c).pop(value),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) widget.onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.options.length > _maxChips
        ? [
            ...widget.options.take(_maxChips),
            // A subject picked from "More" is shown as a chip too, so the choice is visible.
            ...widget.options.skip(_maxChips).where((o) => o.$1 == widget.selected),
          ]
        : widget.options;
    Widget chip(String label, bool on, VoidCallback onTap) => Padding(
          key: on ? _selectedKey : null,
          padding: const EdgeInsets.only(right: AppTokens.spaceS2),
          child: Semantics(
            button: true,
            selected: on,
            label: label,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppTokens.sizeTapTarget),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS3, vertical: 6),
                    decoration: BoxDecoration(
                      color: on ? AppTokens.brandNavy : AppTokens.surface,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      border: Border.all(color: on ? AppTokens.brandNavy : AppTokens.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (on) ...[const Icon(Icons.check_rounded, size: 16, color: AppTokens.brandWhite), const SizedBox(width: 4)],
                        Text(label, style: TextStyle(color: on ? AppTokens.brandWhite : AppTokens.text, fontSize: AppTokens.textSm, fontWeight: on ? FontWeight.w800 : FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    return SizedBox(
      height: AppTokens.sizeTapTarget,
      child: Stack(
        children: [
          ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS7, 0),
            children: [
              chip(widget.allLabel, widget.selected == null, () => widget.onSelected(null)),
              for (final (value, label) in shown) chip(label, widget.selected == value, () => widget.onSelected(widget.selected == value ? null : value)),
              // Many subjects: the first few as chips, the rest behind "More" (the chosen one always stays visible).
              if (widget.options.length > _maxChips) chip('${widget.moreLabel} ▾', false, _openMore),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: AppTokens.spaceS6,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(colors: [AppTokens.surface.withValues(alpha: 0), AppTokens.surface])),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseList extends StatelessWidget {
  const _CourseList({required this.courses});

  final List<CourseCard> courses;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: AppTokens.spaceS2, bottom: AppTokens.spaceS6),
      itemCount: courses.length + 1,
      itemBuilder: (_, i) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: i == 0
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, AppTokens.spaceS1),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l.pResultCount(courses.length), style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textSm, fontWeight: FontWeight.w600)),
                  ),
                )
              : Consumer(
                  builder: (context, ref, _) {
                    final c = courses[i - 1];
                    return CourseTile(course: c, status: ref.watch(myEnrollmentsProvider)[c.slug]?.status, onTap: () => context.push('/courses/${c.slug}'));
                  },
                ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.onClear});

  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Scrollable so pull-to-refresh still works on an empty list.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppTokens.spaceS6),
      children: [
        const SizedBox(height: AppTokens.spaceS6),
        const Icon(Icons.search_off_rounded, size: 56, color: AppTokens.textDisabled),
        const SizedBox(height: AppTokens.spaceS3),
        Text(l.pNoResults, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppTokens.spaceS2),
        Text(l.pNoResultsHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        if (onClear != null) ...[
          const SizedBox(height: AppTokens.spaceS4),
          Center(child: AppButton(label: l.pClearSearch, onPressed: onClear, variant: AppButtonVariant.compact)),
        ],
      ],
    );
  }
}

/// Grey card shapes while the list loads, so the screen doesn't jump when the courses arrive.
class _Skeletons extends StatefulWidget {
  const _Skeletons();

  @override
  State<_Skeletons> createState() => _SkeletonsState();
}

class _SkeletonsState extends State<_Skeletons> with SingleTickerProviderStateMixin {
  // A slow fade in and out; it stops by itself when the real list replaces this widget.
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
      child: _rows(),
    );
  }

  Widget _rows() {
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(color: AppTokens.progressTrack, borderRadius: BorderRadius.circular(AppTokens.radiusSm)),
        );
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppTokens.spaceS4),
      itemCount: 6,
      itemBuilder: (_, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Container(
            margin: const EdgeInsets.only(bottom: AppTokens.spaceS4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  child: Container(width: 128, height: 72, color: AppTokens.progressTrack),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: AppTokens.spaceS3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [bar(150, 16), const SizedBox(height: AppTokens.spaceS2), bar(100, 12), const SizedBox(height: AppTokens.spaceS2), bar(70, 12)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
