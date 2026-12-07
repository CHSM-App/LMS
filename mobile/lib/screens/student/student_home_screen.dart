import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../core/theme/app_tokens.g.dart';
import '../../presentation/providers/core_providers.dart';
import '../../presentation/providers/student_providers.dart';
import '../../widgets/app_chrome.dart';
import '../public/catalog_screen.dart';
import 'student_dashboard_screen.dart';
import 'student_exams_screen.dart';
import 'student_more_screens.dart';
import 'student_search.dart';

/// Student app shell: Home · Exams · Classes · Courses (the catalogue) · More (Doubts is inside More). Starts licence renewal and offline
/// progress sync (now, and whenever the phone comes back online).
class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  ConsumerState<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends ConsumerState<StudentHomeScreen> {
  late int _tab = widget.initialTab.clamp(0, 4);

  // App-bar search: the field replaces the title, and course results cover the page until it is closed.
  final _searchCtl = TextEditingController();
  Timer? _debounce;
  bool _searching = false;
  String _q = '';
  final _filter = ValueNotifier<CatalogFilterAction?>(null); // filled by the Courses tab

  @override
  void dispose() {
    _filter.dispose();
    _debounce?.cancel();
    _searchCtl.dispose();
    super.dispose();
  }

  void _onTyping(String v) {
    setState(() {}); // shows or hides the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => setState(() => _q = v.trim()));
  }

  void _closeSearch() {
    _debounce?.cancel();
    _searchCtl.clear();
    setState(() {
      _searching = false;
      _q = '';
    });
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(offlineSyncProvider).start());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final titles = [l.dashboard, l.sExams, l.sLiveClasses, l.pCourses, l.sMore];
    return PopScope(
      // System Back closes the search first, instead of leaving the app.
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: Scaffold(
      appBar: AppBar(
        // Home shows the student's avatar and name; the other tabs name themselves.
        title: _tab == 0 ? AvatarTitle(name: ref.watch(sessionProvider).user?.name ?? l.appName) : Text(titles[_tab]),
        actions: [
          // Only Exams and Courses have something to search; Home, Classes and More show no icon.
          // The pill grows sideways in the app bar, so the bell stays visible.
          if (_tab == 1 || _tab == 3)
            ExpandingSearch(
              open: _searching,
              hint: _tab == 1 ? l.sSearchExams : l.pSearch,
              controller: _searchCtl,
              onChanged: _onTyping,
              onSubmitted: (v) {
                _debounce?.cancel();
                setState(() => _q = v.trim());
              },
              onOpen: () => setState(() => _searching = true),
              onClose: _closeSearch,
              // Leave room for the bell (48) and, on Courses, the filter button (40 + 4 gap) when there is one.
              reservedWidth: _tab == 3 && _filter.value != null ? 92 : 48,
            ),
          // Courses: filter sits right after search, before the bell.
          if (_tab == 3)
            ValueListenableBuilder<CatalogFilterAction?>(
              valueListenable: _filter,
              builder: (_, f, _) => f == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(left: AppTokens.spaceS1),
                      child: Badge(
                        isLabelVisible: f.active > 0,
                        backgroundColor: AppTokens.actionPrimary,
                        textColor: AppTokens.actionPrimaryText,
                        label: Text('${f.active}'),
                        child: IconButton.filled(
                          tooltip: l.fFilters,
                          style: IconButton.styleFrom(backgroundColor: AppTokens.brandNavy, foregroundColor: AppTokens.brandWhite, minimumSize: const Size(40, 40), fixedSize: const Size(40, 40)),
                          icon: const Icon(Icons.tune_rounded, size: 22),
                          onPressed: f.open,
                        ),
                      ),
                    ),
            ),
          NotificationBell(tooltip: l.sNotifications, onPressed: () => context.push('/student/notifications')),
          const SizedBox(width: AppTokens.spaceS1),
        ],
      ),
      body: Stack(
        children: [
          IndexedStack(
            index: _tab,
            children: [
              StudentDashboardScreen(onOpenClasses: () => setState(() => _tab = 2), onOpenExams: () => setState(() => _tab = 1)),
              // Exams filter in place; Courses shows search results over itself.
              StudentExamsScreen(query: _tab == 1 ? _q : ''),
              const StudentLiveClassesScreen(),
              CatalogScreen(embedded: true, filterAction: _filter),
              const StudentMoreScreen(),
            ],
          ),
          if (_searching && _tab == 3) Positioned.fill(child: ColoredBox(color: AppTokens.bgPage, child: StudentSearchResults(query: _q))),
        ],
      ),
      bottomNavigationBar: RoundedNavBar(child: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (_searching) _closeSearch();
          setState(() => _tab = i);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.sHome),
          NavigationDestination(icon: const Icon(Icons.quiz_outlined), selectedIcon: const Icon(Icons.quiz_rounded), label: l.sExams),
          NavigationDestination(icon: const Icon(Icons.videocam_outlined), selectedIcon: const Icon(Icons.videocam_rounded), label: l.sClasses),
          NavigationDestination(icon: const Icon(Icons.search), selectedIcon: const Icon(Icons.search), label: l.pCourses),
          NavigationDestination(icon: const Icon(Icons.menu),selectedIcon: const Icon(Icons.menu_open_rounded), label: l.sMore),
        ],
      )),
      ),
    );
  }
}
