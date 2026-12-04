import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lms_app/core/push/push_registrar.dart';
import 'package:lms_app/core/theme/app_theme.dart';
import 'package:lms_app/data/models/student_models.dart';
import 'package:lms_app/l10n/gen/app_localizations.dart';
import 'package:lms_app/presentation/providers/student_providers.dart';
import 'package:lms_app/screens/student/student_more_screens.dart';

import 'fake_student_repo.dart';

class _Repo extends FakeStudentRepo {
  _Repo({this.link});
  final String? link;
  final pages = <int>[];
  final read = <int>[];
  final deleted = <int>[];
  // 25 notifications, newest first: ids 25..1, all today, all unread.
  late final all = [for (var i = 25; i >= 1; i--) AppNotification(id: i, title: 'Note $i', message: 'm', createdAt: DateTime.now().subtract(Duration(minutes: 25 - i)), link: link)];

  @override
  Future<NotificationPage> notificationsPage(int page) async {
    pages.add(page);
    return NotificationPage(all.skip((page - 1) * 20).take(20).toList(), all.length);
  }

  @override
  Future<int> unreadCount() async => all.length;

  @override
  Future<void> markRead(int id) async => read.add(id);

  @override
  Future<void> deleteNotification(int id) async => deleted.add(id);
}

Widget _app(_Repo repo) => ProviderScope(
      overrides: [studentRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NotificationsScreen(),
      ),
    );

// The screen inside a real router, so a tap can be followed to the page it opens.
Widget _routed(_Repo repo) => ProviderScope(
      overrides: [studentRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, _) => const NotificationsScreen()),
          GoRoute(path: '/student', builder: (_, _) => const Scaffold(body: Text('HOME PAGE'))),
          GoRoute(path: '/student/doubts', builder: (_, _) => const Scaffold(body: Text('DOUBTS PAGE'))),
        ]),
      ),
    );

void main() {
  testWidgets('loads 20, then the next page when scrolled to the bottom', (tester) async {
    final repo = _Repo();
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    expect(repo.pages, [1]);
    expect(find.text('Note 25'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(repo.pages, [1, 2]);
  });

  testWidgets('tapping an unread notification marks it read', (tester) async {
    final repo = _Repo();
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Note 25'));
    await tester.pump();
    expect(repo.read, [25]);
  });

  test('links map to app routes; unknown and teacher links do not', () {
    expect(appRouteFor('/student/exams'), '/student?tab=1');
    expect(appRouteFor('/student/doubts'), '/student/doubts');
    expect(appRouteFor('/student/live-classes'), '/student?tab=2');
    expect(appRouteFor('/student/courses/3?lesson=9'), '/student/courses/3?lesson=9');
    expect(appRouteFor('/teacher/requests'), isNull);
    expect(appRouteFor(null), isNull);
  });

  testWidgets('tapping a doubt notification opens the doubts page', (tester) async {
    final repo = _Repo(link: '/student/doubts');
    await tester.pumpWidget(_routed(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Note 25'));
    await tester.pumpAndSettle();
    expect(find.text('DOUBTS PAGE'), findsOneWidget);
    expect(repo.read, [25]);
  });

  testWidgets('tapping an enrolment notification goes to the student home', (tester) async {
    await tester.pumpWidget(_routed(_Repo(link: '/student')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Note 25'));
    await tester.pumpAndSettle();
    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  testWidgets('swiping a notification away deletes it', (tester) async {
    final repo = _Repo();
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Note 25'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(repo.deleted, [25]);
    expect(find.text('Note 25'), findsNothing);
    expect(find.text('Note 24'), findsOneWidget);
  });
}
