import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/models/garden.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable UI state for the interactive Gardens Map screen.
@immutable
class GardensMapState {
  const GardensMapState({
    this.selectedGardenId,
    this.selectedCategory,
    this.userLocation,
    this.isLocating = false,
    this.currentZoom = 12.6,
  });

  final String? selectedGardenId;
  final GardenCategory? selectedCategory;
  final LatLng? userLocation;
  final bool isLocating;
  final double currentZoom;

  GardensMapState copyWith({
    String? selectedGardenId,
    bool clearSelectedGarden = false,
    GardenCategory? selectedCategory,
    bool clearCategory = false,
    LatLng? userLocation,
    bool? isLocating,
    double? currentZoom,
  }) {
    return GardensMapState(
      selectedGardenId: clearSelectedGarden
          ? null
          : (selectedGardenId ?? this.selectedGardenId),
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      userLocation: userLocation ?? this.userLocation,
      isLocating: isLocating ?? this.isLocating,
      currentZoom: currentZoom ?? this.currentZoom,
    );
  }
}

/// Manages map selection, category filtering, zoom state, and user location.
class GardensMapNotifier extends Notifier<GardensMapState> {
  @override
  GardensMapState build() => const GardensMapState();

  void selectGarden(String? gardenId) {
    if (gardenId == null) {
      state = state.copyWith(clearSelectedGarden: true);
    } else {
      state = state.copyWith(selectedGardenId: gardenId);
    }
  }

  void selectCategory(GardenCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(
        selectedCategory: category,
        clearSelectedGarden: true,
      );
    }
  }

  void setLocating(bool value) {
    state = state.copyWith(isLocating: value);
  }

  void setUserLocation(LatLng position) {
    state = state.copyWith(
      userLocation: position,
      isLocating: false,
    );
  }

  void setZoom(double zoom) {
    state = state.copyWith(currentZoom: zoom.clamp(3.0, 18.0));
  }
}

final gardensMapProvider =
    NotifierProvider<GardensMapNotifier, GardensMapState>(
  GardensMapNotifier.new,
);

/// Gardens visible on the map after applying the active category filter.
final mapFilteredGardensProvider = Provider<List<Garden>>((ref) {
  final category = ref.watch(gardensMapProvider).selectedCategory;
  if (category == null) {
    return ExploreSeedData.gardens;
  }
  return ExploreSeedData.gardens
      .where((garden) => garden.category == category)
      .toList();
});
