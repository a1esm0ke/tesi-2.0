import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';

class StorageService {
  static const String _stateKey = 'tesi_state_v1';
  static const String _competitorsKey = 'scanned_competitors';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  Future<UserProfile> loadProfile() async {
    final String? jsonStr = _prefs.getString(_stateKey);
    if (jsonStr == null || jsonStr.isEmpty) return const UserProfile();
    try {
      return UserProfile.fromJson(jsonDecode(jsonStr));
    } catch (_) {
      return const UserProfile();
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_stateKey, jsonEncode(profile.toJson()));
  }

  Future<void> clearProfile() async {
    await _prefs.remove(_stateKey);
  }

  Future<List<String>> loadScannedCompetitors() async {
    final String? jsonStr = _prefs.getString(_competitorsKey);
    if (jsonStr == null || jsonStr.isEmpty) return <String>[];
    try {
      final List<dynamic> list = jsonDecode(jsonStr) as List;
      return list.cast<String>();
    } catch (_) {
      return <String>[];
    }
  }

  Future<void> saveScannedCompetitors(List<String> ids) async {
    await _prefs.setString(_competitorsKey, jsonEncode(ids));
  }

  Future<void> addScannedCompetitor(String id) async {
    final List<String> list = await loadScannedCompetitors();
    if (!list.contains(id)) {
      list.add(id);
      await saveScannedCompetitors(list);
    }
  }

  String getLastWeekReset() => _prefs.getString('last_week_reset') ?? '';
  Future<void> setLastWeekReset(String value) async =>
      _prefs.setString('last_week_reset', value);

  String getLastMiniGameTime() => _prefs.getString('last_minigame_time') ?? '';
  Future<void> setLastMiniGameTime(String value) async =>
      _prefs.setString('last_minigame_time', value);

  String getLastQuizTime() => _prefs.getString('last_quiz_time') ?? '';
  Future<void> setLastQuizTime(String value) async =>
      _prefs.setString('last_quiz_time', value);
}
