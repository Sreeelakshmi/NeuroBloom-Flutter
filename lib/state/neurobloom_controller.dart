import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide Snapshot;
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';
import '../models/catalog.dart';
import '../models/learning.dart';
import '../services/guest_storage_service.dart';
import '../services/supabase_service.dart';

enum AppMode { welcome, preview, authenticated }

class NeuroBloomController extends ChangeNotifier {
  NeuroBloomController({
    SupabaseService? supabase,
    GuestStorageService? storage,
  })  : _supabase = supabase,
        _storage = storage ?? GuestStorageService();

  final SupabaseService? _supabase;
  final GuestStorageService _storage;
  final _uuid = const Uuid();

  AppMode _mode = AppMode.welcome;
  Catalog? _catalog;
  Snapshot _snapshot = emptySnapshot();
  bool _loading = true;
  String? _error;

  bool _guideDismissed = false;
  Map<String, bool> _dailyMissions = {};
  FocusTimerState? _focusTimer;
  Timer? _ticker;
  int _nowMs = DateTime.now().millisecondsSinceEpoch;
  int _celebrationCount = 0;
  String _toastMessage = '';
  Timer? _toastTimer;

  bool _partnerRealtimeConnected = false;
  RealtimeChannel? _learnerChannel;
  RealtimeChannel? _groupChannel;
  String? _groupTopic;
  StreamSubscription<AuthState>? _authSub;

  AppMode get mode => _mode;
  bool get isPreview => _mode == AppMode.preview;
  bool get isAuthenticated => _mode == AppMode.authenticated;
  bool get isLoading => _loading;
  String? get error => _error;
  Catalog? get catalog => _catalog;
  Snapshot get snapshot => _snapshot;
  LearningStats get stats => learningStats(_catalog!, _snapshot);
  bool get guideDismissed => _guideDismissed;
  Map<String, bool> get dailyMissions => _dailyMissions;
  FocusTimerState? get focusTimer => _focusTimer;
  int get nowMs => _nowMs;
  int get celebrationCount => _celebrationCount;
  String get toastMessage => _toastMessage;
  bool get partnerRealtimeConnected => _partnerRealtimeConnected;
  bool get isSupabaseConfigured =>
      AppConfig.isSupabaseConfigured && _supabase != null;

  Future<void> initialize() async {
    _loading = true;
    notifyListeners();
    try {
      await initializeDateFormatting('en_GB');
      _catalog = await Catalog.loadBundled();

      if (_supabase != null) {
        _authSub = _supabase.onAuthStateChange.listen((event) {
          if (event.event == AuthChangeEvent.signedIn) {
            unawaited(loadAuthenticatedWorkspace());
          } else if (event.event == AuthChangeEvent.signedOut) {
            unawaited(_handleSignedOut());
          }
        });

        if (_supabase.currentUser != null) {
          await loadAuthenticatedWorkspace();
          return;
        }
      }

      final guestEnabled = await _storage.isGuestModeEnabled();
      if (guestEnabled) {
        await enterGuestPreview();
      } else {
        _mode = AppMode.welcome;
      }
    } catch (e) {
      _error = 'Failed to initialize NeuroBloom: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _handleSignedOut() async {
    await _teardownRealtime();
    _snapshot = emptySnapshot();
    _focusTimer = null;
    _stopTicker();
    _mode = AppMode.welcome;
    notifyListeners();
  }

  Future<void> enterGuestPreview() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _teardownRealtime();
      await _storage.setGuestModeEnabled(true);
      _catalog ??= await Catalog.loadBundled();
      _snapshot = await _storage.loadGuestSnapshot();
      _mode = AppMode.preview;
      await _hydrateLocalPrefs();
    } catch (e) {
      _error = 'Could not load preview workspace: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> exitToWelcome() async {
    await _storage.setGuestModeEnabled(false);
    await _teardownRealtime();
    _mode = AppMode.welcome;
    notifyListeners();
  }

