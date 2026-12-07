import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../data/models/student_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/core_providers.dart';
import '../../presentation/providers/student_providers.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/logout_dialog.dart';
import '../../widgets/skeleton.dart';
import '../../core/push/push_registrar.dart';
import 'widgets/common.dart';

class StudentLiveClassesScreen extends ConsumerStatefulWidget {
  const StudentLiveClassesScreen({super.key});

  @override
  ConsumerState<StudentLiveClassesScreen> createState() => _StudentLiveClassesScreenState();
}

class _StudentLiveClassesScreenState extends ConsumerState<StudentLiveClassesScreen> {
  bool? _past; // null until the student picks; then it follows what is available

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final upcoming = ref.watch(studentLiveClassesProvider);
    // Nothing upcoming (e.g. opened from yesterday's notification): show Past instead of an empty page.
    final past = _past ?? (upcoming.valueOrNull?.isEmpty ?? false);
    final provider = past ? studentPastClassesProvider : studentLiveClassesProvider;
    return Scaffold(
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS3, AppTokens.spaceS4, 0),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(999)),
            child: Row(children: [
              for (final (value, icon, label) in [(false, Icons.event_outlined, l.sTabUpcoming), (true, Icons.history_rounded, l.sTabPast)])
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: past == value,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _past = value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: past == value ? AppTokens.actionPrimary : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(icon, size: 18, color: past == value ? AppTokens.actionPrimaryText : AppTokens.textSecondary),
                          const SizedBox(width: 6),
                          Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: past == value ? AppTokens.actionPrimaryText : AppTokens.textSecondary)),
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(provider.future),
            child: AsyncView<List<LiveClassItem>>(
              value: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              builder: (list) => list.isEmpty
                  ? ListView(children: [EmptyState(title: past ? l.sNoPast : l.sNoUpcoming, icon: Icons.videocam_off_outlined)])
                  : ListView(
                      padding: const EdgeInsets.all(AppTokens.spaceS4),
                      children: [for (final c in list) _tile(context, l, c, past)],
                    ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _tile(BuildContext context, AppLocalizations l, LiveClassItem c, bool past) {
    final watch = past && c.stage == 'recorded' && c.courseId != null && c.contentId != null;
    return LiveClassTile(
      liveClassId: c.id,
      topic: c.topic,
      subtitle: [c.course, ?c.batch].join(' · '),
      when: formatDateTime(context, c.startsAt),
      attended: past ? c.attended : null,
      meetLink: c.canJoin ? c.meetLink : null,
      waitingForLink: c.waitingForLink,
      ended: past,
      onWatch: watch ? () => context.push('/student/courses/${c.courseId}?lesson=${c.contentId}') : null,
    );
  }
}

/// Doubts opened from More: the same screen with its own app bar and back button.
class StudentDoubtsPage extends StatelessWidget {
  const StudentDoubtsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context).sDoubts)),
        body: const StudentDoubtsScreen(),
      );
}

/// Doubts: my questions and the teacher's answers first, and "Ask a doubt" as one clear button that opens a sheet.
class StudentDoubtsScreen extends ConsumerWidget {
  const StudentDoubtsScreen({super.key});

  Future<void> _ask(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const _AskDoubtSheet(),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ask(context),
        backgroundColor: AppTokens.actionPrimary,
        foregroundColor: AppTokens.actionPrimaryText,
        elevation: 2,
        icon: const Icon(Icons.edit_outlined),
        label: Text(l.sAskDoubt, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTokens.textBase)),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(studentDoubtsProvider.future),
        child: AsyncView<List<StudentDoubt>>(
          value: ref.watch(studentDoubtsProvider),
          onRetry: () => ref.invalidate(studentDoubtsProvider),
          builder: (list) => list.isEmpty
              ? ListView(children: [EmptyState(title: l.sNoDoubts, icon: Icons.help_outline_rounded, actionLabel: l.sAskDoubt, onAction: () => _ask(context))])
              : ListView(
                  padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS4, AppTokens.spaceS4, 96),
                  children: [for (final d in list) _DoubtCard(doubt: d)],
                ),
        ),
      ),
    );
  }
}

