import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting event registrations locally.
abstract class EventRegistrationStorage {
  Future<Set<String>> loadRegisteredEventIds();

  Future<void> saveRegisteredEventIds(Set<String> eventIds);
}

/// Offline-first storage backed by Hive CE ([GreenoraLocalDb]), falling back
/// cleanly to `shared_preferences` when Hive boxes are not opened.
class SharedPreferencesEventStorage implements EventRegistrationStorage {
  const SharedPreferencesEventStorage({this.db});

  static const String registeredEventsKey = 'greenora_event_registrations_v1';
  final GreenoraLocalDb? db;

  @override
  Future<Set<String>> loadRegisteredEventIds() async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        return (activeDb.readStringList(
                  GreenoraLocalDb.eventsBox,
                  GreenoraLocalDb.keyRegisteredEvents,
                ) ??
                const <String>[])
            .toSet();
      }

      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(registeredEventsKey) ?? const <String>[])
          .toSet();
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<void> saveRegisteredEventIds(Set<String> eventIds) async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeStringList(
          GreenoraLocalDb.eventsBox,
          GreenoraLocalDb.keyRegisteredEvents,
          eventIds.toList(),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(registeredEventsKey, eventIds.toList());
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final eventRegistrationStorageProvider = Provider<EventRegistrationStorage>(
  (ref) => SharedPreferencesEventStorage(
    db: ref.watch(greenoraLocalDbProvider),
  ),
);
