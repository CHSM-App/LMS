import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../data/models/teacher_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/teacher_providers.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/skeleton.dart';
import 'course_modules.dart';
import 'exams_screen.dart' show categoryLabel, modeLabel;
import 'live_schedule_screen.dart' show pickLiveDateTime;
import 'question_bank_screen.dart' show levelLabel;

typedef _J = Map<String, dynamic>;

/// Website exam builder: scope, mode, questions, category, batches and options. Save a draft, check it, publish it.
class ExamBuilderScreen extends ConsumerStatefulWidget {
  const ExamBuilderScreen({super.key, required this.courseId, this.examId});
  final int courseId;
  final int? examId; // null = new exam
  @override
  ConsumerState<ExamBuilderScreen> createState() => _ExamBuilderScreenState();
}

class _ExamBuilderScreenState extends ConsumerState<ExamBuilderScreen> {
  final _title = TextEditingController();
  final _totalMarks = TextEditingController();
  final _weightage = TextEditingController(text: '20');
  final _timeLimit = TextEditingController(text: '30');
  final _passing = TextEditingController(text: '40');
  final _attempts = TextEditingController(text: '1');
  final _mixCtl = <String, TextEditingController>{}; // "moduleId-difficulty"

  String _scope = 'module';
  String _mode = 'mock';
  String _selection = 'random';
  String _category = 'unit_test_1';
  bool _negative = false;
  bool _shuffleQ = true;
  bool _shuffleO = true;
  bool _allowLate = true;
  DateTime? _startsAt;
  DateTime? _endsAt;
  List<int> _moduleIds = [];
  List<int> _questionIds = [];
  List<int> _batchIds = [];

  _J? _exam; // as loaded (status etc.)
  List<ModuleRef> _modules = const [];
  List<Batch> _batches = const [];
  final _counts = <int, _J>{};
  final _bank = <int, List<_J>>{};
  _J? _problems;
  bool _loading = true;
  bool _dirty = false;
  bool _saving = false;
  bool _publishing = false;
  String? _error;

  bool get _isNew => widget.examId == null;
  bool get _locked => !_isNew && _exam?['status'] == 'published';
  bool get _practice => _mode == 'practice';
  late int _courseId = widget.courseId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    for (final c in [_title, _totalMarks, _weightage, _timeLimit, _passing, _attempts, ..._mixCtl.values]) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _mix(int id, String d, [int v = 0]) => _mixCtl.putIfAbsent('$id-$d', () => TextEditingController(text: v == 0 ? '' : '$v'));

  Future<void> _init() async {
    final repo = ref.read(teacherRepositoryProvider);
    try {
      if (!_isNew) {
        final e = await repo.call('get', '/teacher/exams/${widget.examId}') as _J;
        _exam = e;
        _courseId = e['courseId'] as int;
        _title.text = '${e['title'] ?? ''}';
        _scope = '${e['scope'] ?? 'module'}';
        _mode = '${e['mode'] ?? 'mock'}';
        _selection = '${e['selection'] ?? 'random'}';
        _category = '${e['category'] ?? 'unit_test_1'}';
        _weightage.text = '${e['weightage'] ?? 0}';
        _totalMarks.text = '${e['totalMarks'] ?? ''}';
        _timeLimit.text = '${e['timeLimitMin'] ?? ''}';
        _passing.text = '${e['passingPct'] ?? ''}';
        _attempts.text = '${e['attemptLimit'] ?? ''}';
        _negative = e['negativeMarking'] == true;
        _shuffleQ = e['shuffleQuestions'] != false;
        _shuffleO = e['shuffleOptions'] != false;
        _allowLate = e['allowLate'] != false;
        _startsAt = e['startsAt'] == null ? null : DateTime.parse('${e['startsAt']}').toLocal();
        _endsAt = e['endsAt'] == null ? null : DateTime.parse('${e['endsAt']}').toLocal();
        _moduleIds = ((e['moduleIds'] ?? const []) as List).cast<int>();
        _questionIds = ((e['questionIds'] ?? const []) as List).cast<int>();
        _batchIds = ((e['batchIds'] ?? const []) as List).cast<int>();
        for (final m in ((e['randomMix'] ?? const []) as List).cast<_J>()) {
          for (final d in ['easy', 'medium', 'hard']) {
            _mix(m['moduleId'] as int, d, (m[d] ?? 0) as int);
          }
        }
      }
      final mods = await courseModules(repo, _courseId);
      final b = await repo.batches(_courseId);
      if (!mounted) return;
      setState(() { _modules = mods; _batches = b; _loading = false; });
      await _loadModuleData();
      if (!_isNew) await _validate();
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    }
  }

  List<int> get _selectedModules => _scope == 'course' ? [for (final m in _modules) m.id] : _moduleIds;