/// One question and its answer: the question on top, the teacher's reply in a soft box under it.
class _DoubtCard extends StatelessWidget {
  const _DoubtCard({required this.doubt});

  final StudentDoubt doubt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = doubt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text('${d.courseTitle} · ${formatDate(context, d.createdAt)}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs)),
                ),
                const SizedBox(width: AppTokens.spaceS2),
                StatusBadge(status: d.status, label: d.status),
              ],
            ),
            const SizedBox(height: AppTokens.spaceS2),
            Text(d.question, style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textBase, fontWeight: FontWeight.w700, height: 1.4)),
            const SizedBox(height: AppTokens.spaceS3),
            Container(
              padding: const EdgeInsets.all(AppTokens.spaceS3),
              decoration: BoxDecoration(color: d.reply == null ? AppTokens.hoverBg : AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(d.reply == null ? Icons.schedule_rounded : Icons.school_rounded, size: 18, color: AppTokens.textSecondary),
                  const SizedBox(width: AppTokens.spaceS2),
                  Expanded(
                    child: Text(
                      d.reply ?? l.sWaitingReply,
                      style: TextStyle(color: d.reply == null ? AppTokens.textSecondary : AppTokens.text, fontSize: AppTokens.textSm + 1, fontWeight: d.reply == null ? FontWeight.w500 : FontWeight.w600, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ask-a-doubt form, in a bottom sheet. With one course it is chosen already.
class _AskDoubtSheet extends ConsumerStatefulWidget {
  const _AskDoubtSheet();

  @override
  ConsumerState<_AskDoubtSheet> createState() => _AskDoubtSheetState();
}

class _AskDoubtSheetState extends ConsumerState<_AskDoubtSheet> {
  final _q = TextEditingController();
  int? _courseId;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _send(AppLocalizations l, int? courseId) async {
    if (courseId == null) return setState(() => _error = l.sNeedCourse);
    if (_q.text.trim().isEmpty) return setState(() => _error = l.requiredField);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(studentRepositoryProvider).askDoubt(courseId, _q.text);
      ref.invalidate(studentDoubtsProvider);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l.sDoubtSent)));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final courses = (ref.watch(studentDashboardProvider).valueOrNull?.myCourses ?? const <MyCourse>[]).where((c) => !c.readOnly).toList();
    final courseId = _courseId ?? (courses.length == 1 ? courses.first.courseId : null);
    return Padding(
      // Lifts the sheet above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, AppTokens.spaceS4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(l.sAskDoubt, style: Theme.of(context).textTheme.titleMedium)),
            const SizedBox(height: AppTokens.spaceS3),
            DropdownButtonFormField<int>(
              initialValue: courseId,
              // Fills the width, so a long course name is cut with "…" instead of overflowing.
              isExpanded: true,
              decoration: InputDecoration(labelText: l.sChooseCourse),
              items: [for (final c in courses) DropdownMenuItem(value: c.courseId, child: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => setState(() => _courseId = v),
            ),
            const SizedBox(height: AppTokens.spaceS3),
            AppTextField(label: l.sQuestion, controller: _q, maxLines: 4, requiredField: true, autofocus: false),
            if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS3), child: AppBanner(kind: 'error', message: _error!)),
            AppButton(label: l.sSendToTeacher, loading: _busy, expand: true, onPressed: () => _send(l, courseId)),
          ],
        ),
      ),
    );
  }
}

