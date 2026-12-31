import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/models/learning_topic.dart';
import 'package:greenora/services/local/learning_progress_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable UI state for the Learning Hub.
@immutable
class LearnState {
  const LearnState({
    this.searchQuery = '',
    this.selectedCategory,
    this.savedOnly = false,
    this.bookmarkedIds = const {'topic_water_management'},
    this.completedIds = const {},
    this.completedStepsByTopic = const {},
    this.isHydrated = false,
  });

  final String searchQuery;
  final LearningCategory? selectedCategory;
  final bool savedOnly;
  final Set<String> bookmarkedIds;
  final Set<String> completedIds;
  final Map<String, Set<int>> completedStepsByTopic;
  final bool isHydrated;

  int completedStepsCount(String topicId) =>
      completedStepsByTopic[topicId]?.length ?? 0;

  double topicProgress(LearningTopic topic) {
    if (completedIds.contains(topic.id)) return 1.0;
    if (topic.steps.isEmpty) return 0.0;
    return (completedStepsCount(topic.id) / topic.steps.length).clamp(0.0, 1.0);
  }

  int get totalCompletedSteps {
    var total = 0;
    for (final topic in LearnSeedData.topics) {
      if (completedIds.contains(topic.id)) {
        total += topic.steps.length;
      } else {
        total += completedStepsCount(topic.id).clamp(0, topic.steps.length);
      }
    }
    return total;
  }

  int get totalStepsCount {
    var total = 0;
    for (final topic in LearnSeedData.topics) {
      total += topic.steps.length;
    }
    return total;
  }

  LearnState copyWith({
    String? searchQuery,
    LearningCategory? selectedCategory,
    bool clearCategory = false,
    bool? savedOnly,
    Set<String>? bookmarkedIds,
    Set<String>? completedIds,
    Map<String, Set<int>>? completedStepsByTopic,
    bool? isHydrated,
  }) {
    return LearnState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      savedOnly: savedOnly ?? this.savedOnly,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      completedIds: completedIds ?? this.completedIds,
      completedStepsByTopic:
          completedStepsByTopic ?? this.completedStepsByTopic,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }
}

/// Manages filtering, search, bookmarks, step-by-step progress, and local
/// persistence in the Learning Hub.
class LearnNotifier extends Notifier<LearnState> {
  late final LearningProgressStorage _storage;

  @override
  LearnState build() {
    _storage = ref.watch(learningProgressStorageProvider);
    unawaited(hydrate());
    return const LearnState();
  }