  /// Question counts (random) or the question list (manual) of the chosen modules.
  Future<void> _loadModuleData() async {
    final repo = ref.read(teacherRepositoryProvider);
    for (final id in _selectedModules) {
      try {
        if (_selection == 'random' && !_counts.containsKey(id)) {
          _counts[id] = await repo.call('get', '/teacher/modules/$id/question-counts') as _J;
        }
        if (_selection == 'manual' && !_bank.containsKey(id)) {
          _bank[id] = ((await repo.call('get', '/teacher/modules/$id/questions')) as List).cast<_J>();
        }
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e.message);
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _validate() async {
    try {
      final r = await ref.read(teacherRepositoryProvider).call('post', '/teacher/exams/${widget.examId}/validate') as _J;
      if (mounted) setState(() => _problems = r);
    } on ApiException catch (_) {}
  }

  void _touch(VoidCallback f) => setState(() { f(); _dirty = true; });

  num? _num(TextEditingController c) => c.text.trim().isEmpty ? null : num.tryParse(c.text.trim().replaceAll(',', '.'));

  Map<String, dynamic> _body() => {
        'title': _title.text.trim(),
        'scope': _scope,
        'moduleIds': _moduleIds,
        'mode': _mode,
        'selection': _selection,
        'randomMix': [
          for (final id in _selectedModules) {'moduleId': id, for (final d in ['easy', 'medium', 'hard']) d: int.tryParse(_mix(id, d).text.trim()) ?? 0},
        ],
        'questionIds': _questionIds,
        'category': _category,
        'weightage': _num(_weightage) ?? 0,
        'totalMarks': _num(_totalMarks),
        'negativeMarking': _negative,
        'timeLimitMin': _num(_timeLimit),
        'passingPct': _num(_passing),
        'shuffleQuestions': _shuffleQ,
        'shuffleOptions': _shuffleO,
        'attemptLimit': _num(_attempts),
        'startsAt': _startsAt?.toUtc().toIso8601String(),
        'endsAt': _endsAt?.toUtc().toIso8601String(),
        'allowLate': _allowLate,
        'batchIds': _batchIds,
      };

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final repo = ref.read(teacherRepositoryProvider);
      if (_isNew) {
        final r = await repo.call('post', '/teacher/courses/$_courseId/exams', _body()) as _J;
        if (!mounted) return;
        _snack(l.tExSaved);
        await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => ExamBuilderScreen(courseId: _courseId, examId: r['id'] as int)));
        return;
      }
      await repo.call('put', '/teacher/exams/${widget.examId}', _body());
      if (!mounted) return;
      _snack(l.tExSaved);
      setState(() => _dirty = false);
      await _validate();
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _publish() async {
    final l = AppLocalizations.of(context);
    setState(() => _publishing = true);
    try {
      await ref.read(teacherRepositoryProvider).call('post', '/teacher/exams/${widget.examId}/publish');
      if (!mounted) return;
      _snack(l.tExPublished);
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      final p = e.details?['problems'];
      if (!mounted) return;
      if (p is List) {
        setState(() => _problems = {'ok': false, 'problems': p});
      } else {
        _snack(e.message);
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  Future<DateTime?> _pickWhen() => pickLiveDateTime(context);

  Widget _section(int n, String title, List<Widget> children) => Card(
        margin: const EdgeInsets.only(bottom: AppTokens.spaceS3),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceS3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('$n. $title', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppTokens.spaceS3),
            ...children,
          ]),
        ),
      );