class StudentProgressScreen extends ConsumerWidget {
  const StudentProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.sProgress)),
      body: AsyncView<List<CourseProgress>>(
        value: ref.watch(studentProgressProvider),
        onRetry: () => ref.invalidate(studentProgressProvider),
        builder: (list) => list.isEmpty
            ? EmptyState(title: l.sNoCourses)
            : ListView(
                padding: const EdgeInsets.all(AppTokens.spaceS4),
                children: [
                  for (final c in list)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.spaceS4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(c.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: AppTokens.spaceS2),
                            LabeledProgress(value: c.progressPct / 100, semanticLabel: c.title),
                            Text(l.sLessonsDone('${c.completedLessons}', c.totalLessons)),
                            Text(l.sAttendance('${c.attendancePct.round()}', '${c.classesAttended}', '${c.classesHeld}')),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class StudentProfileScreen extends ConsumerStatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  ConsumerState<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  final _c = <String, TextEditingController>{for (final k in ['name', 'education', 'classStandard', 'city', 'email']) k: TextEditingController()};
  StudentProfile? _loaded;
  String _lang = 'en';
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(StudentProfile p) {
    _loaded = p;
    _c['name']!.text = p.name;
    _c['education']!.text = p.education ?? '';
    _c['classStandard']!.text = p.classStandard ?? '';
    _c['city']!.text = p.city ?? '';
    _c['email']!.text = p.email ?? '';
    _lang = p.preferredLang;
  }

  Future<void> _save(AppLocalizations l) async {
    String? v(String k) => _c[k]!.text.trim().isEmpty ? null : _c[k]!.text.trim();
    setState(() => _busy = true);
    try {
      await ref.read(studentRepositoryProvider).saveProfile(StudentProfile(
            name: _c['name']!.text.trim(),
            mobile: _loaded!.mobile,
            education: v('education'),
            classStandard: v('classStandard'),
            city: v('city'),
            email: v('email'),
            preferredLang: _lang,
          ));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.saved)));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // A labelled field with a leading icon; the theme gives it the rounded outline.
  Widget _field(String label, String key, IconData icon, {TextInputType? type, bool required = false}) => Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.spaceS3),
        child: TextField(
          controller: _c[key],
          keyboardType: type,
          onChanged: key == 'name' ? (_) => setState(() {}) : null, // the avatar follows the name
          decoration: InputDecoration(labelText: required ? '$label *' : label, prefixIcon: Icon(icon, color: AppTokens.textSecondary)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = _c['name']!.text.trim();
    return Scaffold(
      appBar: AppBar(title: Text(l.sProfile)),
      body: AsyncView<StudentProfile>(
        value: ref.watch(studentProfileProvider),
        onRetry: () => ref.invalidate(studentProfileProvider),
        builder: (p) {
          if (_loaded == null) _fill(p);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS2, AppTokens.spaceS4, AppTokens.spaceS4),
                  children: [
                    // Avatar with the first letter, and the mobile number (it cannot be edited here).
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: AppTokens.selectedBg, shape: BoxShape.circle),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: AppTokens.actionPrimary,
                          child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(), style: const TextStyle(color: AppTokens.actionPrimaryText, fontSize: AppTokens.textXl, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.spaceS3),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS3, vertical: 6),
                        decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.lock_outline_rounded, size: 16, color: AppTokens.text),
                          const SizedBox(width: 6),
                          Text(p.mobile, style: const TextStyle(color: AppTokens.text, fontSize: AppTokens.textSm, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                    ),
                    Center(child: Padding(padding: const EdgeInsets.only(top: 6, bottom: AppTokens.spaceS5), child: Text(l.changeMobile, textAlign: TextAlign.center, style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs)))),
                    _field(l.sName, 'name', Icons.person_outline_rounded, required: true),
                    // Education and class sit side by side, as they are short.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _field(l.sEducation, 'education', Icons.school_outlined)),
                        const SizedBox(width: AppTokens.spaceS3),
                        Expanded(child: _field(l.sClass, 'classStandard', Icons.class_outlined)),
                      ],
                    ),
                    _field(l.sCity, 'city', Icons.location_city_outlined),
                    _field(l.sEmail, 'email', Icons.mail_outline_rounded, type: TextInputType.emailAddress),
                    DropdownButtonFormField<String>(
                      initialValue: _lang,
                      decoration: InputDecoration(labelText: l.sLanguage, prefixIcon: const Icon(Icons.translate_rounded, color: AppTokens.textSecondary)),
                      items: const [DropdownMenuItem(value: 'en', child: Text('English')), DropdownMenuItem(value: 'mr', child: Text('मराठी')), DropdownMenuItem(value: 'hi', child: Text('हिन्दी'))],
                      onChanged: (v) => setState(() => _lang = v ?? 'en'),
                    ),
                  ],
                ),
              ),
              // Save stays at the bottom, so it is always in reach without scrolling.
              Container(
                padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS3, AppTokens.spaceS4, AppTokens.spaceS3),
                decoration: const BoxDecoration(color: AppTokens.surface, border: Border(top: BorderSide(color: AppTokens.divider))),
                child: SafeArea(top: false, child: AppButton(label: l.sSave, loading: _busy, expand: true, onPressed: () => _save(l))),
              ),
            ],
          );
        },
      ),
    );
  }
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

