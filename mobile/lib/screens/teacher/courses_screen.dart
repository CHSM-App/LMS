import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/api_client.dart';
import '../../core/network/file_url.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/teacher_providers.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/skeleton.dart';
import 'course_editor_screen.dart';

String languageLabel(AppLocalizations l, String? code) => switch (code) {
      'en' => l.tCLangEn,
      'mr' => l.tCLangMr,
      'hi' => l.tCLangHi,
      _ => l.tCLangOther,
    };

String statusLabel(AppLocalizations l, String s) => switch (s) {
      'draft' => l.tStDraft,
      'published' => l.tStPublished,
      'active' => l.tStActive,
      'closed' => l.tStClosed,
      _ => s,
    };

/// Website "Courses": stats, status filter, search, course list and "New course".
class CoursesScreen extends ConsumerStatefulWidget {
  const CoursesScreen({super.key});
  @override
  ConsumerState<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends ConsumerState<CoursesScreen> {
  List<Map<String, dynamic>>? _all;
  String? _error;
  String _filter = 'all';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final c = await ref.read(teacherRepositoryProvider).rawCourses();
      if (mounted) setState(() => _all = c);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _open(int id) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CourseEditorScreen(courseId: id)));
    if (mounted) _load();
  }

  Future<void> _new() async {
    final id = await showModalBottomSheet<int>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => const _NewCourseSheet());
    if (id != null) _open(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final all = _all;
    final published = all?.where((c) => c['status'] == 'published').length ?? 0;
    final lessons = all?.fold<int>(0, (n, c) => n + ((c['contentCount'] ?? 0) as int)) ?? 0;
    final needle = _search.trim().toLowerCase();
    final shown = (all ?? const []).where((c) => (_filter == 'all' || c['status'] == _filter) && (needle.isEmpty || '${c['title']} ${c['subject']}'.toLowerCase().contains(needle))).toList();
    Widget stat(String label, int v) => Expanded(
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceS2, horizontal: AppTokens.spaceS2),
              child: Column(children: [
                Text('$v', style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textXl, fontWeight: FontWeight.w800, height: 1.1)),
                Text(label, style: text.bodySmall, textAlign: TextAlign.center, maxLines: 2),
              ]),
            ),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.tCourses)),
      floatingActionButton: FloatingActionButton.extended(onPressed: _new, icon: const Icon(Icons.add_rounded), label: Text(l.tCNew)),
      body: all == null
          ? (_error != null ? EmptyState(title: _error!, actionLabel: l.tryAgain, onAction: _load) : const ListSkeleton())
          : RefreshIndicator(
              onRefresh: _load,
              child: all.isEmpty
                  ? ListView(children: [EmptyState(title: l.tCEmpty, actionLabel: l.tCNew, onAction: _new)])
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, AppTokens.spaceS3, AppTokens.spaceS3, 88),
                      children: [
                        Row(children: [
                          stat(l.tCStatTotal, all.length),
                          const SizedBox(width: AppTokens.spaceS2),
                          stat(l.tCStatPublished, published),
                          const SizedBox(width: AppTokens.spaceS2),
                          stat(l.tCStatDrafts, all.length - published),
                          const SizedBox(width: AppTokens.spaceS2),
                          stat(l.tCStatLessons, lessons),
                        ]),
                        const SizedBox(height: AppTokens.spaceS3),
                        Wrap(spacing: AppTokens.spaceS2, children: [
                          for (final f in [('all', l.tCFilterAll), ('published', l.tStPublished), ('draft', l.tStDraft)])
                            ChoiceChip(label: Text(f.$2), selected: _filter == f.$1, onSelected: (_) => setState(() => _filter = f.$1)),
                        ]),
                        const SizedBox(height: AppTokens.spaceS2),
                        TextField(decoration: InputDecoration(hintText: l.tCSearch, prefixIcon: const Icon(Icons.search_rounded)), onChanged: (v) => setState(() => _search = v)),
                        const SizedBox(height: AppTokens.spaceS2),
                        if (shown.isEmpty) Padding(padding: const EdgeInsets.all(AppTokens.spaceS4), child: Center(child: Text(l.tCNoMatch))),
                        for (final c in shown)
                          Card(
                            margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _open(c['id'] as int),
                              child: Padding(
                                padding: const EdgeInsets.all(AppTokens.spaceS2),
                                child: Row(children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                                    child: SizedBox(
                                      width: 96,
                                      height: 54,
                                      child: absoluteFileUrl(c['thumbnailUrl'] as String?) != null
                                          ? Image.network(absoluteFileUrl(c['thumbnailUrl'] as String?)!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _initial(c))
                                          : _initial(c),
                                    ),
                                  ),
                                  const SizedBox(width: AppTokens.spaceS2),
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text('${c['title']}', style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                                      Text('${c['subject']} · ${languageLabel(l, c['language'] as String?)}', style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      Text('${l.tCLessons}: ${c['contentCount'] ?? 0}${c['updatedAt'] == null ? '' : ' · ${DateFormat.yMMMd(loc).format(DateTime.parse('${c['updatedAt']}').toLocal())}'}', style: text.bodySmall),
                                    ]),
                                  ),
                                  StatusBadge(status: '${c['status']}', label: statusLabel(l, '${c['status']}')),
                                ]),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
    );
  }

  Widget _initial(Map<String, dynamic> c) => Container(
        color: AppTokens.brandIce,
        alignment: Alignment.center,
        child: Text('${c['title'] ?? '?'}'.trim().isEmpty ? '?' : '${c['title']}'.trim().substring(0, 1).toUpperCase(), style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textXl, fontWeight: FontWeight.w800)),
      );
}

