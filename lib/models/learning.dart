import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'catalog.dart';

bool _tzInitialized = false;

void ensureTimezonesInitialized() {
  if (_tzInitialized) return;
  tzdata.initializeTimeZones();
  _tzInitialized = true;
}

class Profile {
  const Profile({
    required this.id,
    required this.displayName,
    this.avatarUrl,
    required this.degree,
    required this.specialization,
    required this.weeklyMinutes,
    required this.weeklyMinutesCeiling,
    required this.dailyMinutes,
    required this.timezone,
    required this.learningStart,
  });

  final String id;
  final String displayName;
  final String? avatarUrl;
  final String degree;
  final String specialization;
  final int weeklyMinutes;
  final int weeklyMinutesCeiling;
  final int dailyMinutes;
  final String timezone;
  final String learningStart;

  Profile copyWith({
    String? id,
    String? displayName,
    String? avatarUrl,
    bool clearAvatar = false,
    String? degree,
    String? specialization,
    int? weeklyMinutes,
    int? weeklyMinutesCeiling,
    int? dailyMinutes,
    String? timezone,
    String? learningStart,
  }) {
    return Profile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
      degree: degree ?? this.degree,
      specialization: specialization ?? this.specialization,
      weeklyMinutes: weeklyMinutes ?? this.weeklyMinutes,
      weeklyMinutesCeiling: weeklyMinutesCeiling ?? this.weeklyMinutesCeiling,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      timezone: timezone ?? this.timezone,
      learningStart: learningStart ?? this.learningStart,
    );
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      displayName: json['display_name'] as String? ?? 'Learner',
      avatarUrl: json['avatar_url'] as String?,
      degree:
          json['degree'] as String? ??
          'BTech in Artificial Intelligence and Machine Learning',
      specialization:
          json['specialization'] as String? ?? 'NLP & LLM Engineering',
      weeklyMinutes: (json['weekly_minutes'] as num?)?.toInt() ?? 630,
      weeklyMinutesCeiling:
          (json['weekly_minutes_ceiling'] as num?)?.toInt() ?? 840,
      dailyMinutes: (json['daily_minutes'] as num?)?.toInt() ?? 105,
      timezone: json['timezone'] as String? ?? 'Asia/Kolkata',
      learningStart: json['learning_start'] as String? ?? dateKey(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'display_name': displayName,
        'avatar_url': avatarUrl,
        'degree': degree,
        'specialization': specialization,
        'weekly_minutes': weeklyMinutes,
        'weekly_minutes_ceiling': weeklyMinutesCeiling,
        'daily_minutes': dailyMinutes,
        'timezone': timezone,
        'learning_start': learningStart,
      };
}

class TopicProgress {
  const TopicProgress({
    required this.topicId,
    required this.status,
    required this.completedAt,
  });

  final String topicId;
  final String status; // 'completed' | 'revised'
  final String completedAt;

