import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.controller});
  final NeuroBloomController controller;

  @override
  Widget build(BuildContext context) {
    final unlocked = controller.snapshot.achievements;
    final available = [
      ...starterBadges,
      ...unlocked
          .where((a) => a.code.startsWith('course-'))
          .map(
            (a) => BadgeInfo(
              code: a.code,
              title: a.title,
              goal: 'Completed the course checklist.',
            ),
          ),
    ];

    const tones = ['rose', 'lavender', 'sage', 'peach'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text('Achievements', style: sakuraDisplayStyle(fontSize: 26)),
        const SizedBox(height: 4),
        const Text(
          'Celebrate the progress you’ve earned along the way.',
          style: TextStyle(color: SakuraColors.muted, fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        ...List.generate(available.length, (i) {
          final badge = available[i];
          final record =
              unlocked.where((a) => a.code == badge.code).firstOrNull;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              variant:
                  record != null ? GlassVariant.sakura : GlassVariant.standard,
              child: Row(
                children: [
                  ToneIconBox(
                    icon: record != null
                        ? Icons.local_florist_rounded
                        : Icons.emoji_events_rounded,
                    tone: tones[i % 4],
                    size: 46,
                    iconSize: 23,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(badge.title, style: sakuraDisplayStyle(fontSize: 18)),
                        const SizedBox(height: 2),
                        Text(
                          badge.goal,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SakuraColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        PhasePill(
                          text: record != null
                              ? 'Earned ${dateLabel(record.earnedAt)}'
                              : 'In progress',
                          tone: record != null ? 'sage' : 'lavender',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