// Loads 20 at a time and fetches the next page as the list nears the bottom (infinite scroll).
class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _scroll = ScrollController();
  final _items = <AppNotification>[];
  final _read = <int>{}; // ids marked read on this screen, so the card updates without a reload
  int _page = 0;
  int _total = 0;
  bool _loading = false;
  Object? _error;

  bool get _hasMore => _items.length < _total;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _load();
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading || (!reset && _page > 0 && !_hasMore)) return;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _items.clear();
        _read.clear();
        _page = 0;
        _total = 0;
      }
    });
    try {
      final r = await ref.read(studentRepositoryProvider).notificationsPage(_page + 1);
      if (!mounted) return;
      setState(() {
        _page++;
        _total = r.total;
        _items.addAll(r.items);
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Swiped away: gone from the list at once; if the server refuses, reload so the list matches it again.
  Future<void> _delete(AppNotification n) async {
    setState(() {
      _items.removeWhere((x) => x.id == n.id);
      _total--;
    });
    try {
      await ref.read(studentRepositoryProvider).deleteNotification(n.id);
      ref.invalidate(unreadCountProvider);
    } catch (_) {
      if (mounted) await _load(reset: true);
    }
  }

  Future<void> _open(AppNotification n) async {
    final go = appRouteFor(n.link);
    if (!n.isRead && !_read.contains(n.id)) {
      await ref.read(studentRepositoryProvider).markRead(n.id);
      if (!mounted) return;
      setState(() => _read.add(n.id));
      ref.invalidate(unreadCountProvider);
    }
    if (go != null && mounted) go.startsWith('/student/') ? context.push(go) : context.go(go);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTokens.statusNeutralBg,
      appBar: AppBar(title: Text(l.sNotifications), actions: [
        TextButton(
          onPressed: () async {
            await ref.read(studentRepositoryProvider).markAllRead();
            ref.invalidate(unreadCountProvider);
            await _load(reset: true);
          },
          child: Text(l.sMarkAllRead),
        ),
      ]),
      body: _body(l),
    );
  }

  Widget _body(AppLocalizations l) {
    if (_items.isEmpty) {
      if (_error != null) return EmptyState(title: _error.toString(), actionLabel: l.tryAgain, onAction: () => _load(reset: true));
      if (_loading || _page == 0) return const ListSkeleton();
      return EmptyState(title: l.sNoNotifications);
    }
    // Grouped under a localised date heading; the list arrives newest first.
    final heading = DateFormat.yMMMMEEEEd(Localizations.localeOf(context).languageCode);
    final children = <Widget>[];
    String? last;
    for (final n in _items) {
      final h = heading.format(n.createdAt.toLocal());
      if (h != last) {
        last = h;
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.spaceS1, AppTokens.spaceS3, 0, AppTokens.spaceS2),
          child: Text(h, style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs, fontWeight: FontWeight.w700)),
        ));
      }
      // Opening a notification marks it read (the bell count follows) and goes to its screen.
      children.add(Dismissible(
        key: ValueKey(n.id),
        direction: DismissDirection.endToStart,
        background: Container(
          margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppTokens.spaceS5),
          decoration: BoxDecoration(color: AppTokens.errorText, borderRadius: BorderRadius.circular(AppTokens.radiusLg)),
          child: const Icon(Icons.delete_outline_rounded, color: AppTokens.surface),
        ),
        onDismissed: (_) => _delete(n),
        child: _NotificationCard(n: n, unread: !n.isRead && !_read.contains(n.id), onTap: () => _open(n)),
      ));
    }
    if (_loading) children.add(const Padding(padding: EdgeInsets.all(AppTokens.spaceS4), child: Center(child: CircularProgressIndicator())));
    if (_error != null) {
      children.add(TextButton(onPressed: _load, child: Text(l.tryAgain)));
    }
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(unreadCountProvider);
        await _load(reset: true);
      },
      child: ListView(controller: _scroll, physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(AppTokens.spaceS4), children: children),
    );
  }
}

