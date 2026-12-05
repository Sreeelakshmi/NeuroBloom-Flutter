import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/learning.dart';

class GuestStorageService {
  static const _snapshotKey = 'neurobloom:v1:guest-snapshot';
  static const _missionsPrefix = 'neurobloom:v1:missions:';
  static const _focusPrefix = 'neurobloom:v1:focus:';
  static const _guidePrefix = 'neurobloom:v1:guide:';
  static const _blossomPrefix = 'neurobloom:v1:blossom:';
  static const _guestModeKey = 'neurobloom:v1:guest-mode';

  Future<bool> isGuestModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_guestModeKey) ?? false;
  }

  Future<void> setGuestModeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guestModeKey, enabled);
  }

  Future<Snapshot> loadGuestSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_snapshotKey);
    if (raw == null || raw.isEmpty) {
      return emptySnapshot();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return Snapshot.fromJson(map);
    } catch (_) {
      return emptySnapshot();
    }
  }

  Future<void> saveGuestSnapshot(Snapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    final map = {
      'profile': snapshot.profile.toJson(),
      'topics': snapshot.topics.map((e) => e.toJson()).toList(),
      'tasks': snapshot.tasks.map((e) => e.toJson()).toList(),
      'sessions': snapshot.sessions.map((e) => e.toJson()).toList(),
      'revisions': snapshot.revisions.map((e) => e.toJson()).toList(),
      'notes': snapshot.notes.map((e) => e.toJson()).toList(),
      'projects': snapshot.projects.map((e) => e.toJson()).toList(),
      'goals': snapshot.goals.map((e) => e.toJson()).toList(),
      'achievements': snapshot.achievements.map((e) => e.toJson()).toList(),
      'activities': snapshot.activities.map((e) => e.toJson()).toList(),
      'group_id': null,
      'partners': const <dynamic>[],
    };
    await prefs.setString(_snapshotKey, jsonEncode(map));
  }

  Future<Map<String, bool>> loadMissions(String profileId, String day) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_missionsPrefix$profileId:$day');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v == true));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveMissions(
    String profileId,
    String day,
    Map<String, bool> map,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_missionsPrefix$profileId:$day', jsonEncode(map));
  }

  Future<FocusTimerState?> loadFocusTimer(String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_focusPrefix$profileId');
    if (raw == null || raw.isEmpty) return null;
    try {
      return FocusTimerState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveFocusTimer(String profileId, FocusTimerState? timer) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_focusPrefix$profileId';
    if (timer == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, jsonEncode(timer.toJson()));
    }
  }

  Future<bool> isGuideDismissed(String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_guidePrefix$profileId') ?? false;
  }

  Future<void> setGuideDismissed(String profileId, bool dismissed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_guidePrefix$profileId', dismissed);
  }

  Future<bool> isKudosSent(String viewerId, String recipientId, String day) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_blossomPrefix$viewerId:$recipientId:$day') ?? false;
  }

  Future<void> setKudosSent(String viewerId, String recipientId, String day) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_blossomPrefix$viewerId:$recipientId:$day', true);
  }
}
