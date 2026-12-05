import 'package:file_picker/file_picker.dart';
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
import '../../widgets/video_source_field.dart';
import 'live_schedule_screen.dart' show pickLiveDateTime;

typedef Json = Map<String, dynamic>;

List<Json> _list(dynamic v) => ((v ?? const []) as List).cast<Json>();

/// The batch sessions of a live lesson (older API answers carry only the lesson's own session).
List<Json> _sessionsOf(Json c) {
  final live = c['live'] as Json;
  if (live['sessions'] != null) return _list(live['sessions']);
  return live['liveClassId'] == null ? const [] : [{'contentId': c['id'], ...live, 'recording': c['recording']}];
}

List<int> _swapped(List<Json> list, int i, int j) {
  final ids = [for (final x in list) x['id'] as int];
  final t = ids[i];
  ids[i] = ids[j];
  ids[j] = t;
  return ids;
}

/// Website "Curriculum" tab: subject (hidden when there is one) > modules > lessons (video, PDF, link, live class).
class CurriculumTab extends ConsumerStatefulWidget {
  const CurriculumTab({super.key, required this.courseId, required this.courseTitle});
  final int courseId;
  final String courseTitle;
  @override
  ConsumerState<CurriculumTab> createState() => _CurriculumTabState();
}

class _CurriculumTabState extends ConsumerState<CurriculumTab> with AutomaticKeepAliveClientMixin {
  Json? _data;
  String? _error;
  bool _busy = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final d = await ref.read(teacherRepositoryProvider).curriculum(widget.courseId);
      if (mounted) setState(() => _data = d);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  /// Runs one change, then reloads. Returns false (and shows the server message) when it fails.
  Future<bool> _run(String method, String path, [Object? body]) async {
    setState(() => _busy = true);
    try {
      await ref.read(teacherRepositoryProvider).call(method, path, body);
      await _load();
      return true;
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<T?> _sheet<T>(WidgetBuilder b) => showModalBottomSheet<T>(context: context, isScrollControlled: true, showDragHandle: true, builder: b);

  // ---- subject / module ----
  Future<void> _editSubject([Json? s]) async {
    final l = AppLocalizations.of(context);
    final r = await _sheet<Json>((_) => _NameSheet(title: s == null ? l.tKAddSubject : l.tKEditSubject, initial: s, withDescription: true));
    if (r == null) return;
    await (s == null ? _run('post', '/teacher/courses/${widget.courseId}/subjects', r) : _run('put', '/teacher/subjects/${s['id']}', r));
  }

  Future<void> _editModule({Json? module, int? subjectId}) async {
    final l = AppLocalizations.of(context);
    final r = await _sheet<Json>((_) => _NameSheet(title: module == null ? l.tKAddModule : l.tKEditModule, initial: module));
    if (r == null) return;
    if (module != null) {
      await _run('put', '/teacher/modules/${module['id']}', r);
    } else if (subjectId != null) {
      await _run('post', '/teacher/subjects/$subjectId/modules', r);
    } else {
      // The first module quietly creates the one hidden subject (named after the course).
      setState(() => _busy = true);
      try {
        final repo = ref.read(teacherRepositoryProvider);
        final sub = await repo.call('post', '/teacher/courses/${widget.courseId}/subjects', {'name': (widget.courseTitle.isEmpty ? l.tKDefaultSubject : widget.courseTitle).characters.take(120).toString()}) as Json;
        await repo.call('post', '/teacher/subjects/${sub['id']}/modules', r);
        await _load();
      } on ApiException catch (e) {
        if (mounted) _snack(e.message);
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }
  }

  // ---- lessons ----
  Future<void> _editLesson({Json? lesson, required int moduleId}) async {
    final r = await _sheet<Json>((_) => _LessonSheet(courseId: widget.courseId, initial: lesson));
    if (r == null) return;
    await (lesson == null ? _run('post', '/teacher/modules/$moduleId/contents', r) : _run('put', '/teacher/contents/${lesson['id']}', r));
  }

  Future<void> _deleteLesson(Json c) async {
    final l = AppLocalizations.of(context);
    final sessions = c['live'] != null ? _sessionsOf(c) : const <Json>[];
    if (sessions.isNotEmpty) {
      final names = sessions.map((s) => s['batch'] == null ? l.tAllBatches : '${(s['batch'] as Json)['name']}').join(', ');
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.tKDeleteLiveTitle('${c['title']}')),
          content: Text(l.tKDeleteLiveBody(names)),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.tDelete))],
        ),
      );
      if (ok != true) return;
    }
    await _run('delete', '/teacher/contents/${c['id']}');
  }

  Future<void> _confirmDelete(String path) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.tDeleteAsk),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.tDelete))],
      ),
    );
    if (ok == true) await _run('delete', path);
  }

  Future<void> _addSession(Json lesson) async {
    final r = await _sheet<Json>((_) => _SessionSheet(courseId: widget.courseId, lesson: lesson));
    if (r != null) await _run('post', '/teacher/contents/${lesson['id']}/sessions', r);
  }

  Future<void> _addRecording(Json lesson, int contentId) async {
    final r = await _sheet<Json>((_) => _RecordingSheet(lesson: lesson));
    if (r != null) await _run('put', '/teacher/contents/$contentId/recording', r);
  }

  // ---- widgets ----
  Widget _menu(List<(String, VoidCallback?)> items) => PopupMenuButton<int>(
        icon: const Icon(Icons.more_vert_rounded, size: 20),
        padding: EdgeInsets.zero,
        onSelected: (i) => items[i].$2?.call(),
        itemBuilder: (_) => [for (var i = 0; i < items.length; i++) PopupMenuItem(value: i, enabled: items[i].$2 != null, child: Text(items[i].$1))],
      );

  String _stage(AppLocalizations l, String? s) => switch (s) {
        'upcoming' => l.tKStageUpcoming,
        'live' => l.tKStageLive,
        'ended' => l.tKStageEnded,
        'recorded' => l.tKStageRecorded,
        'cancelled' => l.tKStageCancelled,
        _ => l.tKStageUnscheduled,
      };

  String _typeLabel(AppLocalizations l, String t) => switch (t) {
        'video' => l.tKTypeVideo,
        'pdf' => l.tKTypePdf,
        'link' => l.tKTypeLink,
        _ => l.tKTypeLive,
      };

  Widget _lessonRow(AppLocalizations l, Json m, List<Json> contents, int ci) {
    final c = contents[ci];
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final isLive = c['live'] != null;
    final sessions = isLive ? _sessionsOf(c) : const <Json>[];
    final title = '${c['title']}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
              child: Text(_typeLabel(l, '${c['type']}'), style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: AppTokens.spaceS2),
            Expanded(child: Text(title + (c['isFreePreview'] == true ? ' · ${l.tKFree}' : ''), style: text.bodyMedium)),
            if (isLive && sessions.isEmpty) StatusBadge(status: 'unscheduled', label: l.tKStageUnscheduled),
            _menu([
              (l.tEdit, () => _editLesson(lesson: c, moduleId: m['id'] as int)),
              if (isLive) (l.tKAddBatch, () => _addSession(c)),
              (l.tKMoveUp(title), ci == 0 ? null : () => _run('put', '/teacher/modules/${m['id']}/contents/order', {'contentIds': _swapped(contents, ci, ci - 1)})),
              (l.tKMoveDown(title), ci == contents.length - 1 ? null : () => _run('put', '/teacher/modules/${m['id']}/contents/order', {'contentIds': _swapped(contents, ci, ci + 1)})),
              (l.tDelete, () => _deleteLesson(c)),
            ]),
          ]),
          for (final s in sessions)
            Padding(
              padding: const EdgeInsets.only(left: AppTokens.spaceS3, top: 2),
              child: Row(children: [
                StatusBadge(status: '${s['stage']}', label: _stage(l, s['stage'] as String?)),
                const SizedBox(width: 6),
                Expanded(child: Text('${s['batch'] == null ? l.tAllBatches : (s['batch'] as Json)['name']} · ${s['startsAt'] == null ? '' : DateFormat.yMMMd(loc).add_jm().format(DateTime.parse('${s['startsAt']}').toLocal())}', style: text.bodySmall)),
                s['recording'] != null && s['recording'] != false
                    ? TextButton(onPressed: () => _run('delete', '/teacher/contents/${s['contentId']}/recording'), child: Text(l.tKRemoveRecording))
                    : TextButton(onPressed: () => _addRecording(c, s['contentId'] as int), child: Text(l.tKAddRecording)),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _moduleCard(AppLocalizations l, Json s, List<Json> modules, int mi) {
    final m = modules[mi];
    final contents = _list(m['contents']);
    final name = '${m['name']}';
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(name, style: Theme.of(context).textTheme.titleMedium)),
            _menu([
              (l.tEdit, () => _editModule(module: m)),
              (l.tKMoveUp(name), mi == 0 ? null : () => _run('put', '/teacher/subjects/${s['id']}/modules/order', {'moduleIds': _swapped(modules, mi, mi - 1)})),
              (l.tKMoveDown(name), mi == modules.length - 1 ? null : () => _run('put', '/teacher/subjects/${s['id']}/modules/order', {'moduleIds': _swapped(modules, mi, mi + 1)})),
              (l.tDelete, () => _confirmDelete('/teacher/modules/${m['id']}')),
            ]),
          ]),
          for (var ci = 0; ci < contents.length; ci++) ...[if (ci > 0) const Divider(height: 1), _lessonRow(l, m, contents, ci)],
          const SizedBox(height: AppTokens.spaceS2),
          Align(alignment: Alignment.centerLeft, child: AppButton(label: l.tKAddLesson, variant: AppButtonVariant.compact, icon: Icons.add_rounded, onPressed: () => _editLesson(moduleId: m['id'] as int))),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = AppLocalizations.of(context);
    final d = _data;
    if (d == null) return _error != null ? EmptyState(title: _error!, actionLabel: l.tryAgain, onAction: _load) : const ListSkeleton();
    final subjects = _list(d['subjects']);
    final simple = subjects.length <= 1; // one subject is hidden: Module > Lesson only
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        children: [
          if (_busy) const LinearProgressIndicator(),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: simple ? l.tKAddModule : l.tKAddSubject,
              variant: AppButtonVariant.compact,
              icon: Icons.add_rounded,
              onPressed: simple ? () => _editModule(subjectId: subjects.isEmpty ? null : subjects.first['id'] as int) : _editSubject,
            ),
          ),
          const SizedBox(height: AppTokens.spaceS2),
          if (subjects.isEmpty) EmptyState(title: l.tKEmpty, body: l.tKEmptyBody),
          if (simple && subjects.length == 1) ...[
            Text(l.tKModules, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppTokens.spaceS2),
            for (var i = 0; i < _list(subjects.first['modules']).length; i++) _moduleCard(l, subjects.first, _list(subjects.first['modules']), i),
          ],
          if (!simple)
            for (var si = 0; si < subjects.length; si++) ...[
              Row(children: [
                Expanded(child: Text('${subjects[si]['name']}', style: Theme.of(context).textTheme.titleMedium)),
                _menu([
                  (l.tEdit, () => _editSubject(subjects[si])),
                  (l.tKMoveUp('${subjects[si]['name']}'), si == 0 ? null : () => _run('put', '/teacher/courses/${widget.courseId}/subjects/order', {'subjectIds': _swapped(subjects, si, si - 1)})),
                  (l.tKMoveDown('${subjects[si]['name']}'), si == subjects.length - 1 ? null : () => _run('put', '/teacher/courses/${widget.courseId}/subjects/order', {'subjectIds': _swapped(subjects, si, si + 1)})),
                  (l.tDelete, () => _confirmDelete('/teacher/subjects/${subjects[si]['id']}')),
                ]),
              ]),
              if ('${subjects[si]['description'] ?? ''}'.isNotEmpty) Text('${subjects[si]['description']}', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppTokens.spaceS2),
              for (var i = 0; i < _list(subjects[si]['modules']).length; i++) _moduleCard(l, subjects[si], _list(subjects[si]['modules']), i),
              Align(alignment: Alignment.centerLeft, child: AppButton(label: l.tKAddModule, variant: AppButtonVariant.compact, icon: Icons.add_rounded, onPressed: () => _editModule(subjectId: subjects[si]['id'] as int))),
              const SizedBox(height: AppTokens.spaceS3),
            ],
        ],
      ),
    );
  }
}

