import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_tokens.g.dart';
import '../../data/models/student_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/student_providers.dart';
import '../../widgets/app_widgets.dart';
import 'widgets/common.dart';

String fmtPct(num v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

class StudentExamsScreen extends ConsumerStatefulWidget {
  const StudentExamsScreen({super.key, this.query = ''});

  /// Typed in the app-bar search; only exams whose title contains it are listed.
  final String query;

  @override
  ConsumerState<StudentExamsScreen> createState() => _StudentExamsScreenState();
}

class _StudentExamsScreenState extends ConsumerState<StudentExamsScreen> {
  int? _courseId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: AsyncView<StudentDashboard>(
        value: ref.watch(studentDashboardProvider),
        onRetry: () => ref.invalidate(studentDashboardProvider),
        builder: (d) {
          final courses = d.myCourses.where((c) => !c.readOnly).toList();
          if (courses.isEmpty) return EmptyState(title: l.sNoCourses, icon: Icons.quiz_outlined);
          final id = courses.any((c) => c.courseId == _courseId) ? _courseId! : courses.first.courseId;
          return Column(
            children: [
              // Which course: a swipe row of chips, instead of a big drop-down. Hidden when there is only one.
              if (courses.length > 1)
                Container(
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTokens.divider))),
                  child: SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS4),
                      children: [
                        for (final c in courses) _CourseChip(title: c.title, selected: c.courseId == id, onTap: () => setState(() => _courseId = c.courseId)),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(studentExamsProvider(id).future),
                  child: AsyncView<List<ExamCard>>(
                    value: ref.watch(studentExamsProvider(id)),
                    onRetry: () => ref.invalidate(studentExamsProvider(id)),
                    builder: (exams) => exams.isEmpty ? ListView(children: [EmptyState(title: l.sNoExams, icon: Icons.quiz_outlined)]) : _ExamList(exams: exams, query: widget.query.trim().toLowerCase()),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CourseChip extends StatelessWidget {
  const _CourseChip({required this.title, required this.selected, required this.onTap});

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppTokens.spaceS2),
      child: Semantics(
        button: true,
        selected: selected,
        label: title,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 240),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS3, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? AppTokens.brandNavy : AppTokens.surface,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                border: Border.all(color: selected ? AppTokens.brandNavy : AppTokens.border),
              ),
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: selected ? AppTokens.brandWhite : AppTokens.text, fontSize: AppTokens.textSm, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Exams in three groups, so the ones to act on come first: To do, Done, Locked.
class _ExamList extends StatelessWidget {
  const _ExamList({required this.exams, this.query = ''});

  final List<ExamCard> exams;

  /// Lower-case text typed in the search box; only exams whose title contains it are listed.
  final String query;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shown = query.isEmpty ? exams : [for (final e in exams) if (e.title.toLowerCase().contains(query)) e];
    if (shown.isEmpty) return ListView(physics: const AlwaysScrollableScrollPhysics(), children: [EmptyState(title: l.sNoExams, icon: Icons.search_off_rounded)]);
    final todo = [for (final e in shown) if (!e.locked && (e.openAttemptId != null || (e.bestPct == null && e.attemptsLeft != 0))) e];
    final locked = [for (final e in shown) if (e.locked) e];
    final done = [for (final e in shown) if (!todo.contains(e) && !locked.contains(e)) e];
    // Each group has its own colour: orange = act now, green = finished, grey = locked.
    Widget group(String title, List<ExamCard> list, Color dot, {bool primary = false}) => list.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.spaceS4, bottom: AppTokens.spaceS2),
                child: Semantics(
                  header: true,
                  child: Row(
                    children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
                      const SizedBox(width: AppTokens.spaceS2),
                      Text(title, style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textBase, fontWeight: FontWeight.w800)),
                      const SizedBox(width: AppTokens.spaceS2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS2, vertical: 1),
                        decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
                        child: Text('${list.length}', style: const TextStyle(color: AppTokens.text, fontSize: AppTokens.textXs, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              ),
              for (final e in list) _ExamTile(exam: e, primary: primary),
            ],
          );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, AppTokens.spaceS5),
      children: [
        group(l.sExamsTodo, todo, AppTokens.brandOrange, primary: true),
        group(l.sExamsDone, done, AppTokens.brandLime),
        group(l.sExamsLocked, locked, AppTokens.textDisabled),
      ],
    );
  }
}

