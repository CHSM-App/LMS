import 'package:flutter/foundation.dart';
import 'package:lms_app/screens/live/room_session.dart';

/// A RoomSession for widget tests: no WebRTC, it only records what the screen asked for.
class FakeRoomSession extends ChangeNotifier implements RoomSession {
  FakeRoomSession({this.connectError, this.screenShareAllowed = true});
  final Object? connectError;
  bool screenShareAllowed;

  bool? connectedWithMedia;
  bool disconnected = false;
  final calls = <String>[];

  @override
  List<RoomTile> tiles = const [RoomTile(id: 'a', name: 'Teacher')];
  @override
  List<ChatMessage> messages = [];
  @override
  bool micOn = false;
  @override
  bool camOn = false;
  @override
  bool sharing = false;
  @override
  bool connected = false;
  @override
  String? error;

  @override
  Future<void> connect(String url, String token, {required bool publishMedia}) async {
    connectedWithMedia = publishMedia;
    if (connectError != null) {
      error = connectError.toString();
    } else {
      connected = true;
      micOn = publishMedia;
      camOn = publishMedia;
    }
    notifyListeners();
  }

  @override
  Future<void> setMic(bool on) async {
    calls.add('mic:$on');
    micOn = on;
    notifyListeners();
  }

  @override
  Future<void> setCamera(bool on) async {
    calls.add('cam:$on');
    camOn = on;
    notifyListeners();
  }

  /// A message from someone else arrives.
  void receive(String from, String text) {
    messages = [...messages, ChatMessage(from: from, text: text, at: DateTime(2026), mine: false)];
    notifyListeners();
  }

  @override
  Future<void> flipCamera() async => calls.add('flip');

  @override
  Future<bool> setScreenShare(bool on, {String? noticeTitle, String? noticeText}) async {
    calls.add('share:$on');
    if (on && !screenShareAllowed) return false;
    sharing = on;
    notifyListeners();
    return true;
  }

  @override
  Future<void> sendChat(String text) async {
    calls.add('chat:$text');
    messages = [...messages, ChatMessage(from: 'Me', text: text, at: DateTime(2026), mine: true)];
    notifyListeners();
  }

  @override
  Future<void> disconnect() async {
    disconnected = true;
    connected = false;
  }
}
