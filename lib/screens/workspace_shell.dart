import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';
import '../widgets/command_search_sheet.dart';
import '../widgets/study_sheet.dart';
import 'achievements_screen.dart';
import 'analytics_screen.dart';
import 'auth_screen.dart';
import 'course_detail_screen.dart';
import 'courses_screen.dart';
import 'dashboard_screen.dart';
import 'notes_screen.dart';
import 'planner_screen.dart';
import 'projects_screen.dart';
import 'revision_screen.dart';
import 'roadmap_screen.dart';
import 'settings_screen.dart';
import 'study_together_screen.dart';

class WorkspaceShell extends StatefulWidget {
  const WorkspaceShell({
    super.key,
    required this.controller,
    required this.onOpenAuth,
  });

  final NeuroBloomController controller;
  final void Function(AuthMode mode) onOpenAuth;

  @override
  State<WorkspaceShell> createState() => _WorkspaceShellState();
}

class _WorkspaceShellState extends State<WorkspaceShell> {
  String _section = 'dashboard';
  String _coursesPhase = 'all';

  static const _primaryBottomSlugs = [
    'dashboard',
    'roadmap',
    'courses',
    'planner',
    'study-together',
  ];

  void _navigateSection(String slug, {String phase = 'all'}) {
    setState(() {
      _section = slug;
      if (slug == 'courses') {
        _coursesPhase = phase;
      }
    });
  }

