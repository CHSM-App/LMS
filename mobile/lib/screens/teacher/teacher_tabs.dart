import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/api_client.dart';
import '../../core/network/file_url.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../data/models/teacher_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/teacher_providers.dart';
import '../../presentation/viewModels/teacher_viewmodels.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/motion.dart';
import '../../widgets/skeleton.dart';
import '../live/live_room_screen.dart';
import '../student/widgets/common.dart' show externalOpenerProvider;
import 'date_range_dialog.dart';
import 'courses_screen.dart';
import 'exams_screen.dart';
import 'live_class_form_screen.dart';
import 'question_bank_screen.dart';
import 'teacher_profile_screen.dart';
import 'demo_link_dialog.dart';

/// Short date for cards: "Dec 1, 3:52 PM" (the year only when it is not this year).
String _whenShort(BuildContext context, DateTime d) {
  final loc = Localizations.localeOf(context).toString();
  final local = d.toLocal();
  return (local.year == DateTime.now().year ? DateFormat.MMMd(loc) : DateFormat.yMMMd(loc)).add_jm().format(local);
}

String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

void _snack(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

/// A LiveKit class has a "livekit:" link: the teacher starts it (host room in the app). Anything else is a Meet link.
String _joinLabel(AppLocalizations l, String link) => link.startsWith('livekit:') ? l.tStartClass : l.join;

Future<void> _joinClass(BuildContext context, WidgetRef ref, {required int id, required String topic, required String link}) async {
  if (!link.startsWith('livekit:')) return ref.read(externalOpenerProvider)(link);
  final repo = ref.read(teacherRepositoryProvider);
  try {
    final room = await repo.startLiveClass(id);
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => LiveRoomScreen(url: room.url, token: room.token, title: topic, host: true, onEnd: () => repo.endLiveClass(id)),
    ));
  } on ApiException catch (e) {
    if (context.mounted) _snack(context, e.message);
  } catch (e) {
    // Network/plugin errors (e.g. running in Chrome) must not fail silently.
    if (context.mounted) _snack(context, e.toString());
  }
}

/// Asks the teacher for a Google Meet link. Returns the trimmed link, or null when cancelled.
/// Returned by [_askMeetLink] when the teacher chose "Generate link" instead of pasting one.
const _generateMarker = '__generate__';

Future<String?> _askMeetLink(BuildContext context) {
  final l = AppLocalizations.of(context);
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.tAddMeetLink),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.url,
        autofocus: true,
        decoration: InputDecoration(labelText: l.tMeetLinkLabel, hintText: 'https://meet.google.com/abc-defg-hij', helperText: l.tMeetLinkHint, helperMaxLines: 3),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.cancel)),
        TextButton(onPressed: () => Navigator.of(ctx).pop(_generateMarker), child: Text(l.tGenerateLink)),
        FilledButton(onPressed: () => ctrl.text.trim().isEmpty ? null : Navigator.of(ctx).pop(ctrl.text.trim()), child: Text(l.tSaveLink)),
      ],
    ),
  );
}

String _msg(AppLocalizations l, String keyOrMessage) => switch (keyOrMessage) {
      'needBatch' => l.needBatch,
      'needDates' => l.needDates,
      'dateOrder' => l.dateOrder,
      'needWhen' => l.needWhen,
      'minReason' => l.minReason,
      'required' => l.requiredField,
      _ => keyOrMessage,
    };

Widget _states<T>(BuildContext context, LoadState<T> s, Future<void> Function() reload, Widget Function(T data) builder) {
  final l = AppLocalizations.of(context);
  if (s.data == null && s.loading) return const ListSkeleton();
  if (s.data == null && s.error != null) return EmptyState(title: s.error!, actionLabel: l.tryAgain, onAction: reload);
  return RefreshIndicator(onRefresh: reload, child: builder(s.data as T));
}