  Future<void> loadAuthenticatedWorkspace() async {
    if (_supabase == null || _supabase.currentUser == null) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _storage.setGuestModeEnabled(false);
      final results = await Future.wait([
        _supabase.loadCatalog(),
        _supabase.loadSnapshot(),
      ]);
      _catalog = results[0] as Catalog;
      _snapshot = results[1] as Snapshot;
      _mode = AppMode.authenticated;
      await _hydrateLocalPrefs();
      await _setupRealtime();
    } catch (e) {
      _error = 'Could not load your NeuroBloom workspace: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshSnapshot() async {
    if (_mode != AppMode.authenticated || _supabase == null) return;
    try {
      _snapshot = await _supabase.loadSnapshot();
      await _setupRealtime();
      notifyListeners();
    } catch (e) {
      debugPrint('Snapshot refresh error: $e');
    }
  }

  Future<void> refreshPartnerSummaries() async {
    if (_mode != AppMode.authenticated || _supabase == null) return;
    try {
      final partners = await _supabase.loadPartnerSummaries();
      _snapshot = _snapshot.copyWith(partners: partners);
      notifyListeners();
    } catch (e) {
      debugPrint('Partner refresh error: $e');
    }
  }

  Future<void> _hydrateLocalPrefs() async {
    final pid = _snapshot.profile.id;
    final today = dateKey(DateTime.now(), _snapshot.profile.timezone);
    _guideDismissed = await _storage.isGuideDismissed(pid);
    _dailyMissions = await _storage.loadMissions(pid, today);
    _focusTimer = await _storage.loadFocusTimer(pid);
    _nowMs = DateTime.now().millisecondsSinceEpoch;
    if (_focusTimer != null && _focusTimer!.isRunning(_nowMs)) {
      _startTicker();
    } else {
      _stopTicker();
    }
  }

  Future<void> _setupRealtime() async {
    if (_supabase == null) return;
    final learnerId = _snapshot.profile.id;
    final groupId = _snapshot.groupId;

    _learnerChannel ??= _supabase.subscribeToLearningSignal(
      channelName: 'learner:$learnerId',
      onChanged: () => unawaited(refreshSnapshot()),
    );

    final expectedGroupTopic = groupId == null ? null : 'study-group:$groupId';
    if (_groupChannel != null && _groupTopic != expectedGroupTopic) {
      await _supabase.removeChannel(_groupChannel!);
      _groupChannel = null;
      _groupTopic = null;
      _partnerRealtimeConnected = false;
    }

    if (expectedGroupTopic != null && _groupChannel == null) {
      _groupTopic = expectedGroupTopic;
      _groupChannel = _supabase.subscribeToLearningSignal(
        channelName: expectedGroupTopic,
        onChanged: () => unawaited(refreshPartnerSummaries()),
        onStatus: (connected) {
          _partnerRealtimeConnected = connected;
          notifyListeners();
        },
      );
    }
  }

  Future<void> _teardownRealtime() async {
    if (_supabase == null) return;
    if (_learnerChannel != null) {
      await _supabase.removeChannel(_learnerChannel!);
      _learnerChannel = null;
    }
    if (_groupChannel != null) {
      await _supabase.removeChannel(_groupChannel!);
      _groupChannel = null;
      _groupTopic = null;
    }
    _partnerRealtimeConnected = false;
  }

