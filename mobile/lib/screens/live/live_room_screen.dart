import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livekit_client/livekit_client.dart' show VideoTrackRenderer, VideoViewFit;

import '../../core/theme/app_tokens.g.dart';
import '../../l10n/gen/app_localizations.dart';
import 'room_session.dart';

/// A LiveKit class inside the app (native room, so screen share works).
/// A student joins with mic and camera off; the host (teacher) joins with them on and can end the class for everyone.
/// What the router passes to the room (the route's `extra`).
class LiveRoomArgs {
  const LiveRoomArgs({required this.url, required this.token, required this.title, this.host = false});
  final String url;
  final String token;
  final String title;
  final bool host;
}

class LiveRoomScreen extends ConsumerStatefulWidget {
  const LiveRoomScreen({super.key, required this.url, required this.token, required this.title, this.host = false, this.onEnd});
  final String url;
  final String token;
  final String title;
  final bool host;

  /// Host only: ends the class for everyone (the API closes the room).
  final Future<void> Function()? onEnd;

  @override
  ConsumerState<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends ConsumerState<LiveRoomScreen> {
  late final RoomSession _session;
  bool _started = false;
  bool _left = false;
  int _seen = 0; // chat messages already read
  final _since = DateTime.now();
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _session = ref.read(roomSessionFactoryProvider)();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _join();
  }

  Future<void> _join() async {
    await _session.connect(widget.url, widget.token, publishMedia: widget.host);
    if (mounted) setState(() => _started = true);
  }

  Future<void> _leave() async {
    if (_left) return;
    _left = true;
    await _session.disconnect();
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _clock?.cancel();
    if (!_left) _session.disconnect();
    if (_session is ChangeNotifier) (_session as ChangeNotifier).dispose();
    super.dispose();
  }

  Future<void> _toggleShare(AppLocalizations l) async {
    // A refusal (the person did not allow screen capture) is not an error: the button just stays on "Share screen".
    await _session.setScreenShare(!_session.sharing, noticeTitle: l.liveSharingNoticeTitle, noticeText: l.liveSharingNoticeText);
  }

  Future<void> _end() async {
    await widget.onEnd?.call();
    await _leave();
  }

  void _openChat() {
    setState(() => _seen = _session.messages.length);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ChatSheet(session: _session),
    ).whenComplete(() {
      if (mounted) setState(() => _seen = _session.messages.length);
    });
  }

  String _elapsed() {
    final d = DateTime.now().difference(_since);
    String two(int n) => n.toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}' : '${two(d.inMinutes)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTokens.brandNavy,
      appBar: AppBar(
        backgroundColor: AppTokens.navBg,
        foregroundColor: AppTokens.navText,
        elevation: 0,
        title: ListenableBuilder(
          listenable: _session,
          builder: (_, _) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: AppTokens.textBase, fontWeight: FontWeight.w700)),
            Text('${_elapsed()} · ${l.liveParticipants(_session.tiles.where((t) => !t.isScreen).length)}', style: const TextStyle(fontSize: AppTokens.textXs, color: AppTokens.navTextMuted)),
          ]),
        ),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _leave),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: AppTokens.spaceS3),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS2, vertical: 4),
            decoration: BoxDecoration(color: AppTokens.error, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
            child: Text(AppLocalizations.of(context).liveBadge, style: TextStyle(color: AppTokens.textOnError, fontSize: AppTokens.textXs, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _session,
          builder: (context, _) {
            if (_session.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceS5),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(l.liveRoomFailed, textAlign: TextAlign.center, style: const TextStyle(color: AppTokens.surface)),
                    const SizedBox(height: AppTokens.spaceS4),
                    FilledButton(onPressed: _leave, child: Text(l.liveBack)),
                  ]),
                ),
              );
            }
            if (!_started || !_session.connected) {
              return Center(child: Text(l.liveConnecting, style: const TextStyle(color: AppTokens.surface)));
            }
            return Column(children: [
              Expanded(child: _Grid(tiles: _session.tiles)),
              _Controls(session: _session, host: widget.host, l: l, onFlip: _session.flipCamera, unread: (_session.messages.length - _seen).clamp(0, 99), onShare: () => _toggleShare(l), onChat: _openChat, onLeave: _leave, onEnd: _end),
            ]);
          },
        ),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.tiles});
  final List<RoomTile> tiles;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    // A shared screen (always first) takes the big spot; everyone else sits in a row under it.
    final screen = tiles.first.isScreen ? tiles.first : null;
    final rest = screen == null ? tiles : tiles.sublist(1);
    if (screen != null) {
      return Column(children: [
        Expanded(flex: 3, child: _Tile(tile: screen, fit: true)),
        if (rest.isNotEmpty)
          SizedBox(
            height: 120,
            child: ListView(scrollDirection: Axis.horizontal, children: [for (final t in rest) SizedBox(width: 160, child: _Tile(tile: t))]),
          ),
      ]);
    }
    // Two people (you and one other): the other fills the screen and you are a small self-view, like Meet and Zoom.
    if (rest.length == 2 && rest.any((t) => t.isLocal)) {
      final me = rest.firstWhere((t) => t.isLocal);
      final other = rest.firstWhere((t) => !t.isLocal);
      return Stack(children: [
        Positioned.fill(child: _Tile(tile: other)),
        Positioned(key: const ValueKey('self-view'), right: AppTokens.spaceS3, bottom: AppTokens.spaceS3, width: 104, height: 140, child: _Tile(tile: me)),
      ]);
    }
    if (rest.length == 1) return _Tile(tile: rest.first);
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth > c.maxHeight; // phone turned sideways
      final cols = wide ? (rest.length <= 4 ? 2 : 3) : 2;
      final rows = (rest.length / cols).ceil();
      return GridView.count(crossAxisCount: cols, childAspectRatio: (c.maxWidth / cols) / (c.maxHeight / rows), children: [for (final t in rest) _Tile(tile: t)]);
    });
  }
}

