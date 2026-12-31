import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted snapshot of favorite/saved and joined gardens.
class GardensPersistenceSnapshot {
  const GardensPersistenceSnapshot({
    this.favoriteGardenIds,
    this.joinedGardenIds = const {},
  });

  final Set<String>? favoriteGardenIds;
  final Set<String> joinedGardenIds;
}

/// Abstraction for persisting joined & favorite gardens locally.
abstract class GardensStorage {
  Future<GardensPersistenceSnapshot> load();

  Future<void> saveFavorites(Set<String> favoriteIds);

  Future<void> saveJoined(Set<String> joinedIds);
}

/// Offline-first storage backed by Hive CE ([GreenoraLocalDb]), falling back
/// cleanly to `shared_preferences` when Hive boxes are not opened.
class LocalGardensStorage implements GardensStorage {
  const LocalGardensStorage({this.db});

  static const String favoritesKey = 'greenora_favorite_gardens_v1';
  static const String joinedKey = 'greenora_joined_gardens_v1';
  final GreenoraLocalDb? db;

  @override
  Future<GardensPersistenceSnapshot> load() async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        final favs = activeDb
            .readStringList(
              GreenoraLocalDb.gardensBox,
              GreenoraLocalDb.keyFavoriteGardens,
            )
            ?.toSet();
        final joined = (activeDb.readStringList(
                  GreenoraLocalDb.gardensBox,
                  GreenoraLocalDb.keyJoinedGardens,
                ) ??
                const <String>[])
            .toSet();
        return GardensPersistenceSnapshot(
          favoriteGardenIds: favs,
          joinedGardenIds: joined,
        );
      }

      final prefs = await SharedPreferences.getInstance();
      return GardensPersistenceSnapshot(
        favoriteGardenIds: prefs.getStringList(favoritesKey)?.toSet(),
        joinedGardenIds:
            (prefs.getStringList(joinedKey) ?? const <String>[]).toSet(),
      );
    } catch (_) {
      return const GardensPersistenceSnapshot();
    }
  }

  @override
  Future<void> saveFavorites(Set<String> favoriteIds) async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeStringList(
          GreenoraLocalDb.gardensBox,
          GreenoraLocalDb.keyFavoriteGardens,
          favoriteIds.toList(),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(favoritesKey, favoriteIds.toList());
    } catch (_) {
      // Keep UI responsive.
    }
  }

  @override
  Future<void> saveJoined(Set<String> joinedIds) async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeStringList(
          GreenoraLocalDb.gardensBox,
          GreenoraLocalDb.keyJoinedGardens,
          joinedIds.toList(),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(joinedKey, joinedIds.toList());
    } catch (_) {
      // Keep UI responsive.
    }
  }
}

final gardensStorageProvider = Provider<GardensStorage>(
  (ref) => LocalGardensStorage(db: ref.watch(greenoraLocalDbProvider)),
);