  /// Loads persisted completed topics, completed step indices, and bookmarks.
  Future<void> hydrate() async {
    final snapshot = await _storage.load();
    if (!ref.mounted) return;

    final mergedCompleted = {
      ...snapshot.completedTopicIds,
      ...state.completedIds,
    };

    final mergedSteps = <String, Set<int>>{
      for (final entry in snapshot.completedStepsByTopic.entries)
        entry.key: Set<int>.from(entry.value),
    };
    for (final entry in state.completedStepsByTopic.entries) {
      mergedSteps[entry.key] = {
        ...(mergedSteps[entry.key] ?? const <int>{}),
        ...entry.value,
      };
    }

    state = state.copyWith(
      completedIds: mergedCompleted,
      completedStepsByTopic: mergedSteps,
      bookmarkedIds: snapshot.bookmarkedTopicIds ?? state.bookmarkedIds,
      isHydrated: true,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    state = state.copyWith(searchQuery: '');
  }

  void selectCategory(LearningCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void toggleSavedOnly() {
    state = state.copyWith(savedOnly: !state.savedOnly);
  }

  void toggleBookmark(String topicId) {
    final next = Set<String>.from(state.bookmarkedIds);
    if (!next.remove(topicId)) {
      next.add(topicId);
    }
    state = state.copyWith(bookmarkedIds: next);
    unawaited(_storage.saveBookmarks(next));
  }

  /// Toggles an individual step inside a lesson; auto-completes the topic when
  /// all steps are checked off and persists immediately.
  bool toggleStep(String topicId, int stepIndex, int totalSteps) {
    final nextSteps = Map<String, Set<int>>.from(state.completedStepsByTopic);
    final topicSteps = Set<int>.from(nextSteps[topicId] ?? const <int>{});
    if (!topicSteps.remove(stepIndex)) {
      topicSteps.add(stepIndex);
    }

    if (topicSteps.isEmpty) {
      nextSteps.remove(topicId);
    } else {
      nextSteps[topicId] = topicSteps;
    }

    final nextCompleted = Set<String>.from(state.completedIds);
    final allStepsDone = totalSteps > 0 && topicSteps.length >= totalSteps;
    final justCompletedTopic =
        allStepsDone && !state.completedIds.contains(topicId);

    if (allStepsDone) {
      nextCompleted.add(topicId);
    } else {
      nextCompleted.remove(topicId);
    }

    state = state.copyWith(
      completedStepsByTopic: nextSteps,
      completedIds: nextCompleted,
    );
    unawaited(
      _storage.saveProgress(
        completedTopicIds: nextCompleted,
        completedStepsByTopic: nextSteps,
      ),
    );
    return justCompletedTopic;
  }

  void toggleCompleted(String topicId) {
    final topic = findLearningTopicById(topicId);
    final nextCompleted = Set<String>.from(state.completedIds);
    final nextSteps = Map<String, Set<int>>.from(state.completedStepsByTopic);

    if (nextCompleted.contains(topicId)) {
      nextCompleted.remove(topicId);
      nextSteps.remove(topicId);
    } else {
      nextCompleted.add(topicId);
      if (topic != null) {
        nextSteps[topicId] = {
          for (var i = 0; i < topic.steps.length; i++) i,
        };
      }
    }

    state = state.copyWith(
      completedIds: nextCompleted,
      completedStepsByTopic: nextSteps,
    );
    unawaited(
      _storage.saveProgress(
        completedTopicIds: nextCompleted,
        completedStepsByTopic: nextSteps,
      ),
    );
  }

  void resetFilters() {
    state = state.copyWith(
      searchQuery: '',
      clearCategory: true,
      savedOnly: false,
    );
  }
}

final learnProvider = NotifierProvider<LearnNotifier, LearnState>(
  LearnNotifier.new,
);

/// Filtered learning guides matching search, category, and saved toggles.
final filteredLearningTopicsProvider = Provider<List<LearningTopic>>((ref) {
  final state = ref.watch(learnProvider);
  final query = state.searchQuery.trim().toLowerCase();

  return LearnSeedData.topics.where((topic) {
    if (state.savedOnly && !state.bookmarkedIds.contains(topic.id)) {
      return false;
    }
    if (state.selectedCategory != null &&
        topic.category != state.selectedCategory) {
      return false;
    }
    if (query.isEmpty) {
      return true;
    }
    return topic.title.toLowerCase().contains(query) ||
        topic.summary.toLowerCase().contains(query) ||
        topic.category.label.toLowerCase().contains(query);
  }).toList();
});

/// Look up a single learning topic by its ID.
LearningTopic? findLearningTopicById(String id) {
  for (final topic in LearnSeedData.topics) {
    if (topic.id == id) return topic;
  }
  return null;
}

/// Curated seed guides spanning all 6 requested Learning Hub categories.
abstract final class LearnSeedData {
  static final List<LearningTopic> topics = [
    LearningTopic(
      id: 'topic_water_management',
      title: 'Reading Soil Moisture',
      summary:
          'Avoid overwatering and conserve rainwater with the two-inch finger check and deep-soak timing.',
      overview:
          'Smart water management keeps roots oxygenated while cutting waste. Learn when to water, how terracotta behaves differently from plastic, and why morning irrigation supports healthier leaves.',
      category: LearningCategory.waterManagement,
      difficulty: LearningDifficulty.beginner,
      readTimeLabel: '4 min read',
      imageAsset: GardenImages.watering.assetPath,
      semanticLabel: GardenImages.watering.semanticLabel,
      fallbackIcon: Icons.water_drop_rounded,
      steps: [
        const LearningStep(
          title: 'Check the top two inches',
          detail:
              'Press a finger into the soil near the root zone. Water only when the top two inches feel dry and crumbly.',
        ),
        const LearningStep(
          title: 'Water deeply at sunrise',
          detail:
              'Slow morning watering reduces evaporation and lets foliage dry cleanly before cooler evening air arrives.',
        ),
        const LearningStep(
          title: 'Mulch to lock in moisture',
          detail:
              'Spread a thin layer of shredded leaves or compost over bare potting mix to reduce watering frequency.',
        ),
      ],
      tips: [
        'Terracotta pots breathe and dry faster than glazed ceramics—check them a day earlier.',
        'Catch roof or balcony runoff in a covered bucket for chlorine-free watering.',
      ],
    ),
    LearningTopic(
      id: 'topic_beginner',
      title: 'Starting Your First Potted Garden',
      summary:
          'Pick forgiving herbs, match containers to sunlight, and plant young seedlings without root shock.',
      overview:
          'You do not need a large yard to grow thriving greens. Start with three sunlit pots, breathable soil, and a simple weekly check-in to build lasting confidence.',
      category: LearningCategory.beginner,
      difficulty: LearningDifficulty.beginner,
      readTimeLabel: '5 min read',
      imageAsset: GardenImages.planting.assetPath,
      semanticLabel: GardenImages.planting.semanticLabel,
      fallbackIcon: Icons.spa_rounded,
      steps: [
        const LearningStep(
          title: 'Observe your light',
          detail:
              'Watch one windowsill or balcony spot for a day to count hours of direct versus indirect sunlight.',
        ),
        const LearningStep(
          title: 'Choose containers with drainage',
          detail:
              'Pick pots with bottom holes and saucers so excess water escapes freely instead of pooling around roots.',
        ),
        const LearningStep(
          title: 'Gently loosen seedlings',
          detail:
              'Support young stems by the root ball, settle them at the same soil depth, and water lightly right after.',
        ),
      ],
      tips: [
        'Basil, mint, rosemary, and jade plants are reliable starter choices.',
        'Start small—caring well for three pots beats managing fifteen right away.',
      ],
    ),
    LearningTopic(
      id: 'topic_organic',
      title: 'Chemical-Free Organic Vegetable Beds',
      summary:
          'Feed the soil life first using companion planting, natural mulch, and gentle pest prevention.',
      overview:
          'Organic gardening focuses on healthy soil ecosystems so vegetables grow resilient and flavorful without synthetic sprays. Companion flowers like marigolds invite pollinators right beside your harvest rows.',
      category: LearningCategory.organic,
      difficulty: LearningDifficulty.intermediate,
      readTimeLabel: '6 min read',
      imageAsset: GardenImages.vegetables.assetPath,
      semanticLabel: GardenImages.vegetables.semanticLabel,
      fallbackIcon: Icons.eco_rounded,
      steps: [
        const LearningStep(
          title: 'Build rich living soil',
          detail:
              'Blend screened compost and aged leaf mold into raised beds before each planting season.',
        ),
        const LearningStep(
          title: 'Pair veggies with companions',
          detail:
              'Plant basil near tomatoes and marigolds along bed edges to attract beneficial insects naturally.',
        ),
        const LearningStep(
          title: 'Rotate crop families',
          detail:
              'Move leafy greens, root crops, and fruiting plants each season to prevent nutrient depletion.',
        ),
      ],
      tips: [
        'Healthy, well-watered plants naturally resist most aphids and mildew.',
        'Inspect the undersides of leaves once a week to catch pests early by hand.',
      ],
    ),
    LearningTopic(
      id: 'topic_composting',
      title: 'Apartment & Backyard Composting Basics',
      summary:
          'Balance green scraps with dry browns to turn kitchen waste into dark, earthy potting gold.',
      overview:
          'Composting closes the loop between your kitchen and garden. With the right mix of nitrogen-rich greens, carbon-rich browns, moisture, and airflow, scraps break down cleanly without odors.',
      category: LearningCategory.composting,
      difficulty: LearningDifficulty.beginner,
      readTimeLabel: '6 min read',
      imageAsset: GardenImages.composting.assetPath,
      semanticLabel: GardenImages.composting.semanticLabel,
      fallbackIcon: Icons.recycling_rounded,
      steps: [
        const LearningStep(
          title: 'Follow the 3:1 brown-to-green ratio',
          detail:
              'Layer three parts dry shredded cardboard or leaves for every one part coffee grounds and veggie peels.',
        ),
        const LearningStep(
          title: 'Keep moisture like a wrung sponge',
          detail:
              'Squeeze a handful—it should feel damp with no dripping water. Add dry leaves if it gets soggy.',
        ),
        const LearningStep(
          title: 'Aerate every week or two',
          detail:
              'Turn the pile with a trowel or fork to feed oxygen-loving microbes and speed decomposition.',
        ),
      ],
      tips: [
        'Avoid meat, dairy, and oily leftovers in home compost bins.',
        'Finished compost smells like warm forest floor and looks dark cocoa brown.',
      ],
    ),
    LearningTopic(
      id: 'topic_plant_care',
      title: 'Indoor Light, Humidity & Pruning Care',
      summary:
          'Read leaf cues early, rotate pots evenly, and prune spent stems to encourage lush regrowth.',
      overview:
          'Indoor plants communicate clearly through leaf posture and color. Adjusting window distance, wiping dust from leaves, and snipping leggy tips keeps foliage vibrant year-round.',
      category: LearningCategory.plantCare,
      difficulty: LearningDifficulty.intermediate,
      readTimeLabel: '5 min read',
      imageAsset: GardenImages.greenhouse.assetPath,
      semanticLabel: GardenImages.greenhouse.semanticLabel,
      fallbackIcon: Icons.local_florist_rounded,
      steps: [
        const LearningStep(
          title: 'Rotate planters quarterly',
          detail:
              'Give pots a quarter turn each time you water so stems grow upright and balanced toward the window.',
        ),
        const LearningStep(
          title: 'Wipe broad leaves clean',
          detail:
              'Use a soft damp cloth monthly to remove dust so foliage absorbs light efficiently.',
        ),
        const LearningStep(
          title: 'Prune just above a node',
          detail:
              'Clean snips encourage bushier branching—root healthy cuttings in water to share with neighbors.',
        ),
      ],
      tips: [
        'Group humidity-loving ferns and pothos together on pebble trays.',
        'Yellow lower leaves often mean too much water rather than too little.',
      ],
    ),
    LearningTopic(
      id: 'topic_sustainable',
      title: 'Designing Pollinator & Zero-Waste Gardens',
      summary:
          'Reuse containers, choose native blooms, and save heirloom seeds for a thriving eco ecosystem.',
      overview:
          'Sustainable gardening gives back to local wildlife and reduces plastic waste. From terracotta repairs to seed saving and native perennials, every small habit builds resilience.',
      category: LearningCategory.sustainable,
      difficulty: LearningDifficulty.advanced,
      readTimeLabel: '7 min read',
      imageAsset: GardenImages.flowers.assetPath,
      semanticLabel: GardenImages.flowers.semanticLabel,
      fallbackIcon: Icons.public_rounded,
      steps: [
        const LearningStep(
          title: 'Plant layered native blooms',
          detail:
              'Mix marigolds, lavender, cosmos, and zinnias so bees and butterflies find nectar across three seasons.',
        ),
        const LearningStep(
          title: 'Leave quiet winter shelter',
          detail:
              'Keep a small corner of dried stems and fallen leaves where beneficial insects overwinter safely.',
        ),
        const LearningStep(
          title: 'Save and swap heirloom seeds',
          detail:
              'Dry mature flower heads in paper envelopes, label dates, and trade extras at neighborhood swaps.',
        ),
      ],
      tips: [
        'Skip peat-heavy mixes in favor of coco coir, leaf mold, and local compost.',
        'Repair cracked terracotta pots into drainage shards or labeled plant markers.',
      ],
    ),
  ];
}
