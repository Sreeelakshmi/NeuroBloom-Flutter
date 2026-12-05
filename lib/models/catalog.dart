import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Phase {
  const Phase({
    required this.id,
    required this.position,
    required this.title,
    required this.short,
    required this.color,
    required this.description,
    this.specializationUrl,
  });

  final String id;
  final int position;
  final String title;
  final String short;
  final String color;
  final String description;
  final String? specializationUrl;

  factory Phase.fromJson(Map<String, dynamic> json, [int? fallbackPosition]) {
    return Phase(
      id: json['id'] as String,
      position: (json['position'] as num?)?.toInt() ?? fallbackPosition ?? 1,
      title: json['title'] as String,
      short: json['short'] as String,
      color: json['color'] as String,
      description: json['description'] as String,
      specializationUrl: json['specialization_url'] as String?,
    );
  }
}

class MonthPlan {
  const MonthPlan({
    required this.month,
    required this.title,
    required this.focus,
  });

  final int month;
  final String title;
  final String focus;

  factory MonthPlan.fromJson(Map<String, dynamic> json, [int? fallbackMonth]) {
    return MonthPlan(
      month: (json['month'] as num?)?.toInt() ?? fallbackMonth ?? 1,
      title: json['title'] as String,
      focus: json['focus'] as String,
    );
  }
}

class Topic {
  const Topic({
    required this.id,
    required this.position,
    required this.title,
  });

  final String id;
  final int position;
  final String title;

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      position: (json['position'] as num).toInt(),
      title: json['title'] as String,
    );
  }
}

enum TaskKind {
  assignment,
  quiz,
  revision;

  static TaskKind fromString(String value) {
    switch (value) {
      case 'assignment':
        return TaskKind.assignment;
      case 'quiz':
        return TaskKind.quiz;
      default:
        return TaskKind.revision;
    }
  }

  String get label => name[0].toUpperCase() + name.substring(1);
}

class LearningTask {
  const LearningTask({
    required this.id,
    required this.position,
    required this.title,
    required this.kind,
  });

  final String id;
  final int position;
  final String title;
  final TaskKind kind;

  factory LearningTask.fromJson(Map<String, dynamic> json) {
    return LearningTask(
      id: json['id'] as String,
      position: (json['position'] as num).toInt(),
      title: json['title'] as String,
      kind: TaskKind.fromString(json['kind'] as String),
    );
  }
}

class CourseModule {
  const CourseModule({
    required this.id,
    required this.position,
    required this.title,
    required this.topics,
    required this.tasks,
  });

  final String id;
  final int position;
  final String title;
  final List<Topic> topics;
  final List<LearningTask> tasks;

