import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meditation_session.dart';
import 'storage_helper.dart';

/// Web storage implementation using SharedPreferences
/// Stores sessions as JSON in browser's local storage
class WebStorageHelper implements StorageHelper {
  static final WebStorageHelper _instance = WebStorageHelper._internal();
  static WebStorageHelper get instance => _instance;
  
  static const String _sessionsKey = 'meditation_sessions';
  static const String _nextIdKey = 'meditation_next_id';
  
  WebStorageHelper._internal();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<MeditationSession>> _loadSessions() async {
    final prefs = await _prefs;
    final sessionsJson = prefs.getString(_sessionsKey);
    if (sessionsJson == null || sessionsJson.isEmpty) {
      return [];
    }
    
    try {
      final List<dynamic> sessionsList = json.decode(sessionsJson);
      return sessionsList
          .map((json) => MeditationSession.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveSessions(List<MeditationSession> sessions) async {
    final prefs = await _prefs;
    final sessionsJson = json.encode(
      sessions.map((s) => s.toMap()).toList(),
    );
    await prefs.setString(_sessionsKey, sessionsJson);
  }

  Future<int> _getNextId() async {
    final prefs = await _prefs;
    final nextId = prefs.getInt(_nextIdKey) ?? 1;
    await prefs.setInt(_nextIdKey, nextId + 1);
    return nextId;
  }

  @override
  Future<int> insertSession(MeditationSession session) async {
    final sessions = await _loadSessions();
    final id = await _getNextId();
    final sessionWithId = MeditationSession(
      id: id,
      dateTime: session.dateTime,
      durationMinutes: session.durationMinutes,
      feedback: session.feedback,
      rating: session.rating,
      audioType: session.audioType,
      audioSource: session.audioSource,
    );
    sessions.add(sessionWithId);
    await _saveSessions(sessions);
    return id;
  }

  @override
  Future<List<MeditationSession>> getAllSessions() async {
    final sessions = await _loadSessions();
    // Sort by date descending (most recent first)
    sessions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return sessions;
  }

  @override
  Future<List<MeditationSession>> getSessionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final sessions = await _loadSessions();
    return sessions
        .where((s) => 
            s.dateTime.isAfter(start.subtract(const Duration(days: 1))) &&
            s.dateTime.isBefore(end.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  @override
  Future<int> getTotalSessions() async {
    final sessions = await _loadSessions();
    return sessions.length;
  }

  @override
  Future<int> getTotalMinutes() async {
    final sessions = await _loadSessions();
    return sessions.fold<int>(0, (int sum, session) => sum + session.durationMinutes);
  }

  @override
  Future<void> deleteSession(int id) async {
    final sessions = await _loadSessions();
    sessions.removeWhere((s) => s.id == id);
    await _saveSessions(sessions);
  }
}

