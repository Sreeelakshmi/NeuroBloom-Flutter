import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({
    super.key,
    required this.controller,
    required this.onOpenCourse,
    required this.onOpenPhase,
  });

  final NeuroBloomController controller;
  final void Function(String courseId) onOpenCourse;
  final void Function(String phaseId) onOpenPhase;

  @override
  Widget build(BuildContext context) {
    final catalog = controller.catalog!;
    final stats = controller.stats;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text('My Learning Roadmap', style: sakuraDisplayStyle(fontSize: 26)),
        const SizedBox(height: 4),
        const Text(
          'Eight flexible months of Python, mathematics, ML and language engineering.',
          style: TextStyle(color: SakuraColors.muted, fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        GlassCard(
          variant: GlassVariant.sakura,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your eight-month plan',
                            style: sakuraDisplayStyle(fontSize: 19)),
                        Text(
                          'Month ${stats.effortMonth} · ${stats.onTrack ? 'On track for your planned pace' : 'Earlier coursework is still open'}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SakuraColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PhasePill(text: '${stats.progress}% complete'),
                ],
              ),
              const SizedBox(height: 12),
              BlossomProgressBar(value: stats.progress.toDouble()),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: catalog.phases
              .map(
                (p) => ActionChip(
                  backgroundColor: SakuraColors.toneBackground(p.color),
                  label: Text(
                    p.short,
                    style: TextStyle(
                      color: SakuraColors.toneForeground(p.color),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  onPressed: () => onOpenPhase(p.id),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        ...catalog.months.map((m) {
          final courses =
              stats.courses.where((c) => c.course.month == m.month).toList();
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PhasePill(text: 'Month ${m.month}', tone: 'rose'),
                const SizedBox(height: 4),
                Text(m.title, style: sakuraDisplayStyle(fontSize: 20)),
                Text(
                  m.focus,
                  style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                ),
                const SizedBox(height: 10),
                ...courses.map((c) {
                  final phase = catalog.phases
                      .where((p) => p.id == c.course.phaseId)
                      .firstOrNull;
                  final pct = percent(c.done, c.total);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () => onOpenCourse(c.course.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (phase != null)
                                PhasePill(text: phase.short, tone: phase.color),
                              const Spacer(),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: SakuraColors.rose,
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, size: 18),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.course.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${c.course.provider} · ${c.done} of ${c.total} items',
                            style: const TextStyle(
                              fontSize: 12,
                              color: SakuraColors.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          BlossomProgressBar(value: pct.toDouble()),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    );
  }
}