  Widget _gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS3), child: w);

  List<int> _toggled(List<int> list, int id) => list.contains(id) ? [...list.where((x) => x != id)] : [...list, id];

  Widget _dateButton(String label, DateTime? v, ValueChanged<DateTime?> onChanged, String hint) {
    final loc = Localizations.localeOf(context).toString();
    return _gap(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.event_rounded),
            label: Text(v == null ? label : '$label: ${DateFormat.yMMMd(loc).add_jm().format(v)}', overflow: TextOverflow.ellipsis),
            onPressed: () async { final d = await _pickWhen(); if (d != null) _touch(() => onChanged(d)); },
          ),
        ),
        if (v != null) IconButton(onPressed: () => _touch(() => onChanged(null)), icon: const Icon(Icons.close_rounded)),
      ]),
      Padding(padding: const EdgeInsets.only(top: 4), child: Text(hint, style: Theme.of(context).textTheme.bodySmall)),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    if (_loading) return Scaffold(appBar: AppBar(), body: const ListSkeleton());
    if (_error != null && _exam == null && !_isNew) return Scaffold(appBar: AppBar(), body: EmptyState(title: _error!, actionLabel: l.tryAgain, onAction: _init));
    final canPublish = !_isNew && !_locked && !_dirty && (_problems?['ok'] == true);
    final problems = ((_problems?['problems'] ?? const []) as List).map((e) => '$e').toList();
    final title = _isNew ? l.tExNewTitle : (_title.text.trim().isEmpty ? l.tExUntitled : _title.text.trim());
    return Scaffold(
      appBar: AppBar(
        title: Text(title, overflow: TextOverflow.ellipsis),
        actions: [if (!_isNew) Padding(padding: const EdgeInsets.only(right: AppTokens.spaceS3), child: Center(child: StatusBadge(status: '${_exam?['status']}', label: '${_exam?['status']}')))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        children: [
          if (_locked) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS2), child: Text(l.tExLockedNote, style: text.bodySmall)),
          if (_dirty && !_isNew) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS2), child: Text(l.tExSaveFirst, style: text.bodySmall)),
          if (_problems?['ok'] == false && problems.isNotEmpty) AppBanner(kind: 'warning', message: '${l.tExProblems}\n${problems.map((p) => '• $p').join('\n')}'),
          AbsorbPointer(
            absorbing: _locked,
            child: Opacity(
              opacity: _locked ? 0.6 : 1,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _section(1, l.tExScope, [
                  _gap(TextField(controller: _title, onChanged: (_) => _touch(() {}), decoration: InputDecoration(labelText: '${l.tExTitle} *'))),
                  _gap(DropdownButtonFormField<String>(
                    initialValue: _scope,
                    decoration: InputDecoration(labelText: l.tExScopeLabel),
                    items: [
                      DropdownMenuItem(value: 'module', child: Text(l.tExScopeModule)),
                      DropdownMenuItem(value: 'modules', child: Text(l.tExScopeModules)),
                      DropdownMenuItem(value: 'course', child: Text(l.tExScopeCourse)),
                    ],
                    onChanged: (v) { _touch(() { _scope = v ?? _scope; _moduleIds = []; }); _loadModuleData(); },
                  )),
                  if (_scope == 'module')
                    RadioGroup<int>(
                      groupValue: _moduleIds.isEmpty ? null : _moduleIds.first,
                      onChanged: (v) { _touch(() => _moduleIds = v == null ? [] : [v]); _loadModuleData(); },
                      child: Column(children: [for (final m in _modules) RadioListTile<int>(dense: true, contentPadding: EdgeInsets.zero, title: Text(m.label), value: m.id)]),
                    ),
                  if (_scope == 'modules')
                    for (final m in _modules)
                      CheckboxListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text(m.label), value: _moduleIds.contains(m.id), onChanged: (_) { _touch(() => _moduleIds = _toggled(_moduleIds, m.id)); _loadModuleData(); }),
                ]),
                _section(2, l.tExMode, [
                  DropdownButtonFormField<String>(
                    initialValue: _mode,
                    decoration: InputDecoration(labelText: l.tExMode),
                    items: [DropdownMenuItem(value: 'mock', child: Text(modeLabel(l, 'mock'))), DropdownMenuItem(value: 'practice', child: Text(modeLabel(l, 'practice')))],
                    onChanged: (v) => _touch(() {
                      if (v == 'practice') {
                        _mode = 'practice';
                        _category = 'practice';
                        _weightage.text = '0';
                        _timeLimit.text = '';
                        _attempts.text = '';
                      } else {
                        _mode = 'mock';
                        if (_category == 'practice') _category = 'unit_test_1';
                      }
                    }),
                  ),
                  Padding(padding: const EdgeInsets.only(top: 4), child: Text(_practice ? l.tExPracticeHint : l.tExMockHint, style: text.bodySmall)),
                ]),
                _section(3, l.tExQuestions, [
                  _gap(DropdownButtonFormField<String>(
                    initialValue: _selection,
                    decoration: InputDecoration(labelText: l.tExSelection),
                    items: [DropdownMenuItem(value: 'random', child: Text(l.tExSelRandom)), DropdownMenuItem(value: 'manual', child: Text(l.tExSelManual))],
                    onChanged: (v) { _touch(() => _selection = v ?? _selection); _loadModuleData(); },
                  )),
                  if (_selection == 'random')
                    for (final id in _selectedModules)
                      _gap(Container(
                        padding: const EdgeInsets.all(AppTokens.spaceS2),
                        decoration: BoxDecoration(border: Border.all(color: AppTokens.border), borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_modules.where((m) => m.id == id).map((m) => m.label).firstOrNull ?? '$id', style: text.titleSmall),
                          if (_counts[id] != null) Text(l.tExAvailable('${_counts[id]!['easy'] ?? 0}', '${_counts[id]!['medium'] ?? 0}', '${_counts[id]!['hard'] ?? 0}'), style: text.bodySmall),
                          const SizedBox(height: AppTokens.spaceS2),
                          Row(children: [
                            for (final d in ['easy', 'medium', 'hard']) ...[
                              Expanded(child: TextField(controller: _mix(id, d), keyboardType: TextInputType.number, onChanged: (_) => _touch(() {}), decoration: InputDecoration(labelText: levelLabel(l, d)))),
                              if (d != 'hard') const SizedBox(width: AppTokens.spaceS2),
                            ],
                          ]),
                        ]),
                      )),
                  if (_selection == 'manual') ...[
                    for (final id in _selectedModules)
                      for (final q in _bank[id] ?? const <_J>[])
                        CheckboxListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text('${q['text']} (${q['marks']})'), value: _questionIds.contains(q['id']), onChanged: (_) => _touch(() => _questionIds = _toggled(_questionIds, q['id'] as int))),
                    const SizedBox(height: AppTokens.spaceS2),
                    TextField(controller: _totalMarks, keyboardType: TextInputType.number, onChanged: (_) => _touch(() {}), decoration: InputDecoration(labelText: '${l.tExTotalMarks} (${l.tOptional})')),
                  ],
                ]),
                _section(4, l.tExCategory, [
                  _gap(DropdownButtonFormField<String>(
                    key: ValueKey('cat$_category'),
                    initialValue: _category,
                    decoration: InputDecoration(labelText: l.tExCategoryLabel),
                    items: [for (final c in ['unit_test_1', 'unit_test_2', 'final', 'practice']) DropdownMenuItem(value: c, child: Text(categoryLabel(l, c)))],
                    onChanged: _practice ? null : (v) => _touch(() => _category = v ?? _category),
                  )),
                  TextField(controller: _weightage, enabled: !_practice, keyboardType: TextInputType.number, onChanged: (_) => _touch(() {}), decoration: InputDecoration(labelText: l.tExWeightage, helperText: _practice ? l.tExPracticeWeight : l.tExWeightHint, helperMaxLines: 3)),
                ]),
                _section(5, l.tExBatches, [
                  Text(l.tExBatchesHint, style: text.bodySmall),
                  for (final b in _batches) CheckboxListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text(b.name), value: _batchIds.contains(b.id), onChanged: (_) => _touch(() => _batchIds = _toggled(_batchIds, b.id))),
                ]),
                _section(6, l.tExOptions, [
                  if (!_practice) ...[
                    _gap(TextField(controller: _timeLimit, keyboardType: TextInputType.number, onChanged: (_) => _touch(() {}), decoration: InputDecoration(labelText: l.tExTimeLimit))),
                    _gap(TextField(controller: _passing, keyboardType: TextInputType.number, onChanged: (_) => _touch(() {}), decoration: InputDecoration(labelText: l.tExPassing))),
                    _gap(TextField(controller: _attempts, keyboardType: TextInputType.number, onChanged: (_) => _touch(() {}), decoration: InputDecoration(labelText: '${l.tExAttemptLimit} (${l.tOptional})', helperText: l.tExAttemptsHint))),
                  ],
                  _dateButton('${l.tExStartsAt} (${l.tOptional})', _startsAt, (v) => _startsAt = v, l.tExStartsHint),
                  _dateButton('${l.tExEndsAt} (${l.tOptional})', _endsAt, (v) => _endsAt = v, l.tExEndsHint),
                  Text(l.tExAfterDue, style: text.titleSmall),
                  RadioGroup<bool>(
                    groupValue: _allowLate,
                    onChanged: (v) => _touch(() => _allowLate = v ?? _allowLate),
                    child: Column(children: [RadioListTile<bool>(dense: true, contentPadding: EdgeInsets.zero, title: Text(l.tExLateYes), value: true), RadioListTile<bool>(dense: true, contentPadding: EdgeInsets.zero, title: Text(l.tExLateNo), value: false)]),
                  ),
                  if (!_allowLate) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS2), child: Text(l.tExAllowLateOff, style: text.bodySmall)),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.tExNegative), value: _negative, onChanged: (v) => _touch(() => _negative = v)),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.tExShuffleQ), value: _shuffleQ, onChanged: (v) => _touch(() => _shuffleQ = v)),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.tExShuffleO), value: _shuffleO, onChanged: (v) => _touch(() => _shuffleO = v)),
                ]),
              ]),
            ),
          ),
          if (!_locked) AppButton(label: l.tExSaveDraft, variant: AppButtonVariant.secondary, loading: _saving, expand: true, onPressed: _save),
          if (!_isNew && !_locked) ...[
            const SizedBox(height: AppTokens.spaceS2),
            AppButton(label: l.tExPublish, loading: _publishing, expand: true, onPressed: canPublish ? _publish : null),
          ],
          const SizedBox(height: AppTokens.spaceS4),
        ],
      ),
    );
  }
}