class _ExamTile extends ConsumerWidget {
  const _ExamTile({required this.exam, this.primary = false});
  final ExamCard exam;

  /// To-do exams get the solid orange button; done ones (a retake) get the quieter outlined one.
  final bool primary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final e = exam;
    Future<void> open() async {
      await context.push('/student/exams/${e.id}/take');
      ref.invalidate(studentExamsProvider);
    }

    // Each fact is its own piece, so a narrow phone wraps between them and never in the middle of one.
    final facts = [
      if (e.timeLimitMin != null) (Icons.timer_outlined, '${e.timeLimitMin} min'),
      // Attempts used out of the limit, e.g. 2/3.
      if (!e.locked && e.attemptsLeft != null) (Icons.replay_rounded, '${e.attemptsUsed}/${e.attemptsUsed + e.attemptsLeft!}'),
    ];
    final inProgress = e.openAttemptId != null;
    final canStart = !e.locked && !inProgress && e.attemptsLeft != 0;
    // Icon colour tells the state at a glance: orange to do, green done, grey locked.
    // A finished exam is green if passed, red if failed, neutral when there is no pass mark.
    final failed = e.lastPassed == false;
    final (Color scoreBg, Color scoreFg) = failed
        ? (AppTokens.statusRejectedBg, AppTokens.statusRejectedFg)
        : e.lastPassed == true
            ? (AppTokens.statusApprovedBg, AppTokens.statusApprovedFg)
            : (AppTokens.statusNeutralBg, AppTokens.statusNeutralFg);
    final done = !primary && !e.locked;
    final iconBg = e.locked ? AppTokens.disabledBg : primary ? AppTokens.accentSoft : scoreBg;
    final iconColor = primary && !e.locked ? AppTokens.brandOrange : done ? scoreFg : AppTokens.text;
    final icon = e.locked ? Icons.lock_outline_rounded : primary ? Icons.quiz_rounded : failed ? Icons.close_rounded : Icons.check_rounded;

    // One compact row, like a list in a learning app: status dot · title + facts · action. Tapping a finished exam opens its result.
    final hasResult = e.lastAttemptId != null;
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceS3),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: hasResult ? () => context.push('/student/attempts/${e.lastAttemptId}/result') : null,
        child: Container(
          padding: const EdgeInsets.all(AppTokens.spaceS3 + 2),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(AppTokens.radiusMd + 2)),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(width: AppTokens.spaceS3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textBase, fontWeight: FontWeight.w800, height: 1.25, letterSpacing: -0.1)),
                    if (facts.isNotEmpty || e.bestPct != null || e.locked || e.attemptsLeft == 0) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final f in facts)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(f.$1, size: 14, color: AppTokens.text),
                                const SizedBox(width: 4),
                                Text(f.$2, style: const TextStyle(color: AppTokens.text, fontSize: AppTokens.textXs, fontWeight: FontWeight.w600)),
                              ]),
                            ),
                          // Score of the latest attempt (the one a tap opens), coloured by pass / fail.
                          if (e.lastPct != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: scoreBg, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
                              child: Text('${e.lastPassed == null ? '' : '${e.lastPassed! ? l.sPassed : l.sFailed} · '}${fmtPct(e.lastPct!)}%', style: TextStyle(color: scoreFg, fontSize: AppTokens.textXs, fontWeight: FontWeight.w800)),
                            ),
                          if (e.locked)
                            Text(l.sFinalLocked, style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs))
                          else if (e.attemptsLeft == 0)
                            Text(l.sNoAttempts, style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (!e.locked && (inProgress || canStart)) ...[
                const SizedBox(width: AppTokens.spaceS2),
                AppButton(label: inProgress ? l.sResumeExam : l.sStart, icon: Icons.play_arrow_rounded, variant: primary ? AppButtonVariant.primary : AppButtonVariant.compact, dense: true, onPressed: open),
              ] else if (hasResult)
                const Icon(Icons.chevron_right_rounded, color: AppTokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
