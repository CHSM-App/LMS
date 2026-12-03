import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/theme/app_theme.dart';
import 'package:lms_app/data/models/teacher_models.dart';
import 'package:lms_app/data/repositories/teacher_repository.dart';
import 'package:lms_app/l10n/gen/app_localizations.dart';
import 'package:lms_app/presentation/providers/teacher_providers.dart';
import 'package:lms_app/screens/live/live_room_screen.dart';
import 'package:lms_app/screens/live/room_session.dart';
import 'package:lms_app/screens/student/widgets/common.dart';
import 'package:lms_app/screens/teacher/teacher_tabs.dart';

import '../live/fake_room_session.dart';

class _Repo implements TeacherRepository {
  _Repo(this.link);
  final String link;
  final started = <int>[];
  final ended = <int>[];
  @override
  Future<List<LiveClass>> liveClasses() async => [
        LiveClass(id: 7, topic: 'Algebra', courseTitle: 'Maths', startsAt: DateTime.now().add(const Duration(hours: 1)), status: 'scheduled', meetLink: link, courseId: 1),
      ];
  @override
  Future<({String url, String token})> startLiveClass(int id) async {
    started.add(id);
    return (url: 'wss://lk.example', token: 'host-jwt');
  }

  @override
  Future<void> endLiveClass(int id) async => ended.add(id);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Widget _app(_Repo repo, FakeRoomSession room, List<String> outside) => ProviderScope(
      overrides: [
        teacherRepositoryProvider.overrideWithValue(repo),
        roomSessionFactoryProvider.overrideWithValue(() => room),
        externalOpenerProvider.overrideWithValue((u) async => outside.add(u)),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: ClassesTab()),
      ),
    );

void main() {
  testWidgets('a class with a livekit: link shows Start class instead of Join', (t) async {
    await t.pumpWidget(_app(_Repo('livekit:lms-abc'), FakeRoomSession(), []));
    await t.pumpAndSettle();
    expect(find.text('Start class'), findsOneWidget);
    expect(find.text('Join'), findsNothing);
  });

  testWidgets('Start class calls the API and opens the room as host', (t) async {
    final repo = _Repo('livekit:lms-abc');
    final room = FakeRoomSession();
    await t.pumpWidget(_app(repo, room, []));
    await t.pumpAndSettle();
    await t.tap(find.text('Start class'));
    await t.pumpAndSettle();
    expect(repo.started, [7]);
    expect(find.byType(LiveRoomScreen), findsOneWidget);
    expect(room.connectedWithMedia, isTrue);
    expect(find.text('End class'), findsOneWidget);
  });

  testWidgets('End class calls the API once and closes the room', (t) async {
    final repo = _Repo('livekit:lms-abc');
    await t.pumpWidget(_app(repo, FakeRoomSession(), []));
    await t.pumpAndSettle();
    await t.tap(find.text('Start class'));
    await t.pumpAndSettle();
    await t.tap(find.text('End class'));
    await t.pumpAndSettle();
    expect(repo.ended, [7]);
    expect(find.byType(LiveRoomScreen), findsNothing);
  });

  testWidgets('a Meet link class still opens the link outside the app', (t) async {
    final outside = <String>[];
    await t.pumpWidget(_app(_Repo('https://meet.google.com/abc-defg-hij'), FakeRoomSession(), outside));
    await t.pumpAndSettle();
    expect(find.text('Join'), findsOneWidget);
    await t.tap(find.text('Join'));
    await t.pumpAndSettle();
    expect(outside, ['https://meet.google.com/abc-defg-hij']);
  });
}
