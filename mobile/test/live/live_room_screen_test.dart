import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/theme/app_theme.dart';
import 'package:lms_app/l10n/gen/app_localizations.dart';
import 'package:lms_app/screens/live/live_room_screen.dart';
import 'package:lms_app/screens/live/room_session.dart';

import 'fake_room_session.dart';

Widget host(Widget home, FakeRoomSession s) => ProviderScope(
      overrides: [roomSessionFactoryProvider.overrideWithValue(() => s)],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (c) => Scaffold(body: Center(child: ElevatedButton(onPressed: () => Navigator.of(c).push(MaterialPageRoute(builder: (_) => home)), child: const Text('open'))))),
      ),
    );

Future<void> open(WidgetTester t, Widget room, FakeRoomSession s) async {
  await t.pumpWidget(host(room, s));
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('shows Mic, Camera, Share screen, Chat and Leave', (t) async {
    final s = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'Algebra'), s);
    for (final label in ['Mic', 'Camera', 'Share screen', 'Chat', 'Leave']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Algebra'), findsOneWidget);
  });

  testWidgets('a student joins with mic and camera off', (t) async {
    final student = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), student);
    expect(student.connectedWithMedia, isFalse);
  });

  testWidgets('the host joins with mic and camera on', (t) async {
    final teacher = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A', host: true), teacher);
    expect(teacher.connectedWithMedia, isTrue);
  });

  testWidgets('Share screen starts sharing and the button becomes Stop sharing', (t) async {
    final s = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    await t.tap(find.text('Share screen'));
    await t.pumpAndSettle();
    expect(s.calls, contains('share:true'));
    expect(find.text('Stop sharing'), findsOneWidget);
  });

  testWidgets('a denied screen-capture permission keeps the button on Share screen and shows no error', (t) async {
    final s = FakeRoomSession(screenShareAllowed: false);
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    await t.tap(find.text('Share screen'));
    await t.pumpAndSettle();
    expect(find.text('Share screen'), findsOneWidget);
    expect(find.text('Stop sharing'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a connection error shows the failed message and a Back button', (t) async {
    final s = FakeRoomSession(connectError: 'boom');
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    expect(find.text('Could not join the class. Please try again.'), findsOneWidget);
    await t.tap(find.text('Back'));
    await t.pumpAndSettle();
    expect(find.byType(LiveRoomScreen), findsNothing);
  });

  testWidgets('Leave disconnects and closes the room', (t) async {
    final s = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    await t.tap(find.text('Leave'));
    await t.pumpAndSettle();
    expect(s.disconnected, isTrue);
    expect(find.byType(LiveRoomScreen), findsNothing);
  });

  testWidgets('the host sees End class; it calls onEnd and closes, and a student does not see it', (t) async {
    var ended = 0;
    final s = FakeRoomSession();
    await open(t, LiveRoomScreen(url: 'wss://x', token: 't', title: 'A', host: true, onEnd: () async => ended++), s);
    await t.tap(find.text('End class'));
    await t.pumpAndSettle();
    expect(ended, 1);
    expect(find.byType(LiveRoomScreen), findsNothing);
    final student = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), student);
    expect(find.text('End class'), findsNothing);
  });

  testWidgets('Flip camera switches front and back, and only shows while the camera is on', (t) async {
    final s = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    expect(find.text('Flip'), findsNothing);
    await t.tap(find.text('Camera'));
    await t.pumpAndSettle();
    await t.tap(find.text('Flip'));
    await t.pumpAndSettle();
    expect(s.calls, contains('flip'));
  });

  testWidgets('the top bar shows how many people are in the class', (t) async {
    final s = FakeRoomSession()..tiles = const [RoomTile(id: 'a', name: 'Teacher'), RoomTile(id: 'b', name: 'Asha'), RoomTile(id: 'c', name: 'Me', isLocal: true)];
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    expect(find.textContaining('3 participants'), findsOneWidget);
  });

  testWidgets('with two people the other person fills the screen and you are a small self-view', (t) async {
    final s = FakeRoomSession()..tiles = const [RoomTile(id: 'a', name: 'Teacher'), RoomTile(id: 'c', name: 'Me', isLocal: true)];
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    expect(find.byKey(const ValueKey('self-view')), findsOneWidget);
    expect(find.text('Teacher'), findsOneWidget);
  });

  testWidgets('a new message shows an unread badge on Chat until the chat is opened', (t) async {
    final s = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    expect(find.byKey(const ValueKey('chat-badge')), findsNothing);
    s.receive('Teacher', 'hello class');
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-badge')), findsOneWidget);
    await t.tap(find.text('Chat'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-badge')), findsNothing);
  });

  testWidgets('chat opens, sends a message and shows it', (t) async {
    final s = FakeRoomSession();
    await open(t, const LiveRoomScreen(url: 'wss://x', token: 't', title: 'A'), s);
    await t.tap(find.text('Chat'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'hello');
    await t.tap(find.byIcon(Icons.send));
    await t.pumpAndSettle();
    expect(s.calls, contains('chat:hello'));
    expect(find.text('hello'), findsOneWidget);
  });
}