// ---------------- Dashboard ----------------
class DashboardTab extends ConsumerStatefulWidget {
  const DashboardTab({super.key});
  @override
  ConsumerState<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends ConsumerState<DashboardTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(teacherDashboardProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(teacherDashboardProvider);
    return _states(context, s, () => ref.read(teacherDashboardProvider.notifier).load(), (TeacherDashboardData d) {
      final tiles = [
        (d.pendingDemoRequests, l.tDemoWaiting, Icons.ondemand_video_rounded),
        (d.pendingEnrollments, l.tEnrollWaiting, Icons.how_to_reg_rounded),
        (d.openDoubts, l.tOpenDoubts, Icons.help_rounded),
        (d.activeStudents, l.tActiveStudents, Icons.groups_rounded),
      ];
      return ListView(
        padding: const EdgeInsets.all(AppTokens.spaceS4),
        children: [
          // Hero: today's date and the teacher's main action, on navy like the student home.
          FadeSlideIn(
            child: Container(
              padding: const EdgeInsets.all(AppTokens.spaceS4),
              decoration: BoxDecoration(
                color: AppTokens.brandNavy,
                borderRadius: BorderRadius.circular(AppTokens.radiusLg + 12),
                boxShadow: const [BoxShadow(color: AppTokens.shadow, blurRadius: 24, offset: Offset(0, 10))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    const Icon(Icons.calendar_today_rounded, size: 16, color: AppTokens.brandOrange),
                    const SizedBox(width: 6),
                    Expanded(child: Text(DateFormat.yMMMMEEEEd(Localizations.localeOf(context).toString()).format(DateTime.now()), style: const TextStyle(color: AppTokens.navText, fontSize: AppTokens.textBase, fontWeight: FontWeight.w700))),
                  ]),
                  const SizedBox(height: AppTokens.spaceS3),
                  AppButton(label: l.tDScheduleClass, icon: Icons.videocam_rounded, expand: true, onPressed: () => _push(context, const LiveClassFormScreen())),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceS3),
          if (d.profileDone != null && d.hasCourse != null && !(d.profileDone! && d.hasCourse!)) ...[
            _SetupCard(steps: [
              (d.profileDone!, l.tDSetupProfile, l.tDSetupProfileHint, () => _push(context, const TeacherProfileScreen())),
              (d.hasCourse!, l.tDSetupCourse, l.tDSetupCourseHint, () => _push(context, const CoursesScreen())),
            ]),
            const SizedBox(height: AppTokens.spaceS3),
          ],
          for (var r = 0; r < tiles.length; r += 2) ...[
            if (r > 0) const SizedBox(height: AppTokens.spaceS3),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _StatTile(value: tiles[r].$1, label: tiles[r].$2, icon: tiles[r].$3, highlight: tiles[r].$1 > 0 && r < 2)),
                  const SizedBox(width: AppTokens.spaceS3),
                  Expanded(child: _StatTile(value: tiles[r + 1].$1, label: tiles[r + 1].$2, icon: tiles[r + 1].$3, highlight: tiles[r + 1].$1 > 0 && r < 2)),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppTokens.spaceS5),
          Semantics(header: true, child: Text(l.tToday, style: Theme.of(context).textTheme.titleMedium)),
          const SizedBox(height: AppTokens.spaceS3),
          if (d.todaysClasses.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceS4),
                child: Row(
                  children: [
                    const Icon(Icons.event_available_rounded, color: AppTokens.textSecondary),
                    const SizedBox(width: AppTokens.spaceS3),
                    Expanded(child: Text(l.tNoClasses, style: Theme.of(context).textTheme.bodySmall)),
                  ],
                ),
              ),
            ),
          for (final c in d.todaysClasses)
            Card(
              child: ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
                  child: Text(DateFormat.jm().format(c.startsAt.toLocal()), textAlign: TextAlign.center, style: const TextStyle(color: AppTokens.text, fontSize: AppTokens.textXs, fontWeight: FontWeight.w800, height: 1.15)),
                ),
                title: Text(c.topic),
                subtitle: Text('${c.course}${c.batch != null ? ' · ${c.batch}' : ''}'),
                trailing: c.meetLink != null
                    ? AppButton(label: _joinLabel(l, c.meetLink!), onPressed: () => _joinClass(context, ref, id: c.id, topic: c.topic, link: c.meetLink!))
                    : AppButton(
                        label: l.tAddMeetLink,
                        variant: AppButtonVariant.secondary,
                        onPressed: () async {
                          final link = await _askMeetLink(context);
                          if (link == null) return;
                          try {
                            if (link == _generateMarker) {
                              await ref.read(teacherRepositoryProvider).generateClassLink(c.id);
                            } else {
                              await ref.read(teacherRepositoryProvider).setMeetLink(c.id, link);
                            }
                            await ref.read(teacherDashboardProvider.notifier).load();
                          } on ApiException catch (e) {
                            if (context.mounted) _snack(context, e.message);
                          }
                        },
                      ),
              ),
            ),
          const SizedBox(height: AppTokens.spaceS4),
          Semantics(header: true, child: Text(l.tDShortcuts, style: Theme.of(context).textTheme.titleMedium)),
          const SizedBox(height: AppTokens.spaceS2),
          for (final s in [
            (Icons.checklist_rounded, l.tDShortcutQuestions, const QuestionBankScreen()),
            (Icons.assignment_outlined, l.tDShortcutExam, const ExamsScreen()),
            (Icons.fact_check_outlined, l.tDShortcutAttendance, null),
            (Icons.badge_outlined, l.tDShortcutProfile, const TeacherProfileScreen()),
          ])
            Card(
              margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
              child: ListTile(
                leading: Icon(s.$1, color: AppTokens.heading),
                title: Text(s.$2),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => s.$3 == null ? ref.read(teacherTabProvider.notifier).state = 3 : _push(context, s.$3 as Widget),
              ),
            ),
        ],
      );
    });
  }
}

void _push(BuildContext context, Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// The website's "Get started" checklist; hidden once every step is done.
class _SetupCard extends StatelessWidget {
  const _SetupCard({required this.steps});
  final List<(bool, String, String, VoidCallback)> steps;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final done = steps.where((s) => s.$1).length;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.tDSetupTitle, style: text.titleMedium),
          Text(l.tDSetupSubtitle, style: text.bodySmall),
          const SizedBox(height: 4),
          Text(l.tDSetupProgress('$done', steps.length), style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppTokens.spaceS2),
          for (var i = 0; i < steps.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: steps[i].$4,
              leading: CircleAvatar(radius: 14, backgroundColor: steps[i].$1 ? AppTokens.brandLime : AppTokens.brandIce, child: steps[i].$1 ? const Icon(Icons.check_rounded, size: 16, color: AppTokens.heading) : Text('${i + 1}', style: const TextStyle(color: AppTokens.heading, fontWeight: FontWeight.w800))),
              title: Text(steps[i].$2),
              subtitle: Text(steps[i].$3),
              trailing: steps[i].$1 ? Text(l.tDSetupDone, style: text.bodySmall) : const Icon(Icons.chevron_right_rounded),
            ),
        ]),
      ),
    );
  }
}

