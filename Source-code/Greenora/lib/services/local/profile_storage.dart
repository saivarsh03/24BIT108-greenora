import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting the local user profile.
abstract class ProfileStorage {
  Future<UserProfile?> loadProfile();

  Future<void> saveProfile(UserProfile profile);
}

/// `shared_preferences`-backed storage for user profile data and avatar photo.
class SharedPreferencesProfileStorage implements ProfileStorage {
  const SharedPreferencesProfileStorage();

  static const String profileKey = 'greenora_user_profile_v1';

  @override
  Future<UserProfile?> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(profileKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return UserProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(profileKey, jsonEncode(profile.toJson()));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final profileStorageProvider = Provider<ProfileStorage>(
  (ref) => const SharedPreferencesProfileStorage(),
);