// ---------------- sheets ----------------
Widget _sheetFrame(BuildContext context, String title, List<Widget> children) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, MediaQuery.of(context).viewInsets.bottom + AppTokens.spaceS4),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppTokens.spaceS3),
        ...children,
      ]),
    );

Widget _gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS3), child: w);

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.title, this.initial, this.withDescription = false});
  final String title;
  final Json? initial;
  final bool withDescription;
  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _name = TextEditingController(text: '${widget.initial?['name'] ?? ''}');
  late final _description = TextEditingController(text: '${widget.initial?['description'] ?? ''}');
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _sheetFrame(context, widget.title, [
      _gap(TextField(controller: _name, autofocus: true, decoration: InputDecoration(labelText: '${l.tKName} *', errorText: _submitted && _name.text.trim().isEmpty ? l.requiredField : null))),
      if (widget.withDescription) _gap(TextField(controller: _description, maxLines: 3, decoration: InputDecoration(labelText: '${l.tKDescription} (${l.tOptional})'))),
      AppButton(
        label: l.tSave,
        expand: true,
        onPressed: () {
          setState(() => _submitted = true);
          if (_name.text.trim().isEmpty) return;
          Navigator.of(context).pop(<String, dynamic>{'name': _name.text.trim(), 'description': _description.text.trim().isEmpty ? null : _description.text.trim()});
        },
      ),
    ]);
  }
}