// ---------------- Requests ----------------
class RequestsTab extends ConsumerStatefulWidget {
  const RequestsTab({super.key});
  @override
  ConsumerState<RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends ConsumerState<RequestsTab> {
  String _demoFilter = '';
  String _enrollFilter = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(requestsProvider.notifier).load());
  }

  Future<void> _schedule(DemoRequest r) async {
    final l = AppLocalizations.of(context);
    final date = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)), initialDate: DateTime.now().add(const Duration(days: 1)));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 10, minute: 0));
    if (time == null || !mounted) return;
    final when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    // The demo needs a Meet link before it can be scheduled: pasted, or made with "Generate link".
    final link = await askDemoLink(context, topic: 'Demo: ${r.courseTitle}', startsAt: when);
    if (link == null || !mounted) return;
    final err = await ref.read(requestsProvider.notifier).schedule(r.id, when, meetLink: link);
    if (mounted) _snack(context, err == null ? l.saved : _msg(l, err));
  }

  Future<void> _whatsApp(DemoRequest r) async {
    final l = AppLocalizations.of(context);
    final res = await ref.read(requestsProvider.notifier).sendWhatsApp(r.id);
    if (!mounted) return;
    if (res.sent) return _snack(context, l.waSent);
    _snack(context, res.message ?? l.waNotSent);
    if (res.fallbackUrl != null) await _open(res.fallbackUrl!);
  }

  Future<void> _startDemo(DemoRequest r) async {
    final repo = ref.read(teacherRepositoryProvider);
    try {
      final room = await repo.startDemo(r.id);
      if (!mounted) return;
      await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => LiveRoomScreen(url: room.url, token: room.token, title: r.courseTitle, host: true)));
    } on ApiException catch (e) {
      if (mounted) _snack(context, e.message);
    }
  }

  /// Marks a demo done, or rejects it (after a confirm). Returns after the list reloads.
  Future<void> _demoStatus(DemoRequest r, String status) async {
    final l = AppLocalizations.of(context);
    if (status == 'rejected') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.tRqRejectDemoTitle(r.name)),
          content: Text(l.tRqRejectDemoIntro),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.tRqReject))],
        ),
      );
      if (ok != true) return;
    }
    try {
      await ref.read(requestsProvider.notifier).setDemoStatus(r.id, status);
    } on ApiException catch (e) {
      if (mounted) _snack(context, e.message);
    }
  }

  Future<void> _rejectEnrollment(EnrollmentRequest e) async {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    String? error;
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(l.tRqRejectEnrollTitle(e.studentName)),
          content: TextField(controller: ctrl, maxLines: 3, decoration: InputDecoration(labelText: l.tRqReason, helperText: l.tRqReasonHint, errorText: error)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            TextButton(
              onPressed: () {
                if (ctrl.text.trim().length < 5) return setD(() => error = l.minReason);
                Navigator.pop(ctx, ctrl.text.trim());
              },
              child: Text(l.tRqReject),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (reason == null || !mounted) return;
    final err = await ref.read(requestsProvider.notifier).reject(e.id, reason);
    if (mounted && err != null) _snack(context, _msg(l, err));
  }

  Widget _filterRow<T>(AppLocalizations l, List<T> all, String Function(T) status, String current, ValueChanged<String> onSet, List<String> options) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: AppTokens.spaceS2),
        child: Row(children: [
          for (final o in options)
            Padding(
              padding: const EdgeInsets.only(right: AppTokens.spaceS2),
              child: ChoiceChip(
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                label: Text('${_statusText(l, o)}  ${o.isEmpty ? all.length : all.where((x) => status(x) == o).length}'),
                selected: current == o,
                selectedColor: AppTokens.brandNavy,
                labelStyle: TextStyle(color: current == o ? AppTokens.navText : AppTokens.heading, fontWeight: FontWeight.w700, fontSize: AppTokens.textSm),
                onSelected: (_) => onSet(o),
              ),
            ),
        ]),
      );

  String _statusText(AppLocalizations l, String s) => switch (s) {
        '' => l.tCFilterAll,
        'pending' => l.tStPending,
        'scheduled' => l.tStScheduled,
        'completed' => l.tStCompleted,
        'approved' => l.tStApproved,
        'rejected' => l.tStRejected,
        _ => s,
      };

  Future<void> _approve(EnrollmentRequest e) async {
    final err = await showModalBottomSheet<String?>(context: context, isScrollControlled: true, builder: (_) => ApproveSheet(enrollment: e));
    if (err == null && mounted) _snack(context, AppLocalizations.of(context).approvedMsg);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(requestsProvider);
    if (s.loading && s.demos.isEmpty && s.enrollments.isEmpty) return const Center(child: CircularProgressIndicator());
    // App-bar search: matches name, mobile or course.
    final needle = (ref.watch(studentSearchProvider) ?? '').trim().toLowerCase();
    bool hit(String a, String b, String c) => needle.isEmpty || '$a $b $c'.toLowerCase().contains(needle);
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(tabs: [Tab(text: l.tDemoTab), Tab(text: l.tEnrollTab)]),
          if (s.error != null) Padding(padding: const EdgeInsets.all(AppTokens.spaceS3), child: AppBanner(message: s.error!, kind: 'error')),
          Expanded(
            child: TabBarView(children: [
              RefreshIndicator(
                onRefresh: () => ref.read(requestsProvider.notifier).load(),
                child: s.demos.isEmpty
                    ? ListView(children: [EmptyState(title: l.tNoDemos)])
                    : ListView(
                        padding: const EdgeInsets.all(AppTokens.spaceS3),
                        children: [
                          _filterRow<DemoRequest>(l, s.demos, (x) => x.status, _demoFilter, (v) => setState(() => _demoFilter = v), const ['', 'pending', 'scheduled', 'completed', 'rejected']),
                          for (final r in s.demos.where((x) => (_demoFilter.isEmpty || x.status == _demoFilter) && hit(x.name, x.mobile, x.courseTitle)))
                            _RequestCard(
                              name: r.name,
                              subtitle: r.courseTitle,
                              status: r.status,
                              statusLabel: _statusText(l, r.status),
                              info: [(Icons.phone_outlined, r.mobile), (Icons.school_outlined, r.education), if (r.scheduledAt != null) (Icons.event_rounded, _whenShort(context, r.scheduledAt!))],
                              primary: r.status == 'pending'
                                  ? (l.schedule, Icons.event_available_rounded, () => _schedule(r))
                                  : r.status == 'scheduled'
                                      ? ((r.meetLink ?? '').startsWith('livekit:') ? (l.tRqStartDemo, Icons.videocam_rounded, () => _startDemo(r)) : (l.reschedule, Icons.edit_calendar_rounded, () => _schedule(r)))
                                      : null,
                              secondary: [
                                if (r.status == 'scheduled')
                                  (s.whatsApp[r.id]?.sent == true || r.whatsappSentAt != null ? l.waSent : l.sendWhatsApp, Icons.chat_rounded, s.whatsApp[r.id]?.sent == true ? null : () => _whatsApp(r)),
                              ],
                              more: [
                                if (r.status == 'scheduled' && (r.meetLink ?? '').startsWith('livekit:')) (l.reschedule, Icons.edit_calendar_rounded, () => _schedule(r), false),
                                if (r.status == 'scheduled') (l.tRqMarkDone, Icons.check_circle_outline_rounded, () => _demoStatus(r, 'completed'), false),
                                if (r.status == 'pending') (l.tRqReject, Icons.close_rounded, () => _demoStatus(r, 'rejected'), true),
                              ],
                            ),
                        ],
                      ),
              ),
              RefreshIndicator(
                onRefresh: () => ref.read(requestsProvider.notifier).load(),
                child: s.enrollments.isEmpty
                    ? ListView(children: [EmptyState(title: l.tNoEnrollments)])
                    : ListView(
                        padding: const EdgeInsets.all(AppTokens.spaceS3),
                        children: [
                          _filterRow<EnrollmentRequest>(l, s.enrollments, (x) => x.status, _enrollFilter, (v) => setState(() => _enrollFilter = v), const ['', 'pending', 'approved', 'rejected']),
                          for (final e in s.enrollments.where((x) => (_enrollFilter.isEmpty || x.status == _enrollFilter) && hit(x.studentName, x.studentMobile, x.courseTitle)))
                            _RequestCard(
                              name: e.studentName,
                              subtitle: e.courseTitle,
                              status: e.status,
                              statusLabel: _statusText(l, e.status),
                              info: [(Icons.phone_outlined, e.studentMobile), if (e.batchName != null) (Icons.groups_outlined, e.batchName!)],
                              primary: e.status == 'pending' ? (l.approve, Icons.check_rounded, () => _approve(e)) : null,
                              secondary: const [],
                              more: [if (e.status == 'pending') (l.tRqReject, Icons.close_rounded, () => _rejectEnrollment(e), true)],
                            ),
                        ],
                      ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

/// One request (demo or enrollment): avatar, name, status, details, a highlighted time, one main action and a "more" menu.
class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.name, required this.subtitle, required this.status, required this.statusLabel, required this.info, required this.secondary, required this.more, this.primary});

  final String name;
  final String subtitle;
  final String status;
  final String statusLabel;
  final List<(IconData, String)> info;
  final (String, IconData, VoidCallback?)? primary;
  final List<(String, IconData, VoidCallback?)> secondary;
  /// Further actions, shown as pills too: (label, icon, action, danger).
  final List<(String, IconData, VoidCallback, bool)> more;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final initials = name.trim().split(RegExp(r'\s+')).take(2).map((w) => w.isEmpty ? '' : w.substring(0, 1)).join().toUpperCase();
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, AppTokens.spaceS2 + 2, AppTokens.spaceS3, AppTokens.spaceS2 + 2),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            CircleAvatar(radius: 18, backgroundColor: AppTokens.brandIce, child: Text(initials.isEmpty ? '?' : initials, style: const TextStyle(color: AppTokens.heading, fontWeight: FontWeight.w800))),
            const SizedBox(width: AppTokens.spaceS3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(subtitle, style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
            StatusBadge(status: status, label: statusLabel, soft: true),
          ]),
          const SizedBox(height: 6),
          Wrap(spacing: AppTokens.spaceS3, runSpacing: 2, children: [
            for (final i in info.where((x) => x.$2.trim().isNotEmpty))
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(i.$1, size: 14, color: AppTokens.textSecondary),
                const SizedBox(width: 4),
                Text(i.$2, style: text.bodySmall),
              ]),
          ]),
          if (primary != null || secondary.isNotEmpty || more.isNotEmpty) ...[
            const Divider(height: 14),
            // Every action is visible: the main one first, then the others. Wraps to a second line when needed.
            Wrap(spacing: 10, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if (primary != null) _ActionPill(label: primary!.$1, icon: primary!.$2, onTap: primary!.$3, main: true),
              for (final a in secondary) _ActionPill(label: a.$1, icon: a.$2, onTap: a.$3),
              for (final a in more) _ActionPill(label: a.$1, icon: a.$2, onTap: a.$3, danger: a.$4),
            ]),
          ],
        ]),
      ),
    );
  }
}