  factory CourseModule.fromJson(Map<String, dynamic> json) {
    return CourseModule(
      id: json['id'] as String,
      position: (json['position'] as num).toInt(),
      title: json['title'] as String,
      topics: (json['topics'] as List<dynamic>? ?? const [])
          .map((e) => Topic.fromJson(e as Map<String, dynamic>))
          .toList(),
      tasks: (json['tasks'] as List<dynamic>? ?? const [])
          .map((e) => LearningTask.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Course {
  const Course({
    required this.id,
    required this.phaseId,
    required this.month,
    required this.position,
    required this.title,
    required this.provider,
    required this.instructor,
    required this.url,
    required this.description,
    required this.targetWeeks,
    required this.modules,
  });

  final String id;
  final String phaseId;
  final int month;
  final int position;
  final String title;
  final String provider;
  final String? instructor;
  final String url;
  final String description;
  final int? targetWeeks;
  final List<CourseModule> modules;

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      phaseId: json['phase_id'] as String,
      month: (json['month'] as num).toInt(),
      position: (json['position'] as num).toInt(),
      title: json['title'] as String,
      provider: json['provider'] as String,
      instructor: json['instructor'] as String?,
      url: json['url'] as String,
      description: json['description'] as String,
      targetWeeks: (json['target_weeks'] as num?)?.toInt(),
      modules: (json['modules'] as List<dynamic>? ?? const [])
          .map((e) => CourseModule.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ProjectTemplate {
  const ProjectTemplate({
    required this.id,
    required this.position,
    required this.title,
    required this.description,
    required this.skills,
    required this.libraries,
  });

  final String id;
  final int position;
  final String title;
  final String description;
  final String skills;
  final String libraries;

  factory ProjectTemplate.fromJson(Map<String, dynamic> json) {
    return ProjectTemplate(
      id: json['id'] as String,
      position: (json['position'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      skills: json['skills'] as String,
      libraries: json['libraries'] as String,
    );
  }
}

class Catalog {
  const Catalog({
    required this.phases,
    required this.months,
    required this.courses,
    required this.projects,
  });

  final List<Phase> phases;
  final List<MonthPlan> months;
  final List<Course> courses;
  final List<ProjectTemplate> projects;

  factory Catalog.fromRpcJson(Map<String, dynamic> json) {
    return Catalog(
      phases: (json['phases'] as List<dynamic>? ?? const [])
          .map((e) => Phase.fromJson(e as Map<String, dynamic>))
          .toList(),
      months: (json['months'] as List<dynamic>? ?? const [])
          .map((e) => MonthPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      courses: (json['courses'] as List<dynamic>? ?? const [])
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList(),
      projects: (json['projects'] as List<dynamic>? ?? const [])
          .map((e) => ProjectTemplate.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  factory Catalog.fromSourceJson(Map<String, dynamic> source) {
    final rawPhases = source['phases'] as List<dynamic>;
    final phases = <Phase>[
      for (var i = 0; i < rawPhases.length; i++)
        Phase.fromJson(rawPhases[i] as Map<String, dynamic>, i + 1),
    ];

    final rawMonths = source['months'] as List<dynamic>;
    final months = <MonthPlan>[
      for (var i = 0; i < rawMonths.length; i++)
        MonthPlan.fromJson(rawMonths[i] as Map<String, dynamic>, i + 1),
    ];

    final rawProjects = source['projects'] as List<dynamic>;
    final projects = <ProjectTemplate>[
      for (var i = 0; i < rawProjects.length; i++)
        () {
          final tuple = rawProjects[i] as List<dynamic>;
          return ProjectTemplate(
            id: tuple[0] as String,
            position: i + 1,
            title: tuple[1] as String,
            description: tuple[2] as String,
            skills: tuple[3] as String,
            libraries: tuple[4] as String,
          );
        }(),
    ];

    final rawCourses = source['courses'] as List<dynamic>;
    final courses = <Course>[
      for (var i = 0; i < rawCourses.length; i++)
        () {
          final c = rawCourses[i] as List<dynamic>;
          final id = c[0] as String;
          final phaseId = c[1] as String;
          final month = (c[2] as num).toInt();
          final title = c[3] as String;
          final provider = c[4] as String;
          final instructor = c[5] as String?;
          final path = c[6] as String;
          final description = c[7] as String;
          final rawModules = c[8] as List<dynamic>;

          final modules = <CourseModule>[];
          for (var j = 0; j < rawModules.length; j++) {
            final m = rawModules[j] as List<dynamic>;
            final moduleName = m[0] as String;
            final topicsStr = m[1] as String;
            final assignment = m[2] as String;
            final quiz = m[3] as String;
            final moduleId = '$id-${j + 1}';

            final topicTitles = topicsStr.split('|');
            final topics = <Topic>[
              for (var k = 0; k < topicTitles.length; k++)
                Topic(
                  id: '$moduleId-t${k + 1}',
                  position: k + 1,
                  title: topicTitles[k],
                ),
            ];

            final taskTitles = [
              assignment,
              quiz,
              'Recall the key ideas in ${moduleName.toLowerCase()} and redo one exercise from memory.',
            ];
            final tasks = <LearningTask>[
              for (var k = 0; k < TaskKind.values.length; k++)
                LearningTask(
                  id: '$moduleId-${TaskKind.values[k].name}',
                  position: k + 1,
                  title: taskTitles[k],
                  kind: TaskKind.values[k],
                ),
            ];

            modules.add(
              CourseModule(
                id: moduleId,
                position: j + 1,
                title: moduleName,
                topics: topics,
                tasks: tasks,
              ),
            );
          }

          return Course(
            id: id,
            phaseId: phaseId,
            month: month,
            position: i + 1,
            title: title,
            provider: provider,
            instructor: instructor,
            url: 'https://www.coursera.org/learn/$path',
            description: description,
            targetWeeks: id == 'python-data' ? 2 : null,
            modules: modules,
          );
        }(),
    ];

    return Catalog(
      phases: phases,
      months: months,
      courses: courses,
      projects: projects,
    );
  }

  static Future<Catalog> loadBundled() async {
    final raw = await rootBundle.loadString('assets/data/catalog-source.json');
    return Catalog.fromSourceJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