/// Date, duration, batch and Meet link of a live lesson (the website's LiveLessonFields).
class _LiveValue {
  _LiveValue({this.startsAt, int duration = 60, String meet = '', this.batchId})
      : duration = TextEditingController(text: '$duration'),
        meet = TextEditingController(text: meet);
  DateTime? startsAt;
  int? batchId;
  final TextEditingController duration;
  final TextEditingController meet;

  factory _LiveValue.of(Json? lesson) {
    final live = lesson?['live'] as Json?;
    return _LiveValue(
      startsAt: live?['startsAt'] == null ? null : DateTime.parse('${live!['startsAt']}').toLocal(),
      duration: (live?['durationMin'] ?? 60) as int,
      meet: '${live?['meetLink'] ?? ''}',
      batchId: (live?['batch'] as Json?)?['id'] as int?,
    );
  }

  void dispose() {
    duration.dispose();
    meet.dispose();
  }

  /// {} when no date and no batch; {error} when a batch has no date; otherwise the API fields.
  Json body() {
    if (startsAt == null) return batchId != null ? {'error': 'needDate'} : {};
    return {
      'startsAt': startsAt!.toUtc().toIso8601String(),
      'durationMin': int.tryParse(duration.text.trim()) ?? 60,
      'meetLink': meet.text.trim().isEmpty ? null : meet.text.trim(),
      'batchId': batchId,
    };
  }
}

