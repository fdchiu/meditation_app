// Stub file for web FFI when dart.library.html is not available (i.e., on desktop/mobile)
import 'package:sqflite/sqflite.dart';

DatabaseFactory get databaseFactoryFfiWeb => throw UnsupportedError(
    'sqflite_common_ffi_web is not available on this platform');

