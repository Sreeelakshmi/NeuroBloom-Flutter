import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide Snapshot;
import '../models/catalog.dart';
import '../models/learning.dart';

class SupabaseService {
  SupabaseService(this._client);

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String displayName,
    String? emailRedirectTo,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
      emailRedirectTo: emailRedirectTo,
    );
  }

  Future<void> sendLoginOtp({
    required String email,
    String? emailRedirectTo,
  }) {
    return _client.auth.signInWithOtp(
      email: email,
      shouldCreateUser: false,
      emailRedirectTo: emailRedirectTo,
    );
  }

  Future<AuthResponse> verifyLoginOtp({
    required String email,
    required String token,
  }) {
    return _client.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.email,
    );
  }

  Future<UserResponse> updatePassword(String newPassword) {
    return _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> signOut() async {
    await _client.auth.signOut(scope: SignOutScope.local);
  }

  Future<Catalog> loadCatalog() async {
    final data = await _client.rpc('learning_catalog');
    return Catalog.fromRpcJson(Map<String, dynamic>.from(data as Map));
  }

  Future<Snapshot> loadSnapshot() async {
    final data = await _client.rpc('learning_snapshot');
    return Snapshot.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<PartnerSummary>> loadPartnerSummaries() async {
    final data = await _client.rpc('study_partner_summaries');
    final list = data as List<dynamic>? ?? const [];
    return list
        .map((e) => PartnerSummary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> setTopicStatus({
    required String userId,
    required String topicId,
    required String status, // 'pending' | 'completed' | 'revised'
  }) async {
    if (status == 'pending') {
      await _client
          .from('user_topic_progress')
          .delete()
          .match({'user_id': userId, 'topic_id': topicId});
    } else {
      await _client.from('user_topic_progress').upsert(
        {'user_id': userId, 'topic_id': topicId, 'status': status},
        onConflict: 'user_id,topic_id',
      );
    }
  }

  Future<void> setTaskStatus({
    required String userId,
    required String taskId,
    required bool completed,
  }) async {
    if (!completed) {
      await _client
          .from('user_task_progress')
          .delete()
          .match({'user_id': userId, 'task_id': taskId});
    } else {
      await _client.from('user_task_progress').upsert(
        {'user_id': userId, 'task_id': taskId},
        onConflict: 'user_id,task_id',
        ignoreDuplicates: true,
      );
    }
  }

  Future<void> upsertStudySession({
    required String userId,
    required StudySession session,
  }) async {
    await _client.from('study_sessions').upsert(
      {
        'id': session.id,
        'user_id': userId,
        'study_date': session.studyDate,
        'minutes': session.minutes,
        'category': session.category,
        'course_id': session.courseId?.isEmpty == true ? null : session.courseId,
        'note': session.note?.isEmpty == true ? null : session.note,
      },
      onConflict: 'id',
      ignoreDuplicates: true,
    );
  }

  Future<void> deleteStudySession({
    required String userId,
    required String sessionId,
  }) async {
    await _client
        .from('study_sessions')
        .delete()
        .match({'id': sessionId, 'user_id': userId});
  }

  Future<void> upsertRevision({
    required String userId,
    String? existingId,
    required String topicId,
    required int round,
    required String scheduledFor,
    required int confidence,
    required bool difficult,
  }) async {
    final fields = {
      'user_id': userId,
      'topic_id': topicId,
      'round': round,
      'confidence': confidence,
      'scheduled_for': scheduledFor,
      'difficult': difficult,
    };
    if (existingId != null && existingId.isNotEmpty) {
      await _client
          .from('revision_records')
          .update(fields)
          .match({'id': existingId, 'user_id': userId});
    } else {
      await _client
          .from('revision_records')
          .upsert(fields, onConflict: 'user_id,topic_id,round');
    }
  }

  Future<void> setRevisionCompleted({
    required String userId,
    required String revisionId,
    required bool complete,
  }) async {
    await _client.from('revision_records').update({
      'completed_at': complete ? DateTime.now().toUtc().toIso8601String() : null,
    }).match({'id': revisionId, 'user_id': userId});
  }

  Future<void> deleteRevision({
    required String userId,
    required String revisionId,
  }) async {
    await _client
        .from('revision_records')
        .delete()
        .match({'id': revisionId, 'user_id': userId});
  }

  Future<void> setWeeklyGoal({
    required String userId,
    required String weekOf,
    required String item,
    required bool complete,
  }) async {
    if (complete) {
      await _client.from('weekly_goals').upsert(
        {'user_id': userId, 'week_of': weekOf, 'item': item},
        ignoreDuplicates: true,
      );
    } else {
      await _client
          .from('weekly_goals')
          .delete()
          .match({'user_id': userId, 'week_of': weekOf, 'item': item});
    }
  }

  Future<void> upsertNote({
    required String userId,
    String? existingId,
    String? courseId,
    required String title,
    required String body,
  }) async {
    final payload = {
      'user_id': userId,
      'title': title,
      'body': body,
      'course_id': (courseId == null || courseId.isEmpty) ? null : courseId,
    };
    if (existingId != null && existingId.isNotEmpty) {
      await _client
          .from('user_notes')
          .update(payload)
          .match({'id': existingId, 'user_id': userId});
    } else {
      await _client.from('user_notes').insert(payload);
    }
  }

  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {
    await _client
        .from('user_notes')
        .delete()
        .match({'id': noteId, 'user_id': userId});
  }

  Future<void> upsertProject({
    required String userId,
    String? existingId,
    String? templateId,
    required ProjectRecord project,
  }) async {
    final fields = {
      'user_id': userId,
      'title': project.title,
      'status': project.status,
      'repository': project.repository,
      'started_on': project.startedOn?.isEmpty == true ? null : project.startedOn,
      'completed_on':
          project.completedOn?.isEmpty == true ? null : project.completedOn,
      'shared': project.shared,
      'description': project.description,
      'skills': project.skills,
      'languages': project.languages,
      'libraries': project.libraries,
      'dataset': project.dataset,
      'metrics': project.metrics,
      'screenshots': project.screenshots,
      'documentation': project.documentation,
    };
    if (existingId != null && existingId.isNotEmpty) {
      await _client
          .from('projects')
          .update(fields)
          .match({'id': existingId, 'user_id': userId});
    } else {
      await _client.from('projects').insert({
        ...fields,
        'template_id': (templateId == null || templateId.isEmpty)
            ? null
            : templateId,
      });
    }
  }

  Future<void> deleteProject({
    required String userId,
    required String projectId,
  }) async {
    await _client
        .from('projects')
        .delete()
        .match({'id': projectId, 'user_id': userId});
  }

  Future<void> updateProfile(Profile profile) async {
    await _client.from('profiles').update({
      'display_name': profile.displayName,
      'avatar_url':
          (profile.avatarUrl == null || profile.avatarUrl!.isEmpty)
              ? null
              : profile.avatarUrl,
      'degree': profile.degree,
      'specialization': profile.specialization,
      'timezone': profile.timezone,
      'learning_start': profile.learningStart,
      'weekly_minutes': profile.weeklyMinutes,
      'weekly_minutes_ceiling': profile.weeklyMinutesCeiling,
      'daily_minutes': profile.dailyMinutes,
    }).eq('id', profile.id);
  }

  Future<void> sendPartnerKudos(String recipientId) async {
    await _client.rpc('send_partner_kudos', params: {'recipient': recipientId});
  }

  String generateInviteToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<({String token, String expiresAt})> createStudyInvite() async {
    final token = generateInviteToken();
    final expiresAt = await _client.rpc(
      'create_study_invite',
      params: {'token': token},
    );
    return (token: token, expiresAt: expiresAt.toString());
  }

  Future<void> acceptStudyInvite(String token) async {
    await _client.rpc('accept_study_invite', params: {'token': token});
  }

  Future<void> revokeStudyInvite() async {
    await _client.rpc('revoke_study_invite');
  }

  Future<void> leaveStudyGroup() async {
    await _client.rpc('leave_study_group');
  }

  RealtimeChannel subscribeToLearningSignal({
    required String channelName,
    required void Function() onChanged,
    void Function(bool connected)? onStatus,
  }) {
    final channel = _client.channel(
      channelName,
      opts: const RealtimeChannelConfig(private: true),
    );
    channel
        .onBroadcast(
          event: 'changed',
          callback: (_) => onChanged(),
        )
        .subscribe((status, [error]) {
          if (status == RealtimeSubscribeStatus.subscribed) {
            onStatus?.call(true);
          } else if (status == RealtimeSubscribeStatus.closed ||
              status == RealtimeSubscribeStatus.channelError ||
              status == RealtimeSubscribeStatus.timedOut) {
            onStatus?.call(false);
          }
          if (error != null) {
            debugPrint('Realtime error on $channelName: $error');
          }
        });
    return channel;
  }

  Future<void> removeChannel(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
