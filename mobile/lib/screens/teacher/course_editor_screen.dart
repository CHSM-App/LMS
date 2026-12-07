import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/api_client.dart';
import '../../core/network/file_url.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../data/course_input.dart';
import '../../data/models/teacher_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/teacher_providers.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/video_source_field.dart';
import 'courses_screen.dart' show languageLabel, statusLabel;
import 'curriculum_tab.dart';
import 'live_schedule_screen.dart';

/// Website course editor: Details, Batches, plus publish / unpublish and duplicate.
class CourseEditorScreen extends ConsumerStatefulWidget {
  const CourseEditorScreen({super.key, required this.courseId});
  final int courseId;
  @override
  ConsumerState<CourseEditorScreen> createState() => _CourseEditorScreenState();
}

class _CourseEditorScreenState extends ConsumerState<CourseEditorScreen> {
  Map<String, dynamic>? _course;
  String? _error;
  List<String>? _missing;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final c = await ref.read(teacherRepositoryProvider).courseDetail(widget.courseId);
      if (mounted) setState(() => _course = c);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _setStatus(String next) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(teacherRepositoryProvider).setCourseStatus(widget.courseId, next);
      _missing = null;
      _snack(next == 'published' ? l.tCPublished : l.tCUnpublished);
      await _load();
    } on ApiException catch (e) {
      if (e.code == 'NOT_READY') {
        setState(() => _missing = ((e.details?['missing'] ?? const []) as List).cast<String>());
      } else {
        _snack(e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _duplicate() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.tCDuplicate),
        content: Text(l.tCDuplicateBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.tCDuplicate)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final id = await ref.read(teacherRepositoryProvider).duplicateCourse(widget.courseId);
      if (!mounted) return;
      _snack(l.tCDuplicated);
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => CourseEditorScreen(courseId: id)));
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  /// Drafts with no students only; the server answers 409 (with a clear message) for a published course or one that has students.
  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.tDelete),
        content: Text(l.tDeleteAsk),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.tDelete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(teacherRepositoryProvider).call('delete', '/teacher/courses/${widget.courseId}');
      if (mounted) Navigator.of(context).pop(); // the course list reloads when the editor closes
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = _course;
    if (c == null) {
      return Scaffold(appBar: AppBar(), body: _error != null ? EmptyState(title: _error!, actionLabel: l.tryAgain, onAction: _load) : const ListSkeleton());
    }
    final published = c['status'] == 'published';
    final missingText = {'title': l.tCMissingTitle, 'description': l.tCMissingDescription, 'demo_video_1': l.tCMissingDemo, 'content': l.tCMissingContent};
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${c['title']}', overflow: TextOverflow.ellipsis),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) => switch (v) {
                'copy' => _duplicate(),
                'delete' => _delete(),
                _ => _setStatus(published ? 'draft' : 'published'),
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'status', child: Text(published ? l.tCUnpublish : l.tCPublish)),
                PopupMenuItem(value: 'copy', child: Text(l.tCDuplicate)),
                PopupMenuItem(value: 'delete', child: Text(l.tDelete)),
              ],
            ),
          ],
          bottom: TabBar(tabs: [Tab(text: l.tCTabDetails), Tab(text: l.tCTabCurriculum), Tab(text: l.tCTabBatches)]),
        ),
        body: Column(
          children: [
            if (_busy) const LinearProgressIndicator(),
            if (published) AppBanner(kind: 'success', message: l.tCLiveNote),
            // Draft: the main action is always in view. If something is missing, the list below says what.
            if (!published)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, AppTokens.spaceS2, AppTokens.spaceS3, AppTokens.spaceS1),
                child: AppButton(label: l.tCPublish, icon: Icons.rocket_launch_rounded, expand: true, loading: _busy, onPressed: () => _setStatus('published')),
              ),
            if (_missing != null)
              AppBanner(kind: 'warning', message: '${l.tCNotReady}\n${_missing!.where(missingText.containsKey).map((m) => '• ${missingText[m]}').join('\n')}'),
            Expanded(
              child: TabBarView(children: [
                _DetailsTab(course: c, onSaved: _load),
                CurriculumTab(courseId: widget.courseId, courseTitle: '${c['title']}'),
                _BatchesTab(courseId: widget.courseId),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsTab extends ConsumerStatefulWidget {
  const _DetailsTab({required this.course, required this.onSaved});
  final Map<String, dynamic> course;
  final Future<void> Function() onSaved;
  @override
  ConsumerState<_DetailsTab> createState() => _DetailsTabState();
}

class _DetailsTabState extends ConsumerState<_DetailsTab> with AutomaticKeepAliveClientMixin {
  late final _title = TextEditingController(text: '${widget.course['title'] ?? ''}');
  late final _subject = TextEditingController(text: '${widget.course['subject'] ?? ''}');
  late final _duration = TextEditingController(text: '${widget.course['durationText'] ?? ''}');
  late final _fee = TextEditingController(text: '${widget.course['feeDisplay'] ?? ''}');
  late final _description = TextEditingController(text: '${widget.course['description'] ?? ''}');
  late String _language = '${widget.course['language'] ?? 'mr'}';
  late String? _thumbKey = widget.course['thumbnailKey'] as String?;
  late String? _thumbUrl = widget.course['thumbnailUrl'] as String?;
  late Map<String, dynamic>? _demo1 = widget.course['demoVideo1'] as Map<String, dynamic>?;
  late Map<String, dynamic>? _demo2 = widget.course['demoVideo2'] as Map<String, dynamic>?;
  bool _saving = false;
  bool _uploading = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final c in [_title, _subject, _duration, _fee, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _pickThumb() async {
    final l = AppLocalizations.of(context);
    final f = await FilePicker.pickFile(type: FileType.image);
    if (f?.path == null) return;
    setState(() => _uploading = true);
    try {
      final up = await ref.read(teacherRepositoryProvider).uploadSmall('thumbnail', f!.path!);
      if (mounted) setState(() { _thumbKey = up.key; _thumbUrl = up.url; });
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    } catch (_) {
      if (mounted) _snack(l.tUploadFailed);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if ([_title, _subject, _description].any((c) => c.text.trim().isEmpty)) return _snack(l.requiredField);
    setState(() => _saving = true);
    try {
      await ref.read(teacherRepositoryProvider).updateCourse(
            widget.course['id'] as int,
            courseInput({
              'title': _title.text.trim(),
              'subject': _subject.text.trim(),
              'language': _language,
              'description': _description.text.trim(),
              'durationText': _duration.text.trim(),
              'thumbnailKey': _thumbKey,
              'demoVideo1': _demo1,
              'demoVideo2': _demo2,
            }, feeDisplay: _fee.text.trim(), keepFee: false),
          );
      _snack(l.saved);
      await widget.onSaved();
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _card(String title, List<Widget> children) => Card(
        margin: const EdgeInsets.only(bottom: AppTokens.spaceS3),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceS3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppTokens.spaceS3),
            ...children,
          ]),
        ),
      );

  Widget _gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS3), child: w);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final thumb = absoluteFileUrl(_thumbUrl);
    return ListView(
      padding: const EdgeInsets.all(AppTokens.spaceS3),
      children: [
        _card(l.tCBasics, [
          _gap(TextField(controller: _title, decoration: InputDecoration(labelText: '${l.tCTitle} *'))),
          _gap(TextField(controller: _subject, decoration: InputDecoration(labelText: '${l.tCSubject} *'))),
          _gap(DropdownButtonFormField<String>(
            initialValue: _language,
            decoration: InputDecoration(labelText: '${l.tCLanguage} *'),
            items: [for (final c in ['en', 'mr', 'hi', 'other']) DropdownMenuItem(value: c, child: Text(languageLabel(l, c)))],
            onChanged: (v) => setState(() => _language = v ?? _language),
          )),
          _gap(TextField(controller: _duration, decoration: InputDecoration(labelText: '${l.tCDuration} (${l.tOptional})', helperText: l.tCDurationHint))),
          _gap(TextField(controller: _fee, maxLength: 60, decoration: InputDecoration(labelText: '${l.tCFee} (${l.tOptional})', helperText: l.tCFeeHint, helperMaxLines: 2))),
          TextField(controller: _description, minLines: 5, maxLines: 10, decoration: InputDecoration(labelText: '${l.tCDescription} *', alignLabelWithHint: true)),
        ]),
        _card(l.tCThumbnail, [
          if (thumb != null) _gap(ClipRRect(borderRadius: BorderRadius.circular(AppTokens.radiusMd), child: AspectRatio(aspectRatio: 16 / 9, child: Image.network(thumb, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())))),
          AppButton(label: '${l.tCThumbnailUpload} (${l.tOptional})', variant: AppButtonVariant.secondary, loading: _uploading, icon: Icons.image_outlined, onPressed: _pickThumb),
          const SizedBox(height: 4),
          Text(l.tCThumbnailHint, style: text.bodySmall),
        ]),
        _card(l.tCDemoVideos, [
          Text(l.tCDemoHint, style: text.bodySmall),
          const SizedBox(height: AppTokens.spaceS3),
          _gap(VideoSourceField(label: l.tCDemo1, kind: 'demo_video', value: _demo1, required: true, onChanged: (v) => setState(() => _demo1 = v))),
          VideoSourceField(label: '${l.tCDemo2} (${l.tOptional})', kind: 'demo_video', value: _demo2, onChanged: (v) => setState(() => _demo2 = v)),
        ]),
        AppButton(label: l.tSave, loading: _saving, expand: true, onPressed: _save),
        const SizedBox(height: AppTokens.spaceS4),
      ],
    );
  }
}

