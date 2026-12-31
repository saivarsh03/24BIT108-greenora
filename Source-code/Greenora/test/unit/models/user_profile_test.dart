import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/models/user_profile.dart';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  group('UserProfile initials and serialization', () {
    test('derives initials for single, multi-word, and blank names', () {
      expect(const UserProfile(displayName: 'Maya').initials, 'M');
      expect(const UserProfile(displayName: 'Maya Lin Woods').initials, 'MW');
      expect(const UserProfile(displayName: '   ').initials, 'G');
    });

    test('round-trips JSON including avatar bytes and clearAvatar copyWith', () {
      final profile = UserProfile(
        displayName: 'Elena Brooks',
        bio: 'Terracotta terrace host',
        location: 'Portland, OR',
        gardenStyle: 'Organic Herbs',
        avatarBytes: _pixel,
      );

      final decoded = UserProfile.fromJson(profile.toJson());
      expect(decoded.displayName, 'Elena Brooks');
      expect(decoded.bio, 'Terracotta terrace host');
      expect(decoded.avatarBytes, equals(_pixel));

      final cleared = decoded.copyWith(clearAvatar: true);
      expect(cleared.avatarBytes, isNull);
      expect(cleared.displayName, 'Elena Brooks');
    });

    test('recovers cleanly from corrupt base64 avatar and blank name', () {
      final decoded = UserProfile.fromJson({
        'displayName': '   ',
        'avatarBase64': '###corrupt###',
      });

      expect(decoded.displayName, 'Greenora Grower');
      expect(decoded.avatarBytes, isNull);
    });
  });
}
