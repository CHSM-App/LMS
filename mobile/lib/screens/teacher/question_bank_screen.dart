import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/api_client.dart';
import '../../core/network/file_url.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../data/models/teacher_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/teacher_providers.dart';
import '../../widgets/app_widgets.dart';
import 'course_modules.dart';

typedef Json = Map<String, dynamic>;

String typeLabel(AppLocalizations l, String t) => switch (t) {
  'mcq' => l.tQTypeMcq,
  'true_false' => l.tQTypeTf,
  'fill_blank' => l.tQTypeFill,
  _ => l.tQTypeMulti,
};

String levelLabel(AppLocalizations l, String t) => switch (t) {
  'easy' => l.tQEasy,
  'hard' => l.tQHard,
  _ => l.tQMedium,
};

/// Website "Question bank": pick a course and module, filter, add / edit / delete questions, import from Excel.
class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({super.key});
  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  List<TeacherCourseRef> _courses = const [];
  List<ModuleRef> _modules = const [];
  int? _courseId;
  int? _moduleId;
  String _difficulty = '';
  bool _archived = false;
  List<Json>? _questions;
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

  Future<void> _pickCourse(int? id) async {
    setState(() {
      _courseId = id;
      _moduleId = null;
      _modules = const [];
      _questions = null;
    });
    if (id == null) return;
    try {
      final m = await courseModules(ref.read(teacherRepositoryProvider), id);
      if (mounted && _courseId == id) setState(() => _modules = m);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _load() async {
    final id = _moduleId;
    if (id == null) return;
    setState(() {
      _error = null;
    });
    try {
      final q = [
        if (_difficulty.isNotEmpty) 'difficulty=$_difficulty',
        if (_archived) 'archived=true',
      ].join('&');
      final r = await ref
          .read(teacherRepositoryProvider)
          .call(
            'get',
            '/teacher/modules/$id/questions${q.isEmpty ? '' : '?$q'}',
          );
      if (mounted && _moduleId == id) {
        setState(() => _questions = ((r ?? const []) as List).cast<Json>());
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _edit([Json? q]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => QuestionFormScreen(moduleId: _moduleId!, initial: q),
      ),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(Json q) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.tDeleteAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.tDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final r =
          await ref
                  .read(teacherRepositoryProvider)
                  .call('delete', '/teacher/questions/${q['id']}')
              as Json?;
      if (mounted) {
        _snack(r?['archived'] == true ? l.tQArchivedMsg : l.tQDeletedMsg);
      }
      _load();
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  Future<void> _import() async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ImportSheet(moduleId: _moduleId!),
    );
    if (done == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final qs = _questions;
    return Scaffold(
      appBar: AppBar(title: Text(l.tQBank)),
      floatingActionButton: _moduleId == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _edit,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.tQAdd),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceS3,
          AppTokens.spaceS3,
          AppTokens.spaceS3,
          88,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _courseId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.tCourse),
                  hint: Text(l.tQChooseCourse, overflow: TextOverflow.ellipsis),
                  items: [
                    for (final c in _courses)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(c.title, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _pickCourse,
                ),
              ),
              const SizedBox(width: AppTokens.spaceS3),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('m$_courseId${_modules.length}'),
                  initialValue: _moduleId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.tQModule),
                  hint: Text(l.tQChooseModule, overflow: TextOverflow.ellipsis),
                  items: [
                    for (final m in _modules)
                      DropdownMenuItem(
                        value: m.id,
                        child: Text(m.label, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _courseId == null
                      ? null
                      : (v) {
                          setState(() {
                            _moduleId = v;
                            _questions = null;
                          });
                          _load();
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spaceS3),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _difficulty,
                  decoration: InputDecoration(labelText: l.tQDifficulty),
                  items: [
                    DropdownMenuItem(value: '', child: Text(l.tCFilterAll)),
                    for (final x in ['easy', 'medium', 'hard'])
                      DropdownMenuItem(value: x, child: Text(levelLabel(l, x))),
                  ],
                  onChanged: (v) {
                    setState(() => _difficulty = v ?? '');
                    _load();
                  },
                ),
              ),
              const SizedBox(width: AppTokens.spaceS2),
              Expanded(
                child: DropdownButtonFormField<bool>(
                  initialValue: _archived,
                  decoration: InputDecoration(labelText: l.tStatus),
                  items: [
                    DropdownMenuItem(value: false, child: Text(l.tStActive)),
                    DropdownMenuItem(value: true, child: Text(l.tStArchived)),
                  ],
                  onChanged: (v) {
                    setState(() => _archived = v ?? false);
                    _load();
                  },
                ),
              ),
            ],
          ),
          if (_moduleId != null) ...[
            const SizedBox(height: AppTokens.spaceS2),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: l.tIOpen,
                variant: AppButtonVariant.secondary,
                icon: Icons.upload_file_rounded,
                onPressed: _import,
              ),
            ),
          ],
          const SizedBox(height: AppTokens.spaceS3),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: AppTokens.errorText)),
          if (_moduleId == null) EmptyState(title: l.tQPickModule),
          if (_moduleId != null && qs == null && _error == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppTokens.spaceS4),
                child: CircularProgressIndicator(),
              ),
            ),
          if (qs != null && qs.isEmpty)
            EmptyState(title: l.tQEmpty, actionLabel: l.tQAdd, onAction: _edit),
          if (qs != null)
            for (var i = 0; i < qs.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceS3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('${i + 1}.', style: text.titleSmall),
                                _chip(
                                  context,
                                  typeLabel(l, '${qs[i]['type']}'),
                                ),
                                _chip(
                                  context,
                                  levelLabel(l, '${qs[i]['difficulty']}'),
                                ),
                                Text(
                                  l.tQMarksShort(
                                    '${qs[i]['marks']}',
                                    '${qs[i]['negativeMarks']}',
                                  ),
                                  style: text.bodySmall,
                                ),
                                if (qs[i]['isArchived'] == true)
                                  StatusBadge(
                                    status: 'archived',
                                    label: l.tStArchived,
                                  ),
                              ],
                            ),
                          ),
                          if (qs[i]['isArchived'] != true)
                            PopupMenuButton<String>(
                              onSelected: (v) =>
                                  v == 'edit' ? _edit(qs[i]) : _delete(qs[i]),
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(l.tEdit),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l.tDelete),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${qs[i]['text']}', style: text.bodyLarge),
                      for (final o
                          in ((qs[i]['options'] ?? const []) as List)
                              .cast<Json>())
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            o['isCorrect'] == true
                                ? '✓ ${o['text']}'
                                : '${o['text']}',
                            style: text.bodyMedium?.copyWith(
                              fontWeight: o['isCorrect'] == true
                                  ? FontWeight.w800
                                  : null,
                            ),
                          ),
                        ),
                      if (((qs[i]['acceptedAnswers'] ?? const []) as List)
                          .isNotEmpty)
                        Text(
                          l.tQAcceptedShort(
                            ((qs[i]['acceptedAnswers']) as List).join(', '),
                          ),
                          style: text.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppTokens.brandIce,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
    ),
    child: Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