/// "Just now", "5m ago", "3h ago", "2d ago"; older than a week shows the date.
String notificationAgo(BuildContext context, DateTime t, {DateTime? now}) {
  final l = AppLocalizations.of(context);
  final d = (now ?? DateTime.now()).difference(t);
  if (d.inMinutes < 1) return l.sAgoNow;
  if (d.inHours < 1) return l.sAgoMin(d.inMinutes);
  if (d.inDays < 1) return l.sAgoHour(d.inHours);
  if (d.inDays < 7) return l.sAgoDay(d.inDays);
  return formatDateTime(context, t);
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.n, required this.unread, this.onTap});
  final AppNotification n;
  final bool unread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        border: Border.all(color: unread ? AppTokens.actionPrimary : AppTokens.divider, width: unread ? 1.2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: onTap,
        child: Padding(
      padding: const EdgeInsets.all(AppTokens.spaceS3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: unread ? AppTokens.accentSoft : AppTokens.statusNeutralBg, borderRadius: BorderRadius.circular(AppTokens.radiusMd + 2)),
          child: Icon(unread ? Icons.notifications_active_rounded : Icons.notifications_none_rounded, size: 22, color: unread ? AppTokens.actionPrimary : AppTokens.textSecondary),
        ),
        const SizedBox(width: AppTokens.spaceS3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(n.title, style: TextStyle(color: AppTokens.heading, fontSize: AppTokens.textBase, fontWeight: unread ? FontWeight.w800 : FontWeight.w600))),
              if (unread) Container(width: 9, height: 9, margin: const EdgeInsets.only(left: AppTokens.spaceS2), decoration: const BoxDecoration(color: AppTokens.actionPrimary, shape: BoxShape.circle)),
            ]),
            if (n.message.isNotEmpty) Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(n.message, style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textSm, height: 1.35)),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.spaceS2),
              child: Row(children: [
                const Icon(Icons.schedule_rounded, size: 14, color: AppTokens.textSecondary),
                const SizedBox(width: 4),
                Text(notificationAgo(context, n.createdAt), style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs)),
              ]),
            ),
          ]),
        ),
      ]),
    )));
  }
}