class _NewCourseSheet extends ConsumerStatefulWidget {
  const _NewCourseSheet();
  @override
  ConsumerState<_NewCourseSheet> createState() => _NewCourseSheetState();
}

class _NewCourseSheetState extends ConsumerState<_NewCourseSheet> {
  final _title = TextEditingController();
  final _subject = TextEditingController();
  final _description = TextEditingController();
  String _language = 'mr';
  bool _submitted = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() { _submitted = true; _error = null; });
    if ([_title, _subject, _description].any((c) => c.text.trim().isEmpty)) return;
    setState(() => _busy = true);
    try {
      final id = await ref.read(teacherRepositoryProvider).createCourse({'title': _title.text.trim(), 'subject': _subject.text.trim(), 'language': _language, 'description': _description.text.trim()});
      if (mounted) Navigator.of(context).pop(id);
    } on ApiException catch (e) {
      if (mounted) setState(() { _busy = false; _error = e.message; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String? req(TextEditingController c) => _submitted && c.text.trim().isEmpty ? l.requiredField : null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, MediaQuery.of(context).viewInsets.bottom + AppTokens.spaceS4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.tCNew, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: _title, decoration: InputDecoration(labelText: l.tCTitle, errorText: req(_title))),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: _subject, decoration: InputDecoration(labelText: l.tCSubject, errorText: req(_subject))),
          const SizedBox(height: AppTokens.spaceS3),
          DropdownButtonFormField<String>(
            initialValue: _language,
            decoration: InputDecoration(labelText: l.tCLanguage),
            items: [for (final c in ['en', 'mr', 'hi', 'other']) DropdownMenuItem(value: c, child: Text(languageLabel(l, c)))],
            onChanged: (v) => setState(() => _language = v ?? 'mr'),
          ),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: _description, maxLines: 4, decoration: InputDecoration(labelText: l.tCDescription, errorText: req(_description))),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.spaceS2), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
          const SizedBox(height: AppTokens.spaceS3),
          AppButton(label: l.tCCreateDraft, loading: _busy, expand: true, onPressed: _create),
        ],
      ),
    );
  }
}
