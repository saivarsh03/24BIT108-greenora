import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/user_profile.dart';
import 'package:greenora/services/local/profile_storage.dart';

/// Manages editable user profile details, profile photo, and local storage.
class ProfileNotifier extends Notifier<UserProfile> {
  late final ProfileStorage _storage;

  @override
  UserProfile build() {
    _storage = ref.watch(profileStorageProvider);
    unawaited(hydrate());
    return const UserProfile();
  }

  Future<void> hydrate() async {
    final saved = await _storage.loadProfile();
    if (saved != null && ref.mounted) {
      state = saved;
    }
  }

  void updateProfile({
    required String displayName,
    required String bio,
    required String location,
    required String gardenStyle,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
  }) {
    final next = state.copyWith(
      displayName: displayName.trim().isEmpty
          ? 'Greenora Grower'
          : displayName.trim(),
      bio: bio.trim(),
      location: location.trim(),
      gardenStyle: gardenStyle.trim(),
      avatarBytes: avatarBytes,
      clearAvatar: clearAvatar,
    );
    state = next;
    unawaited(_storage.saveProfile(next));
  }

  void updateAvatar(Uint8List bytes) {
    final next = state.copyWith(avatarBytes: bytes);
    state = next;
    unawaited(_storage.saveProfile(next));
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);
