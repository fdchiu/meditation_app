import 'package:flutter/foundation.dart';
import '../models/meditation_session.dart';
import '../database/storage_helper.dart';

class MeditationProvider with ChangeNotifier {
  bool _isMeditating = false;
  int _currentDuration = 0; // in seconds
  int _selectedDuration = 5; // in minutes
  MeditationSession? _currentSession;

  bool get isMeditating => _isMeditating;
  int get currentDuration => _currentDuration;
  int get selectedDuration => _selectedDuration;
  MeditationSession? get currentSession => _currentSession;

  void setSelectedDuration(int minutes) {
    _selectedDuration = minutes;
    notifyListeners();
  }

  void startMeditation() {
    _isMeditating = true;
    _currentDuration = 0;
    _currentSession = MeditationSession(
      dateTime: DateTime.now(),
      durationMinutes: _selectedDuration,
    );
    notifyListeners();
  }

  void updateDuration(int seconds) {
    _currentDuration = seconds;
    notifyListeners();
  }

  Future<void> completeMeditation({
    String? feedback,
    int? rating,
    String? audioType,
    String? audioSource,
  }) async {
    if (_currentSession != null) {
      _currentSession = MeditationSession(
        id: _currentSession!.id,
        dateTime: _currentSession!.dateTime,
        durationMinutes: (_currentDuration / 60).ceil(),
        feedback: feedback,
        rating: rating,
        audioType: audioType,
        audioSource: audioSource,
      );
      await StorageHelper.instance.insertSession(_currentSession!);
    }
    _isMeditating = false;
    _currentDuration = 0;
    _currentSession = null;
    notifyListeners();
  }

  void cancelMeditation() {
    _isMeditating = false;
    _currentDuration = 0;
    _currentSession = null;
    notifyListeners();
  }

  Future<List<MeditationSession>> getSessionHistory() async {
    return await StorageHelper.instance.getAllSessions();
  }

  Future<Map<String, dynamic>> getStatistics() async {
    final sessions = await StorageHelper.instance.getAllSessions();
    final totalSessions = sessions.length;
    final totalMinutes = sessions.fold(0, (sum, s) => sum + s.durationMinutes);
    final ratedSessions = sessions.where((s) => s.rating != null).toList();
    final avgRating = ratedSessions.isEmpty
        ? 0.0
        : ratedSessions.map((s) => s.rating!).fold(0, (sum, r) => sum + r) /
            ratedSessions.length;

    return {
      'totalSessions': totalSessions,
      'totalMinutes': totalMinutes,
      'avgRating': avgRating,
      'streak': _calculateStreak(sessions),
    };
  }

  int _calculateStreak(List<MeditationSession> sessions) {
    if (sessions.isEmpty) return 0;
    
    sessions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    int streak = 0;
    DateTime? lastDate;
    
    for (var session in sessions) {
      final sessionDate = DateTime(
        session.dateTime.year,
        session.dateTime.month,
        session.dateTime.day,
      );
      
      if (lastDate == null) {
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);
        final diff = todayDate.difference(sessionDate).inDays;
        
        if (diff <= 1) {
          streak = 1;
          lastDate = sessionDate;
        } else {
          break;
        }
      } else {
        final diff = lastDate.difference(sessionDate).inDays;
        if (diff == 1) {
          streak++;
          lastDate = sessionDate;
        } else {
          break;
        }
      }
    }
    
    return streak;
  }
}