/// One action under a request. The main action is an orange chip (like the app's primary button);
/// the others are plain text: navy, grey when done/disabled, red when destructive.
class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.label, required this.icon, required this.onTap, this.main = false, this.danger = false});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool main;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    if (main) {
      return Material(
        color: on ? AppTokens.actionPrimary : AppTokens.disabledBg,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 16, color: AppTokens.actionPrimaryText),
              const SizedBox(width: 5),
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.actionPrimaryText, fontWeight: FontWeight.w800, fontSize: AppTokens.textSm))),
            ]),
          ),
        ),
      );
    }
    final color = !on ? AppTokens.textSecondary : danger ? AppTokens.errorText : AppTokens.interactive;
    return InkWell(
      borderRadius: BorderRadius.circular(AppTokens.radiusSm),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: AppTokens.textSm)),
      ),
    );
  }
}

/// Approve with a batch and the access period (DECISIONS: batch is required).
class ApproveSheet extends ConsumerStatefulWidget {
  const ApproveSheet({super.key, required this.enrollment});
  final EnrollmentRequest enrollment;
  @override
  ConsumerState<ApproveSheet> createState() => _ApproveSheetState();
}

class _ApproveSheetState extends ConsumerState<ApproveSheet> {
  int? _batch;
  DateTime _start = DateTime.now();
  DateTime? _end;
  String? _error;
  bool _busy = false;

  Future<DateTime?> _pick(DateTime initial) =>
      showDatePicker(context: context, initialDate: initial, firstDate: DateTime(2020), lastDate: DateTime(2100));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final batches = ref.watch(batchesProvider(widget.enrollment.courseId));
    return Padding(
      padding: EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS4, AppTokens.spaceS4, MediaQuery.of(context).viewInsets.bottom + AppTokens.spaceS4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.approveTitle(widget.enrollment.studentName), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppTokens.spaceS3),
          batches.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (list) => DropdownButtonFormField<int>(
              initialValue: _batch,
              decoration: InputDecoration(labelText: l.batch),
              items: [for (final b in list.where((b) => b.status == 'active')) DropdownMenuItem(value: b.id, child: Text(b.maxStudents != null ? '${b.name} (${b.studentCount}/${b.maxStudents})' : b.name))],
              onChanged: (v) => setState(() => _batch = v),
            ),
          ),
          const SizedBox(height: AppTokens.spaceS3),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () async { final d = await _pick(_start); if (d != null) setState(() => _start = d); }, child: Text('${l.startDate}: ${_iso(_start)}'))),
            const SizedBox(width: AppTokens.spaceS2),
            Expanded(child: OutlinedButton(onPressed: () async { final d = await _pick(_end ?? _start.add(const Duration(days: 365))); if (d != null) setState(() => _end = d); }, child: Text('${l.endDate}: ${_end == null ? '—' : _iso(_end!)}'))),
          ]),
          if (_error != null) ...[const SizedBox(height: AppTokens.spaceS2), Text(_error!, style: const TextStyle(color: AppTokens.errorText))],
          const SizedBox(height: AppTokens.spaceS4),
          AppButton(
            label: l.approveStudent,
            loading: _busy,
            expand: true,
            onPressed: () async {
              setState(() => _busy = true);
              final err = await ref.read(requestsProvider.notifier).approve(widget.enrollment.id, batchId: _batch, startDate: _iso(_start), endDate: _end == null ? '' : _iso(_end!));
              if (!context.mounted) return;
              setState(() => _busy = false);
              if (err == null) {
                Navigator.of(context).pop(null);
              } else {
                setState(() => _error = _msg(l, err));
              }
            },
          ),
        ],
      ),
    );
  }
}

