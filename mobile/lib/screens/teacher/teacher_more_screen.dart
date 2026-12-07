import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_tokens.g.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/core_providers.dart';
import '../../widgets/logout_dialog.dart';
import 'courses_screen.dart';
import 'exams_screen.dart';
import 'programs_screen.dart';
import 'question_bank_screen.dart';
import 'teacher_profile_screen.dart';
import 'teacher_tabs.dart' show DoubtsTab;

/// The "More" tab: every teacher section that is not a bottom tab, plus profile, account and log out.
class TeacherMoreScreen extends ConsumerWidget {
  const TeacherMoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(sessionProvider).user;
    final name = user?.name ?? '';
    void open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

    Widget item(IconData icon, Color tint, String label, VoidCallback onTap, {bool danger = false}) => InkWell(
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
              if (!danger) const Icon(Icons.chevron_right_rounded, color: AppTokens.textSecondary),
            ]),
          ),
        );
    Widget section(String title, List<Widget> items) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: AppTokens.spaceS4, bottom: AppTokens.spaceS1),
            child: Text(title.toUpperCase(), style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textXs, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
          ),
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
        ]);

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, AppTokens.spaceS3, AppTokens.spaceS4, AppTokens.spaceS5),
      children: [
        // Header card: tap opens the public profile.
        Material(
          color: AppTokens.brandNavy,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg + 4),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg + 4),
            onTap: () => open(const TeacherProfileScreen()),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceS4),
              child: Row(children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTokens.actionPrimary,
                  child: Text(name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase(), style: const TextStyle(color: AppTokens.actionPrimaryText, fontSize: AppTokens.textLg, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: AppTokens.spaceS3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.navText, fontSize: AppTokens.textMd, fontWeight: FontWeight.w800)),
                    if (user != null && user.mobile.isNotEmpty) Text(user.mobile, style: const TextStyle(color: AppTokens.navTextMuted, fontSize: AppTokens.textSm)),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppTokens.navText),
              ]),
            ),
          ),
        ),
        section(l.tMoreMenu, [
          item(Icons.menu_book_rounded, AppTokens.brandBlue, l.tCourses, () => open(const CoursesScreen())),
          item(Icons.checklist_rounded, AppTokens.brandLime, l.tQBank, () => open(const QuestionBankScreen())),
          item(Icons.assignment_outlined, AppTokens.brandOrange, l.tExams, () => open(const ExamsScreen())),
          item(Icons.calendar_month_rounded, AppTokens.brandBlue, l.tPrograms, () => open(const ProgramsScreen())),
          item(Icons.help_rounded, AppTokens.brandOrange, l.tDoubts, () => open(Scaffold(appBar: AppBar(title: Text(l.tDoubts)), body: const DoubtsTab()))),
        ]),
        section(l.mSecSettings, [
          item(Icons.badge_outlined, AppTokens.brandBlue, l.tProfile, () => open(const TeacherProfileScreen())),
          item(Icons.manage_accounts_rounded, AppTokens.brandNavy, l.account, () => context.push('/account')),
        ]),
        const SizedBox(height: AppTokens.spaceS3),
        const Divider(height: 1),
        item(Icons.logout_rounded, AppTokens.errorText, l.logout, () => confirmLogout(context, ref), danger: true),
      ],
    );
  }
}
