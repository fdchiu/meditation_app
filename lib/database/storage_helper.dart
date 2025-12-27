import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/meditation_session.dart';

// Platform-specific storage implementations
import 'database_helper.dart';
import 'web_storage_helper.dart';

/// Platform-agnostic storage interface
abstract class StorageHelper {
  static StorageHelper get instance => kIsWeb 
      ? WebStorageHelper.instance 
      : DatabaseHelper.instance;

  Future<int> insertSession(MeditationSession session);
  Future<List<MeditationSession>> getAllSessions();
  Future<List<MeditationSession>> getSessionsByDateRange(DateTime start, DateTime end);
  Future<int> getTotalSessions();
  Future<int> getTotalMinutes();
  Future<void> deleteSession(int id);
}

