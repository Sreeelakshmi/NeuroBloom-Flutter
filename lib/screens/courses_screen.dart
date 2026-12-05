import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({
    super.key,
    required this.controller,
    required this.onOpenCourse,
    this.initialPhase = 'all',
  });

  final NeuroBloomController controller;
  final void Function(String courseId) onOpenCourse;
  final String initialPhase;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  late String _phase;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _phase = widget.initialPhase;
  }

  @override
  void didUpdateWidget(covariant CoursesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPhase != widget.initialPhase) {
      _phase = widget.initialPhase;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = controllerCatalog();
    final stats = widget.controller.stats;
    final q = _query.trim().toLowerCase();

    final filtered = stats.courses.where((c) {
      if (_phase != 'all' && c.course.phaseId != _phase) return false;
      if (q.isEmpty) return true;
      final hay = [
        c.course.title,
        c.course.provider,
        ...c.course.modules.expand((m) => m.topics.map((t) => t.title)),
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text('Coursera Courses', style: sakuraDisplayStyle(fontSize: 26)),
        const SizedBox(height: 4),
        const Text(
          'Your curated AI and machine learning course library.',
          style: TextStyle(color: SakuraColors.muted, fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'Find a course or topic',
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All phases'),
                  selected: _phase == 'all',
                  selectedColor: SakuraColors.roseSoft,
                  onSelected: (_) => setState(() => _phase = 'all'),
                ),
              ),
              ...catalog.phases.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(p.short),
                    selected: _phase == p.id,
                    selectedColor: SakuraColors.toneBackground(p.color),
                    onSelected: (_) => setState(() => _phase = p.id),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const GlassCard(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('No courses match your search.'),
              ),
            ),
          )
        else
          ...filtered.map((item) {
            final course = item.course;
            final phase = catalog.phases
                .where((p) => p.id == course.phaseId)
                .firstOrNull;
            final pct = percent(item.done, item.total);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                onTap: () => widget.onOpenCourse(course.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ToneIconBox(
                          icon: _iconForPhase(course.phaseId),
                          tone: phase?.color ?? 'rose',
                        ),
                        const SizedBox(width: 10),
                        PhasePill(
                          text: 'Month ${course.month} · ${phase?.short ?? ''}',
                          tone: phase?.color ?? 'rose',
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded, size: 18),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      course.title,
                      style: sakuraDisplayStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      course.provider,
                      style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${item.done} of ${item.total} items',
                          style: const TextStyle(fontSize: 12, color: SakuraColors.muted),
                        ),
                        Text(
                          '$pct%',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: SakuraColors.rose,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    BlossomProgressBar(value: pct.toDouble()),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  dynamic controllerCatalog() => widget.controller.catalog!;

  IconData _iconForPhase(String phaseId) {
    return switch (phaseId) {
      'python' => Icons.code_rounded,
      'math' => Icons.functions_rounded,
      'ml' => Icons.hub_rounded,
      'deep' => Icons.account_tree_rounded,
      'genai' => Icons.auto_awesome_rounded,
      'nlp' => Icons.chat_bubble_outline_rounded,
      _ => Icons.menu_book_rounded,
    };
  }
}