String _initial(String name) => name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();

class _Tile extends StatelessWidget {
  const _Tile({required this.tile, this.fit = false});
  final RoomTile tile;
  final bool fit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTokens.spaceS1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          // A green frame while the person is speaking.
          border: Border.all(color: tile.speaking ? AppTokens.success : AppTokens.navActiveBg, width: tile.speaking ? 3 : 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg - 1),
          child: Stack(fit: StackFit.expand, children: [
            const ColoredBox(color: AppTokens.navActiveBg),
            if (tile.video != null)
              VideoTrackRenderer(tile.video!, fit: fit ? VideoViewFit.contain : VideoViewFit.cover)
            else
              Center(
                child: CircleAvatar(
                  radius: 34,
                  backgroundColor: AppTokens.navActive,
                  child: Text(_initial(tile.name), style: const TextStyle(color: AppTokens.navText, fontSize: AppTokens.textXl, fontWeight: FontWeight.w800)),
                ),
              ),
            Positioned(
              left: AppTokens.spaceS2,
              bottom: AppTokens.spaceS2,
              right: AppTokens.spaceS2,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS2, vertical: 3),
                  decoration: BoxDecoration(color: AppTokens.backdrop, borderRadius: BorderRadius.circular(AppTokens.radiusPill)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (tile.isScreen) const Padding(padding: EdgeInsets.only(right: 4), child: Icon(Icons.screen_share, size: 14, color: AppTokens.navText)),
                    Flexible(child: Text(tile.isLocal ? '${tile.name} (${AppLocalizations.of(context).liveYou})' : tile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.navText, fontSize: AppTokens.textXs, fontWeight: FontWeight.w600))),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.session, required this.host, required this.l, required this.onShare, required this.onFlip, required this.unread, required this.onChat, required this.onLeave, required this.onEnd});
  final RoomSession session;
  final bool host;
  final AppLocalizations l;
  final VoidCallback onShare, onFlip, onChat, onLeave, onEnd;
  final int unread; // chat messages not read yet

  // A round button with its label under it. `on` = filled white (active); `danger` = red.
  Widget _btn(IconData icon, String label, VoidCallback onTap, {bool on = false, bool danger = false, int badge = 0}) {
    final bg = danger ? AppTokens.error : (on ? AppTokens.navText : AppTokens.navActiveBg);
    final fg = danger ? AppTokens.textOnError : (on ? AppTokens.navBg : AppTokens.navText);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceS1),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Badge(
              key: badge > 0 ? const ValueKey('chat-badge') : null,
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              backgroundColor: AppTokens.actionPrimary,
              textColor: AppTokens.actionPrimaryText,
              child: Container(width: 48, height: 48, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Icon(icon, color: fg)),
            ),
            const SizedBox(height: AppTokens.spaceS1),
            Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTokens.navTextMuted, fontSize: AppTokens.textXs)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS2, vertical: AppTokens.spaceS2),
      decoration: const BoxDecoration(color: AppTokens.navBg, border: Border(top: BorderSide(color: AppTokens.navActiveBg))),
      child: Row(children: [
        _btn(session.micOn ? Icons.mic : Icons.mic_off, l.liveMic, () => session.setMic(!session.micOn), on: session.micOn),
        _btn(session.camOn ? Icons.videocam : Icons.videocam_off, l.liveCamera, () => session.setCamera(!session.camOn), on: session.camOn),
        if (session.camOn) _btn(Icons.flip_camera_android, l.liveFlip, onFlip),
        _btn(session.sharing ? Icons.stop_screen_share : Icons.screen_share, session.sharing ? l.liveStopShare : l.liveShareScreen, onShare, on: session.sharing),
        _btn(Icons.chat_bubble_outline, l.liveChat, onChat, badge: unread),
        if (host) _btn(Icons.stop_circle_outlined, l.liveEndClass, onEnd, danger: true),
        _btn(Icons.call_end, l.liveLeave, onLeave, danger: true),
      ]),
    );
  }
}

class _ChatSheet extends StatefulWidget {
  const _ChatSheet({required this.session});
  final RoomSession session;
  @override
  State<_ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<_ChatSheet> {
  final _text = TextEditingController();

  Future<void> _send() async {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    _text.clear();
    await widget.session.sendChat(t);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: 360,
        child: Column(children: [
          Expanded(
            child: ListenableBuilder(
              listenable: widget.session,
              builder: (_, _) => ListView(padding: const EdgeInsets.all(AppTokens.spaceS3), children: [
                for (final m in widget.session.messages)
                  Align(
                    alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Column(crossAxisAlignment: m.mine ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
                      if (!m.mine && m.from.isNotEmpty) Text(m.from, style: const TextStyle(fontSize: AppTokens.textXs, fontWeight: FontWeight.w700)),
                      Text(m.text),
                      const SizedBox(height: AppTokens.spaceS2),
                    ]),
                  ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppTokens.spaceS2),
            child: Row(children: [
              Expanded(child: TextField(controller: _text, decoration: InputDecoration(hintText: l.liveChatHint), onSubmitted: (_) => _send())),
              IconButton(icon: const Icon(Icons.send), onPressed: _send),
            ]),
          ),
        ]),
      ),
    );
  }
}
