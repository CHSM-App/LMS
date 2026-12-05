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
import 'live_schedule_screen.dart' show pickLiveDateTime;

/// Website "Programs": titled date/time entries, optionally for a course and batch.
class ProgramsScreen extends ConsumerStatefulWidget {
  const ProgramsScreen({super.key});
  @override
  ConsumerState<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends ConsumerState<ProgramsScreen> {
  List<ClassProgram>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final p = await ref.read(teacherRepositoryProvider).programs();
      if (mounted) setState(() => _items = p);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _edit([ClassProgram? p]) async {
    final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => _ProgramSheet(item: p));
    if (saved == true) _load();
  }

  Future<void> _delete(ClassProgram p) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.tDeleteAsk),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.tDelete)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(teacherRepositoryProvider).deleteProgram(p.id);
      _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.tPrograms)),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add_rounded), label: Text(l.tAddProgram)),
      body: items == null
          ? (_error != null ? EmptyState(title: _error!, actionLabel: l.tryAgain, onAction: _load) : const ListSkeleton())
          : RefreshIndicator(
              onRefresh: _load,
              child: items.isEmpty
                  ? ListView(children: [EmptyState(title: l.tNoPrograms)])
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, AppTokens.spaceS3, AppTokens.spaceS3, 88),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppTokens.spaceS2),
                      itemBuilder: (_, i) {
                        final p = items[i];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            title: Text(p.title, style: text.titleMedium),
                            subtitle: Text('${DateFormat.yMMMd(loc).add_jm().format(p.startsAt.toLocal())}\n${p.courseTitle ?? '—'} · ${p.batchName ?? l.tAllBatches}'),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) => v == 'edit' ? _edit(p) : _delete(p),
                              itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text(l.tEdit)), PopupMenuItem(value: 'delete', child: Text(l.tDelete))],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class _ProgramSheet extends ConsumerStatefulWidget {
  const _ProgramSheet({this.item});
  final ClassProgram? item;
  @override
  ConsumerState<_ProgramSheet> createState() => _ProgramSheetState();
}

class _ProgramSheetState extends ConsumerState<_ProgramSheet> {
  late final _title = TextEditingController(text: widget.item?.title ?? '');
  late DateTime? _when = widget.item?.startsAt.toLocal();
  late int? _courseId = widget.item?.courseId;
  late int? _batchId = widget.item?.batchId;
  List<TeacherCourseRef> _courses = const [];
  List<Batch> _batches = const [];
  bool _submitted = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final repo = ref.read(teacherRepositoryProvider);
      try {
        final c = await repo.courses();
        final b = _courseId == null ? <Batch>[] : await repo.batches(_courseId!);
        if (mounted) setState(() { _courses = c; _batches = b; });
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e.message);
      }
    });
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() { _submitted = true; _error = null; });
    if (_title.text.trim().isEmpty || _when == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(teacherRepositoryProvider).saveProgram(id: widget.item?.id, title: _title.text, startsAt: _when!, courseId: _courseId, batchId: _batchId);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() { _busy = false; _error = e.message; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toString();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, MediaQuery.of(context).viewInsets.bottom + AppTokens.spaceS4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.item == null ? l.tAddProgram : l.tEditProgram, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: _title, maxLength: 200, decoration: InputDecoration(labelText: l.tProgramTitle, errorText: _submitted && _title.text.trim().isEmpty ? l.requiredField : null)),
          OutlinedButton.icon(
            icon: const Icon(Icons.event_rounded),
            label: Text(_when == null ? l.tWhen : DateFormat.yMMMd(loc).add_jm().format(_when!)),
            onPressed: () async { final d = await pickLiveDateTime(context); if (d != null) setState(() => _when = d); },
          ),
          if (_submitted && _when == null) Text(l.needWhen, style: const TextStyle(color: AppTokens.errorText)),
          const SizedBox(height: AppTokens.spaceS3),
          DropdownButtonFormField<int?>(
            initialValue: _courseId,
            decoration: InputDecoration(labelText: '${l.tCourse} (${l.tOptional})'),
            items: [const DropdownMenuItem<int?>(value: null, child: Text('—')), for (final c in _courses) DropdownMenuItem<int?>(value: c.id, child: Text(c.title, overflow: TextOverflow.ellipsis))],
            onChanged: (v) async {
              setState(() { _courseId = v; _batchId = null; _batches = const []; });
              if (v != null) {
                final b = await ref.read(teacherRepositoryProvider).batches(v);
                if (mounted && _courseId == v) setState(() => _batches = b);
              }
            },
          ),
          const SizedBox(height: AppTokens.spaceS3),
          DropdownButtonFormField<int?>(
            key: ValueKey('b$_courseId${_batches.length}'),
            initialValue: _batches.any((b) => b.id == _batchId) ? _batchId : null,
            decoration: InputDecoration(labelText: l.batch),
            items: [DropdownMenuItem<int?>(value: null, child: Text(l.tAllBatches)), for (final b in _batches) DropdownMenuItem<int?>(value: b.id, child: Text(b.name))],
            onChanged: _courseId == null ? null : (v) => setState(() => _batchId = v),
          ),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.spaceS2), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
          const SizedBox(height: AppTokens.spaceS3),
          AppButton(label: l.tSave, loading: _busy, expand: true, onPressed: _save),
        ],
      ),
    );
  }
}
