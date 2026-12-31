import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/notifications/providers/notifications_provider.dart';
import 'package:greenora/services/local/greenora_local_db.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('greenora_notif_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('persists notification read/unread status across Hive DB restart',
      () async {
    final db1 = GreenoraLocalDb();
    await db1.init(testDirectoryPath: tempDir.path);
    final c1 = ProviderContainer(
      overrides: [greenoraLocalDbProvider.overrideWithValue(db1)],
    );

    final initialUnread = c1.read(unreadNotificationsCountProvider);
    c1.read(notificationsProvider.notifier).markAsRead('notif_mulch_dropoff');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c1.read(unreadNotificationsCountProvider), initialUnread - 1);
    c1.dispose();
    await db1.close();

    // Restart Hive DB from disk.
    final db2 = GreenoraLocalDb();
    await db2.init(testDirectoryPath: tempDir.path);
    final c2 = ProviderContainer(
      overrides: [greenoraLocalDbProvider.overrideWithValue(db2)],
    );
    addTearDown(() async {
      c2.dispose();
      await db2.close();
    });

    await c2.read(notificationsProvider.notifier).hydrate();
    expect(
      c2.read(notificationsProvider).readIds,
      contains('notif_mulch_dropoff'),
    );
    expect(c2.read(unreadNotificationsCountProvider), initialUnread - 1);
  });
}
