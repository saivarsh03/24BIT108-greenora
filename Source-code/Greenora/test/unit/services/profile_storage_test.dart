import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/profile/providers/profile_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _pixelBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists edited profile details and avatar bytes locally', () async {
    final container1 = ProviderContainer();
    final notifier1 = container1.read(profileProvider.notifier);
    await notifier1.hydrate();

    notifier1.updateProfile(
      displayName: 'Clara Green',
      bio: 'Balcony herbs & terracotta fan.',
      location: 'Seattle, WA',
      gardenStyle: 'Organic Containers',
      avatarBytes: _pixelBytes,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container1.dispose();

    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    await container2.read(profileProvider.notifier).hydrate();

    final restored = container2.read(profileProvider);
    expect(restored.displayName, 'Clara Green');
    expect(restored.location, 'Seattle, WA');
    expect(restored.gardenStyle, 'Organic Containers');
    expect(restored.avatarBytes, isNotNull);
  });
}
