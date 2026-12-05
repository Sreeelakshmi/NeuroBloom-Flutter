import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

Future<void> showStudySheet({
  required BuildContext context,
  required NeuroBloomController controller,
  int initialTab = 0, // 0 = focus, 1 = manual
  String? courseId,
  void Function(String courseId)? onOpenCourse,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StudySheet(
      controller: controller,
      initialTab: initialTab,
      initialCourseId: courseId,
      onOpenCourse: (id) {
        Navigator.of(ctx).pop();
        onOpenCourse?.call(id);
      },
    ),
  );
}

class _StudySheet extends StatefulWidget {
  const _StudySheet({
    required this.controller,
    required this.initialTab,
    this.initialCourseId,
    this.onOpenCourse,
  });

  final NeuroBloomController controller;
  final int initialTab;
  final String? initialCourseId;
  final void Function(String courseId)? onOpenCourse;

  @override
  State<_StudySheet> createState() => _StudySheetState();
}

class _StudySheetState extends State<_StudySheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  String _preset = '25';
  final _customCtrl = TextEditingController(text: '30');
  late String _focusCourseId;

  // Manual form
  final _manualMinCtrl = TextEditingController(text: '25');
  final _manualNoteCtrl = TextEditingController();
  late String _manualDate;
  late String _manualCourseId;
  String _manualCategory = 'Learning';

  bool _pending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    final stats = widget.controller.stats;
    final defaultCourse = widget.initialCourseId ??
        widget.controller.focusTimer?.courseId ??
        stats.current?.course.id ??
        '';
    _focusCourseId = defaultCourse;
    _manualCourseId = defaultCourse;
    _manualDate = stats.today;
  }

  @override
  void dispose() {
    _tabs.dispose();
    _customCtrl.dispose();
    _manualMinCtrl.dispose();
    _manualNoteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final courses = ctrl.catalog?.courses ?? const [];
        final timer = ctrl.focusTimer;
        final nowMs = ctrl.nowMs;

        final presetMinutes = int.tryParse(
              _preset == 'custom' ? _customCtrl.text.trim() : _preset,
            ) ??
            0;
        final activeMinutes = timer?.minutes ?? presetMinutes;
        final validMinutes = activeMinutes >= 1 && activeMinutes <= 720;
        final remainingMs = timer != null
            ? timer.currentRemainingMs(nowMs)
            : (validMinutes ? activeMinutes * 60000 : 0);
        final running = timer != null && timer.isRunning(nowMs);
        final elapsedMin = timer != null ? timer.elapsedMinutes(nowMs) : 0;
        final totalSeconds = (remainingMs / 1000).ceil();
        final mm = (totalSeconds ~/ 60).toString().padLeft(2, '0');
        final ss = (totalSeconds % 60).toString().padLeft(2, '0');
        final effectiveFocusCourse = timer?.courseId ?? _focusCourseId;

        return Container(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
          decoration: const BoxDecoration(
            color: SakuraColors.canvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const ToneIconBox(icon: Icons.timer_rounded, tone: 'rose'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Study time', style: sakuraDisplayStyle(fontSize: 21)),
                          Text(
                            ctrl.isPreview
                                ? 'Try a session here. Your preview journal is saved on this device.'
                                : 'Set aside focus time or add a session to your private journal.',
                            style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _pending ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: SakuraColors.roseSoft.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    controller: _tabs,
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    labelColor: SakuraColors.rose,
                    unselectedLabelColor: SakuraColors.muted,
                    tabs: const [
                      Tab(text: 'Focus timer'),
                      Tab(text: 'Log manual time'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 365,
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      // Tab 1: Focus Timer
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            Wrap(
                              spacing: 8,
                              children: ['25', '50', 'custom'].map((value) {
                                final selected = timer != null
                                    ? (value == 'custom'
                                        ? ![25, 50].contains(timer.minutes)
                                        : int.parse(value) == timer.minutes)
                                    : _preset == value;
                                return ChoiceChip(
                                  label: Text(value == 'custom' ? 'Custom' : '$value min'),
                                  selected: selected,
                                  selectedColor: SakuraColors.roseSoft,
                                  onSelected: timer != null
                                      ? null
                                      : (_) => setState(() => _preset = value),
                                );
                              }).toList(),
                            ),
                            if (_preset == 'custom' && timer == null) ...[
                              const SizedBox(height: 10),
                              TextField(
                                controller: _customCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Minutes (1–720)',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Text(
                              '$mm:$ss',
                              style: sakuraDisplayStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.w700,
                                color: SakuraColors.plum,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SakuraBlossomGlyph(size: 15),
                                const SizedBox(width: 6),
                                Text(
                                  timer == null
                                      ? 'Ready to focus'
                                      : remainingMs == 0
                                          ? 'Session complete'
                                          : running
                                              ? 'Focusing'
                                              : 'Paused',
                                  style: const TextStyle(
                                    color: SakuraColors.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (remainingMs > 0)
                                  FilledButton.icon(
                                    onPressed: (!validMinutes || _pending)
                                        ? null
                                        : () async {
                                            setState(() => _error = null);
                                            await ctrl.startOrToggleFocusTimer(
                                              minutes: activeMinutes,
                                              courseId: _focusCourseId,
                                            );
                                          },
                                    icon: Icon(
                                      running
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                    ),
                                    label: Text(
                                      running
                                          ? 'Pause'
                                          : timer != null
                                              ? 'Resume'
                                              : 'Start focus',
                                    ),
                                  ),
                                if (timer != null) ...[
                                  const SizedBox(width: 10),
                                  OutlinedButton.icon(
                                    onPressed: _pending
                                        ? null
                                        : () async {
                                            setState(() => _error = null);
                                            await ctrl.resetFocusTimer();
                                          },
                                    icon: const Icon(Icons.rotate_left_rounded, size: 18),
                                    label: const Text('Reset'),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: courses.any((c) => c.id == effectiveFocusCourse)
                                  ? effectiveFocusCourse
                                  : '',
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'Course'),
                              items: [
                                const DropdownMenuItem(
                                  value: '',
                                  child: Text('General study'),
                                ),
                                ...courses.map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.title, overflow: TextOverflow.ellipsis),
                                  ),
                                ),
                              ],
                              onChanged: timer != null
                                  ? null
                                  : (v) {
                                      if (v != null) setState(() => _focusCourseId = v);
                                    },
                            ),
                            if (effectiveFocusCourse.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () =>
                                      widget.onOpenCourse?.call(effectiveFocusCourse),
                                  icon: const Icon(Icons.menu_book_rounded, size: 16),
                                  label: const Text('Open course'),
                                ),
                              ),
                            ],
                            if (timer != null && elapsedMin > 0) ...[
                              const SizedBox(height: 8),
                              FilledButton.icon(
                                onPressed: _pending
                                    ? null
                                    : () async {
                                        setState(() {
                                          _pending = true;
                                          _error = null;
                                        });
                                        try {
                                          await ctrl.saveFocusSession(
                                            category: 'Learning',
                                          );
                                          if (context.mounted) {
                                            Navigator.of(context).pop();
                                          }
                                        } catch (e) {
                                          setState(() => _error = e.toString());
                                        } finally {
                                          if (mounted) {
                                            setState(() => _pending = false);
                                          }
                                        }
                                      },
                                icon: const Icon(Icons.check_rounded, size: 18),
                                label: Text(
                                  _pending ? 'Saving…' : 'Log $elapsedMin min',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Tab 2: Manual Entry
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _manualMinCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Duration (min)',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.parse(_manualDate),
                                        firstDate: DateTime(2024),
                                        lastDate: DateTime.parse(ctrl.stats.today),
                                      );
                                      if (picked != null) {
                                        setState(() {
                                          _manualDate =
                                              picked.toIso8601String().substring(0, 10);
                                        });
                                      }
                                    },
                                    child: InputDecorator(
                                      decoration: const InputDecoration(labelText: 'Date'),
                                      child: Text(dateLabel(_manualDate)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: courses.any((c) => c.id == _manualCourseId)
                                  ? _manualCourseId
                                  : '',
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'Course'),
                              items: [
                                const DropdownMenuItem(
                                  value: '',
                                  child: Text('General study'),
                                ),
                                ...courses.map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.title, overflow: TextOverflow.ellipsis),
                                  ),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _manualCourseId = v);
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _manualCategory,
                              decoration: const InputDecoration(labelText: 'Activity'),
                              items: const ['Learning', 'Coding', 'Revision', 'Project']
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _manualCategory = v);
                              },
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _manualNoteCtrl,
                              maxLines: 2,
                              maxLength: 500,
                              decoration: const InputDecoration(
                                labelText: 'Session note (optional)',
                                hintText: 'What did you work on?',
                              ),
                            ),
                            const SizedBox(height: 8),
                            FilledButton.icon(
                              onPressed: _pending
                                  ? null
                                  : () async {
                                      setState(() {
                                        _pending = true;
                                        _error = null;
                                      });
                                      try {
                                        final mins = int.tryParse(
                                              _manualMinCtrl.text.trim(),
                                            ) ??
                                            0;
                                        await ctrl.logStudySession(
                                          StudySession(
                                            id: const Uuid().v4(),
                                            courseId: _manualCourseId.isEmpty
                                                ? null
                                                : _manualCourseId,
                                            minutes: mins,
                                            category: _manualCategory,
                                            studyDate: _manualDate,
                                            note: _manualNoteCtrl.text.trim().isEmpty
                                                ? null
                                                : _manualNoteCtrl.text.trim(),
                                          ),
                                        );
                                        if (context.mounted) {
                                          Navigator.of(context).pop();
                                        }
                                      } catch (e) {
                                        setState(() => _error = e.toString());
                                      } finally {
                                        if (mounted) {
                                          setState(() => _pending = false);
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.check_rounded, size: 18),
                              label: Text(_pending ? 'Saving…' : 'Save session'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!.replaceFirst('Exception: ', ''),
                    style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