  factory TopicProgress.fromJson(Map<String, dynamic> json) {
    return TopicProgress(
      topicId: json['topic_id'] as String,
      status: json['status'] as String,
      completedAt: json['completed_at'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'topic_id': topicId,
        'status': status,
        'completed_at': completedAt,
      };
}

class TaskProgress {
  const TaskProgress({required this.taskId, required this.completedAt});

  final String taskId;
  final String completedAt;

  factory TaskProgress.fromJson(Map<String, dynamic> json) {
    return TaskProgress(
      taskId: json['task_id'] as String,
      completedAt: json['completed_at'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'task_id': taskId,
        'completed_at': completedAt,
      };
}

class StudySession {
  const StudySession({
    required this.id,
    this.courseId,
    required this.minutes,
    required this.category,
    required this.studyDate,
    this.note,
  });

  final String id;
  final String? courseId;
  final int minutes;
  final String category; // 'Learning' | 'Coding' | 'Revision' | 'Project'
  final String studyDate; // YYYY-MM-DD
  final String? note;

  factory StudySession.fromJson(Map<String, dynamic> json) {
    return StudySession(
      id: json['id'] as String,
      courseId: json['course_id'] as String?,
      minutes: (json['minutes'] as num).toInt(),
      category: json['category'] as String,
      studyDate: (json['study_date'] as String).substring(0, 10),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'course_id': courseId,
        'minutes': minutes,
        'category': category,
        'study_date': studyDate,
        'note': note,
      };
}

class RevisionRecord {
  const RevisionRecord({
    required this.id,
    required this.topicId,
    required this.round,
    required this.scheduledFor,
    required this.confidence,
    required this.difficult,
    this.completedAt,
  });

  final String id;
  final String topicId;
  final int round;
  final String scheduledFor; // YYYY-MM-DD
  final int confidence;
  final bool difficult;
  final String? completedAt;

  RevisionRecord copyWith({
    String? id,
    String? topicId,
    int? round,
    String? scheduledFor,
    int? confidence,
    bool? difficult,
    String? completedAt,
    bool clearCompleted = false,
  }) {
    return RevisionRecord(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      round: round ?? this.round,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      confidence: confidence ?? this.confidence,
      difficult: difficult ?? this.difficult,
      completedAt: clearCompleted ? null : (completedAt ?? this.completedAt),
    );
  }

  factory RevisionRecord.fromJson(Map<String, dynamic> json) {
    return RevisionRecord(
      id: json['id'] as String,
      topicId: json['topic_id'] as String,
      round: (json['round'] as num).toInt(),
      scheduledFor: (json['scheduled_for'] as String).substring(0, 10),
      confidence: (json['confidence'] as num).toInt(),
      difficult: json['difficult'] as bool? ?? false,
      completedAt: json['completed_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic_id': topicId,
        'round': round,
        'scheduled_for': scheduledFor,
        'confidence': confidence,
        'difficult': difficult,
        'completed_at': completedAt,
      };
}

class UserNote {
  const UserNote({
    required this.id,
    this.courseId,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String? courseId;
  final String title;
  final String body;
  final String updatedAt;

  factory UserNote.fromJson(Map<String, dynamic> json) {
    return UserNote(
      id: json['id'] as String,
      courseId: json['course_id'] as String?,
      title: json['title'] as String,
      body: json['body'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'course_id': courseId,
        'title': title,
        'body': body,
        'updated_at': updatedAt,
      };
}

class ProjectRecord {
  const ProjectRecord({
    required this.id,
    this.templateId,
    required this.title,
    required this.description,
    required this.skills,
    required this.languages,
    required this.libraries,
    required this.dataset,
    required this.repository,
    required this.status,
    this.startedOn,
    this.completedOn,
    required this.metrics,
    required this.screenshots,
    required this.documentation,
    required this.shared,
  });

  final String id;
  final String? templateId;
  final String title;
  final String description;
  final String skills;
  final String languages;
  final String libraries;
  final String dataset;
  final String repository;
  final String status; // 'Planned' | 'In progress' | 'Completed'
  final String? startedOn;
  final String? completedOn;
  final String metrics;
  final String screenshots;
  final String documentation;
  final bool shared;

  factory ProjectRecord.fromJson(Map<String, dynamic> json) {
    return ProjectRecord(
      id: json['id'] as String,
      templateId: json['template_id'] as String?,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      skills: json['skills'] as String? ?? '',
      languages: json['languages'] as String? ?? 'Python',
      libraries: json['libraries'] as String? ?? '',
      dataset: json['dataset'] as String? ?? '',
      repository: json['repository'] as String? ?? '',
      status: json['status'] as String? ?? 'Planned',
      startedOn: json['started_on'] as String?,
      completedOn: json['completed_on'] as String?,
      metrics: json['metrics'] as String? ?? '',
      screenshots: json['screenshots'] as String? ?? '',
      documentation: json['documentation'] as String? ?? '',
      shared: json['shared'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'template_id': templateId,
        'title': title,
        'description': description,
        'skills': skills,
        'languages': languages,
        'libraries': libraries,
        'dataset': dataset,
        'repository': repository,
        'status': status,
        'started_on': startedOn,
        'completed_on': completedOn,
        'metrics': metrics,
        'screenshots': screenshots,
        'documentation': documentation,
        'shared': shared,
      };
}

class WeeklyGoal {
  const WeeklyGoal({required this.weekOf, required this.item});

  final String weekOf;
  final String item;

  factory WeeklyGoal.fromJson(Map<String, dynamic> json) {
    return WeeklyGoal(
      weekOf: (json['week_of'] as String).substring(0, 10),
      item: json['item'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'week_of': weekOf, 'item': item};
}

class Achievement {
  const Achievement({
    required this.code,
    required this.title,
    required this.earnedAt,
  });

  final String code;
  final String title;
  final String earnedAt;

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      code: json['code'] as String,
      title: json['title'] as String,
      earnedAt: json['earned_at'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'earned_at': earnedAt,
      };
}

class ActivityLog {
  const ActivityLog({
    required this.event,
    required this.label,
    required this.createdAt,
  });

  final String event;
  final String label;
  final String createdAt;

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      event: json['event'] as String,
      label: json['label'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'event': event,
        'label': label,
        'created_at': createdAt,
      };
}

class StudyDaySummary {
  const StudyDaySummary({required this.studyDate, required this.minutes});

  final String studyDate;
  final int minutes;

  factory StudyDaySummary.fromJson(Map<String, dynamic> json) {
    return StudyDaySummary(
      studyDate: (json['study_date'] as String).substring(0, 10),
      minutes: (json['minutes'] as num).toInt(),
    );
  }
}

class PartnerAchievement {
  const PartnerAchievement({required this.title, required this.earnedAt});

  final String title;
  final String earnedAt;

  factory PartnerAchievement.fromJson(Map<String, dynamic> json) {
    return PartnerAchievement(
      title: json['title'] as String,
      earnedAt: json['earned_at'] as String,
    );
  }
}

class PartnerSummary {
  const PartnerSummary({
    required this.id,
    required this.name,
    this.avatar,
    required this.topics,
    required this.tasks,
    required this.completedCourses,
    required this.studyDays,
    required this.today,
    required this.revisions,
    required this.projects,
    required this.sharedProjects,
    required this.achievements,
  });

  final String id;
  final String name;
  final String? avatar;
  final int topics;
  final int tasks;
  final List<String> completedCourses;
  final List<StudyDaySummary> studyDays;
  final String today;
  final int revisions;
  final int projects;
  final List<String> sharedProjects;
  final List<PartnerAchievement> achievements;

  factory PartnerSummary.fromJson(Map<String, dynamic> json) {
    return PartnerSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      avatar: json['avatar'] as String?,
      topics: (json['topics'] as num?)?.toInt() ?? 0,
      tasks: (json['tasks'] as num?)?.toInt() ?? 0,
      completedCourses: (json['completed_courses'] as List<dynamic>? ?? const [])
          .cast<String>(),
      studyDays: (json['study_days'] as List<dynamic>? ?? const [])
          .map((e) => StudyDaySummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      today: (json['today'] as String? ?? dateKey()).substring(0, 10),
      revisions: (json['revisions'] as num?)?.toInt() ?? 0,
      projects: (json['projects'] as num?)?.toInt() ?? 0,
      sharedProjects: (json['shared_projects'] as List<dynamic>? ?? const [])
          .cast<String>(),
      achievements: (json['achievements'] as List<dynamic>? ?? const [])
          .map((e) => PartnerAchievement.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Snapshot {
  const Snapshot({
    required this.profile,
    required this.topics,
    required this.tasks,
    required this.sessions,
    required this.revisions,
    required this.notes,
    required this.projects,
    required this.goals,
    required this.achievements,
    required this.activities,
    this.groupId,
    required this.partners,
  });

  final Profile profile;
  final List<TopicProgress> topics;
  final List<TaskProgress> tasks;
  final List<StudySession> sessions;
  final List<RevisionRecord> revisions;
  final List<UserNote> notes;
  final List<ProjectRecord> projects;
  final List<WeeklyGoal> goals;
  final List<Achievement> achievements;
  final List<ActivityLog> activities;
  final String? groupId;
  final List<PartnerSummary> partners;

  Snapshot copyWith({
    Profile? profile,
    List<TopicProgress>? topics,
    List<TaskProgress>? tasks,
    List<StudySession>? sessions,
    List<RevisionRecord>? revisions,
    List<UserNote>? notes,
    List<ProjectRecord>? projects,
    List<WeeklyGoal>? goals,
    List<Achievement>? achievements,
    List<ActivityLog>? activities,
    String? groupId,
    bool clearGroupId = false,
    List<PartnerSummary>? partners,
  }) {
    return Snapshot(
      profile: profile ?? this.profile,
      topics: topics ?? this.topics,
      tasks: tasks ?? this.tasks,
      sessions: sessions ?? this.sessions,
      revisions: revisions ?? this.revisions,
      notes: notes ?? this.notes,
      projects: projects ?? this.projects,
      goals: goals ?? this.goals,
      achievements: achievements ?? this.achievements,
      activities: activities ?? this.activities,
      groupId: clearGroupId ? null : (groupId ?? this.groupId),
      partners: partners ?? this.partners,
    );
  }

  factory Snapshot.fromJson(Map<String, dynamic> json) {
    return Snapshot(
      profile: Profile.fromJson(json['profile'] as Map<String, dynamic>),
      topics: (json['topics'] as List<dynamic>? ?? const [])
          .map((e) => TopicProgress.fromJson(e as Map<String, dynamic>))
          .toList(),
      tasks: (json['tasks'] as List<dynamic>? ?? const [])
          .map((e) => TaskProgress.fromJson(e as Map<String, dynamic>))
          .toList(),
      sessions: (json['sessions'] as List<dynamic>? ?? const [])
          .map((e) => StudySession.fromJson(e as Map<String, dynamic>))
          .toList(),
      revisions: (json['revisions'] as List<dynamic>? ?? const [])
          .map((e) => RevisionRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: (json['notes'] as List<dynamic>? ?? const [])
          .map((e) => UserNote.fromJson(e as Map<String, dynamic>))
          .toList(),
      projects: (json['projects'] as List<dynamic>? ?? const [])
          .map((e) => ProjectRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      goals: (json['goals'] as List<dynamic>? ?? const [])
          .map((e) => WeeklyGoal.fromJson(e as Map<String, dynamic>))
          .toList(),
      achievements: (json['achievements'] as List<dynamic>? ?? const [])
          .map((e) => Achievement.fromJson(e as Map<String, dynamic>))
          .toList(),
      activities: (json['activities'] as List<dynamic>? ?? const [])
          .map((e) => ActivityLog.fromJson(e as Map<String, dynamic>))
          .toList(),
      groupId: json['group_id'] as String?,
      partners: (json['partners'] as List<dynamic>? ?? const [])
          .map((e) => PartnerSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class FocusTimerState {
  const FocusTimerState({
    required this.id,
    required this.minutes,
    required this.remainingMs,
    this.endsAtMs,
    required this.courseId,
  });

  final String id;
  final int minutes;
  final int remainingMs;
  final int? endsAtMs;
  final String courseId;

  int currentRemainingMs(int nowMs) {
    if (endsAtMs == null) return math.max(0, remainingMs);
    return math.max(0, endsAtMs! - nowMs);
  }

  bool isRunning(int nowMs) => endsAtMs != null && currentRemainingMs(nowMs) > 0;

  int elapsedMinutes(int nowMs) {
    final rem = currentRemainingMs(nowMs);
    return math.max(0, ((minutes * 60000 - rem) / 60000).floor());
  }

  factory FocusTimerState.fromJson(Map<String, dynamic> json) {
    return FocusTimerState(
      id: json['id'] as String,
      minutes: (json['minutes'] as num).toInt(),
      remainingMs: (json['remainingMs'] as num).toInt(),
      endsAtMs: (json['endsAtMs'] as num?)?.toInt(),
      courseId: json['courseId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'minutes': minutes,
        'remainingMs': remainingMs,
        'endsAtMs': endsAtMs,
        'courseId': courseId,
      };
}

class DayPlan {
  const DayPlan({required this.day, required this.type, required this.tasks});

  final String day;
  final String type;
  final List<String> tasks;
}

class BadgeInfo {
  const BadgeInfo({
    required this.code,
    required this.title,
    required this.goal,
  });

  final String code;
  final String title;
  final String goal;
}

const List<DayPlan> weekPlan = [
  DayPlan(
    day: 'Monday',
    type: 'New learning',
    tasks: [
      'Watch a course lesson',
      'Summarise new concepts',
      'Update the module checklist',
    ],
  ),
  DayPlan(
    day: 'Tuesday',
    type: 'Programming',
    tasks: [
      'Practise with a Python library',
      'Implement an ML algorithm',
      'Review and test your code',
    ],
  ),
  DayPlan(
    day: 'Wednesday',
    type: 'New learning',
    tasks: [
      'Watch a course lesson',
      'Work on an assignment',
      'Attempt a quiz',
    ],
  ),
  DayPlan(
    day: 'Thursday',
    type: 'Mathematics & concepts',
    tasks: [
      'Solve a mathematical problem',
      'Review a difficult concept',
      'Verify the result in Python',
    ],
  ),
  DayPlan(
    day: 'Friday',
    type: 'Project development',
    tasks: [
      'Run a project experiment',
      'Record model results',
      'Commit progress to GitHub',
    ],
  ),
  DayPlan(
    day: 'Saturday',
    type: 'Weekly revision',
    tasks: [
      'Review the week’s notes',
      'Redo a coding problem',
      'Reattempt missed questions',
      'Finish a pending assignment',
    ],
  ),
  DayPlan(
    day: 'Sunday',
    type: 'Assessment & revision',
    tasks: [
      'Take a self-assessment',
      'Revise one coding concept',
      'Review mistakes',
      'Plan next week',
    ],
  ),
];

const List<String> careerTasks = [
  'Publish a reproducible project with data and setup instructions',
  'Write a README that explains the problem, metrics and limitations',
  'Pin three relevant repositories on GitHub',
  'Practise explaining one project in an interview',
  'Review core ML concepts and complete a mock interview',
  'Tailor your résumé and shortlist internship opportunities',
];

const List<BadgeInfo> starterBadges = [
  BadgeInfo(
    code: 'first-topic',
    title: 'First Blossom',
    goal: 'Complete or revise your first topic.',
  ),
  BadgeInfo(
    code: 'first-session',
    title: 'Steady Beginnings',
    goal: 'Log your first study session.',
  ),
  BadgeInfo(
    code: 'first-revision',
    title: 'Deepened Roots',
    goal: 'Finish your first scheduled revision.',
  ),
  BadgeInfo(
    code: 'first-project',
    title: 'Portfolio in Bloom',
    goal: 'Complete your first portfolio project.',
  ),
];

bool isValidTimezone(String zone) {
  ensureTimezonesInitialized();
  try {
    tz.getLocation(zone);
    return true;
  } catch (_) {
    return false;
  }
}

String dateKey([DateTime? date, String zone = 'Asia/Kolkata']) {
  ensureTimezonesInitialized();
  final dt = (date ?? DateTime.now()).toUtc();
  try {
    final location = tz.getLocation(zone);
    final zoned = tz.TZDateTime.from(dt, location);
    return '${zoned.year.toString().padLeft(4, '0')}-'
        '${zoned.month.toString().padLeft(2, '0')}-'
        '${zoned.day.toString().padLeft(2, '0')}';
  } catch (_) {
    final local = (date ?? DateTime.now()).toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}

String localDayFromIso(String stamp, String timezone) {
  try {
    final parsed = DateTime.parse(stamp);
    return dateKey(parsed, timezone);
  } catch (_) {
    return stamp.length >= 10 ? stamp.substring(0, 10) : stamp;
  }
}

DateTime _parseDayUtc(String day) {
  final clean = day.length >= 10 ? day.substring(0, 10) : day;
  return DateTime.parse('${clean}T12:00:00Z');
}

String addDays(String day, int n) {
  final dt = _parseDayUtc(day).add(Duration(days: n));
  return '${dt.year.toString().padLeft(4, '0')}-'
      '${dt.month.toString().padLeft(2, '0')}-'
      '${dt.day.toString().padLeft(2, '0')}';
}

String weekStart(String day) {
  final dt = _parseDayUtc(day);
  // DateTime.weekday: Monday = 1 ... Sunday = 7
  return addDays(day, -(dt.weekday - 1));
}

String dateLabel(
  String day, {
  bool includeWeekday = false,
  bool longMonth = false,
  bool includeYear = false,
}) {
  final dt = _parseDayUtc(day);
  String fmt(String pattern) {
    try {
      return DateFormat(pattern, 'en_GB').format(dt);
    } catch (_) {
      return DateFormat(pattern).format(dt);
    }
  }

  final buffer = StringBuffer();
  if (includeWeekday) {
    buffer.write(fmt('EEEE'));
    buffer.write(', ');
  }
  buffer.write(fmt(longMonth ? 'd MMMM' : 'd MMM'));
  if (includeYear) {
    buffer.write(' ');
    buffer.write(fmt('yy'));
  }
  return buffer.toString();
}

String weekdayShort(String day) {
  final dt = _parseDayUtc(day);
  try {
    return DateFormat('EEE', 'en_GB').format(dt);
  } catch (_) {
    return DateFormat('EEE').format(dt);
  }
}

String hoursLabel(int minutes) {
  final value = (minutes / 60.0).toStringAsFixed(1);
  final trimmed = value.endsWith('.0') ? value.substring(0, value.length - 2) : value;
  return '${trimmed}h';
}

String weeklyTargetLabel(Profile profile) {
  if (profile.weeklyMinutes == profile.weeklyMinutesCeiling) {
    return hoursLabel(profile.weeklyMinutes);
  }
  final minLabel = hoursLabel(profile.weeklyMinutes);
  final maxLabel = hoursLabel(profile.weeklyMinutesCeiling);
  return '${minLabel.substring(0, minLabel.length - 1)}–$maxLabel';
}

int percent(int done, int total) {
  if (total <= 0) return 0;
  if (done >= total) return 100;
  return math.min(99, (done * 100) ~/ total);
}

/// Coursework determines completion. Practice contributes up to 20% of the
/// remaining distance over 336 hours (32 weeks * 630 min/week).
double growthProgress(int done, int total, int minutes) {
  if (total <= 0) return 0;
  if (done >= total) return 100;
  final coursework = done / total;
  final practice = math.min(minutes / (32 * 630), 1.0);
  return math.min(99.99, (coursework + (1 - coursework) * practice * 0.2) * 100);
}

String growthLabel(double value) {
  if (value > 0 && value < 0.01) return '<0.01%';
  if (value < 1) {
    final fixed = double.parse(value.toStringAsFixed(2));
    return '$fixed%';
  }
  final floored = (value * 10).floor() / 10;
  final text = floored.toStringAsFixed(1);
  return text.endsWith('.0')
      ? '${text.substring(0, text.length - 2)}%'
      : '$text%';
}

int streak(List<String> days, String today) {
  final done = days.toSet();
  var day = done.contains(today) ? today : addDays(today, -1);
  var count = 0;
  while (done.contains(day)) {
    count++;
    day = addDays(day, -1);
  }
  return count;
}

Set<String> checklistIds(Snapshot snapshot) {
  return {
    ...snapshot.topics.map((t) => t.topicId),
    ...snapshot.tasks.map((t) => t.taskId),
  };
}

({int total, int done}) moduleCounts(CourseModule module, Set<String> done) {
  final total = module.topics.length + module.tasks.length;
  var count = 0;
  for (final t in module.topics) {
    if (done.contains(t.id)) count++;
  }
  for (final t in module.tasks) {
    if (done.contains(t.id)) count++;
  }
  return (total: total, done: count);
}

({int total, int done}) courseCounts(Course course, Set<String> done) {
  var total = 0;
  var count = 0;
  for (final m in course.modules) {
    final c = moduleCounts(m, done);
    total += c.total;
    count += c.done;
  }
  return (total: total, done: count);
}

class CourseWithProgress {
  const CourseWithProgress({
    required this.course,
    required this.total,
    required this.done,
  });

  final Course course;
  final int total;
  final int done;

  bool get isComplete => total > 0 && done == total;
}

class UpcomingQuiz {
  const UpcomingQuiz({required this.task, required this.course});

  final LearningTask task;
  final Course course;
}

class LearningStats {
  const LearningStats({
    this.current,
    this.module,
    this.nextItemId,
    this.nextItemTitle,
    required this.all,
    required this.done,
    required this.completedCoursesCount,
    required this.courses,
    required this.today,
    required this.week,
    required this.studyMinutes,
    required this.weekMinutes,
    required this.dayStreak,
    required this.effortMonth,
    required this.upcomingQuizzes,
    required this.progress,
    required this.growth,
    required this.onTrack,
  });

  final CourseWithProgress? current;
  final CourseModule? module;
  final String? nextItemId;
  final String? nextItemTitle;
  final int all;
  final Set<String> done;
  final int completedCoursesCount;
  final List<CourseWithProgress> courses;
  final String today;
  final String week;
  final int studyMinutes;
  final int weekMinutes;
  final int dayStreak;
  final int effortMonth;
  final List<UpcomingQuiz> upcomingQuizzes;
  final int progress;
  final double growth;
  final bool onTrack;
}

LearningStats learningStats(Catalog catalog, Snapshot snapshot) {
  final done = checklistIds(snapshot);
  final courses = catalog.courses.map((course) {
    final counts = courseCounts(course, done);
    return CourseWithProgress(
      course: course,
      total: counts.total,
      done: counts.done,
    );
  }).toList();

  CourseWithProgress? current;
  for (final c in courses) {
    if (c.done < c.total) {
      current = c;
      break;
    }
  }

  CourseModule? currentModule;
  if (current != null) {
    for (final m in current.course.modules) {
      final counts = moduleCounts(m, done);
      if (counts.done < counts.total) {
        currentModule = m;
        break;
      }
    }
  }

  String? nextId;
  String? nextTitle;
  if (currentModule != null) {
    for (final t in currentModule.topics) {
      if (!done.contains(t.id)) {
        nextId = t.id;
        nextTitle = t.title;
        break;
      }
    }
    if (nextId == null) {
      for (final t in currentModule.tasks) {
        if (!done.contains(t.id)) {
          nextId = t.id;
          nextTitle = t.title;
          break;
        }
      }
    }
  }

  final all = courses.fold<int>(0, (sum, c) => sum + c.total);
  final completed = courses.where((c) => c.isComplete).length;
  final today = dateKey(DateTime.now(), snapshot.profile.timezone);
  final week = weekStart(today);
  final studyMinutes = snapshot.sessions.fold<int>(0, (s, e) => s + e.minutes);
  final weekMinutes = snapshot.sessions
      .where((s) => s.studyDate.compareTo(week) >= 0 && s.studyDate.compareTo(today) <= 0)
      .fold<int>(0, (sum, s) => sum + s.minutes);
  final dayStreak = streak(
    snapshot.sessions.map((s) => s.studyDate).toList(),
    today,
  );

  final startDt = _parseDayUtc(snapshot.profile.learningStart);
  final todayDt = _parseDayUtc(today);
  final diffMs = todayDt.millisecondsSinceEpoch - startDt.millisecondsSinceEpoch;
  final effortMonth = math.max(1, math.min(8, (diffMs ~/ 2629746000) + 1));

  final expected = courses
      .where((c) => c.course.month < effortMonth)
      .fold<int>(0, (sum, c) => sum + c.total);
  final finishedInPlan = courses
      .where((c) => c.course.month < effortMonth)
      .fold<int>(0, (sum, c) => sum + c.done);

  final upcomingQuizzes = <UpcomingQuiz>[];
  for (final c in courses) {
    for (final m in c.course.modules) {
      for (final t in m.tasks) {
        if (t.kind == TaskKind.quiz && !done.contains(t.id)) {
          upcomingQuizzes.add(UpcomingQuiz(task: t, course: c.course));
        }
      }
    }
  }

  return LearningStats(
    current: current,
    module: currentModule,
    nextItemId: nextId,
    nextItemTitle: nextTitle,
    all: all,
    done: done,
    completedCoursesCount: completed,
    courses: courses,
    today: today,
    week: week,
    studyMinutes: studyMinutes,
    weekMinutes: weekMinutes,
    dayStreak: dayStreak,
    effortMonth: effortMonth,
    upcomingQuizzes: upcomingQuizzes,
    progress: percent(done.length, all),
    growth: growthProgress(done.length, all, studyMinutes),
    onTrack: finishedInPlan >= expected,
  );
}

Snapshot emptySnapshot() {
  return Snapshot(
    profile: Profile(
      id: 'preview',
      displayName: 'Learner',
      avatarUrl: null,
      degree: 'BTech in Artificial Intelligence and Machine Learning',
      specialization: 'NLP & LLM Engineering',
      weeklyMinutes: 630,
      weeklyMinutesCeiling: 840,
      dailyMinutes: 105,
      timezone: 'Asia/Kolkata',
      learningStart: dateKey(),
    ),
    topics: const [],
    tasks: const [],
    sessions: const [],
    revisions: const [],
    notes: const [],
    projects: const [],
    goals: const [],
    achievements: const [],
    activities: const [],
    groupId: null,
    partners: const [],
  );
}
