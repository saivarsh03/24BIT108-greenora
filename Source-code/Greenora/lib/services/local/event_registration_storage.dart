import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting event registrations locally.
abstract class EventRegistrationStorage {
  Future<Set<String>> loadRegisteredEventIds();

  Future<void> saveRegisteredEventIds(Set<String> eventIds);
}

/// `shared_preferences`-backed storage for event registrations.
class SharedPreferencesEventStorage implements EventRegistrationStorage {
  const SharedPreferencesEventStorage();

  static const String registeredEventsKey = 'greenora_event_registrations_v1';

  @override
  Future<Set<String>> loadRegisteredEventIds() async {
    try {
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
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(registeredEventsKey, eventIds.toList());
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final eventRegistrationStorageProvider = Provider<EventRegistrationStorage>(
  (ref) => const SharedPreferencesEventStorage(),
);
