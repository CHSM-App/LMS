import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_tokens.g.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../presentation/providers/student_providers.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/course_card.dart';
import '../../widgets/skeleton.dart';

/// Course results under the app-bar search field (the same catalogue search as the Courses tab).
/// With nothing typed yet it lists the catalogue, so the page is never blank.
class StudentSearchResults extends ConsumerWidget {
  const StudentSearchResults({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final mine = ref.watch(myEnrollmentsProvider);
    return ref.watch(catalogProvider(query)).when(
          loading: () => const ListSkeleton(rows: 4),
          error: (e, _) => EmptyState(title: e.toString(), actionLabel: l.tryAgain, onAction: () => ref.invalidate(catalogProvider(query))),
          data: (courses) {
            if (courses.isEmpty) return EmptyState(title: l.pNoResults, body: l.pNoResultsHint, icon: Icons.search_off_rounded);
            return ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(top: AppTokens.spaceS2, bottom: AppTokens.spaceS6),
              itemCount: courses.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(AppTokens.spaceS4, 0, AppTokens.spaceS4, AppTokens.spaceS1),
                    child: Text(l.pResultCount(courses.length), style: const TextStyle(color: AppTokens.textSecondary, fontSize: AppTokens.textSm, fontWeight: FontWeight.w600)),
                  );
                }
                final c = courses[i - 1];
                return CourseTile(course: c, status: mine[c.slug]?.status, onTap: () => context.push('/courses/${c.slug}'));
              },
            );
          },
        );
  }
}
