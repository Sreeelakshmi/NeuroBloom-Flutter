import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key, required this.controller});
  final NeuroBloomController controller;

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  String _filter = 'pending'; // pending | completed | difficult | all

  Future<void> _openRevisionForm({RevisionRecord? existing}) async {
    final ctrl = widget.controller;
    final catalog = ctrl.catalog!;
    final topics = catalog.courses
        .expand(
          (c) => c.modules.expand(
            (m) => m.topics.map((t) => (id: t.id, title: t.title, course: c.title)),
          ),
        )
        .toList();

    var topicId = existing?.topicId ?? (topics.isNotEmpty ? topics.first.id : '');
    var round = existing?.round ?? 1;
    var confidence = existing?.confidence ?? 3;
    var difficult = existing?.difficult ?? false;
    var scheduledFor = existing?.scheduledFor ?? addDays(ctrl.stats.today, 7);
    String? error;
    var pending = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: SakuraColors.canvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Schedule a revision' : 'Edit revision',
                  style: sakuraDisplayStyle(fontSize: 21),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: topicId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Topic'),
                  items: topics
                      .map(
                        (t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(
                            '${t.title} · ${t.course}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => topicId = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: round,
                        decoration: const InputDecoration(labelText: 'Round'),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('First revision')),
                          DropdownMenuItem(value: 2, child: Text('Second revision')),
                          DropdownMenuItem(value: 3, child: Text('Third revision')),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => round = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime.parse(scheduledFor),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() {
                              scheduledFor =
                                  picked.toIso8601String().substring(0, 10);
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Scheduled date'),
                          child: Text(dateLabel(scheduledFor)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: confidence,
                  decoration: const InputDecoration(labelText: 'Confidence'),
                  items: [1, 2, 3, 4, 5]
                      .map((v) => DropdownMenuItem(value: v, child: Text('$v / 5')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => confidence = v);
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: difficult,
                  onChanged: (v) => setModalState(() => difficult = v ?? false),
                  title: const Text('Flag as difficult'),
                ),
                if (error != null) ...[
                  Text(error!, style: const TextStyle(color: Colors.redAccent)),
                  const SizedBox(height: 8),
                ],
                FilledButton(
                  onPressed: pending
                      ? null
                      : () async {
                          setModalState(() {
                            pending = true;
                            error = null;
                          });
                          try {
                            await ctrl.saveRevision(
                              existingId: existing?.id,
                              topicId: topicId,
                              round: round,
                              scheduledFor: scheduledFor,
                              confidence: confidence,
                              difficult: difficult,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (e) {
                            setModalState(() => error = e.toString());
                          } finally {
                            if (ctx.mounted) setModalState(() => pending = false);
                          }
                        },
                  child: Text(
                    existing == null ? 'Schedule revision' : 'Update revision',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final catalog = ctrl.catalog!;
    final snap = ctrl.snapshot;
    final stats = ctrl.stats;

    final topicMap = <String, String>{};
    for (final c in catalog.courses) {
      for (final m in c.modules) {
        for (final t in m.topics) {
          topicMap[t.id] = t.title;
        }
      }
    }

    final scheduledThisWeek = snap.revisions.where((r) {
      final weekEnd = addDays(stats.week, 6);
      return r.scheduledFor.compareTo(stats.week) >= 0 &&
          r.scheduledFor.compareTo(weekEnd) <= 0;
    }).toList();
    final doneThisWeek =
        scheduledThisWeek.where((r) => r.completedAt != null).length;

    final list = snap.revisions.where((r) {
      return switch (_filter) {
        'pending' => r.completedAt == null,
        'completed' => r.completedAt != null,
        'difficult' => r.difficult,
        _ => true,
      };
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Revision Centre', style: sakuraDisplayStyle(fontSize: 26)),
                  const Text(
                    'Schedule repeat reviews and keep track of topics that need more practice.',
                    style: TextStyle(color: SakuraColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _openRevisionForm(),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Schedule'),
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
                        Text('This week’s revision',
                            style: sakuraDisplayStyle(fontSize: 19)),
                        Text(
                          '$doneThisWeek of ${scheduledThisWeek.length} scheduled reviews complete',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SakuraColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const ToneIconBox(icon: Icons.refresh_rounded, tone: 'sage'),
                ],
              ),
              const SizedBox(height: 10),
              BlossomProgressBar(
                value: percent(doneThisWeek, scheduledThisWeek.length).toDouble(),
                tone: 'sage',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['pending', 'completed', 'difficult', 'all'].map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f[0].toUpperCase() + f.substring(1)),
                  selected: _filter == f,
                  selectedColor: SakuraColors.roseSoft,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No ${_filter == 'all' ? '' : '$_filter '}revisions yet.',
                  style: const TextStyle(color: SakuraColors.muted),
                ),
              ),
            ),
          )
        else
          ...list.map((r) {
            final isDone = r.completedAt != null;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ToneIconBox(
                          icon: isDone
                              ? Icons.check_rounded
                              : Icons.calendar_today_rounded,
                          tone: isDone ? 'sage' : 'rose',
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                topicMap[r.topicId] ?? 'Topic',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              Text(
                                'Round ${r.round} · ${dateLabel(r.scheduledFor)} · Confidence ${r.confidence}/5${r.difficult ? ' · Difficult' : ''}${isDone ? ' · Completed ${dateLabel(r.completedAt!)}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: SakuraColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              ctrl.toggleRevisionComplete(r.id, !isDone),
                          icon: Icon(
                            isDone ? Icons.undo_rounded : Icons.check_rounded,
                            size: 16,
                          ),
                          label: Text(isDone ? 'Done' : 'Complete'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _openRevisionForm(existing: r),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                        TextButton(
                          onPressed: () => ctrl.deleteRevision(r.id),
                          child: const Text('Remove'),
                        ),
                      ],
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