// ---------------- Batches ----------------
class _BatchesTab extends ConsumerStatefulWidget {
  const _BatchesTab({required this.courseId});
  final int courseId;
  @override
  ConsumerState<_BatchesTab> createState() => _BatchesTabState();
}

class _BatchesTabState extends ConsumerState<_BatchesTab> with AutomaticKeepAliveClientMixin {
  List<Batch>? _batches;
  String? _error;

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
      final b = await ref.read(teacherRepositoryProvider).batches(widget.courseId);
      if (mounted) setState(() => _batches = b);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _edit([Batch? b]) async {
    final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => _BatchSheet(courseId: widget.courseId, batch: b));
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final list = _batches;
    if (list == null) return _error != null ? EmptyState(title: _error!, actionLabel: l.tryAgain, onAction: _load) : const ListSkeleton();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        children: [
          Text(l.tBIntro, style: text.bodySmall),
          const SizedBox(height: AppTokens.spaceS2),
          Align(alignment: Alignment.centerLeft, child: AppButton(label: l.tBAdd, variant: AppButtonVariant.compact, icon: Icons.add_rounded, onPressed: _edit)),
          const SizedBox(height: AppTokens.spaceS2),
          if (list.isEmpty) Padding(padding: const EdgeInsets.all(AppTokens.spaceS4), child: Center(child: Text(l.tBEmpty))),
          for (final b in list)
            Card(
              margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceS3),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(b.name, style: text.titleMedium)),
                    StatusBadge(status: b.status, label: statusLabel(l, b.status)),
                  ]),
                  const SizedBox(height: 4),
                  if (b.startDate != null) Text('${l.startDate}: ${DateFormat.yMMMd(loc).format(DateTime.parse(b.startDate!))}', style: text.bodySmall),
                  if ((b.timingText ?? '').isNotEmpty) Text('${l.tBTiming}: ${b.timingText}', style: text.bodySmall),
                  Text('${l.tStudents}: ${b.maxStudents != null ? '${b.studentCount} / ${b.maxStudents}' : b.studentCount}', style: text.bodySmall),
                  const SizedBox(height: AppTokens.spaceS2),
                  Wrap(spacing: AppTokens.spaceS2, children: [
                    AppButton(label: l.tEdit, variant: AppButtonVariant.compact, onPressed: () => _edit(b)),
                    if (b.status != 'closed')
                      AppButton(
                        label: l.tBLiveSchedule,
                        variant: AppButtonVariant.compact,
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LiveScheduleScreen(courseId: widget.courseId, batchId: b.id, batchName: b.name))),
                      ),
                  ]),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _BatchSheet extends ConsumerStatefulWidget {
  const _BatchSheet({required this.courseId, this.batch});
  final int courseId;
  final Batch? batch;
  @override
  ConsumerState<_BatchSheet> createState() => _BatchSheetState();
}

