import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/env.dart';
import '../../core/network/api_client.dart';
import '../../core/network/file_url.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../data/course_input.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/teacher_providers.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/skeleton.dart';

const _social = ['website', 'youtube', 'facebook', 'instagram', 'linkedin'];

/// Website "Public profile": about you, photo, public page (address, intro video, social links) and per-course fees.
class TeacherProfileScreen extends ConsumerStatefulWidget {
  const TeacherProfileScreen({super.key});
  @override
  ConsumerState<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends ConsumerState<TeacherProfileScreen> {
  final _c = <String, TextEditingController>{};
  Map<String, dynamic>? _p;
  List<Map<String, dynamic>> _courses = const [];
  final _fees = <int, TextEditingController>{};
  String? _photoKey;
  String? _photoUrl;
  String? _error;
  bool _saving = false;
  bool _savingFees = false;
  bool _uploading = false;

  TextEditingController _t(String k) => _c.putIfAbsent(k, () => TextEditingController());

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    for (final c in [..._c.values, ..._fees.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final repo = ref.read(teacherRepositoryProvider);
      final p = await repo.profile();
      final courses = await repo.rawCourses();
      if (!mounted) return;
      final links = (p['socialLinks'] as Map?)?.cast<String, dynamic>() ?? const {};
      for (final k in ['name', 'email', 'subjects', 'experienceYears', 'qualification', 'languages', 'bio', 'publicSlug', 'introVideoUrl']) {
        _t(k).text = '${p[k] ?? ''}';
      }
      for (final k in _social) {
        _t('social_$k').text = '${links[k] ?? ''}';
      }
      for (final c in courses) {
        _fees.putIfAbsent(c['id'] as int, () => TextEditingController()).text = '${c['feeDisplay'] ?? ''}';
      }
      setState(() {
        _p = p;
        _courses = courses;
        _photoKey = p['photoKey'] as String?;
        _photoUrl = p['photoUrl'] as String?;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _pickPhoto() async {
    final l = AppLocalizations.of(context);
    final path = (await FilePicker.pickFile(type: FileType.image))?.path;
    if (path == null) return;
    setState(() => _uploading = true);
    try {
      final up = await ref.read(teacherRepositoryProvider).uploadSmall('photo', path);
      if (mounted) setState(() { _photoKey = up.key; _photoUrl = up.url; });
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
    if (_t('name').text.trim().isEmpty) return _snack(l.requiredField);
    setState(() => _saving = true);
    try {
      await ref.read(teacherRepositoryProvider).saveProfile({
        'name': _t('name').text.trim(),
        'email': _t('email').text.trim(),
        'subjects': _t('subjects').text.trim(),
        'experienceYears': _t('experienceYears').text.trim().isEmpty ? null : int.tryParse(_t('experienceYears').text.trim()),
        'qualification': _t('qualification').text.trim(),
        'languages': _t('languages').text.trim(),
        'bio': _t('bio').text.trim(),
        'publicSlug': _t('publicSlug').text.trim(),
        'introVideoUrl': _t('introVideoUrl').text.trim(),
        'socialLinks': {for (final k in _social) k: _t('social_$k').text.trim()},
        'photoKey': _photoKey,
        'preferredLang': _p?['preferredLang'],
      });
      if (mounted) _snack(l.saved);
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveFees() async {
    final l = AppLocalizations.of(context);
    setState(() => _savingFees = true);
    try {
      final repo = ref.read(teacherRepositoryProvider);
      for (final c in _courses) {
        final fee = _fees[c['id'] as int]!.text.trim();
        if (fee != '${c['feeDisplay'] ?? ''}') await repo.updateCourse(c['id'] as int, courseInput(c, feeDisplay: fee, keepFee: false));
      }
      await _load();
      if (mounted) _snack(l.saved);
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    } finally {
      if (mounted) setState(() => _savingFees = false);
    }
  }

  Widget _field(String k, String label, {String? hint, int maxLines = 1, TextInputType? type, int? maxLength}) => Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.spaceS3),
        child: TextField(controller: _t(k), maxLines: maxLines, keyboardType: type, maxLength: maxLength, decoration: InputDecoration(labelText: label, helperText: hint, helperMaxLines: 2)),
      );

  Widget _section(String title, List<Widget> children) => Card(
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final slug = '${_p?['publicSlug'] ?? ''}';
    final photo = absoluteFileUrl(_photoUrl);
    final labels = {'website': l.tWebsite, 'youtube': l.tYoutube, 'facebook': l.tFacebook, 'instagram': l.tInstagram, 'linkedin': l.tLinkedin};
    return Scaffold(
      appBar: AppBar(title: Text(l.tProfile)),
      body: _p == null
          ? (_error != null ? EmptyState(title: _error!, actionLabel: l.tryAgain, onAction: _load) : const ListSkeleton())
          : ListView(
              padding: const EdgeInsets.all(AppTokens.spaceS3),
              children: [
                Text(l.tProfileSub, style: Theme.of(context).textTheme.bodySmall),
                if (slug.isNotEmpty) Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => launchUrl(Uri.parse('${Env.webOrigin}/teachers/$slug'), mode: LaunchMode.externalApplication), child: Text(l.tViewPublic))),
                const SizedBox(height: AppTokens.spaceS2),
                _section(l.tAboutYou, [
                  Row(children: [
                    CircleAvatar(radius: 36, backgroundColor: AppTokens.brandIce, backgroundImage: photo == null ? null : NetworkImage(photo), child: photo == null ? const Icon(Icons.person_rounded, size: 36, color: AppTokens.textSecondary) : null),
                    const SizedBox(width: AppTokens.spaceS3),
                    Expanded(child: AppButton(label: l.tChoosePhoto, variant: AppButtonVariant.secondary, loading: _uploading, icon: Icons.photo_camera_outlined, onPressed: _pickPhoto)),
                  ]),
                  const SizedBox(height: AppTokens.spaceS3),
                  _field('name', l.tName, maxLength: 120),
                  _field('email', l.tEmail, type: TextInputType.emailAddress),
                  _field('subjects', l.tSubjects, hint: l.tSubjectsHint, maxLength: 120),
                  _field('experienceYears', l.tExperience, type: TextInputType.number),
                  _field('qualification', l.tQualification, maxLength: 160),
                  _field('languages', l.tTeachLangs, hint: l.tTeachLangsHint, maxLength: 200),
                  _field('bio', l.tBio, maxLines: 5, maxLength: 2000),
                ]),
                _section(l.tPublicPage, [
                  _field('publicSlug', l.tSlug, hint: l.tSlugHint),
                  _field('introVideoUrl', l.tIntroVideo, type: TextInputType.url),
                  for (final k in _social) _field('social_$k', labels[k]!, type: TextInputType.url),
                ]),
                AppButton(label: l.tSaveChanges, loading: _saving, expand: true, onPressed: _save),
                const SizedBox(height: AppTokens.spaceS4),
                _section(l.tCourseFees, [
                  Text(l.tFeeHint, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: AppTokens.spaceS3),
                  if (_courses.isEmpty) Text(l.tNoCoursesFee),
                  for (final c in _courses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppTokens.spaceS3),
                      child: TextField(controller: _fees[c['id'] as int], maxLength: 60, decoration: InputDecoration(labelText: '${c['title']}', hintText: l.tFeePlaceholder)),
                    ),
                  if (_courses.isNotEmpty) AppButton(label: l.tSaveFees, loading: _savingFees, expand: true, onPressed: _saveFees),
                ]),
              ],
            ),
    );
  }
}
