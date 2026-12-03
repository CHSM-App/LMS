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

  @override
  void initState() {
    super.initState();
    _session = ref.read(roomSessionFactoryProvider)();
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ChatSheet(session: _session),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTokens.brandNavy,
      appBar: AppBar(title: Text(widget.title), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _leave)),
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
              _Controls(session: _session, host: widget.host, l: l, onShare: () => _toggleShare(l), onChat: _openChat, onLeave: _leave, onEnd: _end),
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
        if (rest.isNotEmpty) SizedBox(height: 110, child: ListView(scrollDirection: Axis.horizontal, children: [for (final t in rest) SizedBox(width: 150, child: _Tile(tile: t))])),
      ]);
    }
    return GridView.count(crossAxisCount: rest.length <= 1 ? 1 : 2, children: [for (final t in rest) _Tile(tile: t)]);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.tile, this.fit = false});
  final RoomTile tile;
  final bool fit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTokens.spaceS1),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Stack(fit: StackFit.expand, children: [
          const ColoredBox(color: AppTokens.text),
          if (tile.video != null)
            VideoTrackRenderer(tile.video!, fit: fit ? VideoViewFit.contain : VideoViewFit.cover)
          else
            const Center(child: Icon(Icons.person, size: 56, color: AppTokens.surface)),
          Positioned(left: AppTokens.spaceS2, bottom: AppTokens.spaceS2, child: Text(tile.name, style: const TextStyle(color: AppTokens.surface, fontSize: AppTokens.textXs))),
        ]),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.session, required this.host, required this.l, required this.onShare, required this.onChat, required this.onLeave, required this.onEnd});
  final RoomSession session;
  final bool host;
  final AppLocalizations l;
  final VoidCallback onShare, onChat, onLeave, onEnd;

  Widget _btn(IconData icon, String label, VoidCallback onTap, {bool active = false, bool danger = false}) {
    final color = danger ? AppTokens.error : (active ? AppTokens.surface : AppTokens.brandIce);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceS2),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: color),
            const SizedBox(height: AppTokens.spaceS1),
            Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: AppTokens.textXs)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _btn(session.micOn ? Icons.mic : Icons.mic_off, l.liveMic, () => session.setMic(!session.micOn), active: session.micOn),
      _btn(session.camOn ? Icons.videocam : Icons.videocam_off, l.liveCamera, () => session.setCamera(!session.camOn), active: session.camOn),
      _btn(Icons.screen_share, session.sharing ? l.liveStopShare : l.liveShareScreen, onShare, active: session.sharing),
      _btn(Icons.chat_bubble_outline, l.liveChat, onChat),
      if (host) _btn(Icons.stop_circle_outlined, l.liveEndClass, onEnd, danger: true),
      _btn(Icons.logout, l.liveLeave, onLeave, danger: true),
    ]);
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