class StudentMoreScreen extends ConsumerWidget {
  const StudentMoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(sessionProvider).user;
    final name = user?.name ?? '';
    final unread = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    // A flat row: a coloured icon tile, the name, an optional count and a chevron. Each row gets its own tint, so the list is not all one colour.
    Widget item(IconData icon, Color tint, String label, VoidCallback onTap, {bool danger = false, int badge = 0}) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: tint.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(AppTokens.radiusMd + 2)),
                child: Icon(icon, size: 22, color: danger ? AppTokens.errorText : AppTokens.brandNavy),
              ),
              const SizedBox(width: AppTokens.spaceS3),
              Expanded(child: Text(label, style: TextStyle(color: danger ? AppTokens.errorText : AppTokens.heading, fontSize: AppTokens.textBase, fontWeight: FontWeight.w700))),
              if (badge > 0)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppTokens.actionPrimary, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
                  child: Text(badge > 9 ? '9+' : '$badge', style: const TextStyle(color: AppTokens.actionPrimaryText, fontSize: AppTokens.textXs, fontWeight: FontWeight.w800)),
                ),
              if (!danger) const Icon(Icons.chevron_right_rounded, color: AppTokens.textSecondary),
            ]),
          ),
        );
    Widget section(String title, List<Widget> items) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppTokens.spaceS4, bottom: AppTokens.spaceS1),
              child: Text(title.toUpperCase(), style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
            ),
            // The rows sit together in one white card instead of floating on the page.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS3, vertical: 2),
              decoration: BoxDecoration(
                color: AppTokens.surface,
                borderRadius: BorderRadius.circular(AppTokens.radiusLg + 4),
                border: Border.all(color: AppTokens.divider),
                boxShadow: const [BoxShadow(color: AppTokens.shadow, blurRadius: 12, offset: Offset(0, 4))],
              ),
              child: Column(children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 54),
                  items[i],
                ],
              ]),
            ),
          ],
        );
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS3, AppTokens.spaceS4, AppTokens.spaceS5),
        children: [
          // Profile header: navy card with the brand's orange ring, the avatar, and a "View profile" pill.
          Material(
            color: AppTokens.brandNavy,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg + 4),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/student/profile'),
              child: Stack(
                children: [
                  Positioned(
                    top: -34,
                    right: -34,
                    child: Container(width: 110, height: 110, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppTokens.brandOrange, width: 16))),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceS4 + 2),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color: AppTokens.navActiveBg, shape: BoxShape.circle),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: AppTokens.actionPrimary,
                            child: Text(name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase(), style: const TextStyle(color: AppTokens.actionPrimaryText, fontSize: AppTokens.textLg, fontWeight: FontWeight.w800)),
                          ),
                        ),
                        const SizedBox(width: AppTokens.spaceS3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.navText, fontSize: AppTokens.textMd, fontWeight: FontWeight.w800)),
                              if (user != null && user.mobile.isNotEmpty) Text(user.mobile, style: const TextStyle(color: AppTokens.navTextMuted, fontSize: AppTokens.textSm)),
                              const SizedBox(height: AppTokens.spaceS2),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: AppTokens.navActiveBg, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text(l.mViewProfile, style: const TextStyle(color: AppTokens.navText, fontSize: AppTokens.textXs, fontWeight: FontWeight.w700)),
                                  const SizedBox(width: 2),
                                  const Icon(Icons.chevron_right_rounded, size: 16, color: AppTokens.navText),
                                ]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          section(l.mSecLearning, [
            item(Icons.insights_rounded, AppTokens.brandLime, l.sProgress, () => context.push('/student/progress')),
            item(Icons.download_for_offline_rounded, AppTokens.brandBlue, l.sDownloads, () => context.push('/student/downloads')),
            item(Icons.notifications_rounded, AppTokens.brandOrange, l.sNotifications, () => context.push('/student/notifications'), badge: unread),
          ]),
          section(l.mSecSettings, [
            item(Icons.person_rounded, AppTokens.brandBlue, l.sProfile, () => context.push('/student/profile')),
            item(Icons.manage_accounts_rounded, AppTokens.brandNavy, l.account, () => context.push('/account')),
            item(Icons.help_rounded, AppTokens.brandOrange, l.sDoubts, () => context.push('/student/doubts')),
          ]),
          const SizedBox(height: AppTokens.spaceS3),
          const Divider(height: 1),
          item(Icons.logout_rounded, AppTokens.errorText, l.logout, () => confirmLogout(context, ref), danger: true),
        ],
      ),
    );
  }
}