// ---------------- Students ----------------
class StudentsTab extends ConsumerStatefulWidget {
  const StudentsTab({super.key});
  @override
  ConsumerState<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends ConsumerState<StudentsTab> {
  int? _courseId;
  String? _batch; // batch name: students only carry the name of their batch

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(studentsProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(studentsProvider);
    return _states(context, s, () => ref.read(studentsProvider.notifier).load(), (List<StudentRow> list) {
      if (list.isEmpty) return ListView(children: [EmptyState(title: l.tNoStudents)]);
      final courses = {for (final st in list) st.courseId: st.courseTitle};
      final batches = {for (final st in list.where((x) => x.courseId == _courseId && x.batchName != null)) st.batchName!};
      final needle = (ref.watch(studentSearchProvider) ?? '').trim().toLowerCase();
      final shown = list.where((st) => (_courseId == null || st.courseId == _courseId) && (_batch == null || st.batchName == _batch) && (needle.isEmpty || st.name.toLowerCase().contains(needle) || st.mobile.contains(needle))).toList();
      return ListView.separated(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        itemCount: shown.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppTokens.spaceS2),
        itemBuilder: (_, i) {
          if (i == 0) {
            return Column(children: [
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    initialValue: _courseId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.tCourse),
                    items: [DropdownMenuItem<int?>(value: null, child: Text(l.tCFilterAll)), for (final c in courses.entries) DropdownMenuItem<int?>(value: c.key, child: Text(c.value, overflow: TextOverflow.ellipsis))],
                    onChanged: (v) => setState(() { _courseId = v; _batch = null; }),
                  ),
                ),
                const SizedBox(width: AppTokens.spaceS2),
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey('b$_courseId'),
                    initialValue: _batch,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.batch),
                    items: [DropdownMenuItem<String?>(value: null, child: Text(l.tCFilterAll)), for (final b in batches) DropdownMenuItem<String?>(value: b, child: Text(b, overflow: TextOverflow.ellipsis))],
                    onChanged: _courseId == null ? null : (v) => setState(() => _batch = v),
                  ),
                ),
              ]),
              if (shown.isEmpty) Padding(padding: const EdgeInsets.all(AppTokens.spaceS4), child: Text(l.tNoStudents)),
            ]);
          }
          final st = shown[i - 1];
          return _StudentCard(
            st: st,
            onCalendar: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => AttendanceCalendarSheet(student: st)),
            onManage: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => ManageAccessSheet(student: st)),
          );
        },
      );
    });
  }
}

/// One student, like a row on the website: avatar, name + mobile, course · batch, attendance bar, dates, access switch.
class _StudentCard extends StatelessWidget {
  const _StudentCard({required this.st, required this.onCalendar, required this.onManage});

  final StudentRow st;
  final VoidCallback onCalendar;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final initials = st.name.trim().split(RegExp(r'\s+')).take(2).map((w) => w.isEmpty ? '' : w.substring(0, 1)).join().toUpperCase();
    final tone = st.attPct >= 75 ? AppTokens.brandLime : st.attPct >= 50 ? AppTokens.brandOrange : AppTokens.functionalError;
    final enrolled = st.enrolledAt == null ? null : DateTime.tryParse(st.enrolledAt!);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS3, vertical: AppTokens.spaceS2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTokens.brandIce,
                  child: Text(initials.isEmpty ? '?' : initials, style: const TextStyle(color: AppTokens.heading, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
                const SizedBox(width: AppTokens.spaceS2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(st.name, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (st.mobile.isNotEmpty) Text(st.mobile, style: text.bodySmall),
                    ],
                  ),
                ),
                StatusBadge(status: st.subscriptionStatus, label: st.subscriptionStatus),
              ],
            ),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.menu_book_rounded, size: 15, color: AppTokens.textSecondary),
              const SizedBox(width: 4),
              Expanded(child: Text('${st.courseTitle}${st.batchName != null ? ' · ${st.batchName}' : ''}', style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 4),
            Wrap(spacing: AppTokens.spaceS3, runSpacing: 2, children: [
              if (st.attHeld > 0) Text('${l.attendance} ${st.attPct}% (${st.attAttended}/${st.attHeld})', style: text.bodySmall?.copyWith(color: tone, fontWeight: FontWeight.w700)),
              if (enrolled != null) Text('${l.tEnrolled}: ${DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(enrolled.toLocal())}', style: text.bodySmall),
              Text(l.accessUntil(st.endDate ?? '—'), style: text.bodySmall),
            ]),
            const SizedBox(height: 2),
            Wrap(spacing: AppTokens.spaceS2, children: [
              _linkAction(Icons.calendar_month_rounded, l.tCalendar, onCalendar),
              _linkAction(Icons.tune_rounded, l.tManage, onManage),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Website "Manage access": dates, batch and the access switch for one student in one course.
class ManageAccessSheet extends ConsumerStatefulWidget {
  const ManageAccessSheet({super.key, required this.student});
  final StudentRow student;
  @override
  ConsumerState<ManageAccessSheet> createState() => _ManageAccessSheetState();
}

class _ManageAccessSheetState extends ConsumerState<ManageAccessSheet> {
  late DateTime? _start = DateTime.tryParse(widget.student.startDate ?? '');
  late DateTime? _end = DateTime.tryParse(widget.student.endDate ?? '');
  late bool _enabled = widget.student.accessEnabled;
  late int? _batch = widget.student.batchId;
  String? _error;
  bool _busy = false;

  Future<DateTime?> _pick(DateTime? initial) =>
      showDatePicker(context: context, initialDate: initial ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final st = widget.student;
    final batches = ref.watch(batchesProvider(st.courseId));
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, MediaQuery.of(context).viewInsets.bottom + AppTokens.spaceS4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${st.name} — ${st.courseTitle}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppTokens.spaceS3),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () async { final d = await _pick(_start); if (d != null) setState(() => _start = d); }, child: Text('${l.startDate}: ${_start == null ? '—' : _iso(_start!)}'))),
            const SizedBox(width: AppTokens.spaceS2),
            Expanded(child: OutlinedButton(onPressed: () async { final d = await _pick(_end ?? _start); if (d != null) setState(() => _end = d); }, child: Text('${l.endDate}: ${_end == null ? '—' : _iso(_end!)}'))),
          ]),
          const SizedBox(height: AppTokens.spaceS3),
          batches.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
            data: (list) => DropdownButtonFormField<int>(
              initialValue: list.any((b) => b.id == _batch) ? _batch : null,
              decoration: InputDecoration(labelText: l.batch),
              items: [for (final b in list.where((b) => b.status == 'active' || b.id == st.batchId)) DropdownMenuItem(value: b.id, child: Text(b.name))],
              onChanged: (v) => setState(() => _batch = v),
            ),
          ),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.tAccessOn), subtitle: Text(l.tAccessHint), value: _enabled, onChanged: (v) => setState(() => _enabled = v)),
          if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.spaceS2), child: Text(_error!, style: const TextStyle(color: AppTokens.errorText))),
          AppButton(
            label: l.tSave,
            loading: _busy,
            expand: true,
            onPressed: () async {
              setState(() => _busy = true);
              final err = await ref.read(studentsProvider.notifier).manage(st, startDate: _start == null ? '' : _iso(_start!), endDate: _end == null ? '' : _iso(_end!), enabled: _enabled, batchId: _batch);
              if (!context.mounted) return;
              if (err == null) {
                Navigator.of(context).pop();
                _snack(context, l.saved);
              } else {
                setState(() { _busy = false; _error = _msg(l, err); });
              }
            },
          ),
        ],
      ),
    );
  }
}

