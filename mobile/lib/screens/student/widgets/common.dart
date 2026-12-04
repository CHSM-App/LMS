import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../live/live_room_screen.dart';
import '../../../app_router.dart';
import '../../../core/theme/app_tokens.g.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../presentation/providers/student_providers.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/skeleton.dart';

/// Spinner / error-with-retry / data for a FutureProvider value.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.builder, this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return value.when(
      data: builder,
      loading: () => const ListSkeleton(),
      error: (e, _) => EmptyState(title: e.toString(), actionLabel: onRetry == null ? null : l.tryAgain, onAction: onRetry),
    );
  }
}

String formatDate(BuildContext context, DateTime d) => DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(d.toLocal());
String formatDateTime(BuildContext context, DateTime d) => DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_jm().format(d.toLocal());

String formatBytes(int bytes) {
  const mb = 1024 * 1024;
  if (bytes >= 1024 * mb) return '${(bytes / (1024 * mb)).toStringAsFixed(1)} GB';
  return '${(bytes / mb).round()} MB';
}

/// Opens Meet links, notes and outside videos in the browser / Meet app.
Future<void> openExternal(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// Opens a URL outside the app; overridden in tests.
final externalOpenerProvider = Provider<Future<void> Function(String url)>((ref) => openExternal);

/// Opens a LiveKit class (the website's live room page) inside the app; overridden in tests.
final liveRoomOpenerProvider = Provider<Future<void> Function(LiveRoomArgs args)>((ref) => (args) async {
      ref.read(routerProvider).push('/student/live-room', extra: args);
    });

/// Join: marks the student present (automatic attendance), then opens Meet.
/// Meet opens even if marking fails (e.g. a network drop), so the student is never blocked.
Future<void> joinLiveClass(WidgetRef ref, int? liveClassId, String meetLink, {String title = ''}) async {
  Map<String, dynamic> answer = const {};
  if (liveClassId != null) {
    try {
      answer = await ref.read(studentRepositoryProvider).joinLiveClass(liveClassId);
    } catch (_) {}
  }
  // A LiveKit class has no outside link ("livekit:lms-..."): the room opens on the website with the token from the API.
  final lk = answer['livekit'];
  if (lk is Map && lk['url'] is String && lk['token'] is String) {
    await ref.read(liveRoomOpenerProvider)(LiveRoomArgs(url: lk['url'] as String, token: lk['token'] as String, title: title));
    return;
  }
  if (meetLink.startsWith('livekit:')) return; // no token (setup problem or no network): never open a link no app can handle
  await ref.read(externalOpenerProvider)(meetLink);
}

/// Notes open in an in-app browser tab (no download/share controls of ours).
Future<void> openInApp(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppTokens.spaceS6, bottom: AppTokens.spaceS3),
        child: Semantics(
          header: true,
          child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTokens.heading, fontWeight: FontWeight.w800)),
        ),
      );
}

/// Join shows only when [meetLink] is set, which the API does only in the join window
/// (10 min before start until the end). Before that the tile says when Join opens.
class LiveClassTile extends ConsumerWidget {
  const LiveClassTile({super.key, this.liveClassId, required this.topic, required this.subtitle, required this.meetLink, this.waitingForLink = false, this.ended = false, this.onWatch, this.when, this.attended});
  final int? liveClassId;

  /// Optional date/time line and (past classes) attendance, shown as a chip row under the subtitle.
  final String? when;
  final bool? attended;
  final String topic;
  final String subtitle;
  final String? meetLink;

  /// Class time, but the teacher has not added the Meet link yet.
  final bool waitingForLink;
  final bool ended;
  /// Past class with a recording: opens it.
  final VoidCallback? onWatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final link = meetLink;
    final statusText = ended ? l.sLiveEnded : waitingForLink ? l.sLiveWaitingForLink : l.sLiveJoinSoon;
    final present = attended;
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceS2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS3, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CoverBadge(size: 44, icon: Icons.videocam_rounded),
            const SizedBox(width: AppTokens.spaceS3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title on the left, status pills side by side on the right.
                  SizedBox(width: double.infinity, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: Text(topic, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: AppTokens.textBase, fontWeight: FontWeight.w800, color: AppTokens.heading, height: 1.25))),
                    if ((onWatch == null && link == null) || present != null) ...[
                      const SizedBox(width: AppTokens.spaceS2),
                      if (onWatch == null && link == null) ConstrainedBox(constraints: const BoxConstraints(maxWidth: 104), child: _pill(statusText, AppTokens.error, AppTokens.errorText)),
                      if (present != null) ...[
                        const SizedBox(width: 6),
                        _pill(present ? l.sPresent : l.sAbsent, present ? AppTokens.success : AppTokens.error, present ? _greenText : AppTokens.errorText, icon: present ? Icons.check_circle_rounded : Icons.cancel_rounded),
                      ],
                    ],
                  ])),
                  const SizedBox(height: 2),
                  Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: AppTokens.textSm, color: AppTokens.textSecondary)),
                  if (when != null) ...[
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.calendar_today_outlined, size: 13, color: AppTokens.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(child: Text(when!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: AppTokens.textXs, color: AppTokens.textSecondary))),
                    ]),
                  ],
                  if (onWatch != null || link != null) ...[
                    const SizedBox(height: AppTokens.spaceS2),
                    if (onWatch != null)
                      AppButton(label: l.sWatchRecording, variant: AppButtonVariant.compact, onPressed: onWatch)
                    else
                      AppButton(label: l.join, variant: AppButtonVariant.compact, onPressed: () => joinLiveClass(ref, liveClassId, link!, title: topic)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Readable green for text: the success token darkened with the brand navy (no token for dark green).
  static final Color _greenText = Color.lerp(AppTokens.success, AppTokens.brandNavy, 0.45)!;

  static Widget _pill(String text, Color tint, Color fg, {IconData? icon}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: tint.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999), border: Border.all(color: tint.withValues(alpha: 0.4))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Flexible(child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: AppTokens.textXs, fontWeight: FontWeight.w700, color: fg))),
        ]),
      );
}

/// Photo of a worked solution (e.g. a maths sum solved on paper), shown with the explanation.
/// The whole photo is kept (no cropping); if it fails to load, nothing is shown.
class SolutionImage extends StatelessWidget {
  const SolutionImage({super.key, required this.url, required this.label});
  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.spaceS2),
      child: Semantics(
        label: label,
        image: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 480),
            child: Image.network(url, fit: BoxFit.contain, excludeFromSemantics: true, errorBuilder: (_, _, _) => const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}
