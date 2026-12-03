import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_background/flutter_background.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' show Helper;
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';

/// One picture in the room: a person's camera, or a shared screen.
class RoomTile {
  const RoomTile({required this.id, required this.name, this.video, this.isScreen = false, this.isLocal = false, this.speaking = false});
  final String id;
  final String name;
  final VideoTrack? video; // null: camera off, show the name only
  final bool isScreen;
  final bool isLocal;
  final bool speaking; // talking right now: the tile gets a green frame
}

class ChatMessage {
  const ChatMessage({required this.from, required this.text, required this.at, required this.mine});
  final String from;
  final String text;
  final DateTime at;
  final bool mine;
}

/// What the room screen needs from LiveKit. The screen talks to this, so widget tests use a fake and never touch WebRTC.
abstract class RoomSession implements Listenable {
  List<RoomTile> get tiles;
  List<ChatMessage> get messages;
  bool get micOn;
  bool get camOn;
  bool get sharing;
  bool get connected;

  /// Set when joining or the connection failed (the screen shows the failed message).
  String? get error;

  /// A student joins with [publishMedia] false (mic and camera off); the host joins with it true.
  Future<void> connect(String url, String token, {required bool publishMedia});
  Future<void> setMic(bool on);
  Future<void> setCamera(bool on);

  /// Switches between the front and the back camera (phones).
  Future<void> flipCamera();

  /// Starts or stops screen share. Returns false when the person did not allow screen capture.
  Future<bool> setScreenShare(bool on, {String? noticeTitle, String? noticeText});
  Future<void> sendChat(String text);
  Future<void> disconnect();
}

final roomSessionFactoryProvider = Provider<RoomSession Function()>((ref) => () => LiveKitRoomSession());

const _chatTopic = 'lk.chat'; // the same topic the website's room uses

class LiveKitRoomSession extends ChangeNotifier implements RoomSession {
  final Room _room = Room(roomOptions: const RoomOptions(adaptiveStream: true, dynacast: true));
  EventsListener<RoomEvent>? _events;
  final List<ChatMessage> _messages = [];
  bool _connected = false;
  bool _sharing = false;
  String? _error;

  @override
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  @override
  bool get connected => _connected;
  @override
  bool get sharing => _sharing;
  @override
  String? get error => _error;
  @override
  bool get micOn => _room.localParticipant?.isMicrophoneEnabled() ?? false;
  @override
  bool get camOn => _room.localParticipant?.isCameraEnabled() ?? false;

  @override
  List<RoomTile> get tiles {
    final out = <RoomTile>[];
    final all = <Participant>[?_room.localParticipant, ..._room.remoteParticipants.values];
    // A shared screen goes first so it gets the big spot.
    for (final p in all) {
      for (final pub in p.videoTrackPublications) {
        if (pub.source == TrackSource.screenShareVideo && pub.track != null && !pub.muted) {
          out.add(RoomTile(id: '${p.sid}-screen', name: p.name.isEmpty ? p.identity : p.name, video: pub.track as VideoTrack?, isScreen: true, isLocal: p is LocalParticipant));
        }
      }
    }
    for (final p in all) {
      VideoTrack? cam;
      for (final pub in p.videoTrackPublications) {
        if (pub.source == TrackSource.camera && pub.track != null && !pub.muted) cam = pub.track as VideoTrack?;
      }
      out.add(RoomTile(id: p.sid, name: p.name.isEmpty ? p.identity : p.name, video: cam, isLocal: p is LocalParticipant, speaking: p.isSpeaking));
    }
    return out;
  }

  @override
  Future<void> connect(String url, String token, {required bool publishMedia}) async {
    try {
      if (publishMedia) await [Permission.microphone, Permission.camera].request();
      _events = _room.createListener()
        ..listen((_) => notifyListeners())
        ..on<RoomDisconnectedEvent>((_) {
          _connected = false;
          notifyListeners();
        });
      _room.registerTextStreamHandler(_chatTopic, (reader, identity) async {
        final text = await reader.readAll();
        final from = _room.remoteParticipants.values.where((p) => p.identity == identity).map((p) => p.name).firstOrNull;
        _messages.add(ChatMessage(from: (from == null || from.isEmpty) ? identity : from, text: text, at: DateTime.now(), mine: false));
        notifyListeners();
      });
      await _room.connect(url, token);
      _connected = true;
      if (publishMedia) {
        await _room.localParticipant?.setMicrophoneEnabled(true);
        await _room.localParticipant?.setCameraEnabled(true);
      }
    } catch (e) {
      debugPrint('LiveRoom connect failed: $e');
      _error = e.toString();
    }
    notifyListeners();
  }

  @override
  Future<void> setMic(bool on) async {
    await _room.localParticipant?.setMicrophoneEnabled(on);
    notifyListeners();
  }

  @override
  Future<void> setCamera(bool on) async {
    await _room.localParticipant?.setCameraEnabled(on);
    notifyListeners();
  }

  bool _backCamera = false;

  @override
  Future<void> flipCamera() async {
    final pub = _room.localParticipant?.videoTrackPublications.where((p) => p.source == TrackSource.camera).firstOrNull;
    final track = pub?.track;
    if (track == null) return;
    _backCamera = !_backCamera;
    await track.setCameraPosition(_backCamera ? CameraPosition.back : CameraPosition.front);
    notifyListeners();
  }

  @override
  Future<bool> setScreenShare(bool on, {String? noticeTitle, String? noticeText}) async {
    if (!on) {
      await _room.localParticipant?.setScreenShareEnabled(false);
      if (FlutterBackground.isBackgroundExecutionEnabled) await FlutterBackground.disableBackgroundExecution();
      _sharing = false;
      notifyListeners();
      return true;
    }
    // Android: ask for screen capture first, then run the media-projection foreground service, then share.
    if (!await Helper.requestCapturePermission()) return false;
    final ready = await FlutterBackground.initialize(
      androidConfig: FlutterBackgroundAndroidConfig(
        notificationTitle: noticeTitle ?? '',
        notificationText: noticeText ?? '',
        notificationImportance: AndroidNotificationImportance.normal,
        notificationIcon: const AndroidResource(name: 'ic_launcher', defType: 'mipmap'),
      ),
    );
    if (!ready || !await FlutterBackground.enableBackgroundExecution()) return false;
    await _room.localParticipant?.setScreenShareEnabled(true, captureScreenAudio: false);
    _sharing = true;
    notifyListeners();
    return true;
  }

  @override
  Future<void> sendChat(String text) async {
    await _room.localParticipant?.sendText(text, options: SendTextOptions(topic: _chatTopic));
    _messages.add(ChatMessage(from: '', text: text, at: DateTime.now(), mine: true));
    notifyListeners();
  }

  @override
  Future<void> disconnect() async {
    if (FlutterBackground.isBackgroundExecutionEnabled) await FlutterBackground.disableBackgroundExecution();
    _room.unregisterTextStreamHandler(_chatTopic);
    await _events?.dispose();
    await _room.disconnect();
    _connected = false;
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // LiveKit events can arrive after the screen closed
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_room.dispose());
    super.dispose();
  }
}
