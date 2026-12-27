import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:datawatch/core/storage/app_database.dart';
import 'package:datawatch/features/dashboard/monitoring_provider.dart';
import 'package:datawatch/shared/models/app_settings.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    await database.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await database.close();
  });

  test('settings update is immediate and persisted', () async {
    final notifier = SettingsNotifier(database);
    addTearDown(notifier.dispose);
    final changed = AppSettings.defaults.copyWith(monitoringEnabled: true);

    final save = notifier.update(changed);

    expect(notifier.state.monitoringEnabled, isTrue);
    await save;

    expect((await database.loadSettings()).monitoringEnabled, isTrue);
  });
}
