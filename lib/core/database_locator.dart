
import '../core/storage/app_database.dart';

/// Simplified database locator: main.dart assigns the opened database
/// before any provider reads it.
class DatabaseLocator {
  static AppDatabase? _db;
  static AppDatabase get db => _db ??
      (throw StateError(
          'AppDatabase not initialized; run bootstrap() in main.dart'));
  static set db(AppDatabase value) => _db = value;
}
