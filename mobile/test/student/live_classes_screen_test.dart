import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/theme/app_theme.dart';
import 'package:lms_app/data/models/student_models.dart';
import 'package:lms_app/l10n/gen/app_localizations.dart';
import 'package:lms_app/presentation/providers/student_providers.dart';
import 'package:lms_app/screens/student/student_more_screens.dart';

import 'fake_student_repo.dart';

class _Repo extends FakeStudentRepo {
  final past = [
    LiveClassItem(id: 9, topic: 'Yesterday algebra', course: 'Maths', startsAt: DateTime.utc(2026, 6, 14, 12), stage: 'recorded', courseId: 3, contentId: 7, attended: true),
    LiveClassItem(id: 8, topic: 'Old geometry', course: 'Maths', startsAt: DateTime.utc(2026, 6, 10, 12), stage: 'ended', courseId: 3, attended: false),
  ];

  @override
  Future<List<LiveClassItem>> liveClasses({bool past = false}) async => past ? this.past : const [];
}

void main() {
  testWidgets('with nothing upcoming it opens on Past with attendance and a Watch button only for recorded classes', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [studentRepositoryProvider.overrideWithValue(_Repo())],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: StudentLiveClassesScreen()),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Yesterday algebra'), findsOneWidget);
    expect(find.textContaining('Present'), findsOneWidget);
    expect(find.textContaining('Absent'), findsOneWidget);
    expect(find.text('Watch recording'), findsOneWidget); // only the recorded one

    await tester.tap(find.text('Upcoming'));
    await tester.pumpAndSettle();
    expect(find.text('No upcoming live classes'), findsOneWidget);
  });
}