/// Website "Calendar": one student's attendance for a month, ✓ present / ✗ absent per class.
class AttendanceCalendarSheet extends ConsumerStatefulWidget {
  const AttendanceCalendarSheet({super.key, required this.student});
  final StudentRow student;
  @override
  ConsumerState<AttendanceCalendarSheet> createState() => _AttendanceCalendarSheetState();
}

class _AttendanceCalendarSheetState extends ConsumerState<AttendanceCalendarSheet> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  Map<String, dynamic>? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _data = null; _error = null; });
    final month = _month;
    try {
      final d = await ref.read(teacherRepositoryProvider).studentAttendance(widget.student.publicId, DateFormat('yyyy-MM').format(month));
      if (mounted && month == _month) setState(() => _data = d);
    } on ApiException catch (e) {
      if (mounted && month == _month) setState(() => _error = e.message);
    }
  }

  void _move(int by) {
    _month = DateTime(_month.year, _month.month + by);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final days = <String, List<Map<String, dynamic>>>{
      for (final d in ((_data?['days'] ?? const []) as List).cast<Map<String, dynamic>>()) d['date'] as String: (d['classes'] as List).cast<Map<String, dynamic>>(),
    };
    final key = DateFormat('yyyy-MM').format(_month);
    final lead = DateTime(_month.year, _month.month, 1).weekday % 7; // Sunday first, like the website
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);
    Widget mark(bool present) => Icon(present ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 12, color: present ? AppTokens.brandLime : AppTokens.functionalError);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, AppTokens.spaceS4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${l.tCalendar}: ${widget.student.name}', style: text.titleMedium),
            Row(children: [
              IconButton(onPressed: () => _move(-1), icon: const Icon(Icons.chevron_left_rounded)),
              Expanded(child: Text(DateFormat.yMMMM(loc).format(_month), textAlign: TextAlign.center, style: text.titleSmall)),
              IconButton(onPressed: () => _move(1), icon: const Icon(Icons.chevron_right_rounded)),
            ]),
            if (_error != null) Text(_error!, style: const TextStyle(color: AppTokens.errorText)),
            if (_data == null && _error == null) const Padding(padding: EdgeInsets.all(AppTokens.spaceS4), child: Center(child: CircularProgressIndicator())),
            if (_data != null) ...[
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 0.9,
                children: [
                  for (var i = 0; i < 7; i++) Center(child: Text(DateFormat.E(loc).format(DateTime(2023, 1, 1 + i)), style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700))),
                  for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                  for (var d = 1; d <= count; d++)
                    Container(
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(color: days.containsKey('$key-${d.toString().padLeft(2, '0')}') ? AppTokens.brandIce : null, borderRadius: BorderRadius.circular(AppTokens.radiusSm)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('$d', style: text.bodySmall?.copyWith(color: AppTokens.heading, fontWeight: FontWeight.w700)),
                        Wrap(alignment: WrapAlignment.center, children: [for (final c in days['$key-${d.toString().padLeft(2, '0')}'] ?? const <Map<String, dynamic>>[]) mark(c['present'] == true)]),
                      ]),
                    ),
                ],
              ),
              if (days.isEmpty) Padding(padding: const EdgeInsets.all(AppTokens.spaceS3), child: Text(l.tNoClassesMonth, style: text.bodySmall)),
              for (final e in days.entries) ...[
                const SizedBox(height: AppTokens.spaceS2),
                for (final c in e.value)
                  Row(children: [
                    mark(c['present'] == true),
                    const SizedBox(width: 6),
                    Expanded(child: Text('${e.key.substring(8)} ${DateFormat.MMM(loc).format(_month)} · ${c['time']} · ${(c['course'] as Map)['title']} · ${c['topic']}', style: text.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis)),
                  ]),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------- Live classes + attendance ----------------
class ClassesTab extends ConsumerStatefulWidget {
  const ClassesTab({super.key});
  @override
  ConsumerState<ClassesTab> createState() => _ClassesTabState();
}

class _ClassesTabState extends ConsumerState<ClassesTab> {
  int? _courseFilter; // null = all courses
  DateTimeRange? _range; // null = all dates; one day = start == end

  String _rangeLabel(BuildContext context, DateTimeRange r) {
    final f = DateFormat.MMMd(Localizations.localeOf(context).toString());
    return DateUtils.isSameDay(r.start, r.end) ? f.format(r.start) : '${f.format(r.start)} – ${f.format(r.end)}';
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangeDialog(context, initial: _range);
    if (picked != null && mounted) setState(() => _range = DateTimeRange(start: DateUtils.dateOnly(picked.start), end: DateUtils.dateOnly(picked.end)));
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(liveClassesProvider.notifier).load());
  }

  Future<void> _openForm([LiveClass? item]) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => LiveClassFormScreen(item: item)));
    if (saved == true && mounted) await ref.read(liveClassesProvider.notifier).load();
  }

  Future<void> _cancel(LiveClass c) async {
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.tCancelClass),
        content: Text(l.tCancelClassAsk),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.tKeepClass)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.tCancelClass)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final error = await ref.read(liveClassesProvider.notifier).cancel(c.id);
    if (mounted) _snack(context, error ?? l.tClassCancelled);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(liveClassesProvider);
    return _states(context, s, () => ref.read(liveClassesProvider.notifier).load(), (List<LiveClass> all) {
      // Same as the website: filter by course (only courses that have classes), add a class, open a batch's schedule.
      final courses = <int, String>{for (final c in all) c.courseId: c.courseTitle};
      final filter = courses.containsKey(_courseFilter) ? _courseFilter : null;
      final r = _range;
      bool inRange(LiveClass c) {
        if (r == null) return true;
        final d = DateUtils.dateOnly(c.startsAt.toLocal());
        return !d.isBefore(r.start) && !d.isAfter(r.end);
      }

      final needle = (ref.watch(studentSearchProvider) ?? '').trim().toLowerCase(); // app-bar search: topic or course
      final list = all.where((c) => (filter == null || c.courseId == filter) && inRange(c) && (needle.isEmpty || '${c.topic} ${c.courseTitle}'.toLowerCase().contains(needle))).toList();
      // One card for a class, shared by this list and the calendar page.
      Widget card(LiveClass c) => _ClassCard(
            c: c,
            // A finished or cancelled class cannot be started again.
            onJoin: (c.status == 'scheduled' || c.status == 'live') && c.meetLink != null ? () => _joinClass(context, ref, id: c.id, topic: c.topic, link: c.meetLink!) : null,
            joinLabel: c.meetLink == null ? l.join : _joinLabel(l, c.meetLink!),
            onAddLink: !c.needsMeetLink
                ? null
                : () async {
                    final link = await _askMeetLink(context);
                    if (link == null) return;
                    final vm = ref.read(liveClassesProvider.notifier);
                    final error = link == _generateMarker ? await vm.generateLink(c.id) : await vm.setMeetLink(c.id, link);
                    if (error != null && context.mounted) _snack(context, error);
                  },
            onAttendance: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AttendanceScreen(liveClass: c))),
            onEdit: c.status == 'cancelled' ? null : () => _openForm(c),
            onCancel: c.status == 'scheduled' ? () => _cancel(c) : null,
          );
      final header = Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int?>(
              key: ValueKey('filter-$filter-${courses.length}'),
              initialValue: filter,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTokens.textSecondary),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: AppTokens.text),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppTokens.surface,
                isDense: true,
                prefixIcon: const Icon(Icons.tune_rounded, size: 20, color: AppTokens.textSecondary),
                contentPadding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS2, vertical: 14),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd), borderSide: const BorderSide(color: AppTokens.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd), borderSide: const BorderSide(color: AppTokens.actionPrimary, width: 1.5)),
              ),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l.tAllCourses, overflow: TextOverflow.ellipsis)),
                for (final e in courses.entries) DropdownMenuItem<int?>(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _courseFilter = v),
            ),
          ),
          const SizedBox(width: AppTokens.spaceS2),
          IconButton.outlined(
            tooltip: l.tAllDates,
            style: IconButton.styleFrom(
              fixedSize: const Size(48, 48),
              backgroundColor: _range == null ? AppTokens.surface : AppTokens.brandIce,
              foregroundColor: AppTokens.heading,
              side: BorderSide(color: _range == null ? AppTokens.border : AppTokens.actionPrimary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
            ),
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _pickRange,
          ),
          const SizedBox(width: AppTokens.spaceS2),
          IconButton.filled(
            tooltip: l.tAddLiveClass,
            style: IconButton.styleFrom(
              fixedSize: const Size(48, 48),
              backgroundColor: AppTokens.actionPrimary,
              foregroundColor: AppTokens.actionPrimaryText,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
            ),
            icon: const Icon(Icons.add_rounded),
            onPressed: _openForm,
          ),
        ],
      );
      // Two columns on tablets / landscape, one on phones; content never stretches past 1100.
      final cards = [for (final c in list) card(c)];
      return LayoutBuilder(builder: (context, box) {
        final cols = box.maxWidth >= 700 ? 2 : 1;
        final gap = AppTokens.spaceS3;
        final w = (math.min(box.maxWidth, 1100) - gap * 2 - gap * (cols - 1)) / cols;
        return ListView(
          padding: EdgeInsets.fromLTRB(gap, gap, gap, gap * 2),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    if (_range != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppTokens.spaceS2),
                          child: InputChip(
                            avatar: const Icon(Icons.event_rounded, size: 18),
                            label: Text(_rangeLabel(context, _range!)),
                            onDeleted: () => setState(() => _range = null),
                          ),
                        ),
                      ),
                    if (list.isEmpty) EmptyState(title: l.tNoClasses, actionLabel: l.tAddLiveClass, onAction: _openForm),
                    const SizedBox(height: AppTokens.spaceS1),
                    Wrap(spacing: gap, runSpacing: 0, children: [for (final c in cards) SizedBox(width: w, child: c)]),
                  ],
                ),
              ),
            ),
          ],
        );
      });
    });
  }
}

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key, required this.liveClass});
  final LiveClass liveClass;
  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(attendanceProvider(widget.liveClass.id).notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final provider = attendanceProvider(widget.liveClass.id);
    final s = ref.watch(provider);
    final vm = ref.read(provider.notifier);
    final rows = s.data ?? const <AttendanceRow>[];
    return Scaffold(
      appBar: AppBar(title: Text(widget.liveClass.topic)),
      body: s.data == null
          ? (s.error != null ? EmptyState(title: s.error!) : const Center(child: CircularProgressIndicator()))
          : ListView(
              padding: const EdgeInsets.all(AppTokens.spaceS3),
              children: [
                Row(children: [
                  AppButton(label: l.markAllPresent, variant: AppButtonVariant.compact, onPressed: vm.markAllPresent),
                  const SizedBox(width: AppTokens.spaceS3),
                  Text(l.presentCount(rows.where((r) => r.present == true).length, rows.length)),
                ]),
                const SizedBox(height: AppTokens.spaceS3),
                if (rows.isEmpty) EmptyState(title: l.tNoStudents),
                for (final r in rows)
                  Card(
                    child: ListTile(
                      title: Text(r.name),
                      trailing: SegmentedButton<bool>(
                        segments: [ButtonSegment(value: true, label: Text(l.present)), ButtonSegment(value: false, label: Text(l.absent))],
                        selected: r.present == null ? <bool>{} : {r.present!},
                        emptySelectionAllowed: true,
                        onSelectionChanged: (sel) => sel.isEmpty ? null : vm.mark(r.studentPublicId, sel.first),
                      ),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceS3),
          child: AppButton(
            label: l.saveAttendance,
            loading: _saving,
            expand: true,
            onPressed: rows.isEmpty
                ? null
                : () async {
                    setState(() => _saving = true);
                    final err = await vm.save();
                    if (!context.mounted) return;
                    setState(() => _saving = false);
                    _snack(context, err ?? l.saved);
                  },
          ),
        ),
      ),
    );
  }
}

