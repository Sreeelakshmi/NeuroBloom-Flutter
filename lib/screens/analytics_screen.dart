import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, required this.controller});
  final NeuroBloomController controller;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _range = '30'; // '7' | '30' | '90' | 'all'

  @override
  Widget build(BuildContext context) {
    final catalog = widget.controller.catalog!;
    final snap = widget.controller.snapshot;
    final stats = widget.controller.stats;
    final partner =
        snap.partners.where((p) => p.id != snap.profile.id).firstOrNull;
    final today = stats.today;
    final tz = snap.profile.timezone;

    final checkDates = <String>[
      ...snap.topics.map((t) => localDayFromIso(t.completedAt, tz)),
      ...snap.tasks.map((t) => localDayFromIso(t.completedAt, tz)),
    ];
    final allDates = <String>[
      ...snap.sessions.map((s) => s.studyDate),
      ...checkDates,
      ...snap.revisions
          .where((r) => r.completedAt != null)
          .map((r) => localDayFromIso(r.completedAt!, tz)),
      ...snap.projects
          .where((p) => p.completedOn != null)
          .map((p) => p.completedOn!),
      today,
    ]..sort();

    final since = _range == 'all'
        ? allDates.first
        : addDays(today, 1 - int.parse(_range));
    bool inWindow(String d) =>
        d.compareTo(since) >= 0 && d.compareTo(today) <= 0;

    final daily = snap.sessions.where((s) => inWindow(s.studyDate)).toList();
    final revisions = snap.revisions
        .where((r) =>
            r.completedAt != null && inWindow(localDayFromIso(r.completedAt!, tz)))
        .toList();
    final completedProjects = snap.projects
        .where((p) =>
            p.status == 'Completed' &&
            (_range == 'all' || (p.completedOn != null && inWindow(p.completedOn!))))
        .toList();
    final topicNow = snap.topics
        .where((t) => inWindow(localDayFromIso(t.completedAt, tz)))
        .length;

    final completedItemDay = <String, String>{};
    for (final t in snap.topics) {
      completedItemDay[t.topicId] = localDayFromIso(t.completedAt, tz);
    }
    for (final t in snap.tasks) {
      completedItemDay[t.taskId] = localDayFromIso(t.completedAt, tz);
    }
    final completedCourseDates = <String>[];
    for (final c in catalog.courses) {
      final itemDays = c.modules
          .expand((m) => [
                ...m.topics.map((t) => completedItemDay[t.id]),
                ...m.tasks.map((t) => completedItemDay[t.id]),
              ])
          .toList();
      if (itemDays.isNotEmpty && itemDays.every((d) => d != null)) {
        final nonNull = itemDays.cast<String>()..sort();
        if (inWindow(nonNull.last)) {
          completedCourseDates.add(nonNull.last);
        }
      }
    }

    final spanDays = math.max(
      1,
      DateTime.parse('${today}T12:00:00Z')
          .difference(DateTime.parse('${since}T12:00:00Z'))
          .inDays,
    );
    final step = _range == '7'
        ? 1
        : _range == '30'
            ? 5
            : _range == '90'
                ? 10
                : math.max(1, (spanDays / 15).ceil());

    final trend = <({String label, int progress, int revisions})>[];
    for (var cursor = since;
        cursor.compareTo(today) <= 0;
        cursor = addDays(cursor, step)) {
      final rawEnd = addDays(cursor, step - 1);
      final end = rawEnd.compareTo(today) > 0 ? today : rawEnd;
      final doneByEnd = checkDates.where((d) => d.compareTo(end) <= 0).length;
      final revInBucket = revisions.where((r) {
        final day = localDayFromIso(r.completedAt!, tz);
        return day.compareTo(cursor) >= 0 && day.compareTo(end) <= 0;
      }).length;
      trend.add((
        label: dateLabel(end),
        progress: percent(doneByEnd, stats.all),
        revisions: revInBucket,
      ));
    }

    final monthlyMap = <String, int>{};
    for (final s in daily) {
      final ym = s.studyDate.substring(0, 7);
      final prev = monthlyMap[ym] ?? 0;
      monthlyMap[ym] = prev + s.minutes;
    }
    final monthlyKeys = monthlyMap.keys.toList()..sort();
    final monthly = monthlyKeys
        .map((m) => (
              label: dateLabel('$m-01', includeYear: true),
              hours: (monthlyMap[m]! / 60.0),
            ))
        .toList();

    final week = weekStart(today);
    final weeklyComparison = List.generate(7, (i) {
      final d = addDays(week, i);
      final myMin = snap.sessions
          .where((s) => s.studyDate == d)
          .fold<int>(0, (sum, s) => sum + s.minutes);
      final partnerMin = partner?.studyDays
              .where((sd) => sd.studyDate == d)
              .fold<int>(0, (sum, sd) => sum + sd.minutes) ??
          0;
      return (
        label: weekdayShort(d),
        you: myMin / 60.0,
        partner: partnerMin / 60.0,
      );
    });

    final outputs = [
      ('Topics', topicNow),
      ('Courses', completedCourseDates.length),
      ('Revisions', revisions.length),
      ('Projects', completedProjects.length),
    ];

    final studyHoursTotal =
        hoursLabel(daily.fold<int>(0, (s, d) => s + d.minutes));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Analytics', style: sakuraDisplayStyle(fontSize: 26)),
                  const Text(
                    'See how your study sessions translate into consistent progress.',
                    style: TextStyle(color: SakuraColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            DropdownButton<String>(
              value: _range,
              items: const [
                DropdownMenuItem(value: '7', child: Text('Last 7 days')),
                DropdownMenuItem(value: '30', child: Text('Last 30 days')),
                DropdownMenuItem(value: '90', child: Text('Last 3 months')),
                DropdownMenuItem(value: 'all', child: Text('All time')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _range = v);
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _SummaryTile('Study time', studyHoursTotal, Icons.schedule_rounded, 'rose'),
            _SummaryTile('Topics completed', '$topicNow', Icons.menu_book_rounded, 'lavender'),
            _SummaryTile('Revisions complete', '${revisions.length}', Icons.refresh_rounded, 'sage'),
            _SummaryTile('Projects completed', '${completedProjects.length}', Icons.spa_rounded, 'peach'),
          ],
        ),
        const SizedBox(height: 14),

        // 1. Overall Progress Line Chart
        _ChartCard(
          title: 'Overall progress',
          description: 'Percentage of the roadmap checklist complete.',
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: 100,
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: _axisTitles(
                bottomLabel: (idx) =>
                    idx >= 0 && idx < trend.length ? trend[idx].label : '',
                unit: '%',
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < trend.length; i++)
                      FlSpot(i.toDouble(), trend[i].progress.toDouble()),
                  ],
                  isCurved: true,
                  color: SakuraColors.rose,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: SakuraColors.primaryPink.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. Weekly Study Hours (You vs Partner)
        _ChartCard(
          title: 'Weekly study hours',
          description: partner != null
              ? 'This week with ${partner.name}.'
              : 'Your study time this week.',
          child: BarChart(
            BarChartData(
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: _axisTitles(
                bottomLabel: (idx) =>
                    idx >= 0 && idx < weeklyComparison.length
                        ? weeklyComparison[idx].label
                        : '',
                unit: 'h',
              ),
              barGroups: [
                for (var i = 0; i < weeklyComparison.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: weeklyComparison[i].you,
                        color: SakuraColors.rose,
                        width: partner != null ? 9 : 14,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(5),
                        ),
                      ),
                      if (partner != null)
                        BarChartRodData(
                          toY: weeklyComparison[i].partner,
                          color: SakuraColors.lavenderDeep.withValues(alpha: 0.65),
                          width: 9,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 3. Monthly Study Hours
        _ChartCard(
          title: 'Monthly study hours',
          description: 'Time logged each month in the selected range.',
          child: monthly.isEmpty
              ? const Center(
                  child: Text(
                    'No monthly sessions yet.',
                    style: TextStyle(color: SakuraColors.muted),
                  ),
                )
              : BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                    titlesData: _axisTitles(
                      bottomLabel: (idx) =>
                          idx >= 0 && idx < monthly.length ? monthly[idx].label : '',
                      unit: 'h',
                    ),
                    barGroups: [
                      for (var i = 0; i < monthly.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: monthly[i].hours,
                              color: SakuraColors.lavenderDeep.withValues(alpha: 0.72),
                              width: 18,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 14),

        // 4. Completion by Activity
        _ChartCard(
          title: 'Completion by activity',
          description: 'Topics, full courses, revisions and portfolio projects.',
          child: BarChart(
            BarChartData(
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: _axisTitles(
                bottomLabel: (idx) =>
                    idx >= 0 && idx < outputs.length ? outputs[idx].$1 : '',
              ),
              barGroups: [
                for (var i = 0; i < outputs.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: outputs[i].$2.toDouble(),
                        color: SakuraColors.sage,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 5. Revision Consistency
        _ChartCard(
          title: 'Revision consistency',
          description: 'Completed revision sessions in the selected range.',
          child: LineChart(
            LineChartData(
              minY: 0,
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: _axisTitles(
                bottomLabel: (idx) =>
                    idx >= 0 && idx < trend.length ? trend[idx].label : '',
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < trend.length; i++)
                      FlSpot(i.toDouble(), trend[i].revisions.toDouble()),
                  ],
                  isCurved: true,
                  color: SakuraColors.sage,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  FlTitlesData _axisTitles({
    required String Function(int index) bottomLabel,
    String unit = '',
  }) {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 38,
          getTitlesWidget: (value, _) => Text(
            '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)}$unit',
            style: const TextStyle(fontSize: 10.5, color: SakuraColors.muted),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 1,
          getTitlesWidget: (value, _) {
            final label = bottomLabel(value.toInt());
            if (label.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                label,
                style: const TextStyle(fontSize: 10, color: SakuraColors.muted),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile(this.label, this.value, this.icon, this.tone);
  final String label;
  final String value;
  final IconData icon;
  final String tone;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ToneIconBox(icon: icon, tone: tone, size: 30, iconSize: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(value, style: sakuraDisplayStyle(fontSize: 22)),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: sakuraDisplayStyle(fontSize: 19)),
          Text(
            description,
            style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
          ),
          const SizedBox(height: 16),
          SizedBox(height: 190, child: child),
        ],
      ),
    );
  }
}