// ---------------- question form ----------------
class _Opt {
  _Opt(String text, this.correct) : text = TextEditingController(text: text);
  final TextEditingController text;
  bool correct;
}

/// Add or edit one question. Fields change with the type: MCQ, True/False, Fill in the blank, Multiple correct.
class QuestionFormScreen extends ConsumerStatefulWidget {
  const QuestionFormScreen({super.key, required this.moduleId, this.initial});
  final int moduleId;
  final Json? initial;
  @override
  ConsumerState<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends ConsumerState<QuestionFormScreen> {
  late String _type = '${widget.initial?['type'] ?? 'mcq'}';
  late String _difficulty = '${widget.initial?['difficulty'] ?? 'medium'}';
  late final _text = TextEditingController(
    text: '${widget.initial?['text'] ?? ''}',
  );
  late final _marks = TextEditingController(
    text: '${widget.initial?['marks'] ?? 1}',
  );
  late final _negative = TextEditingController(
    text: '${widget.initial?['negativeMarks'] ?? 0}',
  );
  late final _explanation = TextEditingController(
    text: '${widget.initial?['explanation'] ?? ''}',
  );
  late final _accepted = TextEditingController(
    text: ((widget.initial?['acceptedAnswers'] ?? const []) as List).join('; '),
  );
  late final List<_Opt> _options = _initialOptions();
  late bool? _tf = _initialTf();
  late String? _imageKey = widget.initial?['explanationImageKey'] as String?;
  late String? _imageUrl = widget.initial?['explanationImageUrl'] as String?;
  List<String> _errors = const [];
  bool _saving = false;
  bool _uploading = false;

  List<_Opt> _initialOptions() {
    final i = widget.initial;
    if (i != null && (i['type'] == 'mcq' || i['type'] == 'multi_correct')) {
      return [
        for (final o in ((i['options'] ?? const []) as List).cast<Json>())
          _Opt('${o['text']}', o['isCorrect'] == true),
      ];
    }
    return [for (var k = 0; k < 4; k++) _Opt('', false)];
  }

  bool? _initialTf() {
    final i = widget.initial;
    if (i == null || i['type'] != 'true_false') return null;
    final correct = ((i['options'] ?? const []) as List).cast<Json>().where(
      (o) => o['isCorrect'] == true,
    );
    return correct.isEmpty ? null : correct.first['text'] == 'True';
  }

  @override
  void dispose() {
    for (final c in [
      _text,
      _marks,
      _negative,
      _explanation,
      _accepted,
      ..._options.map((o) => o.text),
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final l = AppLocalizations.of(context);
    final f = await FilePicker.pickFile(type: FileType.image);
    if (f?.path == null) return;
    setState(() {
      _uploading = true;
      _errors = const [];
    });
    try {
      final up = await ref
          .read(teacherRepositoryProvider)
          .uploadSmall('solution', f!.path!);
      if (mounted) {
        setState(() {
          _imageKey = up.key;
          _imageUrl = up.url;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _errors = [e.message]);
    } catch (_) {
      if (mounted) setState(() => _errors = [l.tUploadFailed]);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final marks = double.tryParse(_marks.text.trim().replaceAll(',', '.')) ?? 0;
    final neg =
        double.tryParse(_negative.text.trim().replaceAll(',', '.')) ?? 0;
    final body = <String, dynamic>{
      'type': _type,
      'text': _text.text.trim(),
      'difficulty': _difficulty,
      'marks': marks,
      'negativeMarks': neg,
      'explanation': _explanation.text.trim().isEmpty
          ? null
          : _explanation.text.trim(),
      'explanationImageKey': _imageKey,
    };
    if (_type == 'true_false') {
      body['options'] = [
        {'text': 'True', 'isCorrect': _tf == true},
        {'text': 'False', 'isCorrect': _tf == false},
      ];
    } else if (_type == 'fill_blank') {
      body['acceptedAnswers'] = _accepted.text
          .split(';')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else {
      body['options'] = [
        for (final o in _options.where((o) => o.text.text.trim().isNotEmpty))
          {'text': o.text.text.trim(), 'isCorrect': o.correct},
      ];
    }
    final opts = (body['options'] ?? const []) as List;
    final errs = <String>[
      if ((body['text'] as String).isEmpty) l.tQErrText,
      if (_type == 'true_false' && _tf == null) l.tQErrTf,
      if (_type == 'fill_blank' && (body['acceptedAnswers'] as List).isEmpty)
        l.tQErrAccepted,
      if (_type == 'mcq' &&
          opts.where((o) => (o as Json)['isCorrect'] == true).length != 1)
        l.tQErrMcq,
      if (_type == 'multi_correct' &&
          !opts.any((o) => (o as Json)['isCorrect'] == true))
        l.tQErrMulti,
      if (['mcq', 'multi_correct'].contains(_type) && opts.length < 2)
        l.tQErrOptions,
      if (marks <= 0) l.tQErrMarks,
      if (neg > marks) l.tQErrNegative,
    ];
    setState(() => _errors = errs);
    if (errs.isNotEmpty) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(teacherRepositoryProvider);
      await (widget.initial?['id'] != null
          ? repo.call(
              'put',
              '/teacher/questions/${widget.initial!['id']}',
              body,
            )
          : repo.call(
              'post',
              '/teacher/modules/${widget.moduleId}/questions',
              body,
            ));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.tQSaved)));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      final list = ((e.details?['errors'] ?? const []) as List)
          .map((x) => '$x')
          .toList();
      if (mounted) {
        setState(() {
          _saving = false;
          _errors = list.isEmpty ? [e.message] : list;
        });
      }
    }
  }

  Widget _section(String title, List<Widget> children) => Card(
    margin: const EdgeInsets.only(bottom: AppTokens.spaceS3),
    child: Padding(
      padding: const EdgeInsets.all(AppTokens.spaceS3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppTokens.spaceS3),
          ...children,
        ],
      ),
    ),
  );

  Widget _gap(Widget w) => Padding(
    padding: const EdgeInsets.only(bottom: AppTokens.spaceS3),
    child: w,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    const letters = ['A', 'B', 'C', 'D', 'E'];
    final image = absoluteFileUrl(_imageUrl);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial?['id'] != null ? l.tQEdit : l.tQAdd),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        children: [
          if (widget.initial?['id'] != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.spaceS2),
              child: Text(l.tQVersionNote, style: text.bodySmall),
            ),
          _section(l.tQSectionBasics, [
            _gap(
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: InputDecoration(labelText: l.tQType),
                items: [
                  for (final x in [
                    'mcq',
                    'true_false',
                    'fill_blank',
                    'multi_correct',
                  ])
                    DropdownMenuItem(value: x, child: Text(typeLabel(l, x))),
                ],
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
            ),
            _gap(
              DropdownButtonFormField<String>(
                initialValue: _difficulty,
                decoration: InputDecoration(labelText: l.tQDifficulty),
                items: [
                  for (final x in ['easy', 'medium', 'hard'])
                    DropdownMenuItem(value: x, child: Text(levelLabel(l, x))),
                ],
                onChanged: (v) =>
                    setState(() => _difficulty = v ?? _difficulty),
              ),
            ),
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: '${l.tQQuestion} *',
                alignLabelWithHint: true,
              ),
            ),
          ]),
          if (_type == 'mcq' || _type == 'multi_correct')
            _section(_type == 'mcq' ? l.tQOptionsMcq : l.tQOptionsMulti, [
              for (var i = 0; i < _options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.spaceS2),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: _options[i].correct
                            ? AppTokens.brandLime
                            : AppTokens.brandIce,
                        child: Text(
                          letters[i],
                          style: const TextStyle(
                            color: AppTokens.heading,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTokens.spaceS2),
                      Expanded(
                        child: TextField(
                          controller: _options[i].text,
                          decoration: InputDecoration(
                            labelText: l.tQOption(letters[i]),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: l.tQCorrect,
                        child: Checkbox(
                          value: _options[i].correct,
                          onChanged: (v) => setState(() {
                            if (_type == 'mcq' && v == true) {
                              for (final o in _options) {
                                o.correct = false;
                              }
                            }
                            _options[i].correct = v ?? false;
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_options.length < 5)
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: '+ ${l.tQAddOption}',
                    variant: AppButtonVariant.secondary,
                    onPressed: () =>
                        setState(() => _options.add(_Opt('', false))),
                  ),
                ),
            ]),
          if (_type == 'true_false')
            _section(l.tQCorrectAnswer, [
              RadioGroup<bool>(
                groupValue: _tf,
                onChanged: (v) => setState(() => _tf = v),
                child: const Column(
                  children: [
                    RadioListTile<bool>(title: Text('True'), value: true),
                    RadioListTile<bool>(title: Text('False'), value: false),
                  ],
                ),
              ),
            ]),
          if (_type == 'fill_blank')
            _section(l.tQCorrectAnswer, [
              TextField(
                controller: _accepted,
                decoration: InputDecoration(
                  labelText: '${l.tQAccepted} *',
                  helperText: l.tQAcceptedHint,
                  helperMaxLines: 3,
                ),
              ),
            ]),
          _section(l.tQSectionScoring, [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _marks,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.tQMarks),
                  ),
                ),
                const SizedBox(width: AppTokens.spaceS2),
                Expanded(
                  child: TextField(
                    controller: _negative,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.tQNegative),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(l.tQNegativeHint, style: text.bodySmall),
            ),
            const SizedBox(height: AppTokens.spaceS2),
            _gap(
              TextField(
                controller: _explanation,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: '${l.tQExplanation} (${l.tOptional})',
                  helperText: l.tQExplanationHint,
                ),
              ),
            ),
            if (image != null)
              _gap(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                        child: Image.network(
                          image,
                          height: 140,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _imageKey = null;
                        _imageUrl = null;
                      }),
                      child: Text(l.tQRemoveImage),
                    ),
                  ],
                ),
              ),
            AppButton(
              label: '${l.tQSolutionImage} (${l.tOptional})',
              variant: AppButtonVariant.secondary,
              icon: Icons.image_outlined,
              loading: _uploading,
              onPressed: _pickImage,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.tQSolutionImageHint, style: text.bodySmall),
            ),
          ]),
          if (_errors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.spaceS2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in _errors)
                    Text(
                      '• $e',
                      style: const TextStyle(color: AppTokens.errorText),
                    ),
                ],
              ),
            ),
          AppButton(
            label: l.tQSave,
            loading: _saving,
            expand: true,
            onPressed: _uploading ? null : _save,
          ),
          const SizedBox(height: AppTokens.spaceS4),
        ],
      ),
    );
  }
}

