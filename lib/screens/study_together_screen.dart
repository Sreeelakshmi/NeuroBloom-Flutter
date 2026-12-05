import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';
import '../widgets/partner_invite_sheet.dart';

class StudyTogetherScreen extends StatelessWidget {
  const StudyTogetherScreen({
    super.key,
    required this.controller,
    required this.onOpenSignUp,
  });

  final NeuroBloomController controller;
  final VoidCallback onOpenSignUp;

  @override
  Widget build(BuildContext context) {
    final catalog = controller.catalog!;
    final snap = controller.snapshot;
    final pairs = [...snap.partners]..sort(
        (a, b) => (b.id == snap.profile.id ? 1 : 0) -
            (a.id == snap.profile.id ? 1 : 0),
      );
    final totalItems = catalog.courses
        .expand((c) => c.modules)
        .fold<int>(0, (sum, m) => sum + m.topics.length + m.tasks.length);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text('Study Together', style: sakuraDisplayStyle(fontSize: 26)),
        const SizedBox(height: 4),
        const Text(
          'Share progress, study hours and milestones with one learning partner.',
          style: TextStyle(color: SakuraColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 14),
        GlassCard(
          variant: GlassVariant.sakura,
          child: Row(
            children: [
              const ToneIconBox(
                icon: Icons.local_florist_rounded,
                tone: 'rose',
                size: 44,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Growing Together 🌸',
                        style: sakuraDisplayStyle(fontSize: 19)),
                    Text(
                      pairs.length == 2
                          ? 'Celebrate each other’s progress as you work through the roadmap.'
                          : 'Invite a friend to start a two-person learning group.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: SakuraColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (snap.groupId != null)
                PhasePill(
                  text: controller.partnerRealtimeConnected
                      ? 'Live updates'
                      : 'Connecting…',
                  tone: controller.partnerRealtimeConnected ? 'sage' : 'lavender',
                ),
            ],
          ),
        ),
        if (pairs.length < 2) ...[
          const SizedBox(height: 14),
          GlassCard(
            variant: GlassVariant.lavender,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LearnerAvatar(
                      name: snap.profile.displayName,
                      url: snap.profile.avatarUrl,
                      radius: 26,
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      child: const Icon(
                        Icons.people_alt_rounded,
                        color: SakuraColors.lavenderDeep,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Invite a study partner',
                    style: sakuraDisplayStyle(fontSize: 19)),
                const SizedBox(height: 4),
                const Text(
                  'Send your friend a single-use invitation. It expires after 72 hours.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: SakuraColors.muted),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => showPartnerInviteSheet(
                    context: context,
                    controller: controller,
                    onNavigateSignUp: onOpenSignUp,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Invite a study partner'),
                ),
                if (pairs.length == 1) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: controller.revokeInvite,
                    child: const Text('Revoke outstanding invitation'),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (controller.isPreview) ...[
          const SizedBox(height: 14),
          SamplePartnerCard(controller: controller),
        ],
        if (pairs.length == 2) ...[
          const SizedBox(height: 14),
          ...pairs.map((person) {
            final week = weekStart(person.today);
            final days = person.studyDays
                .where((d) =>
                    d.studyDate.compareTo(week) >= 0 &&
                    d.studyDate.compareTo(person.today) <= 0)
                .toList();
            final current = catalog.courses
                .where((c) => !person.completedCourses.contains(c.id))
                .firstOrNull;
            final phase = current == null
                ? null
                : catalog.phases
                    .where((p) => p.id == current.phaseId)
                    .firstOrNull;
            final totalMinutes =
                person.studyDays.fold<int>(0, (n, d) => n + d.minutes);
            final progress = growthProgress(
              person.topics + person.tasks,
              totalItems,
              totalMinutes,
            );
            final weekHours =
                hoursLabel(days.fold<int>(0, (s, d) => s + d.minutes));
            final personStreak = streak(
              person.studyDays.map((d) => d.studyDate).toList(),
              person.today,
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        LearnerAvatar(
                          name: person.name,
                          url: person.avatar,
                          radius: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(person.name,
                                  style: sakuraDisplayStyle(fontSize: 19)),
                              Text(
                                person.id == snap.profile.id
                                    ? 'You'
                                    : 'Study partner',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: SakuraColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          growthLabel(progress),
                          style: sakuraDisplayStyle(
                            fontSize: 20,
                            color: SakuraColors.rose,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    BlossomProgressBar(value: progress),
                    const SizedBox(height: 8),
                    Text(
                      phase != null
                          ? '${phase.title} · ${current?.title}'
                          : 'Roadmap completed',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (person.id != snap.profile.id) ...[
                      const SizedBox(height: 10),
                      KudosButton(
                        controller: controller,
                        recipientId: person.id,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _MiniStat('Topics', '${person.topics}'),
                        _MiniStat('Courses', '${person.completedCourses.length}'),
                        _MiniStat('This week', weekHours),
                        _MiniStat('Days', '${days.length}'),
                        _MiniStat('Revisions', '${person.revisions}'),
                        _MiniStat('Projects', '${person.projects}'),
                        _MiniStat('Streak', '$personStreak days'),
                      ],
                    ),
                    if (person.achievements.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Milestones',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: person.achievements
                            .map((a) => PhasePill(text: a.title, tone: 'rose'))
                            .toList(),
                      ),
                    ],
                    if (person.sharedProjects.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Shared projects',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: person.sharedProjects
                            .map((p) => PhasePill(text: p, tone: 'sage'))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
        if (snap.groupId != null) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Leave study group?'),
                  content: const Text('Your personal learning progress will be kept.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Leave'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await controller.leaveStudyGroup();
              }
            },
            child: const Text('Leave study group'),
          ),
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 10.5, color: SakuraColors.muted)),
          Text(value,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