  // --- Toast & Celebration ---
  void showToast(String message, {bool celebrate = false}) {
    _toastMessage = message;
    if (celebrate) _celebrationCount++;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 3900), () {
      _toastMessage = '';
      notifyListeners();
    });
    notifyListeners();
  }

  // --- Daily Missions & Guide ---
  Future<void> dismissGuide() async {
    _guideDismissed = true;
    await _storage.setGuideDismissed(_snapshot.profile.id, true);
    notifyListeners();
  }

  Future<void> toggleDailyMission(String id, bool nextDone) async {
    _dailyMissions = {..._dailyMissions, id: nextDone};
    final today = dateKey(DateTime.now(), _snapshot.profile.timezone);
    await _storage.saveMissions(_snapshot.profile.id, today, _dailyMissions);
    notifyListeners();
  }

  // --- Focus Timer ---
  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _nowMs = DateTime.now().millisecondsSinceEpoch;
      if (_focusTimer != null && !_focusTimer!.isRunning(_nowMs)) {
        _stopTicker();
      }
      notifyListeners();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> startOrToggleFocusTimer({
    required int minutes,
    required String courseId,
  }) async {
    final at = DateTime.now().millisecondsSinceEpoch;
    _nowMs = at;
    if (_focusTimer == null) {
      _focusTimer = FocusTimerState(
        id: _uuid.v4(),
        minutes: minutes,
        remainingMs: minutes * 60000,
        endsAtMs: at + minutes * 60000,
        courseId: courseId,
      );
      _startTicker();
    } else {
      final left = _focusTimer!.currentRemainingMs(at);
      final resume = _focusTimer!.endsAtMs == null;
      _focusTimer = FocusTimerState(
        id: _focusTimer!.id,
        minutes: _focusTimer!.minutes,
        remainingMs: left,
        endsAtMs: resume ? at + left : null,
        courseId: _focusTimer!.courseId,
      );
      if (resume && left > 0) {
        _startTicker();
      } else {
        _stopTicker();
      }
    }
    await _storage.saveFocusTimer(_snapshot.profile.id, _focusTimer);
    notifyListeners();
  }

  Future<void> resetFocusTimer() async {
    _focusTimer = null;
    _stopTicker();
    _nowMs = DateTime.now().millisecondsSinceEpoch;
    await _storage.saveFocusTimer(_snapshot.profile.id, null);
    notifyListeners();
  }

  Future<void> saveFocusSession({
    required String category,
    String? note,
  }) async {
    final timer = _focusTimer;
    if (timer == null) return;
    final at = DateTime.now().millisecondsSinceEpoch;
    final elapsed = timer.elapsedMinutes(at);
    if (elapsed < 1) {
      throw Exception('Study at least 1 minute before logging.');
    }
    final rem = timer.currentRemainingMs(at);
    final studyDate = (timer.endsAtMs != null && rem == 0)
        ? dateKey(
            DateTime.fromMillisecondsSinceEpoch(timer.endsAtMs!),
            _snapshot.profile.timezone,
          )
        : dateKey(DateTime.now(), _snapshot.profile.timezone);

    final session = StudySession(
      id: timer.id,
      courseId: timer.courseId.isEmpty ? null : timer.courseId,
      minutes: elapsed,
      category: category,
      studyDate: studyDate,
      note: note,
    );
    await logStudySession(session);
    await resetFocusTimer();
  }

  // --- Guest Achievement & Activity Helpers ---
  Future<void> _persistGuest(Snapshot updated) async {
    _snapshot = updated;
    await _storage.saveGuestSnapshot(updated);
    notifyListeners();
  }

  Snapshot _withGuestAchievement(
    Snapshot snap,
    String code,
    String title,
    String activityEvent,
    String activityLabel,
  ) {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final activities = [
      ActivityLog(event: activityEvent, label: activityLabel, createdAt: nowIso),
      ...snap.activities,
    ].take(25).toList();
    final hasBadge = snap.achievements.any((a) => a.code == code);
    final achievements = hasBadge
        ? snap.achievements
        : [
            Achievement(code: code, title: title, earnedAt: nowIso),
            ...snap.achievements,
          ];
    return snap.copyWith(achievements: achievements, activities: activities);
  }

  Snapshot _checkGuestCourseCompletions(Snapshot snap) {
    final cat = _catalog;
    if (cat == null) return snap;
    final done = checklistIds(snap);
    var updated = snap;
    for (final course in cat.courses) {
      final counts = courseCounts(course, done);
      if (counts.total > 0 && counts.done == counts.total) {
        final code = 'course-${course.id}';
        if (!updated.achievements.any((a) => a.code == code)) {
          updated = _withGuestAchievement(
            updated,
            code,
            course.title,
            'course',
            course.title,
          );
        }
      }
    }
    return updated;
  }

  // --- Curriculum & Learning Mutations ---
  Future<void> setTopicStatus(String topicId, String status) async {
    if (!['pending', 'completed', 'revised'].contains(status)) {
      throw Exception('Choose a valid checklist state.');
    }
    if (isPreview) {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final nextTopics =
          _snapshot.topics.where((t) => t.topicId != topicId).toList();
      if (status != 'pending') {
        nextTopics.add(
          TopicProgress(topicId: topicId, status: status, completedAt: nowIso),
        );
      }
      var next = _snapshot.copyWith(topics: nextTopics);
      if (status != 'pending') {
        final topicTitle = _findTopicTitle(topicId) ?? 'Topic';
        next = _withGuestAchievement(
          next,
          'first-topic',
          'First Blossom',
          'topic',
          topicTitle,
        );
        next = _checkGuestCourseCompletions(next);
      }
      await _persistGuest(next);
      return;
    }

    await _supabase!.setTopicStatus(
      userId: _snapshot.profile.id,
      topicId: topicId,
      status: status,
    );
    await refreshSnapshot();
  }

  Future<void> setTaskStatus(String taskId, bool completed) async {
    if (isPreview) {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final nextTasks =
          _snapshot.tasks.where((t) => t.taskId != taskId).toList();
      if (completed) {
        nextTasks.add(TaskProgress(taskId: taskId, completedAt: nowIso));
      }
      var next = _snapshot.copyWith(tasks: nextTasks);
      if (completed) {
        final taskTitle = _findTaskTitle(taskId) ?? 'Task';
        next = next.copyWith(
          activities: [
            ActivityLog(event: 'task', label: taskTitle, createdAt: nowIso),
            ...next.activities,
          ].take(25).toList(),
        );
        next = _checkGuestCourseCompletions(next);
      }
      await _persistGuest(next);
      return;
    }

    await _supabase!.setTaskStatus(
      userId: _snapshot.profile.id,
      taskId: taskId,
      completed: completed,
    );
    await refreshSnapshot();
  }

  Future<void> logStudySession(StudySession session) async {
    if (session.minutes < 1 || session.minutes > 720) {
      throw Exception('Duration must be between 1 and 720 minutes.');
    }
    if (!['Learning', 'Coding', 'Revision', 'Project'].contains(session.category)) {
      throw Exception('Choose a valid activity category.');
    }
    final today = dateKey(DateTime.now(), _snapshot.profile.timezone);
    if (session.studyDate.compareTo(today) > 0) {
      throw Exception('Study logs need today’s date or an earlier date.');
    }

    if (isPreview) {
      final list = [
        session,
        ..._snapshot.sessions.where((s) => s.id != session.id),
      ]..sort((a, b) => b.studyDate.compareTo(a.studyDate));
      var next = _snapshot.copyWith(sessions: list);
      next = _withGuestAchievement(
        next,
        'first-session',
        'Steady Beginnings',
        'session',
        '${session.minutes} minutes of ${session.category.toLowerCase()}',
      );
      await _persistGuest(next);
    } else {
      await _supabase!.upsertStudySession(
        userId: _snapshot.profile.id,
        session: session,
      );
      await refreshSnapshot();
    }
    showToast('${session.minutes} min added to your study journal', celebrate: true);
  }

  Future<void> deleteStudySession(String sessionId) async {
    if (isPreview) {
      final next = _snapshot.copyWith(
        sessions: _snapshot.sessions.where((s) => s.id != sessionId).toList(),
      );
      await _persistGuest(next);
      return;
    }
    await _supabase!.deleteStudySession(
      userId: _snapshot.profile.id,
      sessionId: sessionId,
    );
    await refreshSnapshot();
  }

  Future<void> saveRevision({
    String? existingId,
    required String topicId,
    required int round,
    required String scheduledFor,
    required int confidence,
    required bool difficult,
  }) async {
    if (round < 1 || round > 3 || confidence < 1 || confidence > 5) {
      throw Exception('Choose a valid round (1–3) and confidence (1–5).');
    }
    if (isPreview) {
      final existingIdx = _snapshot.revisions.indexWhere(
        (r) =>
            (existingId != null && r.id == existingId) ||
            (r.topicId == topicId && r.round == round),
      );
      final record = RevisionRecord(
        id: existingIdx >= 0
            ? _snapshot.revisions[existingIdx].id
            : (existingId ?? _uuid.v4()),
        topicId: topicId,
        round: round,
        scheduledFor: scheduledFor,
        confidence: confidence,
        difficult: difficult,
        completedAt:
            existingIdx >= 0 ? _snapshot.revisions[existingIdx].completedAt : null,
      );
      final list = [..._snapshot.revisions];
      if (existingIdx >= 0) {
        list[existingIdx] = record;
      } else {
        list.add(record);
      }
      list.sort((a, b) => a.scheduledFor.compareTo(b.scheduledFor));
      await _persistGuest(_snapshot.copyWith(revisions: list));
      showToast('Revision saved');
      return;
    }
    await _supabase!.upsertRevision(
      userId: _snapshot.profile.id,
      existingId: existingId,
      topicId: topicId,
      round: round,
      scheduledFor: scheduledFor,
      confidence: confidence,
      difficult: difficult,
    );
    await refreshSnapshot();
    showToast('Revision saved');
  }

  Future<void> toggleRevisionComplete(String revisionId, bool complete) async {
    if (isPreview) {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      RevisionRecord? target;
      final list = _snapshot.revisions.map((r) {
        if (r.id != revisionId) return r;
        target = r.copyWith(
          completedAt: complete ? nowIso : null,
          clearCompleted: !complete,
        );
        return target!;
      }).toList();
      var next = _snapshot.copyWith(revisions: list);
      if (complete && target != null) {
        next = _withGuestAchievement(
          next,
          'first-revision',
          'Deepened Roots',
          'revision',
          _findTopicTitle(target!.topicId) ?? 'Topic revision',
        );
      }
      await _persistGuest(next);
      return;
    }
    await _supabase!.setRevisionCompleted(
      userId: _snapshot.profile.id,
      revisionId: revisionId,
      complete: complete,
    );
    await refreshSnapshot();
  }

  Future<void> deleteRevision(String revisionId) async {
    if (isPreview) {
      await _persistGuest(
        _snapshot.copyWith(
          revisions: _snapshot.revisions.where((r) => r.id != revisionId).toList(),
        ),
      );
      return;
    }
    await _supabase!.deleteRevision(
      userId: _snapshot.profile.id,
      revisionId: revisionId,
    );
    await refreshSnapshot();
  }

  Future<void> toggleWeeklyGoal({
    required String weekOf,
    required String item,
    required bool complete,
  }) async {
    if (isPreview) {
      final filtered = _snapshot.goals
          .where((g) => !(g.weekOf == weekOf && g.item == item))
          .toList();
      if (complete) {
        filtered.add(WeeklyGoal(weekOf: weekOf, item: item));
      }
      await _persistGuest(_snapshot.copyWith(goals: filtered));
      return;
    }
    await _supabase!.setWeeklyGoal(
      userId: _snapshot.profile.id,
      weekOf: weekOf,
      item: item,
      complete: complete,
    );
    await refreshSnapshot();
  }

  Future<void> saveNote({
    String? existingId,
    String? courseId,
    required String title,
    required String body,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty || trimmedBody.isEmpty) {
      throw Exception('Add a note title and some text.');
    }
    if (isPreview) {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final note = UserNote(
        id: (existingId != null && existingId.isNotEmpty)
            ? existingId
            : _uuid.v4(),
        courseId: (courseId == null || courseId.isEmpty) ? null : courseId,
        title: trimmedTitle,
        body: trimmedBody,
        updatedAt: nowIso,
      );
      final list = [
        note,
        ..._snapshot.notes.where((n) => n.id != note.id),
      ];
      await _persistGuest(_snapshot.copyWith(notes: list));
      showToast('Note saved');
      return;
    }
    await _supabase!.upsertNote(
      userId: _snapshot.profile.id,
      existingId: existingId,
      courseId: courseId,
      title: trimmedTitle,
      body: trimmedBody,
    );
    await refreshSnapshot();
    showToast('Note saved');
  }

  Future<void> deleteNote(String noteId) async {
    if (isPreview) {
      await _persistGuest(
        _snapshot.copyWith(
          notes: _snapshot.notes.where((n) => n.id != noteId).toList(),
        ),
      );
      return;
    }
    await _supabase!.deleteNote(userId: _snapshot.profile.id, noteId: noteId);
    await refreshSnapshot();
  }

  Future<void> saveProject({
    String? existingId,
    String? templateId,
    required ProjectRecord project,
  }) async {
    if (project.title.trim().isEmpty ||
        !['Planned', 'In progress', 'Completed'].contains(project.status)) {
      throw Exception('Provide a title and valid status.');
    }
    if (project.repository.isNotEmpty &&
        !RegExp(
          r'^https:\/\/(?:www\.)?github\.com\/[\w.-]+\/[\w.-]+\/?$',
          caseSensitive: false,
        ).hasMatch(project.repository)) {
      throw Exception('Enter an HTTPS GitHub repository URL.');
    }
    var completedOn = project.completedOn;
    if (project.status == 'Completed' &&
        (completedOn == null || completedOn.isEmpty)) {
      completedOn = dateKey(DateTime.now(), _snapshot.profile.timezone);
    }
    if (project.startedOn != null &&
        project.startedOn!.isNotEmpty &&
        completedOn != null &&
        completedOn.isNotEmpty &&
        completedOn.compareTo(project.startedOn!) < 0) {
      throw Exception('Completion date must be on or after the start date.');
    }

    final normalized = ProjectRecord(
      id: (existingId != null && existingId.isNotEmpty)
          ? existingId
          : _uuid.v4(),
      templateId: templateId ?? project.templateId,
      title: project.title.trim(),
      description: project.description.trim(),
      skills: project.skills.trim(),
      languages: project.languages.trim(),
      libraries: project.libraries.trim(),
      dataset: project.dataset.trim(),
      repository: project.repository.trim(),
      status: project.status,
      startedOn: project.startedOn?.isEmpty == true ? null : project.startedOn,
      completedOn: completedOn?.isEmpty == true ? null : completedOn,
      metrics: project.metrics.trim(),
      screenshots: project.screenshots.trim(),
      documentation: project.documentation.trim(),
      shared: project.shared,
    );

    if (isPreview) {
      final list = [
        normalized,
        ..._snapshot.projects.where((p) => p.id != normalized.id),
      ];
      var next = _snapshot.copyWith(projects: list);
      if (normalized.status == 'Completed') {
        next = _withGuestAchievement(
          next,
          'first-project',
          'Portfolio in Bloom',
          'project',
          normalized.title,
        );
      }
      await _persistGuest(next);
      showToast('Project saved');
      return;
    }

    await _supabase!.upsertProject(
      userId: _snapshot.profile.id,
      existingId: existingId,
      templateId: templateId,
      project: normalized,
    );
    await refreshSnapshot();
    showToast('Project saved');
  }

  Future<void> deleteProject(String projectId) async {
    if (isPreview) {
      await _persistGuest(
        _snapshot.copyWith(
          projects: _snapshot.projects.where((p) => p.id != projectId).toList(),
        ),
      );
      return;
    }
    await _supabase!.deleteProject(
      userId: _snapshot.profile.id,
      projectId: projectId,
    );
    await refreshSnapshot();
  }

  Future<void> updateProfile(Profile updated) async {
    if (!isValidTimezone(updated.timezone)) {
      throw Exception('Choose a valid IANA timezone, such as Asia/Kolkata.');
    }
    if (updated.displayName.trim().isEmpty ||
        updated.degree.trim().isEmpty ||
        updated.specialization.trim().isEmpty ||
        updated.weeklyMinutes < 60 ||
        updated.weeklyMinutes > 2520 ||
        updated.weeklyMinutesCeiling < updated.weeklyMinutes ||
        updated.weeklyMinutesCeiling > 2520 ||
        updated.dailyMinutes < 15 ||
        updated.dailyMinutes > 360) {
      throw Exception('Review your name, learning date, and study goals.');
    }
    if (updated.avatarUrl != null &&
        updated.avatarUrl!.isNotEmpty &&
        !RegExp(r'^https:\/\/[^\s]+$', caseSensitive: false)
            .hasMatch(updated.avatarUrl!)) {
      throw Exception('Enter an HTTPS image URL for your avatar.');
    }

    if (isPreview) {
      await _persistGuest(_snapshot.copyWith(profile: updated));
      showToast('Profile saved');
      return;
    }
    await _supabase!.updateProfile(updated);
    await refreshSnapshot();
    showToast('Profile saved');
  }

  // --- Partner & Study Together ---
  Future<bool> hasSentKudosToday(String recipientId) {
    final day = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    return _storage.isKudosSent(_snapshot.profile.id, recipientId, day);
  }

  Future<void> sendKudos(String recipientId) async {
    final day = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    if (!isPreview && recipientId != 'sample') {
      await _supabase!.sendPartnerKudos(recipientId);
    }
    await _storage.setKudosSent(_snapshot.profile.id, recipientId, day);
    showToast('Blossom sent 🌸', celebrate: true);
  }

  Future<({String link, String token, String expiresAt})> createInvite() async {
    if (_supabase == null || isPreview) {
      throw Exception('Sign in with a Supabase account to invite a friend.');
    }
    final res = await _supabase.createStudyInvite();
    final link = '${AppConfig.siteUrl}/invite/${res.token}';
    await refreshSnapshot();
    return (link: link, token: res.token, expiresAt: res.expiresAt);
  }

  Future<void> acceptInvite(String input) async {
    if (_supabase == null || isPreview) {
      throw Exception('Sign in first to accept a study invitation.');
    }
    var token = input.trim();
    final match = RegExp(r'([a-f0-9]{64})', caseSensitive: false).firstMatch(token);
    if (match != null) {
      token = match.group(1)!.toLowerCase();
    }
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(token)) {
      throw Exception('Enter a valid invitation link or 64-character token.');
    }
    await _supabase.acceptStudyInvite(token);
    await refreshSnapshot();
    showToast('Joined study group 🌸', celebrate: true);
  }

  Future<void> revokeInvite() async {
    if (_supabase == null || isPreview) return;
    await _supabase.revokeStudyInvite();
    await refreshSnapshot();
    showToast('Invitation revoked');
  }

  Future<void> leaveStudyGroup() async {
    if (_supabase == null || isPreview) return;
    await _supabase.leaveStudyGroup();
    await refreshSnapshot();
    showToast('Left study group');
  }

  // --- Auth Helpers ---
  Future<void> signIn(String email, String password) async {
    if (_supabase == null) {
      throw Exception('Connect a Supabase project to enable account access.');
    }
    await _supabase.signInWithPassword(email: email.trim().toLowerCase(), password: password);
    await loadAuthenticatedWorkspace();
  }

  Future<bool> signUp(String name, String email, String password) async {
    if (_supabase == null) {
      throw Exception('Connect a Supabase project to enable account access.');
    }
    final res = await _supabase.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      displayName: name.trim(),
      emailRedirectTo: '${AppConfig.siteUrl}/auth/callback',
    );
    if (res.session != null) {
      await loadAuthenticatedWorkspace();
      return true;
    }
    return false;
  }

  Future<void> sendOtp(String email) async {
    if (_supabase == null) {
      throw Exception('Connect a Supabase project to enable account access.');
    }
    await _supabase.sendLoginOtp(
      email: email.trim().toLowerCase(),
      emailRedirectTo: '${AppConfig.siteUrl}/auth/callback',
    );
  }

  Future<void> verifyOtp(String email, String code) async {
    if (_supabase == null) {
      throw Exception('Connect a Supabase project to enable account access.');
    }
    await _supabase.verifyLoginOtp(
      email: email.trim().toLowerCase(),
      token: code.replaceAll(RegExp(r'\s+'), ''),
    );
    await loadAuthenticatedWorkspace();
  }

  Future<void> updatePassword(String newPassword) async {
    if (_supabase == null) {
      throw Exception('Connect a Supabase project to enable account access.');
    }
    await _supabase.updatePassword(newPassword);
    showToast('Password updated');
  }

  Future<void> signOut() async {
    if (_supabase != null) {
      await _supabase.signOut();
    }
    await _handleSignedOut();
  }

  String? _findTopicTitle(String topicId) {
    final cat = _catalog;
    if (cat == null) return null;
    for (final c in cat.courses) {
      for (final m in c.modules) {
        for (final t in m.topics) {
          if (t.id == topicId) return t.title;
        }
      }
    }
    return null;
  }

  String? _findTaskTitle(String taskId) {
    final cat = _catalog;
    if (cat == null) return null;
    for (final c in cat.courses) {
      for (final m in c.modules) {
        for (final t in m.tasks) {
          if (t.id == taskId) return t.title;
        }
      }
    }
    return null;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _toastTimer?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
