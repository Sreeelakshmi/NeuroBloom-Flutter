import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';
import '../widgets/partner_invite_sheet.dart';
import '../widgets/sakura_garden_widget.dart';
import '../widgets/study_sheet.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateSection,
    required this.onOpenCourse,
    required this.onOpenCoursesByPhase,
    required this.onOpenSignUp,
  });

  final NeuroBloomController controller;
  final void Function(String slug) onNavigateSection;
  final void Function(String courseId) onOpenCourse;
  final void Function(String phaseId) onOpenCoursesByPhase;
  final VoidCallback onOpenSignUp;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _coachTipIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final catalog = ctrl.catalog!;
    final snap = ctrl.snapshot;
    final stats = ctrl.stats;
    final current = stats.current;
    final module = stats.module;
    final phase = current == null
        ? null
        : catalog.phases.where((p) => p.id == current.course.phaseId).firstOrNull;
    final todayMinutes = snap.sessions
        .where((s) => s.studyDate == stats.today)
        .fold<int>(0, (sum, s) => sum + s.minutes);
    final partner =
        snap.partners.where((p) => p.id != snap.profile.id).firstOrNull;

    final revisionDoneThisWeek = snap.revisions.where((r) {
      if (r.completedAt == null) return false;
      final d = r.completedAt!.substring(0, 10);
      return d.compareTo(stats.week) >= 0 && d.compareTo(stats.today) <= 0;
    }).length;
    final projectsCompleted =
        snap.projects.where((p) => p.status == 'Completed').length;

    final firstName = snap.profile.displayName.split(' ').first;
    final courseProgress = current == null ? 100 : percent(current.done, current.total);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // 1. Welcome Hero + Animated Sakura Garden
        GlassCard(
          variant: GlassVariant.sakura,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 175,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      child: SakuraGardenCanvas(
                        progress: stats.growth,
                        lit: stats.dayStreak > 0,
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.88),
                          foregroundColor: SakuraColors.rose,
                        ),
                        onPressed: () => showInteractiveSakuraGarden(
                          context: context,
                          progress: stats.growth,
                          streak: stats.dayStreak,
                          courses: stats.courses
                              .map(
                                (c) => GardenCourseNode(
                                  id: c.course.id,
                                  title: c.course.title,
                                  phase: catalog.phases
                                          .where((p) => p.id == c.course.phaseId)
                                          .firstOrNull
                                          ?.position ??
                                      1,
                                  progress: percent(c.done, c.total),
                                ),
                              )
                              .toList(),
                          onOpenCourse: widget.onOpenCourse,
                        ),
                        icon: const SakuraBlossomGlyph(size: 15),
                        label: const Text('Explore Garden'),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: SakuraColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          dateLabel(
                            stats.today,
                            includeWeekday: true,
                            longMonth: true,
                          ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: SakuraColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Hello, $firstName 🌸',
                      style: sakuraDisplayStyle(fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Every small step helps your knowledge blossom.',
                      style: TextStyle(color: SakuraColors.muted, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.track_changes_rounded,
                            size: 15,
                            color: SakuraColors.rose,
                          ),
                          const SizedBox(width: 7),
                          Text.rich(
                            TextSpan(
                              text: 'Today’s goal: ',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: SakuraColors.plum,
                              ),
                              children: [
                                TextSpan(
                                  text: '$todayMinutes',
                                  style: const TextStyle(
                                    color: SakuraColors.rose,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' / ${snap.profile.dailyMinutes} min${todayMinutes >= snap.profile.dailyMinutes ? ' · Complete' : ''}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (current != null)
                          FilledButton.icon(
                            onPressed: () => showStudySheet(
                              context: context,
                              controller: ctrl,
                              initialTab: 0,
                              courseId: current.course.id,
                              onOpenCourse: widget.onOpenCourse,
                            ),
                            icon: const Icon(Icons.menu_book_rounded, size: 17),
                            label: const Text('Continue learning'),
                          )
                        else
                          FilledButton(
                            onPressed: () => widget.onNavigateSection('roadmap'),
                            child: const Text('View roadmap'),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => showStudySheet(
                            context: context,
                            controller: ctrl,
                            initialTab: 1,
                            onOpenCourse: widget.onOpenCourse,
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Log study time'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. 2x2 Bento Stat Cards
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 720 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: MediaQuery.of(context).size.width > 720 ? 1.2 : 1.08,
          children: [
            _StatCard(
              label: 'Overall progress',
              valueText: growthLabel(stats.growth),
              meta: '${stats.done.length} of ${stats.all} items',
              icon: Icons.track_changes_rounded,
              tone: 'rose',
              variant: GlassVariant.standard,
              trailing: ProgressRing(value: stats.growth, size: 30, strokeWidth: 3.6),
              footer: BlossomProgressBar(value: stats.growth, tone: 'rose', height: 6),
              onTap: () => widget.onNavigateSection('roadmap'),
            ),
            _StatCard(
              label: 'Weekly study',
              valueText: hoursLabel(stats.weekMinutes),
              meta: '${weeklyTargetLabel(snap.profile)} target',
              icon: Icons.schedule_rounded,
              tone: 'lavender',
              variant: GlassVariant.lavender,
              footer: _MiniWeekStrip(
                weekStartDay: stats.week,
                today: stats.today,
                sessions: snap.sessions,
              ),
              onTap: () => widget.onNavigateSection('analytics'),
            ),
            _StatCard(
              label: 'Courses done',
              valueText: '${stats.completedCoursesCount}',
              meta: 'of ${catalog.courses.length} on roadmap',
              icon: Icons.school_rounded,
              tone: 'sage',
              variant: GlassVariant.highlight,
              footer: BlossomProgressBar(
                value: percent(stats.completedCoursesCount, catalog.courses.length)
                    .toDouble(),
                tone: 'sage',
                height: 6,
              ),
              onTap: () => widget.onNavigateSection('courses'),
            ),
            _StatCard(
              label: 'Study streak',
              valueText: '${stats.dayStreak}',
              meta: stats.dayStreak == 1 ? 'day active' : 'days active',
              icon: Icons.local_fire_department_rounded,
              tone: 'peach',
              variant: GlassVariant.sakura,
              footer: BlossomProgressBar(
                value: percent(todayMinutes, snap.profile.dailyMinutes).toDouble(),
                tone: 'peach',
                height: 6,
              ),
              onTap: () => widget.onNavigateSection('planner'),
            ),
          ],
        ),

        // 3. Dismissible Get Started Bar
        if (!ctrl.guideDismissed && stats.growth == 0) ...[
          const SizedBox(height: 14),
          GlassCard(
            variant: GlassVariant.highlight,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.spa_rounded, size: 18, color: SakuraColors.sage),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Get started',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: ctrl.dismissGuide,
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (current != null && stats.nextItemTitle != null)
                      OutlinedButton.icon(
                        onPressed: () => widget.onOpenCourse(current.course.id),
                        icon: const Icon(Icons.menu_book_rounded, size: 15),
                        label: Text('Open ${stats.nextItemTitle}'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => showStudySheet(
                        context: context,
                        controller: ctrl,
                        initialTab: 0,
                        courseId: current?.course.id,
                        onOpenCourse: widget.onOpenCourse,
                      ),
                      icon: const Icon(Icons.timer_rounded, size: 15),
                      label: const Text('25 min focus session'),
                    ),
                    if (partner == null)
                      OutlinedButton.icon(
                        onPressed: () => showPartnerInviteSheet(
                          context: context,
                          controller: ctrl,
                          onNavigateSignUp: widget.onOpenSignUp,
                        ),
                        icon: const Icon(Icons.people_alt_rounded, size: 15),
                        label: const Text('Invite a partner'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),

        // 4. Dominant Continue Learning Card
        GlassCard(
          variant: GlassVariant.sakura,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PhasePill(text: 'Active focus', tone: 'rose'),
                        SizedBox(height: 6),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigateSection('courses'),
                    child: const Text('All courses >'),
                  ),
                ],
              ),
              Text('Continue learning', style: sakuraDisplayStyle(fontSize: 21)),
              const Text(
                'Pick up right where you left off in your curriculum.',
                style: TextStyle(fontSize: 13, color: SakuraColors.muted),
              ),
              const SizedBox(height: 12),
              if (current != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const ToneIconBox(
                            icon: Icons.code_rounded,
                            tone: 'rose',
                            size: 46,
                            iconSize: 23,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (phase != null)
                                  PhasePill(
                                    text: 'Phase ${phase.position} · ${phase.short}',
                                    tone: phase.color,
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  current.course.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  '${current.course.provider} · Coursera',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: SakuraColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ProgressRing(
                            value: courseProgress.toDouble(),
                            size: 52,
                            strokeWidth: 4.5,
                            center: Text(
                              '$courseProgress%',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: SakuraColors.rose,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${current.done} of ${current.total} items completed',
                            style: const TextStyle(
                              fontSize: 12,
                              color: SakuraColors.muted,
                            ),
                          ),
                          Text(
                            '$courseProgress% complete',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      BlossomProgressBar(value: courseProgress.toDouble()),
                      if (module != null) ...[
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Current module · ${module.title}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: SakuraColors.muted,
                                ),
                              ),
                            ),
                            Text(
                              '${module.topics.length} topics',
                              style: const TextStyle(
                                fontSize: 12,
                                color: SakuraColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...module.topics.take(3).map((topic) {
                          final isDone = stats.done.contains(topic.id);
                          final isNext = stats.nextItemId == topic.id;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () => widget.onOpenCourse(current.course.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(color: Colors.white),
                                ),
                                child: Row(
                                  children: [
                                    ToneIconBox(
                                      icon: isDone
                                          ? Icons.check_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      tone: isDone ? 'sage' : 'rose',
                                      size: 24,
                                      iconSize: 14,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        topic.title,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          decoration: isDone
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: isDone
                                              ? SakuraColors.muted
                                              : SakuraColors.plum,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      isDone
                                          ? 'Done'
                                          : isNext
                                              ? 'Next up'
                                              : 'Open',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: SakuraColors.rose,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => showStudySheet(
                        context: context,
                        controller: ctrl,
                        initialTab: 0,
                        courseId: current.course.id,
                        onOpenCourse: widget.onOpenCourse,
                      ),
                      icon: const Icon(Icons.menu_book_rounded, size: 17),
                      label: const Text('Resume learning'),
                    ),
                    OutlinedButton(
                      onPressed: () => widget.onOpenCourse(current.course.id),
                      child: const Text('Open course checklist'),
                    ),
                  ],
                ),
              ] else
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      SakuraBlossomGlyph(size: 20),
                      SizedBox(width: 10),
                      Text('You’ve completed the roadmap!'),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 5. AI Study Coach Card
        _buildCoachCard(ctrl, stats, todayMinutes),
        const SizedBox(height: 14),

        // 6. Daily Missions Card
        _buildDailyMissionsCard(ctrl, snap, stats, todayMinutes),
        const SizedBox(height: 14),

        // 7. Study Together Card
        _buildStudyTogetherCard(ctrl, snap, stats, partner),
        const SizedBox(height: 14),

        // 8. Weekly Activity (28-day Blossom Heatmap)
        _buildWeeklyHeatmapCard(snap, stats),
        const SizedBox(height: 14),

        // 9. Your Learning Roadmap Summary
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your learning roadmap', style: sakuraDisplayStyle(fontSize: 20)),
                        const Text(
                          'Eight flexible months, from Python libraries to NLP engineering.',
                          style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigateSection('roadmap'),
                    child: const Text('View roadmap >'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 86,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: catalog.months.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final m = catalog.months[idx];
                    final monthCourses =
                        stats.courses.where((c) => c.course.month == m.month).toList();
                    final complete = monthCourses.isNotEmpty &&
                        monthCourses.every((c) => c.isComplete);
                    final active = stats.current?.course.month == m.month;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => widget.onNavigateSection('roadmap'),
                      child: Container(
                        width: 112,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: active
                              ? SakuraColors.roseSoft
                              : Colors.white.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active
                                ? SakuraColors.rose.withValues(alpha: 0.45)
                                : Colors.white,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (complete)
                                  const Icon(Icons.check_circle_rounded,
                                      size: 16, color: SakuraColors.sage)
                                else if (active)
                                  const SakuraBlossomGlyph(size: 16)
                                else
                                  Text(
                                    '${m.month}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                      color: SakuraColors.rose,
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  'Month ${m.month}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              m.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: SakuraColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: catalog.phases.map((p) {
                  final phaseCourses =
                      stats.courses.where((c) => c.course.phaseId == p.id);
                  final tot = phaseCourses.fold<int>(0, (s, c) => s + c.total);
                  final dn = phaseCourses.fold<int>(0, (s, c) => s + c.done);
                  return ActionChip(
                    avatar: CircleAvatar(
                      backgroundColor: SakuraColors.toneBackground(p.color),
                      child: Text(
                        '${percent(dn, tot)}%',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: SakuraColors.toneForeground(p.color),
                        ),
                      ),
                    ),
                    label: Text(p.short, style: const TextStyle(fontSize: 12)),
                    onPressed: () => widget.onOpenCoursesByPhase(p.id),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 10. Achievements + Learning Milestones
        GlassCard(
          variant: GlassVariant.highlight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Achievements', style: sakuraDisplayStyle(fontSize: 20)),
                        Text(
                          '${snap.achievements.length} unlocked · ${starterBadges.length - snap.achievements.where((a) => starterBadges.any((b) => b.code == a.code)).length} starter badges ahead',
                          style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigateSection('achievements'),
                    child: const Text('All badges >'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...starterBadges.map((b) {
                final rec =
                    snap.achievements.where((a) => a.code == b.code).firstOrNull;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: rec != null
                          ? SakuraColors.roseSoft.withValues(alpha: 0.65)
                          : Colors.white.withValues(alpha: 0.68),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Row(
                      children: [
                        ToneIconBox(
                          icon: rec != null
                              ? Icons.local_florist_rounded
                              : Icons.emoji_events_rounded,
                          tone: rec != null ? 'rose' : 'lavender',
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                rec != null
                                    ? 'Earned ${dateLabel(rec.earnedAt)}'
                                    : b.goal,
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
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Learning milestones', style: sakuraDisplayStyle(fontSize: 20)),
              const Text(
                'Quick progress shortcuts.',
                style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
              ),
              const SizedBox(height: 10),
              _MilestoneLink(
                icon: Icons.menu_book_rounded,
                label: 'Topics completed',
                trailing: '${snap.topics.length}',
                onTap: () => widget.onNavigateSection('courses'),
              ),
              _MilestoneLink(
                icon: Icons.edit_note_rounded,
                label: 'Revisions this week',
                trailing: '$revisionDoneThisWeek',
                onTap: () => widget.onNavigateSection('revision'),
              ),
              _MilestoneLink(
                icon: Icons.spa_rounded,
                label: 'Projects completed',
                trailing: '$projectsCompleted',
                onTap: () => widget.onNavigateSection('projects'),
              ),
              if (stats.upcomingQuizzes.isNotEmpty)
                _MilestoneLink(
                  icon: Icons.track_changes_rounded,
                  label: 'Next self-quiz',
                  trailing: 'Open',
                  onTap: () =>
                      widget.onOpenCourse(stats.upcomingQuizzes.first.course.id),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCoachCard(
    NeuroBloomController ctrl,
    LearningStats stats,
    int todayMinutes,
  ) {
    final snap = ctrl.snapshot;
    final pendingRev = snap.revisions.where((r) => r.completedAt == null).firstOrNull;
    final remaining = (snap.profile.dailyMinutes - todayMinutes).clamp(0, 10000);
    final nextQuiz = stats.upcomingQuizzes.firstOrNull;

    final tips = [
      (
        title: remaining > 0 ? '$remaining min to daily bloom' : 'Daily goal complete',
        body: remaining > 0
            ? 'Pair a ${remaining < 25 ? remaining : 25}-minute Pomodoro on ${stats.current?.course.title ?? 'your current course'} with 2 quick bullet notes.'
            : 'Great momentum today. Summarize one key takeaway in your Notes to lock in long-term retention.',
      ),
      (
        title: pendingRev != null ? 'Spaced repetition ready' : 'Keep recall sharp',
        body: pendingRev != null
            ? 'Round ${pendingRev.round} review is scheduled for ${dateLabel(pendingRev.scheduledFor)}. Revisit it before moving ahead.'
            : 'Schedule a short weekend revision round on your newest concept to boost recall.',
      ),
      (
        title: nextQuiz != null
            ? 'Check mastery: ${nextQuiz.task.title}'
            : 'Project-first practice',
        body: nextQuiz != null
            ? 'Test your understanding in ${nextQuiz.course.title} before starting the next module.'
            : 'Turn a recent concept into a tiny reproducible Python notebook in Project Portfolio.',
      ),
    ];

    final activeTip = tips[_coachTipIndex % tips.length];

    return GlassCard(
      variant: GlassVariant.lavender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PhasePill(
                text: 'Smart study guide',
                tone: 'lavender',
                icon: Icons.auto_awesome_rounded,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _coachTipIndex++),
                icon: const Icon(Icons.refresh_rounded, size: 15),
                label: const Text('Next tip'),
              ),
            ],
          ),
          Text('AI study coach', style: sakuraDisplayStyle(fontSize: 20)),
          const Text(
            'Tailored suggestions for today’s flow.',
            style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ToneIconBox(
                      icon: Icons.auto_awesome_rounded,
                      tone: 'lavender',
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeTip.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            activeTip.body,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ToneIconBox(
                      icon: Icons.track_changes_rounded,
                      tone: 'rose',
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stats.nextItemTitle != null
                                ? 'Next lesson: ${stats.nextItemTitle}'
                                : 'Roadmap milestone ready',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            stats.module != null
                                ? 'Inside ${stats.module!.title}'
                                : 'Review your phase goals and projects',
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
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => showStudySheet(
                  context: context,
                  controller: ctrl,
                  initialTab: 0,
                  courseId: stats.current?.course.id,
                  onOpenCourse: widget.onOpenCourse,
                ),
                icon: const Icon(Icons.timer_rounded, size: 15),
                label: const Text('Launch focus session'),
              ),
              OutlinedButton(
                onPressed: () => widget.onNavigateSection('revision'),
                child: const Text('Revision queue'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyMissionsCard(
    NeuroBloomController ctrl,
    Snapshot snap,
    LearningStats stats,
    int todayMinutes,
  ) {
    final tz = snap.profile.timezone;
    final focusGoal = snap.profile.dailyMinutes < 25 ? snap.profile.dailyMinutes : 25;
    final completedItemToday =
        snap.topics.any((t) => localDayFromIso(t.completedAt, tz) == stats.today) ||
            snap.tasks.any((t) => localDayFromIso(t.completedAt, tz) == stats.today);
    final revisedToday = snap.revisions.any(
      (r) => r.completedAt != null && localDayFromIso(r.completedAt!, tz) == stats.today,
    );

    final missions = [
      (
        id: 'topic',
        title: stats.nextItemTitle != null
            ? 'Finish "${stats.nextItemTitle}"'
            : 'Complete 1 learning item',
        detail: completedItemToday
            ? 'Completed in today’s log'
            : 'Check off a topic or quiz',
        xp: 25,
        autoDone: completedItemToday,
      ),
      (
        id: 'focus',
        title: 'Study $focusGoal min with focus',
        detail: '$todayMinutes of $focusGoal min logged today',
        xp: 35,
        autoDone: todayMinutes >= focusGoal,
      ),
      (
        id: 'revise',
        title: 'Review one core concept',
        detail: revisedToday ? 'Revision logged today' : 'Strengthen recall or notes',
        xp: 20,
        autoDone: revisedToday,
      ),
    ];

    final completedCount = missions
        .where((m) => m.autoDone || (ctrl.dailyMissions[m.id] == true))
        .length;
    final earnedXp = missions.fold<int>(
      0,
      (sum, m) =>
          sum + ((m.autoDone || (ctrl.dailyMissions[m.id] == true)) ? m.xp : 0),
    );
    final totalXp = missions.fold<int>(0, (s, m) => s + m.xp);

    return GlassCard(
      variant: GlassVariant.highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily missions', style: sakuraDisplayStyle(fontSize: 20)),
                    Text(
                      '$completedCount of ${missions.length} complete today',
                      style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                    ),
                  ],
                ),
              ),
              PhasePill(
                text: '$earnedXp/$totalXp XP',
                tone: 'rose',
                icon: Icons.auto_awesome_rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),
          BlossomProgressBar(
            value: percent(completedCount, missions.length).toDouble(),
          ),
          const SizedBox(height: 12),
          ...missions.map((m) {
            final done = m.autoDone || (ctrl.dailyMissions[m.id] == true);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => ctrl.toggleDailyMission(m.id, !done),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: done
                        ? SakuraColors.sageSurface.withValues(alpha: 0.78)
                        : Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: done ? SakuraColors.sageSoft : Colors.white,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: done ? SakuraColors.sageSoft : Colors.white,
                          border: Border.all(
                            color: done
                                ? SakuraColors.sage
                                : SakuraColors.primaryPink,
                          ),
                        ),
                        child: done
                            ? const Icon(Icons.check_rounded,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                                color: done
                                    ? SakuraColors.muted
                                    : SakuraColors.plum,
                              ),
                            ),
                            Text(
                              m.detail,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: SakuraColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PhasePill(
                        text: '+${m.xp} XP',
                        tone: done ? 'sage' : 'rose',
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tap to mark custom progress',
                style: TextStyle(fontSize: 12, color: SakuraColors.muted),
              ),
              TextButton.icon(
                onPressed: () => showStudySheet(
                  context: context,
                  controller: ctrl,
                  initialTab: 0,
                  courseId: stats.current?.course.id,
                  onOpenCourse: widget.onOpenCourse,
                ),
                icon: const Icon(Icons.timer_rounded, size: 15),
                label: Text('Start ${focusGoal}m timer'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudyTogetherCard(
    NeuroBloomController ctrl,
    Snapshot snap,
    LearningStats stats,
    PartnerSummary? partner,
  ) {
    final partnerWeekMinutes = partner == null
        ? 0
        : partner.studyDays
            .where((d) =>
                d.studyDate.compareTo(stats.week) >= 0 &&
                d.studyDate.compareTo(stats.today) <= 0)
            .fold<int>(0, (sum, d) => sum + d.minutes);
    final sharedWeekDays = partner == null
        ? 0
        : {
            ...snap.sessions
                .where((s) =>
                    s.studyDate.compareTo(stats.week) >= 0 &&
                    s.studyDate.compareTo(stats.today) <= 0)
                .map((s) => s.studyDate),
            ...partner.studyDays
                .where((d) =>
                    d.studyDate.compareTo(stats.week) >= 0 &&
                    d.studyDate.compareTo(stats.today) <= 0 &&
                    d.minutes > 0)
                .map((d) => d.studyDate),
          }.length;

    return GlassCard(
      variant: GlassVariant.lavender,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Study together', style: sakuraDisplayStyle(fontSize: 20)),
                    const Text(
                      'Share the journey with a friend.',
                      style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                    ),
                  ],
                ),
              ),
              const ToneIconBox(icon: Icons.people_alt_rounded, tone: 'lavender'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LearnerAvatar(
                name: snap.profile.displayName,
                url: snap.profile.avatarUrl,
                radius: 26,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: SakuraBlossomGlyph(size: 18),
              ),
              if (partner != null)
                LearnerAvatar(name: partner.name, url: partner.avatar, radius: 26)
              else
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.75),
                    border: Border.all(
                      color: SakuraColors.primaryPink.withValues(alpha: 0.6),
                    ),
                  ),
                  child: const Icon(Icons.add_rounded, color: SakuraColors.rose),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            partner != null ? 'Growing Together 🌸' : 'Room for one more',
            style: sakuraDisplayStyle(fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            partner != null
                ? '${partner.name} · ${hoursLabel(partnerWeekMinutes)} this week'
                : 'Invite a study partner to share milestones, challenges, and stay in sync.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: SakuraColors.muted),
          ),
          if (partner != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Weekly duo challenge',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: SakuraColors.muted,
                  ),
                ),
                Text(
                  '$sharedWeekDays/7 active days',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SakuraColors.rose,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            BlossomProgressBar(value: percent(sharedWeekDays, 7).toDouble()),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (partner != null) ...[
                FilledButton.tonalIcon(
                  onPressed: () => widget.onNavigateSection('study-together'),
                  icon: const Icon(Icons.people_alt_rounded, size: 16),
                  label: const Text('View shared progress'),
                ),
                KudosButton(controller: ctrl, recipientId: partner.id),
              ] else
                FilledButton.tonalIcon(
                  onPressed: () => showPartnerInviteSheet(
                    context: context,
                    controller: ctrl,
                    onNavigateSignUp: widget.onOpenSignUp,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Invite a study partner'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyHeatmapCard(Snapshot snap, LearningStats stats) {
    final dailyTotals = <String, int>{};
    for (final s in snap.sessions) {
      dailyTotals[s.studyDate] = (dailyTotals[s.studyDate] ?? 0) + s.minutes;
    }
    final startDate = addDays(stats.week, -21);
    final days = List.generate(28, (i) {
      final date = addDays(startDate, i);
      return (
        date: date,
        minutes: dailyTotals[date] ?? 0,
        isToday: date == stats.today,
        dayNum: int.parse(date.substring(8, 10)),
      );
    });
    final activeThisWeek = List.generate(7, (i) => addDays(stats.week, i))
        .where((d) => (dailyTotals[d] ?? 0) > 0)
        .length;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Weekly activity', style: sakuraDisplayStyle(fontSize: 20)),
                    Text(
                      '$activeThisWeek/7 days active this week · ${hoursLabel(stats.weekMinutes)} this week · ${hoursLabel(stats.studyMinutes)} total',
                      style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => widget.onNavigateSection('planner'),
                child: const Text('Planner >'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: weekPlan
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d.day.substring(0, 3),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: SakuraColors.secondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              final d = days[index];
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => widget.onNavigateSection('analytics'),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: d.isToday
                          ? SakuraColors.rose.withValues(alpha: 0.65)
                          : Colors.white,
                      width: d.isToday ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SakuraHeatGlyph(minutes: d.minutes, isToday: d.isToday, size: 18),
                      const SizedBox(height: 2),
                      Text(
                        '${d.dayNum}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: SakuraColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Blossoms deepen with daily focus minutes',
                style: TextStyle(fontSize: 11.5, color: SakuraColors.muted),
              ),
              Row(
                children: [
                  _HeatDot(color: Color(0xFFF6D6E3), label: '<30m'),
                  SizedBox(width: 8),
                  _HeatDot(color: SakuraColors.primaryPink, label: '30m+'),
                  SizedBox(width: 8),
                  _HeatDot(color: SakuraColors.rose, label: '60m+'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeatDot extends StatelessWidget {
  const _HeatDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: SakuraColors.muted)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.valueText,
    required this.meta,
    required this.icon,
    required this.tone,
    required this.variant,
    required this.footer,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final String valueText;
  final String meta;
  final IconData icon;
  final String tone;
  final GlassVariant variant;
  final Widget footer;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      variant: variant,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ToneIconBox(icon: icon, tone: tone, size: 32, iconSize: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: SakuraColors.plum,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const Spacer(),
          Text(
            valueText,
            style: sakuraDisplayStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: SakuraColors.plum,
            ),
          ),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: SakuraColors.muted),
          ),
          const SizedBox(height: 10),
          footer,
        ],
      ),
    );
  }
}

class _MiniWeekStrip extends StatelessWidget {
  const _MiniWeekStrip({
    required this.weekStartDay,
    required this.today,
    required this.sessions,
  });

  final String weekStartDay;
  final String today;
  final List<StudySession> sessions;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final d = addDays(weekStartDay, i);
        final logged = sessions.any((s) => s.studyDate == d);
        final isToday = d == today;
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: logged
                ? SakuraColors.rose
                : Colors.white.withValues(alpha: 0.7),
            border: Border.all(
              color: isToday
                  ? SakuraColors.rose
                  : SakuraColors.primaryPink.withValues(alpha: 0.5),
            ),
          ),
          child: Center(
            child: Text(
              weekPlan[i].day[0],
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: logged ? Colors.white : SakuraColors.muted,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _MilestoneLink extends StatelessWidget {
  const _MilestoneLink({
    required this.icon,
    required this.label,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ToneIconBox(icon: icon, tone: 'rose', size: 34, iconSize: 17),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: PhasePill(text: trailing, tone: 'lavender'),
      onTap: onTap,
    );
  }
}
