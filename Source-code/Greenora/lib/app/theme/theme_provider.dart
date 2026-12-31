import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:material_ui/material_ui.dart';

/// Manages the active [ThemeMode] for Greenora, persisted in Hive CE.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  late final GreenoraLocalDb _db;

  @override
  ThemeMode build() {
    _db = ref.watch(greenoraLocalDbProvider);
    final saved = _db.readString(
      GreenoraLocalDb.settingsBox,
      GreenoraLocalDb.keyThemeMode,
    );
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    unawaited(
      _db.writeString(
        GreenoraLocalDb.settingsBox,
        GreenoraLocalDb.keyThemeMode,
        mode.name,
      ),
    );
  }

  void toggleLightDark() {
    setThemeMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
