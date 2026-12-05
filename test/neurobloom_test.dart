import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:neurobloom/main.dart';
import 'package:neurobloom/models/catalog.dart';
import 'package:neurobloom/models/learning.dart';
import 'package:neurobloom/state/neurobloom_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Catalog & Domain Logic', () {
    test('loads bundled curriculum with 6 phases, 8 months, and 17 courses', () async {
      final catalog = await Catalog.loadBundled();
      expect(catalog.phases.length, 6);
      expect(catalog.months.length, 8);
      expect(catalog.courses.length, 17);
      expect(catalog.projects.length, greaterThanOrEqualTo(5));
      expect(catalog.courses.first.modules, isNotEmpty);
      expect(catalog.courses.first.modules.first.tasks.length, 3);
    });

    test('growthProgress, growthLabel, percent, and streak match web logic', () {
      expect(percent(0, 10), 0);
      expect(percent(999, 1000), 99);
      expect(percent(10, 10), 100);

      expect(growthProgress(0, 100, 0), 0);
      expect(growthProgress(100, 100, 0), 100);
      expect(growthProgress(0, 100, 32 * 630), closeTo(20.0, 0.01));
      expect(growthLabel(0.005), '<0.01%');
      expect(growthLabel(0.45), '0.45%');
      expect(growthLabel(12.39), '12.3%');

      expect(weekStart('2026-12-05'), '2026-11-30');
      expect(addDays('2026-11-30', 6), '2026-12-06');
      expect(hoursLabel(90), '1.5h');
      expect(hoursLabel(120), '2h');

      expect(
        streak(['2026-12-03', '2026-12-04', '2026-12-05'], '2026-12-05'),
        3,
      );
      expect(
        streak(['2026-12-03', '2026-12-04'], '2026-12-05'),
        2,
      );
      expect(streak(['2026-12-01'], '2026-12-05'), 0);
    });
  });

  group('NeuroBloomController Guest Preview', () {
    test('persists topic completion, study session, and achievements', () async {
      final controller = NeuroBloomController();
      await controller.initialize();
      await controller.enterGuestPreview();

      final firstCourse = controller.catalog!.courses.first;
      final firstTopic = firstCourse.modules.first.topics.first;

      await controller.setTopicStatus(firstTopic.id, 'completed');
      expect(
        controller.snapshot.topics.any((t) => t.topicId == firstTopic.id),
        isTrue,
      );
      expect(
        controller.snapshot.achievements.any((a) => a.code == 'first-topic'),
        isTrue,
      );

      await controller.logStudySession(
        StudySession(
          id: 'session-1',
          courseId: firstCourse.id,
          minutes: 30,
          category: 'Learning',
          studyDate: controller.stats.today,
          note: 'NumPy arrays practice',
        ),
      );

      expect(controller.snapshot.sessions.length, 1);
      expect(
        controller.snapshot.achievements.any((a) => a.code == 'first-session'),
        isTrue,
      );
      expect(controller.stats.studyMinutes, 30);
    });
  });

  group('Widget Smoke Tests', () {
    testWidgets('Welcome screen renders and enters Guest Preview Dashboard', (tester) async {
      final controller = NeuroBloomController();
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(NeuroBloomApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Learn together.'), findsOneWidget);
      expect(find.text('Explore the dashboard'), findsOneWidget);

      await tester.runAsync(() => controller.enterGuestPreview());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.textContaining('Hello, Learner'), findsOneWidget);
      expect(find.text('Continue learning'), findsAtLeastNWidgets(1));
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });
}
