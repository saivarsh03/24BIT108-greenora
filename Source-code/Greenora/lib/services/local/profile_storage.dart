import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/user_profile.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting the local user profile.
abstract class ProfileStorage {
  Future<UserProfile?> loadProfile();

  Future<void> saveProfile(UserProfile profile);
}

/// Offline-first storage backed by Hive CE ([GreenoraLocalDb]), falling back
/// cleanly to `shared_preferences` when Hive boxes are not opened (e.g. tests).
class SharedPreferencesProfileStorage implements ProfileStorage {
  const SharedPreferencesProfileStorage({this.db});

  static const String profileKey = 'greenora_user_profile_v1';
  final GreenoraLocalDb? db;

  @override
  Future<UserProfile?> loadProfile() async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        final map = activeDb.readJsonMap(
          GreenoraLocalDb.profileBox,
          GreenoraLocalDb.keyProfile,
        );
        if (map != null) return UserProfile.fromJson(map);
      }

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
      final json = profile.toJson();
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeJsonMap(
          GreenoraLocalDb.profileBox,
          GreenoraLocalDb.keyProfile,
          json,
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(profileKey, jsonEncode(json));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final profileStorageProvider = Provider<ProfileStorage>(
  (ref) => SharedPreferencesProfileStorage(
    db: ref.watch(greenoraLocalDbProvider),
  ),
);