class _BatchSheetState extends ConsumerState<_BatchSheet> {
  late final _name = TextEditingController(text: widget.batch?.name ?? '');
  late final _timing = TextEditingController(text: widget.batch?.timingText ?? '');
  late final _max = TextEditingController(text: '${widget.batch?.maxStudents ?? ''}');
  late DateTime? _start = DateTime.tryParse(widget.batch?.startDate ?? '') ?? (widget.batch == null ? DateTime.now() : null);
  late DateTime? _end = DateTime.tryParse(widget.batch?.endDate ?? '');
  late String _status = widget.batch?.status ?? 'active';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _timing.dispose();
    _max.dispose();
    super.dispose();
  }

  String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  Future<DateTime?> _pick(DateTime? initial) => showDatePicker(context: context, initialDate: initial ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty || _start == null) return setState(() => _error = l.requiredField);
    if (_end != null && _end!.isBefore(_start!)) return setState(() => _error = l.dateOrder);
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(teacherRepositoryProvider).saveBatch(widget.courseId, id: widget.batch?.id, body: {
        'name': _name.text.trim(),
        'startDate': _iso(_start!),
        'endDate': _end == null ? null : _iso(_end!),
        'timingText': _timing.text.trim().isEmpty ? null : _timing.text.trim(),
        'maxStudents': _max.text.trim().isEmpty ? null : int.tryParse(_max.text.trim()),
        'status': _status,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.saved)));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() { _busy = false; _error = e.message; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, MediaQuery.of(context).viewInsets.bottom + AppTokens.spaceS4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.batch == null ? l.tBAdd : l.tBEdit(widget.batch!.name), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: _name, decoration: InputDecoration(labelText: '${l.tBName} *', helperText: l.tBNameHint)),
          const SizedBox(height: AppTokens.spaceS3),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () async { final d = await _pick(_start); if (d != null) setState(() => _start = d); }, child: Text('${l.startDate}: ${_start == null ? '—' : _iso(_start!)}'))),
            const SizedBox(width: AppTokens.spaceS2),
            Expanded(
              child: OutlinedButton(
                onPressed: () async { final d = await _pick(_end ?? _start); if (d != null) setState(() => _end = d); },
                onLongPress: () => setState(() => _end = null),
                child: Text('${l.endDate}: ${_end == null ? '—' : _iso(_end!)}'),
              ),
            ),
          ]),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: _timing, decoration: InputDecoration(labelText: '${l.tBTiming} (${l.tOptional})', helperText: l.tBTimingHint)),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: _max, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: '${l.tBMax} (${l.tOptional})')),
          if (widget.batch != null) ...[
            const SizedBox(height: AppTokens.spaceS3),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: InputDecoration(labelText: l.tStatus),
              items: [for (final s in ['active', 'closed']) DropdownMenuItem(value: s, child: Text(statusLabel(l, s)))],
              onChanged: (v) => setState(() => _status = v ?? _status),
            ),
          ],
          if (_error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.spaceS2), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
          const SizedBox(height: AppTokens.spaceS3),
          AppButton(label: l.tBSave, loading: _busy, expand: true, onPressed: _save),
        ],
      ),
    );
  }
}
