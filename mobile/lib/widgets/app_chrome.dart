import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.g.dart';
import '../presentation/providers/student_providers.dart';

/// The orange logo square, as on the website's sidebar.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: AppTokens.actionPrimary, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
        child: Icon(Icons.school_rounded, color: AppTokens.actionPrimaryText, size: size * 0.62),
      ),
    );
  }
}

/// Logo and app name for the Home tab's app bar.
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandMark(size: 32),
        const SizedBox(width: AppTokens.spaceS2),
        Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

/// Round avatar (first letter of the name) with the person's name beside it, for the Home app bar.
class AvatarTitle extends StatelessWidget {
  const AvatarTitle({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '' : trimmed.characters.first.toUpperCase();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 16,
            backgroundColor: AppTokens.actionPrimary,
            child: initial.isEmpty
                ? Icon(Icons.person_rounded, color: AppTokens.actionPrimaryText, size: 18)
                : Text(initial, style: TextStyle(color: AppTokens.actionPrimaryText, fontWeight: FontWeight.w800, fontSize: AppTokens.textSm)),
          ),
        ),
        const SizedBox(width: AppTokens.spaceS2),
        Flexible(child: Text(trimmed, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

/// Bell with a small orange dot (and count) when there are unread notifications.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key, required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: unread > 0,
        backgroundColor: AppTokens.actionPrimary,
        textColor: AppTokens.actionPrimaryText,
        label: Text(unread > 9 ? '9+' : '$unread'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// Wraps a [NavigationBar] as a floating rounded pill with a soft shadow, clear of the screen edges.
class RoundedNavBar extends StatelessWidget {
  const RoundedNavBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.spaceS3, 0, AppTokens.spaceS3, AppTokens.spaceS2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTokens.navBg,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg + 12),
            boxShadow: const [BoxShadow(color: AppTokens.shadow, blurRadius: 24, offset: Offset(0, 8))],
          ),
          // The pill already sits above the system inset, so the bar must not add it again.
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg + 12),
            child: MediaQuery.removePadding(context: context, removeBottom: true, child: child),
          ),
        ),
      ),
    );
  }
}

/// App-bar search: a round search button that grows sideways into a full-width pill when tapped (and shrinks back on close),
/// so the bell beside it stays visible. [reservedWidth] is the room to leave on the right (the bell is 48).
class ExpandingSearch extends StatelessWidget {
  const ExpandingSearch({
    super.key,
    required this.open,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.onOpen,
    required this.onClose,
    this.onSubmitted,
    this.reservedWidth = 48,
  });

  final bool open;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final double reservedWidth;

  @override
  Widget build(BuildContext context) {
    final fullWidth = MediaQuery.sizeOf(context).width - reservedWidth - AppTokens.spaceS3 * 2;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      width: open ? fullWidth : 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppTokens.brandIce,
        borderRadius: BorderRadius.circular(20),
        border: open ? Border.all(color: AppTokens.focus, width: 1.5) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (_, c) => Row(children: [
          SizedBox(
            width: 40,
            child: IconButton(padding: EdgeInsets.zero, tooltip: hint, icon: const Icon(Icons.search_rounded, color: AppTokens.heading), onPressed: open ? null : onOpen),
          ),
          // The field only appears once the pill is wide enough, so it never overflows mid-animation.
          if (open && c.maxWidth > 140) ...[
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                style: const TextStyle(fontWeight: FontWeight.w600),
                decoration: InputDecoration(hintText: hint, isDense: true, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false),
              ),
            ),
            SizedBox(width: 40, child: IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.close_rounded, size: 20), onPressed: onClose)),
          ],
        ]),
      ),
    );
  }
}
