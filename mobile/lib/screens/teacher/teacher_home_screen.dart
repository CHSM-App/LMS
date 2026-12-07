import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_tokens.g.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/app_chrome.dart';
import '../../presentation/providers/core_providers.dart';
import '../../presentation/providers/teacher_providers.dart';
import 'teacher_more_screen.dart';
import 'teacher_tabs.dart';

/// Teacher app: bottom tabs for daily work; the More tab holds the rest of the website's teacher menu.
class TeacherHomeScreen extends ConsumerStatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  ConsumerState<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends ConsumerState<TeacherHomeScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tab = ref.watch(teacherTabProvider);
    final titles = [l.dashboard, l.tRequests, l.tStudents, l.tClasses, l.sMore];
    const tabs = [DashboardTab(), RequestsTab(), StudentsTab(), ClassesTab(), TeacherMoreScreen()];
    final search = ref.watch(studentSearchProvider);
    final searchable = tab >= 1 && tab <= 3; // Requests, Students and Classes
    final searching = searchable && search != null;
    return Scaffold(
      appBar: AppBar(
        // Home shows the teacher's avatar and name (like the student app); the other tabs name themselves.
        title: tab == 0 ? AvatarTitle(name: ref.watch(sessionProvider).user?.name ?? l.appName) : Text(titles[tab]),
        actions: [
          if (searchable) _ExpandingSearch(open: searching, hint: l.tSearchHint),
          NotificationBell(tooltip: l.sNotifications, onPressed: () => context.push('/teacher/notifications')),
          const SizedBox(width: AppTokens.spaceS1),
        ],
      ),
      body: tabs[tab],
      bottomNavigationBar: RoundedNavBar(child: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) {
          ref.read(studentSearchProvider.notifier).state = null; // the search is shared by three tabs, so close it on switch
          ref.read(teacherTabProvider.notifier).state = i;
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.sHome),
          NavigationDestination(icon: const Icon(Icons.inbox_outlined), selectedIcon: const Icon(Icons.inbox_rounded), label: l.tRequests),
          NavigationDestination(icon: const Icon(Icons.people_outline), selectedIcon: const Icon(Icons.people_rounded), label: l.tStudents),
          NavigationDestination(icon: const Icon(Icons.videocam_outlined), selectedIcon: const Icon(Icons.videocam_rounded), label: l.tClasses),
          NavigationDestination(icon: const Icon(Icons.menu), selectedIcon: const Icon(Icons.menu_open_rounded), label: l.sMore),
        ],
      )),
    );
  }
}

/// App-bar search: a round icon that grows sideways into a full-width pill when tapped (and shrinks back on close).
class _ExpandingSearch extends ConsumerWidget {
  const _ExpandingSearch({required this.open, required this.hint});

  final bool open;
  final String hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(studentSearchProvider.notifier);
    // Room left of the bell (48) plus the app-bar gutters.
    final fullWidth = MediaQuery.sizeOf(context).width - 48 - AppTokens.spaceS3 * 2;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      width: open ? fullWidth : 40,
      height: 40,
      decoration: BoxDecoration(color: AppTokens.brandIce, borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (_, c) => Row(children: [
          SizedBox(
            width: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              tooltip: hint,
              icon: const Icon(Icons.search_rounded, color: AppTokens.heading),
              onPressed: () => notifier.state = open ? null : '',
            ),
          ),
          // The field only appears once the pill is wide enough, so it never overflows mid-animation.
          if (open && c.maxWidth > 140) ...[
            Expanded(
              child: TextField(
                autofocus: true,
                onChanged: (v) => notifier.state = v,
                decoration: InputDecoration(hintText: hint, isDense: true, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false),
              ),
            ),
            SizedBox(width: 40, child: IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => notifier.state = null)),
          ],
        ]),
      ),
    );
  }
}
