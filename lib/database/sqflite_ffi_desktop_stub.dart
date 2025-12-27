// Stub file for desktop FFI when dart.library.io is not available (i.e., on web)
import 'package:sqflite/sqflite.dart';

DatabaseFactory get databaseFactoryFfi => throw UnsupportedError(
    'sqflite_common_ffi is not available on this platform');

