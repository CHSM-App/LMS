import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.g.dart';
import '../../data/models/student_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/student_providers.dart';
import '../../widgets/app_widgets.dart';
import 'student_exams_screen.dart' show fmtPct;
import 'widgets/common.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, required this.attemptId});
  final String attemptId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.sResult)),
      body: AsyncView<AttemptResult>(
        value: ref.watch(attemptResultProvider(attemptId)),
        onRetry: () => ref.invalidate(attemptResultProvider(attemptId)),
        builder: (r) {
          final skipped = r.review.where((q) => q.yourAnswer.isEmpty).length;
          final correct = r.review.where((q) => q.correct).length;
          final wrong = r.review.length - correct - skipped;
          return ListView(
            padding: const EdgeInsets.all(AppTokens.spaceS4),
            children: [
              _Summary(
                r: r,
                stats: [
                  _Stat(icon: Icons.check_circle_rounded, color: AppTokens.brandLime, value: correct, label: l.sCorrect),
                  _Stat(icon: Icons.cancel_rounded, color: AppTokens.brandOrange, value: wrong, label: l.sWrong),
                  _Stat(icon: Icons.remove_circle_rounded, color: AppTokens.navTextMuted, value: skipped, label: l.sNotAnswered),
                ],
              ),
              _ReviewSection(items: r.review),
            ],
          );
        },
      ),
    );
  }
}

/// Navy hero card: percentage ring, score, pass/fail and rank.
class _Summary extends StatelessWidget {
  const _Summary({required this.r, required this.stats});
  final AttemptResult r;
  final List<Widget> stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceS4),
      decoration: BoxDecoration(color: AppTokens.brandNavy, borderRadius: BorderRadius.circular(AppTokens.radiusLg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.navTextMuted, fontSize: AppTokens.textSm, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppTokens.spaceS3),
          Row(
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: (r.pct / 100).clamp(0, 1).toDouble(),
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        color: AppTokens.brandLime,
                        backgroundColor: AppTokens.navActiveBg,
                      ),
                    ),
                    Text('${fmtPct(r.pct)}%', style: const TextStyle(color: AppTokens.brandWhite, fontSize: AppTokens.textMd, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.spaceS4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${fmtPct(r.score)} / ${fmtPct(r.max)}', style: const TextStyle(color: AppTokens.brandWhite, fontSize: AppTokens.textXl, fontWeight: FontWeight.w800, height: 1.1)),
                    const SizedBox(height: AppTokens.spaceS2),
                    Wrap(spacing: AppTokens.spaceS2, runSpacing: AppTokens.spaceS1, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      if (r.passed != null) StatusBadge(status: r.passed! ? 'approved' : 'rejected', label: r.passed! ? l.sPassed : l.sFailed),
                      if (r.rank != null) Text(l.sRank('${r.rank}', '${r.of}'), style: const TextStyle(color: AppTokens.brandWhite, fontSize: AppTokens.textSm, fontWeight: FontWeight.w700)),
                    ]),
                  ],
                ),
              ),
            ],
          ),
          if (r.autoSubmitted) Padding(padding: const EdgeInsets.only(top: AppTokens.spaceS2), child: Text(l.sAuto, style: const TextStyle(color: AppTokens.navTextMuted, fontSize: AppTokens.textXs))),
          const SizedBox(height: AppTokens.spaceS3),
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceS2),
            decoration: BoxDecoration(color: AppTokens.navActiveBg, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
            child: Row(children: [for (final s in stats) Expanded(child: s)]),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.value, required this.label});
  final IconData icon;
  final Color color;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Text('$value', style: const TextStyle(color: AppTokens.brandWhite, fontSize: AppTokens.textBase, fontWeight: FontWeight.w800)),
      ]),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.navTextMuted, fontSize: AppTokens.textXs)),
    ]);
  }
}

/// The review list, with one chip to show only the questions that were wrong or left blank (what a student wants to fix).
class _ReviewSection extends StatefulWidget {
  const _ReviewSection({required this.items});
  final List<ReviewItem> items;

  @override
  State<_ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<_ReviewSection> {
  bool _onlyMissed = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final missed = widget.items.where((q) => !q.correct).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: SectionTitle(l.sReview)),
            if (missed > 0)
              FilterChip(
                label: Text('${l.sWrong} · $missed'),
                selected: _onlyMissed,
                showCheckmark: false,
                selectedColor: AppTokens.navActiveBg,
                backgroundColor: AppTokens.surface,
                side: BorderSide(color: _onlyMissed ? AppTokens.interactive : AppTokens.border),
                labelStyle: const TextStyle(color: AppTokens.text, fontSize: AppTokens.textXs, fontWeight: FontWeight.w700),
                onSelected: (v) => setState(() => _onlyMissed = v),
              ),
          ],
        ),
        for (final (i, q) in widget.items.indexed)
          if (!_onlyMissed || !q.correct) _ReviewTile(index: i, q: q, skipped: q.yourAnswer.isEmpty),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.index, required this.q, required this.skipped});
  final int index;
  final ReviewItem q;
  final bool skipped;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (Color bg, Color fg, IconData icon) = q.correct
        ? (AppTokens.statusApprovedBg, AppTokens.statusApprovedFg, Icons.check_rounded)
        : skipped
            ? (AppTokens.disabledBg, AppTokens.text, Icons.remove_rounded)
            : (AppTokens.statusRejectedBg, AppTokens.statusRejectedFg, Icons.close_rounded);
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceS3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 28, height: 28, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Icon(icon, size: 18, color: fg)),
                const SizedBox(width: AppTokens.spaceS3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l.sQuestionN('${index + 1}')} · ${q.marks}', style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(q.text, style: const TextStyle(color: AppTokens.heading, fontSize: AppTokens.textSm, fontWeight: FontWeight.w700, height: 1.3)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceS2),
            _AnswerLine(label: l.sYourAnswer, text: skipped ? l.sNotAnswered : q.yourAnswer, good: q.correct),
            if (!q.correct) _AnswerLine(label: l.sCorrectAnswer, text: q.correctAnswer, good: true),
            if (q.explanation != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: AppTokens.spaceS2),
                padding: const EdgeInsets.all(AppTokens.spaceS2 + 2),
                decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
                child: Text(q.explanation!, style: const TextStyle(color: AppTokens.text, fontSize: AppTokens.textXs, height: 1.4)),
              ),
            if (q.explanationImageUrl != null) SolutionImage(url: q.explanationImageUrl!, label: l.sSolutionImage),
          ],
        ),
      ),
    );
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({required this.label, required this.text, required this.good});
  final String label;
  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: '$label: ', style: const TextStyle(color: AppTokens.textSecondary)),
          TextSpan(text: text, style: TextStyle(color: good ? AppTokens.text : AppTokens.errorText, fontWeight: FontWeight.w700)),
        ]),
        style: const TextStyle(fontSize: AppTokens.textSm),
      ),
    );
  }
}