class _LiveFields extends ConsumerStatefulWidget {
  const _LiveFields({required this.courseId, required this.topic, required this.value, this.forBatch = false});
  final int courseId;
  final String topic;
  final _LiveValue value;
  final bool forBatch; // scheduling one batch of an existing lesson: date and batch required, no "All batches"
  @override
  ConsumerState<_LiveFields> createState() => _LiveFieldsState();
}

class _LiveFieldsState extends ConsumerState<_LiveFields> {
  List<Batch> _batches = const [];
  bool _generating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        final b = await ref.read(teacherRepositoryProvider).batches(widget.courseId);
        if (mounted) setState(() => _batches = b.where((x) => !widget.forBatch || x.status != 'closed').toList());
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e.message);
      }
    });
  }

  Future<void> _generate() async {
    final v = widget.value;
    final mins = int.tryParse(v.duration.text.trim());
    if (v.startsAt == null || widget.topic.trim().isEmpty || mins == null || mins < 5 || mins > 600) return;
    setState(() { _generating = true; _error = null; });
    try {
      final link = await ref.read(teacherRepositoryProvider).generateMeetLink(topic: widget.topic, startsAt: v.startsAt!, durationMin: mins);
      if (mounted) setState(() => v.meet.text = link);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = widget.value;
    final loc = Localizations.localeOf(context).toString();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OutlinedButton.icon(
        icon: const Icon(Icons.event_rounded),
        label: Text(v.startsAt == null ? '${l.tWhen}${widget.forBatch ? ' *' : ''}' : DateFormat.yMMMd(loc).add_jm().format(v.startsAt!)),
        onPressed: () async { final d = await pickLiveDateTime(context); if (d != null) setState(() => v.startsAt = d); },
      ),
      if (!widget.forBatch) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.tKDateOptionalHint, style: Theme.of(context).textTheme.bodySmall)),
      const SizedBox(height: AppTokens.spaceS3),
      _gap(TextField(controller: v.duration, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.tDuration))),
      _gap(DropdownButtonFormField<int?>(
        key: ValueKey('b${_batches.length}'),
        initialValue: _batches.any((b) => b.id == v.batchId) ? v.batchId : null,
        decoration: InputDecoration(labelText: '${l.batch}${widget.forBatch ? ' *' : ''}'),
        items: [DropdownMenuItem<int?>(value: null, child: Text(widget.forBatch ? '—' : l.tAllBatches)), for (final b in _batches) DropdownMenuItem<int?>(value: b.id, child: Text(b.name))],
        onChanged: (x) => setState(() => v.batchId = x),
      )),
      TextField(controller: v.meet, keyboardType: TextInputType.url, decoration: InputDecoration(labelText: l.sOptional(l.tMeetLinkLabel), hintText: 'https://meet.google.com/abc-defg-hij', helperText: l.tKMeetHint, helperMaxLines: 3)),
      const SizedBox(height: AppTokens.spaceS2),
      Align(
        alignment: Alignment.centerLeft,
        child: AppButton(label: v.startsAt == null ? '${l.tGenerateLink} ${l.tKGenerateNeedsDate}' : l.tGenerateLink, variant: AppButtonVariant.secondary, loading: _generating, onPressed: v.startsAt == null ? null : _generate),
      ),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
    ]);
  }
}