// ---------------- Doubts ----------------
class DoubtsTab extends ConsumerStatefulWidget {
  const DoubtsTab({super.key});
  @override
  ConsumerState<DoubtsTab> createState() => _DoubtsTabState();
}

class _DoubtsTabState extends ConsumerState<DoubtsTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(doubtsProvider.notifier).load());
  }

  Future<void> _reply(Doubt d) async {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: d.reply ?? '');
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.replyTo(d.studentName)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(d.question),
          const SizedBox(height: AppTokens.spaceS3),
          TextField(controller: ctrl, maxLines: 4, maxLength: 2000, decoration: InputDecoration(labelText: l.yourReply)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          AppButton(label: l.sendReply, onPressed: () => Navigator.pop(ctx, ctrl.text)),
        ],
      ),
    );
    ctrl.dispose();
    if (text == null || !mounted) return;
    final err = await ref.read(doubtsProvider.notifier).reply(d.id, text);
    if (mounted) _snack(context, err == null ? l.replySent : _msg(l, err));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(doubtsProvider);
    final vm = ref.read(doubtsProvider.notifier);
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final filter = Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, AppTokens.spaceS2, AppTokens.spaceS3, 0),
      child: Wrap(spacing: AppTokens.spaceS2, children: [
        for (final f in [('', l.tCFilterAll), ('open', l.tStOpen), ('answered', l.tStAnswered), ('closed', l.tStClosed)])
          ChoiceChip(label: Text(f.$2), selected: vm.status == f.$1, onSelected: (_) => vm.setStatus(f.$1)),
      ]),
    );
    return Column(children: [
      filter,
      Expanded(
        child: _states(context, s, () => vm.load(), (List<Doubt> list) {
          if (list.isEmpty) return ListView(children: [EmptyState(title: l.tNoDoubts)]);
          return ListView(
            padding: const EdgeInsets.all(AppTokens.spaceS3),
            children: [
              for (final d in list)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceS3),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(d.studentName, style: text.titleMedium)),
                        StatusBadge(status: d.status, label: d.status == 'open' ? l.tStOpen : d.status == 'answered' ? l.tStAnswered : l.tStClosed),
                      ]),
                      Text('${d.courseTitle} · ${DateFormat.yMMMd(loc).add_jm().format(d.createdAt.toLocal())}', style: text.bodySmall),
                      const SizedBox(height: AppTokens.spaceS2),
                      Text(d.question, style: text.bodyLarge),
                      if (d.attachmentUrl != null)
                        TextButton.icon(
                          onPressed: () => _open(absoluteFileUrl(d.attachmentUrl)!),
                          icon: const Icon(Icons.attach_file_rounded, size: 18),
                          label: Text(l.tDbAttachment),
                        ),
                      if (d.reply != null && d.reply!.isNotEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: AppTokens.spaceS2),
                          padding: const EdgeInsets.all(AppTokens.spaceS2),
                          decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusSm)),
                          child: Text(d.reply!),
                        ),
                      if (d.status != 'closed')
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppTokens.spaceS2),
                            child: AppButton(label: d.reply != null && d.reply!.isNotEmpty ? l.tDbEditReply : l.reply, variant: AppButtonVariant.compact, onPressed: () => _reply(d)),
                          ),
                        ),
                    ]),
                  ),
                ),
            ],
          );
        }),
      ),
    ]);
  }
}

