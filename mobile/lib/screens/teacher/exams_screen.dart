import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../data/models/teacher_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/teacher_providers.dart';
import '../../widgets/app_widgets.dart';
import 'courses_screen.dart' show statusLabel;
import 'exam_builder_screen.dart';

typedef _J = Map<String, dynamic>;

String categoryLabel(AppLocalizations l, String c) => switch (c) {
      'unit_test_1' => l.tExCatUnit1,
      'unit_test_2' => l.tExCatUnit2,
      'final' => l.tExCatFinal,
      _ => l.tExCatPractice,
    };

String modeLabel(AppLocalizations l, String m) => m == 'practice' ? l.tExModePractice : l.tExModeMock;

/// Website "Exams": pick a course, then its exams or its final results; open the builder or the results.
class ExamsScreen extends ConsumerStatefulWidget {
  const ExamsScreen({super.key});
  @override
  ConsumerState<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends ConsumerState<ExamsScreen> {
  List<TeacherCourseRef> _courses = const [];
  int? _courseId;
  bool _final = false;
  List<_J>? _rows;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        final c = await ref.read(teacherRepositoryProvider).courses();
        if (mounted) setState(() => _courses = c);
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e.message);
      }
    });
  }

  Future<void> _load() async {
    final id = _courseId;
    if (id == null) return;
    setState(() { _rows = null; _error = null; });
    try {
      final r = await ref.read(teacherRepositoryProvider).call('get', '/teacher/courses/$id/${_final ? 'final-results' : 'exams'}');
      if (mounted && _courseId == id) setState(() => _rows = ((r ?? const []) as List).cast<_J>());
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _open({int? examId}) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ExamBuilderScreen(courseId: _courseId!, examId: examId)));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(title: Text(l.tExams)),
      floatingActionButton: _courseId == null ? null : FloatingActionButton.extended(onPressed: () => _open(), icon: const Icon(Icons.add_rounded), label: Text(l.tExNew)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, AppTokens.spaceS3, AppTokens.spaceS3, 88),
        children: [
          DropdownButtonFormField<int>(
            initialValue: _courseId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.tCourse),
            hint: Text(l.tQChooseCourse),
            items: [for (final c in _courses) DropdownMenuItem(value: c.id, child: Text(c.title, overflow: TextOverflow.ellipsis))],
            onChanged: (v) { setState(() => _courseId = v); _load(); },
          ),
          const SizedBox(height: AppTokens.spaceS2),
          if (_courseId == null) EmptyState(title: l.tExPickCourse),
          if (_courseId != null) ...[
            Wrap(spacing: AppTokens.spaceS2, children: [
              ChoiceChip(label: Text(l.tExams), selected: !_final, onSelected: (_) { setState(() => _final = false); _load(); }),
              ChoiceChip(label: Text(l.tExFinalResults), selected: _final, onSelected: (_) { setState(() => _final = true); _load(); }),
            ]),
            const SizedBox(height: AppTokens.spaceS2),
            if (_error != null) Text(_error!, style: const TextStyle(color: AppTokens.errorText)),
            if (rows == null && _error == null) const Center(child: Padding(padding: EdgeInsets.all(AppTokens.spaceS4), child: CircularProgressIndicator())),
            if (rows != null && rows.isEmpty) EmptyState(title: _final ? l.tExNoFinal : l.tExEmpty),
            if (rows != null && !_final)
              for (final e in rows)
                Card(
                  margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
                  child: InkWell(
                    onTap: () => _open(examId: e['id'] as int),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.spaceS3),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text('${e['title']}', style: text.titleMedium)),
                          StatusBadge(status: '${e['status']}', label: statusLabel(l, '${e['status']}')),
                        ]),
                        const SizedBox(height: 2),
                        Text('${categoryLabel(l, '${e['category']}')} · ${modeLabel(l, '${e['mode']}')} · ${e['weightage']}%', style: text.bodySmall),
                        Text('${l.tExAttempts}: ${e['attemptCount'] ?? 0}', style: text.bodySmall),
                        if (e['status'] == 'published')
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AppButton(
                              label: l.tExResults,
                              variant: AppButtonVariant.compact,
                              icon: Icons.leaderboard_outlined,
                              onPressed: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ExamResultsScreen(examId: e['id'] as int))),
                            ),
                          ),
                      ]),
                    ),
                  ),
                ),
            if (rows != null && _final)
              for (final r in rows)
                Card(
                  margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceS3),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text('${r['studentName']}', style: text.titleMedium)),
                        StatusBadge(status: r['passed'] == true ? 'approved' : 'rejected', label: r['passed'] == true ? l.tStApproved : l.tStRejected),
                      ]),
                      for (final x in ((r['exams'] ?? const []) as List).cast<_J>())
                        Text('${categoryLabel(l, '${x['category']}')} (${x['weightage']}%): ${x['attempted'] == true ? '${x['pct']}%' : '—'}', style: text.bodySmall),
                      Text('${l.tExWeighted}: ${r['weightedPct']}%', style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

/// Website "Results" of one exam: best attempt per student, with a batch filter.
class ExamResultsScreen extends ConsumerStatefulWidget {
  const ExamResultsScreen({super.key, required this.examId});
  final int examId;
  @override
  ConsumerState<ExamResultsScreen> createState() => _ExamResultsScreenState();
}

class _ExamResultsScreenState extends ConsumerState<ExamResultsScreen> {
  String _title = '';
  List<Batch> _batches = const [];
  int? _batch;
  List<_J>? _rows;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        final repo = ref.read(teacherRepositoryProvider);
        final exam = await repo.call('get', '/teacher/exams/${widget.examId}') as _J;
        final b = await repo.batches(exam['courseId'] as int);
        if (mounted) setState(() { _title = '${exam['title']}'; _batches = b; });
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e.message);
      }
    });
    _load();
  }

  Future<void> _load() async {
    setState(() { _rows = null; _error = null; });
    try {
      final r = await ref.read(teacherRepositoryProvider).call('get', '/teacher/exams/${widget.examId}/results${_batch == null ? '' : '?batch=$_batch'}');
      if (mounted) setState(() => _rows = ((r ?? const []) as List).cast<_J>());
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(title: Text(l.tRsTitle(_title))),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        children: [
          Text(l.tRsSubtitle, style: text.bodySmall),
          const SizedBox(height: AppTokens.spaceS2),
          DropdownButtonFormField<int?>(
            initialValue: _batch,
            decoration: InputDecoration(labelText: l.batch),
            items: [DropdownMenuItem<int?>(value: null, child: Text(l.tCFilterAll)), for (final b in _batches) DropdownMenuItem<int?>(value: b.id, child: Text(b.name))],
            onChanged: (v) { setState(() => _batch = v); _load(); },
          ),
          const SizedBox(height: AppTokens.spaceS2),
          if (_error != null) Text(_error!, style: const TextStyle(color: AppTokens.errorText)),
          if (rows == null && _error == null) const Center(child: Padding(padding: EdgeInsets.all(AppTokens.spaceS4), child: CircularProgressIndicator())),
          if (rows != null && rows.isEmpty) EmptyState(title: l.tRsEmpty),
          if (rows != null)
            for (final r in rows)
              Card(
                margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: AppTokens.brandIce, child: Text('${r['rank']}', style: const TextStyle(color: AppTokens.heading, fontWeight: FontWeight.w800))),
                  title: Text('${r['studentName']}', style: text.titleMedium),
                  subtitle: Text(
                    '${r['studentMobile'] ?? '—'}\n${l.tRsMarks}: ${r['score']} / ${r['max']} (${r['pct']}%) · ${l.tExAttempts}: ${r['attempts']}\n${r['submittedAt'] == null ? '' : DateFormat.yMMMd(loc).add_jm().format(DateTime.parse('${r['submittedAt']}').toLocal())}',
                  ),
                  isThreeLine: true,
                  trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    StatusBadge(status: r['passed'] == true ? 'approved' : 'rejected', label: r['passed'] == true ? l.tStApproved : l.tStRejected),
                    if (r['late'] == true) Padding(padding: const EdgeInsets.only(top: 4), child: StatusBadge(status: 'pending', label: l.tRsLate)),
                  ]),
                ),
              ),
        ],
      ),
    );
  }
}