class _LessonSheet extends ConsumerStatefulWidget {
  const _LessonSheet({required this.courseId, this.initial});
  final int courseId;
  final Json? initial;
  @override
  ConsumerState<_LessonSheet> createState() => _LessonSheetState();
}

class _LessonSheetState extends ConsumerState<_LessonSheet> {
  late final _title = TextEditingController(text: '${widget.initial?['title'] ?? ''}');
  late final _url = TextEditingController(text: widget.initial?['type'] == 'link' ? '${widget.initial?['url'] ?? ''}' : '');
  late final _live = _LiveValue.of(widget.initial);
  late String _type = '${widget.initial?['type'] ?? 'video'}';
  late bool _free = widget.initial?['isFreePreview'] == true;
  late String? _pdfKey = widget.initial?['type'] == 'pdf' ? (widget.initial?['fileKey'] as String?) : null;
  late Json? _video = _initialVideo();
  bool _uploadingPdf = false;
  String? _error;

  Json? _initialVideo() {
    final i = widget.initial;
    if (i == null || i['type'] != 'video') return null;
    return i['videoSource'] == 'upload' ? {'source': 'upload', 'fileKey': i['fileKey'], 'url': i['url']} : {'source': i['videoSource'], 'url': i['url']};
  }

  // A live lesson added without a date is only renamed here; its batches are scheduled with "Add batch".
  bool get _isTemplate => widget.initial?['type'] == 'live' && (widget.initial?['live'] as Json?)?['liveClassId'] == null;

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _live.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    final l = AppLocalizations.of(context);
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['pdf']);
    if (f?.path == null) return;
    setState(() { _uploadingPdf = true; _pdfKey = null; _error = null; });
    try {
      final up = await ref.read(teacherRepositoryProvider).uploadSmall('pdf', f!.path!);
      if (mounted) setState(() => _pdfKey = up.key);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = l.tUploadFailed);
    } finally {
      if (mounted) setState(() => _uploadingPdf = false);
    }
  }

  void _save() {
    final l = AppLocalizations.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) return setState(() => _error = l.requiredField);
    final Json body;
    switch (_type) {
      case 'live':
        if (_isTemplate) {
          body = {'title': title, 'type': 'live'};
        } else {
          final lb = _live.body();
          if (lb['error'] != null) return setState(() => _error = l.tKNeedDateForBatch);
          body = {'title': title, 'type': 'live', ...lb};
        }
      case 'video':
        if (_video == null) return setState(() => _error = l.tKNeedVideo);
        body = {'title': title, 'type': 'video', 'isFreePreview': _free, ..._video!['source'] == 'upload' ? {'videoSource': 'upload', 'fileKey': _video!['fileKey']} : {'videoSource': _video!['source'], 'url': _video!['url']}};
      case 'pdf':
        if (_pdfKey == null) return setState(() => _error = l.tKNeedPdf);
        body = {'title': title, 'type': 'pdf', 'isFreePreview': _free, 'fileKey': _pdfKey};
      default:
        body = {'title': title, 'type': 'link', 'isFreePreview': _free, 'url': _url.text.trim()};
    }
    Navigator.of(context).pop(body);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final editingLive = widget.initial?['type'] == 'live';
    return _sheetFrame(context, widget.initial == null ? l.tKAddLesson : l.tKEditLesson, [
      _gap(TextField(controller: _title, autofocus: widget.initial == null, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: '${l.tKLessonTitle} *'))),
      // A live lesson stays live (the API refuses switching), so its type is fixed when editing.
      _gap(DropdownButtonFormField<String>(
        initialValue: _type,
        decoration: InputDecoration(labelText: l.tKType),
        items: [
          DropdownMenuItem(value: 'video', child: Text(l.tKTypeVideo)),
          DropdownMenuItem(value: 'pdf', child: Text(l.tKTypePdf)),
          DropdownMenuItem(value: 'link', child: Text(l.tKTypeLink)),
          if (widget.initial == null || editingLive) DropdownMenuItem(value: 'live', child: Text(l.tKTypeLive)),
        ],
        onChanged: editingLive ? null : (v) => setState(() => _type = v ?? _type),
      )),
      if (_type == 'live' && !_isTemplate) _gap(_LiveFields(courseId: widget.courseId, topic: _title.text, value: _live)),
      if (_type == 'video') _gap(VideoSourceField(label: l.tKTypeVideo, value: _video, required: true, onChanged: (v) => setState(() => _video = v))),
      if (_type == 'pdf')
        _gap(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppButton(label: '${l.tKPdfFile} *', variant: AppButtonVariant.secondary, icon: Icons.picture_as_pdf_outlined, loading: _uploadingPdf, onPressed: _pickPdf),
          const SizedBox(height: 4),
          Text(_pdfKey != null ? l.tKPdfReady : l.tKPdfHint, style: Theme.of(context).textTheme.bodySmall),
        ])),
      if (_type == 'link') _gap(TextField(controller: _url, keyboardType: TextInputType.url, decoration: InputDecoration(labelText: '${l.tKLinkUrl} *', hintText: 'https://'))),
      if (_type != 'live') SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.tKFreePreview), value: _free, onChanged: (v) => setState(() => _free = v)),
      if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS2), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
      AppButton(label: l.tSave, expand: true, onPressed: _save),
    ]);
  }
}

