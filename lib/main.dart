import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/database_locator.dart';
import 'core/storage/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'DataWatch',
    ], await rootBundle.loadString('LICENSE'));
  });

  // Local-first database under the app's documents directory.
  final documents = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(documents.path, 'DataWatch'));
  await dir.create(recursive: true);
  final dbFile = File(p.join(dir.path, 'datawatch.db'));
  final legacyDb = File(p.join(documents.path, 'datawatch.db'));
  if (!await dbFile.exists() && await legacyDb.exists()) {
    await legacyDb.copy(dbFile.path);
    final legacyWal = File('${legacyDb.path}-wal');
    if (await legacyWal.exists()) {
      await legacyWal.copy('${dbFile.path}-wal');
    }
  }
  final db = AppDatabase(NativeDatabase(dbFile));
  DatabaseLocator.db = db;

  runApp(const ProviderScope(child: DataWatchApp()));
}