  void _openCourse(String courseId) {
    final course = widget.controller.catalog?.courses
        .where((c) => c.id == courseId)
        .firstOrNull;
    if (course == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => ListenableBuilder(
          listenable: widget.controller,
          builder: (ctx, _) => CourseDetailScreen(
            controller: widget.controller,
            course: course,
            onBack: () => Navigator.of(ctx).pop(),
          ),
        ),
      ),
    );
  }

  void _showNotifications() {
    final snap = widget.controller.snapshot;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: SakuraColors.canvas,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notifications', style: sakuraDisplayStyle(fontSize: 20)),
            const SizedBox(height: 12),
            if (snap.activities.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Your learning activity will appear here.',
                  style: TextStyle(color: SakuraColors.muted),
                ),
              )
            else
              ...snap.activities.take(6).map(
                    (a) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const SakuraBlossomGlyph(size: 18),
                      title: Text(a.label, style: const TextStyle(fontSize: 13.5)),
                      subtitle: Text(
                        dateLabel(a.createdAt),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final ctrl = widget.controller;
    return switch (_section) {
      'dashboard' => DashboardScreen(
          controller: ctrl,
          onNavigateSection: (s) => _navigateSection(s),
          onOpenCourse: _openCourse,
          onOpenCoursesByPhase: (phase) =>
              _navigateSection('courses', phase: phase),
          onOpenSignUp: () => widget.onOpenAuth(AuthMode.signUp),
        ),
      'roadmap' => RoadmapScreen(
          controller: ctrl,
          onOpenCourse: _openCourse,
          onOpenPhase: (phase) => _navigateSection('courses', phase: phase),
        ),
      'courses' => CoursesScreen(
          controller: ctrl,
          onOpenCourse: _openCourse,
          initialPhase: _coursesPhase,
        ),
      'planner' => PlannerScreen(
          controller: ctrl,
          onOpenCourse: _openCourse,
        ),
      'revision' => RevisionScreen(controller: ctrl),
      'projects' => ProjectsScreen(controller: ctrl),
      'study-together' => StudyTogetherScreen(
          controller: ctrl,
          onOpenSignUp: () => widget.onOpenAuth(AuthMode.signUp),
        ),
      'analytics' => AnalyticsScreen(controller: ctrl),
      'achievements' => AchievementsScreen(controller: ctrl),
      'notes' => NotesScreen(controller: ctrl),
      'settings' => SettingsScreen(
          controller: ctrl,
          onOpenSignUp: () => widget.onOpenAuth(AuthMode.signUp),
          onOpenResetPassword: () => widget.onOpenAuth(AuthMode.resetPassword),
        ),
      _ => DashboardScreen(
          controller: ctrl,
          onNavigateSection: (s) => _navigateSection(s),
          onOpenCourse: _openCourse,
          onOpenCoursesByPhase: (phase) =>
              _navigateSection('courses', phase: phase),
          onOpenSignUp: () => widget.onOpenAuth(AuthMode.signUp),
        ),
    };
  }

  Widget _buildSidebarContent({bool inDrawer = false}) {
    final ctrl = widget.controller;
    final stats = ctrl.stats;
    final groups = ['YOUR SPACE', 'GROW TOGETHER', 'PERSONAL'];

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 16, 16),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFCE8F0), SakuraColors.lavender],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white),
                  ),
                  child: const Center(child: SakuraBlossomGlyph(size: 19)),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('NeuroBloom', style: sakuraDisplayStyle(fontSize: 20)),
                    Text(
                      ctrl.isPreview ? 'Guest preview' : 'Learning workspace',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: SakuraColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final group in groups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                    child: Text(
                      group,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: SakuraColors.secondary,
                      ),
                    ),
                  ),
                  ...allDestinations
                      .where((d) => d.group == group)
                      .map((item) {
                    final selected = _section == item.slug;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: selected
                            ? SakuraColors.roseSoft.withValues(alpha: 0.9)
                            : null,
                        leading: Icon(
                          item.icon,
                          size: 20,
                          color: selected
                              ? SakuraColors.rose
                              : SakuraColors.muted,
                        ),
                        title: Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? SakuraColors.rose
                                : SakuraColors.plum,
                          ),
                        ),
                        onTap: () {
                          _navigateSection(item.slug);
                          if (inDrawer) Navigator.of(context).pop();
                        },
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: GlassCard(
              variant: GlassVariant.highlight,
              padding: const EdgeInsets.all(12),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SakuraBlossomGlyph(size: 14),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Overall growth',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        growthLabel(stats.growth),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: SakuraColors.rose,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BlossomProgressBar(value: stats.growth, tone: 'sage'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final stats = ctrl.stats;
    final snap = ctrl.snapshot;
    final isWide = MediaQuery.of(context).size.width >= 860;
    final currentDest = allDestinations
        .where((d) => d.slug == _section)
        .firstOrNull;
    final bottomIndex = _primaryBottomSlugs.indexOf(_section);

    return Scaffold(
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: SakuraColors.canvas,
              child: _buildSidebarContent(inDrawer: true),
            ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              indicatorColor: SakuraColors.roseSoft,
              selectedIndex: bottomIndex >= 0 ? bottomIndex : 0,
              onDestinationSelected: (idx) =>
                  _navigateSection(_primaryBottomSlugs[idx]),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded, color: SakuraColors.rose),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map_rounded, color: SakuraColors.rose),
                  label: 'Roadmap',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded, color: SakuraColors.rose),
                  label: 'Courses',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_today_outlined),
                  selectedIcon: Icon(Icons.calendar_today_rounded, color: SakuraColors.rose),
                  label: 'Planner',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_alt_rounded, color: SakuraColors.rose),
                  label: 'Together',
                ),
              ],
            ),
      body: SakuraBackdrop(
        child: Row(
          children: [
            if (isWide)
              Container(
                width: 248,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  border: Border(
                    right: BorderSide(
                      color: SakuraColors.primaryPink.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                child: _buildSidebarContent(),
              ),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    children: [
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            borderRadius: 999,
                            child: Row(
                              children: [
                                if (!isWide)
                                  Builder(
                                    builder: (ctx) => IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.menu_rounded),
                                      onPressed: () =>
                                          Scaffold.of(ctx).openDrawer(),
                                    ),
                                  ),
                                Expanded(
                                  child: Text(
                                    currentDest?.label ?? 'Dashboard',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Search courses & pages',
                                  onPressed: () => showCommandSearchSheet(
                                    context: context,
                                    controller: ctrl,
                                    onNavigateSection: (s) =>
                                        _navigateSection(s),
                                    onOpenCourse: _openCourse,
                                    onOpenStudy: () => showStudySheet(
                                      context: context,
                                      controller: ctrl,
                                      onOpenCourse: _openCourse,
                                    ),
                                  ),
                                  icon: const Icon(Icons.search_rounded, size: 20),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => _navigateSection('analytics'),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SakuraColors.peachSurface,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.local_fire_department_rounded,
                                          size: 15,
                                          color: SakuraColors.peach,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${stats.dayStreak}d',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: SakuraColors.peach,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Notifications',
                                  onPressed: _showNotifications,
                                  icon: Badge(
                                    isLabelVisible: snap.activities.isNotEmpty,
                                    backgroundColor: SakuraColors.rose,
                                    child: const Icon(
                                      Icons.notifications_none_rounded,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    switch (value) {
                                      case 'settings':
                                        _navigateSection('settings');
                                      case 'signup':
                                        widget.onOpenAuth(AuthMode.signUp);
                                      case 'login':
                                        widget.onOpenAuth(AuthMode.login);
                                      case 'signout':
                                        ctrl.signOut();
                                    }
                                  },
                                  itemBuilder: (_) => ctrl.isPreview
                                      ? const [
                                          PopupMenuItem(
                                            value: 'signup',
                                            child: Text('Create account'),
                                          ),
                                          PopupMenuItem(
                                            value: 'login',
                                            child: Text('Sign in'),
                                          ),
                                          PopupMenuItem(
                                            value: 'settings',
                                            child: Text('Preview settings'),
                                          ),
                                        ]
                                      : const [
                                          PopupMenuItem(
                                            value: 'settings',
                                            child: Text('Account settings'),
                                          ),
                                          PopupMenuItem(
                                            value: 'signout',
                                            child: Text('Sign out'),
                                          ),
                                        ],
                                  child: LearnerAvatar(
                                    name: snap.profile.displayName,
                                    url: snap.profile.avatarUrl,
                                    radius: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: _buildBody()),
                    ],
                  ),
                  if (ctrl.toastMessage.isNotEmpty)
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 16,
                      child: Center(
                        child: GlassCard(
                          variant: GlassVariant.sakura,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          borderRadius: 999,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SakuraBlossomGlyph(size: 16),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  ctrl.toastMessage,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