/// "Add batch" on a live lesson: one more batch gets its own date, Meet link, attendance and recording.
class _SessionSheet extends StatefulWidget {
  const _SessionSheet({required this.courseId, required this.lesson});
  final int courseId;
  final Json lesson;
  @override
  State<_SessionSheet> createState() => _SessionSheetState();
}

class _SessionSheetState extends State<_SessionSheet> {
  final _v = _LiveValue();
  String? _error;

  @override
  void dispose() {
    _v.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _sheetFrame(context, l.tKAddBatchTitle('${widget.lesson['title']}'), [
      _gap(_LiveFields(courseId: widget.courseId, topic: '${widget.lesson['title']}', value: _v, forBatch: true)),
      if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS2), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
      AppButton(
        label: l.tSave,
        expand: true,
        onPressed: () {
          final b = _v.body();
          if (b['startsAt'] == null || b['batchId'] == null) return setState(() => _error = l.requiredField);
          Navigator.of(context).pop(<String, dynamic>{'batchId': b['batchId'], 'startsAt': b['startsAt'], 'durationMin': b['durationMin'], 'meetLink': b['meetLink']});
        },
      ),
    ]);
  }
}

/// Recording of a live lesson: an MP4 upload, or a YouTube (unlisted) / Vimeo / Bunny link.
class _RecordingSheet extends StatefulWidget {
  const _RecordingSheet({required this.lesson});
  final Json lesson;
  @override
  State<_RecordingSheet> createState() => _RecordingSheetState();
}

class _RecordingSheetState extends State<_RecordingSheet> {
  Json? _video;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _sheetFrame(context, l.tKAddRecording, [
      Text('${widget.lesson['title']}', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppTokens.spaceS2),
      _gap(VideoSourceField(label: l.tKRecording, value: _video, required: true, onChanged: (v) => setState(() => _video = v))),
      if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS2), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
      AppButton(
        label: l.tSave,
        expand: true,
        onPressed: () {
          final v = _video;
          if (v == null) return setState(() => _error = l.tKNeedVideo);
          Navigator.of(context).pop(v['source'] == 'upload' ? <String, dynamic>{'videoSource': 'upload', 'fileKey': v['fileKey']} : <String, dynamic>{'videoSource': v['source'], 'url': v['url']});
        },
      ),
    ]);
  }
}