/// One dashboard number. Grows with its text, so a long label or a bigger font never overflows.
class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, required this.icon, this.highlight = false});

  final int value;
  final String label;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: highlight ? AppTokens.actionPrimary : AppTokens.brandIce,
                    borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  ),
                  child: Icon(icon, size: 20, color: highlight ? AppTokens.actionPrimaryText : AppTokens.text),
                ),
                const Spacer(),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: value.toDouble()),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Text('${v.round()}', style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textXl, fontWeight: FontWeight.w800, height: 1.1)),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceS3),
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.25, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// Accent per class status: upcoming blue, live orange, done green, cancelled red.
Color classStatusColor(String status) => switch (status) {
      'live' => AppTokens.brandOrange,
      'completed' => AppTokens.brandLime,
      'cancelled' => AppTokens.functionalError,
      _ => AppTokens.brandBlue,
    };

Widget _linkAction(IconData icon, String label, VoidCallback onTap) => TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: AppTokens.brandNavy,
        backgroundColor: AppTokens.brandIce,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
        visualDensity: VisualDensity.compact,
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS2),
        textStyle: const TextStyle(fontSize: AppTokens.textSm, fontWeight: FontWeight.w600),
      ),
    );

/// One live class: a date tile, topic + status, time range, course and batch, then the actions.
class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.c, required this.onJoin, required this.joinLabel, required this.onAddLink, required this.onAttendance, this.onEdit, this.onCancel});

  final LiveClass c;
  final VoidCallback? onJoin;
  final String joinLabel;
  final VoidCallback? onAddLink;
  final VoidCallback onAttendance;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toString();
    final start = c.startsAt.toLocal();
    final end = start.add(Duration(minutes: c.durationMin));
    final time = DateFormat.jm(loc);
    final accent = classStatusColor(c.status);
    final where = '${c.courseTitle} · ${c.batchName ?? l.tAllBatches}';
    return Card(
      margin: const EdgeInsets.only(top: AppTokens.spaceS2),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, AppTokens.spaceS3, AppTokens.spaceS1, AppTokens.spaceS2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(color: accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(AppTokens.radiusSm)),
                          child: Column(children: [
                            Text(DateFormat('d').format(start), style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textMd, fontWeight: FontWeight.w800, height: 1.1)),
                            Text(DateFormat.MMM(loc).format(start), style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700, fontSize: AppTokens.textXs, height: 1.2)),
                          ]),
                        ),
                        const SizedBox(width: AppTokens.spaceS2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.topic, style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(children: [
                                const Icon(Icons.schedule_rounded, size: 16, color: AppTokens.textSecondary),
                                const SizedBox(width: 4),
                                Flexible(child: Text('${time.format(start)} – ${time.format(end)}', style: text.bodySmall?.copyWith(color: AppTokens.text, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                              ]),
                              const SizedBox(height: 2),
                              Row(children: [
                                const Icon(Icons.menu_book_rounded, size: 16, color: AppTokens.textSecondary),
                                const SizedBox(width: 4),
                                Expanded(child: Text(where, style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                              ]),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppTokens.spaceS1),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            StatusBadge(status: c.status, label: c.status),
                            if (onCancel != null)
                              PopupMenuButton<String>(
                                tooltip: '',
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.more_horiz_rounded, color: AppTokens.textSecondary),
                                onSelected: (_) => onCancel?.call(),
                                itemBuilder: (_) => [PopupMenuItem(value: 'cancel', child: Text(l.tCancelClass))],
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    // Main actions are filled buttons; the rest are light icon links.
                    Wrap(
                      spacing: AppTokens.spaceS1,
                      runSpacing: 0,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (onJoin != null) AppButton(label: joinLabel, dense: true, onPressed: onJoin),
                        if (onAddLink != null) AppButton(label: l.tAddMeetLink, dense: true, variant: AppButtonVariant.secondary, onPressed: onAddLink),
                        _linkAction(Icons.fact_check_outlined, l.attendance, onAttendance),
                        if (onEdit != null) _linkAction(Icons.edit_outlined, l.tEditClass, onEdit!),
                      ],
                    ),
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
