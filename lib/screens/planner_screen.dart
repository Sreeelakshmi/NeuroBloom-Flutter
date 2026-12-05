import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';
import '../widgets/study_sheet.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({
    super.key,
    required this.controller,
    required this.onOpenCourse,
  });

  final NeuroBloomController controller;
  final void Function(String courseId) onOpenCourse;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  int _weekOffset = 0;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final catalog = ctrl.catalog!;
    final snap = ctrl.snapshot;
    final stats = ctrl.stats;

    final start = addDays(weekStart(stats.today), _weekOffset * 7);
    final end = addDays(start, 6);
    final weekSessions = snap.sessions
        .where((s) => s.studyDate.compareTo(start) >= 0 && s.studyDate.compareTo(end) <= 0)
        .toList();
    final loggedMinutes = weekSessions.fold<int>(0, (sum, s) => sum + s.minutes);
    final doneGoals = snap.goals
        .where((g) => g.weekOf == start)
        .map((g) => g.item)
        .toSet();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly Planner', style: sakuraDisplayStyle(fontSize: 26)),
                  const Text(
                    'Study on weekdays and set aside the weekend for revision and assessment.',
                    style: TextStyle(color: SakuraColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => showStudySheet(
                context: context,
                controller: ctrl,
                initialTab: 1,
                onOpenCourse: widget.onOpenCourse,
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Log time'),
            ),
          ],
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
                        Text(
                          '${dateLabel(start)} – ${dateLabel(end)}',
                          style: sakuraDisplayStyle(fontSize: 19),
                        ),
                        Text(
                          '${hoursLabel(loggedMinutes)} studied · ${weeklyTargetLabel(snap.profile)} weekly target · ${snap.profile.dailyMinutes} min/day',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SakuraColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() => _weekOffset--),
                    child: const Text('Previous'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => setState(() => _weekOffset++),
                    child: const Text('Next'),
                  ),
                  if (_weekOffset != 0) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => setState(() => _weekOffset = 0),
                      child: const Text('This week'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              BlossomProgressBar(
                value: (loggedMinutes / snap.profile.weeklyMinutes * 100)
                    .clamp(0, 100)
                    .toDouble(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(weekPlan.length, (i) {
          final day = weekPlan[i];
          final dayDate = addDays(start, i);
          final isWeekend = i > 4;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              variant: isWeekend ? GlassVariant.lavender : GlassVariant.standard,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(day.day, style: sakuraDisplayStyle(fontSize: 18)),
                            Text(
                              day.type,
                              style: const TextStyle(
                                fontSize: 12,
                                color: SakuraColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PhasePill(
                        text: dateLabel(dayDate),
                        tone: isWeekend ? 'lavender' : 'rose',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...List.generate(day.tasks.length, (j) {
                    final itemId = '$i-$j';
                    final checked = doneGoals.contains(itemId);
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: SakuraColors.sage,
                      value: checked,
                      title: Text(
                        day.tasks[j],
                        style: TextStyle(
                          fontSize: 13.5,
                          decoration: checked ? TextDecoration.lineThrough : null,
                          color: checked ? SakuraColors.muted : SakuraColors.plum,
                        ),
                      ),
                      onChanged: (v) => ctrl.toggleWeeklyGoal(
                        weekOf: start,
                        item: itemId,
                        complete: v ?? false,
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Study journal', style: sakuraDisplayStyle(fontSize: 20)),
              const Text(
                'Sessions logged for this week.',
                style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
              ),
              const SizedBox(height: 10),
              if (weekSessions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'No sessions logged this week.',
                      style: TextStyle(color: SakuraColors.muted),
                    ),
                  ),
                )
              else
                ...weekSessions.map((s) {
                  final courseTitle = s.courseId == null
                      ? null
                      : catalog.courses
                          .where((c) => c.id == s.courseId)
                          .firstOrNull
                          ?.title;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const ToneIconBox(
                      icon: Icons.schedule_rounded,
                      tone: 'lavender',
                    ),
                    title: Text(
                      '${s.category} · ${s.minutes} min',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${dateLabel(s.studyDate)}${courseTitle != null ? ' · $courseTitle' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (s.note != null && s.note!.isNotEmpty)
                          Text(
                            s.note!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: SakuraColors.muted,
                            ),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Remove study log?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ctrl.deleteStudySession(s.id);
                        }
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