// ---------------- Excel import ----------------
class _ImportSheet extends ConsumerStatefulWidget {
  const _ImportSheet({required this.moduleId});
  final int moduleId;
  @override
  ConsumerState<_ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends ConsumerState<_ImportSheet> {
  String? _path;
  String? _name;
  bool _busy = false;
  Json? _result;
  String? _error;

  Future<void> _template() async {
    try {
      final path = await ref
          .read(teacherRepositoryProvider)
          .downloadImportTemplate();
      await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _pick() async {
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
    );
    if (f?.path != null) {
      setState(() {
        _path = f!.path;
        _name = f.name;
      });
    }
  }

  Future<void> _run() async {
    if (_path == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final r = await ref
          .read(teacherRepositoryProvider)
          .importQuestions(widget.moduleId, _path!);
      if (mounted) setState(() => _result = r);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final r = _result;
    final errors = ((r?['errors'] ?? const []) as List).cast<Json>();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppTokens.spaceS4,
        0,
        AppTokens.spaceS4,
        MediaQuery.of(context).viewInsets.bottom + AppTokens.spaceS4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.tITitle, style: text.titleMedium),
          const SizedBox(height: AppTokens.spaceS2),
          Text(l.tIIntro, style: text.bodySmall),
          const SizedBox(height: AppTokens.spaceS3),
          AppButton(
            label: l.tITemplate,
            variant: AppButtonVariant.secondary,
            icon: Icons.download_rounded,
            onPressed: _template,
          ),
          const SizedBox(height: AppTokens.spaceS2),
          OutlinedButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.attach_file_rounded),
            label: Text(_name ?? l.tIFile, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(height: AppTokens.spaceS2),
          AppButton(
            label: l.tIRun,
            loading: _busy,
            expand: true,
            onPressed: _path == null ? null : _run,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.spaceS2),
              child: Text(
                _error!,
                style: const TextStyle(color: AppTokens.errorText),
              ),
            ),
          if (r != null) ...[
            const SizedBox(height: AppTokens.spaceS3),
            AppBanner(
              kind: errors.isEmpty ? 'success' : 'warning',
              message: errors.isEmpty
                  ? l.tISummary('${r['imported']}')
                  : l.tISummaryErrors('${r['imported']}', '${errors.length}'),
            ),
            if (r['errorFileUrl'] != null)
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse(absoluteFileUrl('${r['errorFileUrl']}')!),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(l.tIDownload),
              ),
            for (final e in errors)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${l.tIRow} ${e['row']} · ${e['field']}: ${e['message']}',
                  style: text.bodySmall,
                ),
              ),
            const SizedBox(height: AppTokens.spaceS2),
            AppButton(
              label: l.tClose,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ],
      ),
    );
  }
}
