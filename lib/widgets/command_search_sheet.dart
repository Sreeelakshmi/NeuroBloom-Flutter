import 'package:flutter/material.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class NavDestinationItem {
  const NavDestinationItem({
    required this.slug,
    required this.label,
    required this.icon,
    required this.group,
  });

  final String slug;
  final String label;
  final IconData icon;
  final String group;
}

const List<NavDestinationItem> allDestinations = [
  NavDestinationItem(
    slug: 'dashboard',
    label: 'Dashboard',
    icon: Icons.dashboard_rounded,
    group: 'YOUR SPACE',
  ),
  NavDestinationItem(
    slug: 'roadmap',
    label: 'My Learning Roadmap',
    icon: Icons.map_rounded,
    group: 'YOUR SPACE',
  ),
  NavDestinationItem(
    slug: 'courses',
    label: 'Coursera Courses',
    icon: Icons.menu_book_rounded,
    group: 'YOUR SPACE',
  ),
  NavDestinationItem(
    slug: 'planner',
    label: 'Weekly Planner',
    icon: Icons.calendar_today_rounded,
    group: 'YOUR SPACE',
  ),
  NavDestinationItem(
    slug: 'revision',
    label: 'Revision Centre',
    icon: Icons.refresh_rounded,
    group: 'YOUR SPACE',
  ),
  NavDestinationItem(
    slug: 'projects',
    label: 'Project Portfolio',
    icon: Icons.folder_special_rounded,
    group: 'YOUR SPACE',
  ),
  NavDestinationItem(
    slug: 'study-together',
    label: 'Study Together',
    icon: Icons.people_alt_rounded,
    group: 'GROW TOGETHER',
  ),
  NavDestinationItem(
    slug: 'analytics',
    label: 'Analytics',
    icon: Icons.insights_rounded,
    group: 'GROW TOGETHER',
  ),
  NavDestinationItem(
    slug: 'achievements',
    label: 'Achievements',
    icon: Icons.emoji_events_rounded,
    group: 'GROW TOGETHER',
  ),
  NavDestinationItem(
    slug: 'notes',
    label: 'Notes',
    icon: Icons.edit_note_rounded,
    group: 'PERSONAL',
  ),
  NavDestinationItem(
    slug: 'settings',
    label: 'Settings',
    icon: Icons.settings_rounded,
    group: 'PERSONAL',
  ),
];

Future<void> showCommandSearchSheet({
  required BuildContext context,
  required NeuroBloomController controller,
  required void Function(String slug) onNavigateSection,
  required void Function(String courseId) onOpenCourse,
  required VoidCallback onOpenStudy,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CommandSearchSheet(
      controller: controller,
      onNavigateSection: (slug) {
        Navigator.of(ctx).pop();
        onNavigateSection(slug);
      },
      onOpenCourse: (id) {
        Navigator.of(ctx).pop();
        onOpenCourse(id);
      },
      onOpenStudy: () {
        Navigator.of(ctx).pop();
        onOpenStudy();
      },
    ),
  );
}

class _CommandSearchSheet extends StatefulWidget {
  const _CommandSearchSheet({
    required this.controller,
    required this.onNavigateSection,
    required this.onOpenCourse,
    required this.onOpenStudy,
  });

  final NeuroBloomController controller;
  final void Function(String slug) onNavigateSection;
  final void Function(String courseId) onOpenCourse;
  final VoidCallback onOpenStudy;

  @override
  State<_CommandSearchSheet> createState() => _CommandSearchSheetState();
}

class _CommandSearchSheetState extends State<_CommandSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final courses = widget.controller.catalog?.courses ?? const [];
    final matchingPages = allDestinations
        .where((d) => q.isEmpty || d.label.toLowerCase().contains(q))
        .toList();
    final matchingCourses = courses
        .where(
          (c) =>
              q.isEmpty ||
              c.title.toLowerCase().contains(q) ||
              c.provider.toLowerCase().contains(q),
        )
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: const BoxDecoration(
        color: SakuraColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Find a course, switch page, or log a session…',
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const ToneIconBox(
                    icon: Icons.timer_rounded,
                    tone: 'rose',
                  ),
                  title: const Text('Start focus timer or log study session'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: widget.onOpenStudy,
                ),
                if (matchingPages.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(8, 10, 8, 4),
                    child: Text(
                      'PAGES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: SakuraColors.secondary,
                      ),
                    ),
                  ),
                  ...matchingPages.map(
                    (d) => ListTile(
                      leading: Icon(d.icon, color: SakuraColors.rose),
                      title: Text(d.label),
                      trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                      onTap: () => widget.onNavigateSection(d.slug),
                    ),
                  ),
                ],
                if (matchingCourses.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(8, 10, 8, 4),
                    child: Text(
                      'COURSERA COURSES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: SakuraColors.secondary,
                      ),
                    ),
                  ),
                  ...matchingCourses.map(
                    (c) => ListTile(
                      leading: const Icon(
                        Icons.menu_book_rounded,
                        color: SakuraColors.lavenderDeep,
                      ),
                      title: Text(c.title),
                      subtitle: Text('Month ${c.month} · ${c.provider}'),
                      trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                      onTap: () => widget.onOpenCourse(c.id),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
