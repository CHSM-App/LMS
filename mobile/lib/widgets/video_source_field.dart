import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.g.dart';
import '../data/repositories/teacher_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../presentation/providers/teacher_providers.dart';

final _patterns = <String, RegExp>{
  'youtube': RegExp(r'^https://(www\.|m\.)?(youtube\.com/(watch\?v=|embed/|shorts/|live/)|youtu\.be/)[\w-]{6,}'),
  'vimeo': RegExp(r'^https://(www\.|player\.)?vimeo\.com/(video/)?\d+'),
  'bunny': RegExp(r'^https://(iframe|video|player)\.mediadelivery\.net/(embed|play)/\d+/[\w-]+'),
};
const _names = {'youtube': 'YouTube', 'vimeo': 'Vimeo', 'bunny': 'Bunny Stream'};

bool isValidVideoLink(String source, String url) => _patterns[source]?.hasMatch(url.trim()) ?? false;

/// A video is a link (YouTube, Vimeo, Bunny) or an uploaded MP4 (up to 500 MB, resumable). Same rules as the website.
/// [value]: {source, url} | {source: 'upload', fileKey, url?} | null.
class VideoSourceField extends ConsumerStatefulWidget {
  const VideoSourceField({super.key, required this.label, required this.value, required this.onChanged, this.kind = 'video', this.required = false});
  final String label;
  final Map<String, dynamic>? value;
  final ValueChanged<Map<String, dynamic>?> onChanged;
  final String kind;
  final bool required;

  @override
  ConsumerState<VideoSourceField> createState() => _VideoSourceFieldState();
}

class _VideoSourceFieldState extends ConsumerState<VideoSourceField> {
  late String? _source = widget.value?['source'] as String?;
  late final _link = TextEditingController(text: widget.value != null && widget.value!['source'] != 'upload' ? '${widget.value!['url'] ?? ''}' : '');
  String? _error;
  String? _fileName;
  String? _path;
  double? _percent; // null = not uploading
  bool _failed = false;
  String? _uploadId;
  bool _cancel = false;

  @override
  void dispose() {
    _cancel = true;
    _link.dispose();
    super.dispose();
  }

  void _commitLink() {
    final l = AppLocalizations.of(context);
    final text = _link.text.trim();
    if (text.isEmpty) return;
    if (!isValidVideoLink(_source!, text)) return setState(() => _error = l.tVInvalid(_names[_source]!));
    setState(() => _error = null);
    widget.onChanged({'source': _source, 'url': text});
  }

  Future<void> _pick() async {
    final l = AppLocalizations.of(context);
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['mp4']);
    if (f == null || f.path == null) return;
    if (!f.name.toLowerCase().endsWith('.mp4')) return setState(() => _error = l.tVOnlyMp4);
    if (await File(f.path!).length() > 500 * 1024 * 1024) return setState(() => _error = l.tVTooBig);
    _fileName = f.name;
    _path = f.path;
    _uploadId = null;
    await _upload();
  }

  Future<void> _upload() async {
    setState(() { _error = null; _failed = false; _percent = 0; _cancel = false; });
    try {
      final key = await ref.read(teacherRepositoryProvider).uploadResumable(widget.kind, _path!, uploadId: _uploadId, cancelled: () => _cancel, onProgress: (p) {
        if (mounted) setState(() => _percent = p);
      });
      if (!mounted) return;
      setState(() => _percent = null);
      widget.onChanged({'source': 'upload', 'fileKey': key});
    } on UploadCancelled {
      if (mounted) setState(() => _percent = null);
    } on UploadFailed catch (e) {
      if (mounted) setState(() { _failed = true; _uploadId = e.uploadId; _error = e.message; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final v = widget.value;
    return InputDecorator(
      decoration: InputDecoration(labelText: widget.required ? '${widget.label} *' : widget.label),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _source,
            decoration: InputDecoration(labelText: l.tVSource),
            hint: Text(l.tVChoose),
            items: [
              DropdownMenuItem(value: 'upload', child: Text(l.tVUpload)),
              for (final e in _names.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (s) => setState(() { _source = s; _error = null; }),
          ),
          if (_source != null && _source != 'upload')
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.spaceS2),
              child: TextField(
                controller: _link,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(labelText: l.tVLink, hintText: 'https://', errorText: _error),
                onEditingComplete: _commitLink,
                onTapOutside: (_) => _commitLink(),
              ),
            ),
          if (_source == 'upload' && _percent == null) ...[
            const SizedBox(height: AppTokens.spaceS2),
            OutlinedButton.icon(onPressed: _pick, icon: const Icon(Icons.video_file_outlined), label: Text(l.tVChooseFile)),
            Text(l.tVUploadHint, style: text.bodySmall),
            if (_error != null) Text(_error!, style: const TextStyle(color: AppTokens.errorText)),
            if (_failed) TextButton(onPressed: _upload, child: Text(l.tryAgain)),
          ],
          if (_percent != null) ...[
            const SizedBox(height: AppTokens.spaceS2),
            Text('${_fileName ?? ''}  ${_percent!.round()}%', style: text.bodySmall),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: _percent! / 100, minHeight: 6, color: AppTokens.progressFill, backgroundColor: AppTokens.progressTrack),
            TextButton(onPressed: () => _cancel = true, child: Text(l.cancel)),
          ],
          if (v != null && _percent == null)
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.spaceS2),
              child: Row(children: [
                const Icon(Icons.check_circle_rounded, size: 16, color: AppTokens.brandLime),
                const SizedBox(width: 4),
                Expanded(child: Text(v['source'] == 'upload' ? l.tVUploaded : '${v['url']}', style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
            ),
        ],
      ),
    );
  }
}
