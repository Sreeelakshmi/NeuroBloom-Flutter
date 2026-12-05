import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/catalog.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';
import 'notes_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({
    super.key,
    required this.controller,
    required this.course,
    required this.onBack,
  });

  final NeuroBloomController controller;
  final Course course;
  final VoidCallback onBack;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late Set<String> _expandedModules;

  @override
  void initState() {
    super.initState();
    final done = widget.controller.stats.done;
    final firstIncomplete = widget.course.modules.where((m) {
      final counts = moduleCounts(m, done);
      return counts.done < counts.total;
    }).firstOrNull;
    final initial = firstIncomplete?.id ?? widget.course.modules.firstOrNull?.id;
    _expandedModules = initial != null ? {initial} : <String>{};
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final catalog = ctrl.catalog!;
    final snap = ctrl.snapshot;
    final done = ctrl.stats.done;
    final course = widget.course;
    final phase =
        catalog.phases.where((p) => p.id == course.phaseId).firstOrNull;
    final counts = courseCounts(course, done);
    final pct = percent(counts.done, counts.total);

    return Scaffold(
      body: SakuraBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                children: [
                  TextButton.icon(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('All Coursera courses'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GlassCard(
                variant: GlassVariant.sakura,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhasePill(
                      text: 'Month ${course.month} · ${phase?.short ?? ''}',
                      tone: phase?.color ?? 'rose',
                    ),
                    const SizedBox(height: 8),
                    Text(course.title, style: sakuraDisplayStyle(fontSize: 23)),
                    const SizedBox(height: 4),
                    Text(
                      '${course.provider}${course.instructor != null ? ' · ${course.instructor}' : ''}${course.targetWeeks != null ? ' · ${course.targetWeeks} week target' : ''}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: SakuraColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      course.description,
                      style: const TextStyle(fontSize: 13.5, height: 1.45),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _openExternal(course.url),
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Open on Coursera'),
                        ),
                        if (phase?.specializationUrl != null)
                          OutlinedButton.icon(
                            onPressed: () =>
                                _openExternal(phase!.specializationUrl!),
                            icon: const Icon(Icons.open_in_new_rounded, size: 15),
                            label: const Text('View specialization'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${counts.done} of ${counts.total} items completed',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SakuraColors.muted,
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: const TextStyle(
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
              const SizedBox(height: 18),
              Text('Learning checklist', style: sakuraDisplayStyle(fontSize: 20)),
              const Text(
                'Work through the topics, then complete the practice, self-quiz and revision.',
                style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
              ),
              const SizedBox(height: 10),
              ...course.modules.map((m) {
                final mCounts = moduleCounts(m, done);
                final expanded = _expandedModules.contains(m.id);
                final mComplete = mCounts.done == mCounts.total && mCounts.total > 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              if (expanded) {
                                _expandedModules.remove(m.id);
                              } else {
                                _expandedModules.add(m.id);
                              }
                            });
                          },
                          child: Row(
                            children: [
                              ToneIconBox(
                                icon: mComplete
                                    ? Icons.check_rounded
                                    : Icons.menu_book_rounded,
                                tone: mComplete ? 'sage' : 'lavender',
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    Text(
                                      '${mCounts.done} of ${mCounts.total} items',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: SakuraColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                expanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                              ),
                            ],
                          ),
                        ),
                        if (expanded) ...[
                          const Divider(height: 18),
                          const Text(
                            'Topics',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: SakuraColors.secondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...m.topics.map((t) {
                            final status = snap.topics
                                    .where((p) => p.topicId == t.id)
                                    .firstOrNull
                                    ?.status ??
                                'pending';
                            return _TopicStatusTile(
                              title: t.title,
                              status: status,
                              onChanged: (next) => ctrl.setTopicStatus(t.id, next),
                            );
                          }),
                          const SizedBox(height: 8),
                          const Text(
                            'Practice & revision',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: SakuraColors.secondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...m.tasks.map((task) {
                            final checked = done.contains(task.id);
                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              activeColor: SakuraColors.sage,
                              value: checked,
                              title: Text(
                                '${task.kind.label} · ${task.title}',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  decoration: checked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: checked
                                      ? SakuraColors.muted
                                      : SakuraColors.plum,
                                ),
                              ),
                              onChanged: (v) =>
                                  ctrl.setTaskStatus(task.id, v ?? false),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              NotesSection(controller: ctrl, scopedCourse: course),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicStatusTile extends StatelessWidget {
  const _TopicStatusTile({
    required this.title,
    required this.status,
    required this.onChanged,
  });

  final String title;
  final String status; // 'pending' | 'completed' | 'revised'
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDone = status != 'pending';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          InkWell(
            onTap: () => onChanged(isDone ? 'pending' : 'completed'),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                color: status == 'revised'
                    ? SakuraColors.lavender
                    : isDone
                        ? SakuraColors.sageSoft
                        : Colors.white,
                border: Border.all(
                  color: status == 'revised'
                      ? SakuraColors.lavenderDeep
                      : isDone
                          ? SakuraColors.sage
                          : SakuraColors.primaryPink,
                ),
              ),
              child: isDone
                  ? Icon(
                      status == 'revised'
                          ? Icons.auto_awesome_rounded
                          : Icons.check_rounded,
                      size: 15,
                      color: status == 'revised'
                          ? SakuraColors.lavenderDeep
                          : Colors.white,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                decoration: isDone ? TextDecoration.lineThrough : null,
                color: isDone ? SakuraColors.muted : SakuraColors.plum,
              ),
            ),
          ),
          PopupMenuButton<String>(
            initialValue: status,
            onSelected: onChanged,
            child: PhasePill(
              text: status[0].toUpperCase() + status.substring(1),
              tone: status == 'revised'
                  ? 'lavender'
                  : status == 'completed'
                      ? 'sage'
                      : 'rose',
            ),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pending', child: Text('Pending')),
              PopupMenuItem(value: 'completed', child: Text('Completed')),
              PopupMenuItem(value: 'revised', child: Text('Revised')),
            ],
          ),
        ],
      ),
    );
  }
}
