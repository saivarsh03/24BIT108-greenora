import 'package:material_ui/material_ui.dart';

/// All 6 Learning Hub categories requested for Greenora.
enum LearningCategory {
  beginner('Beginner Gardening', Icons.spa_outlined),
  organic('Organic Gardening', Icons.eco_outlined),
  composting('Composting', Icons.recycling_rounded),
  plantCare('Plant Care', Icons.local_florist_outlined),
  waterManagement('Water Management', Icons.water_drop_outlined),
  sustainable('Sustainable Gardening', Icons.public_outlined);

  const LearningCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Skill level badge for a learning guide.
enum LearningDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const LearningDifficulty(this.label);

  final String label;
}

/// A single numbered step inside a [LearningTopic].
@immutable
class LearningStep {
  const LearningStep({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

/// Immutable learning guide model displayed in the Learning Hub.
@immutable
class LearningTopic {
  const LearningTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.overview,
    required this.category,
    required this.difficulty,
    required this.readTimeLabel,
    required this.imageAsset,
    required this.semanticLabel,
    required this.fallbackIcon,
    required this.steps,
    required this.tips,
  });

  final String id;
  final String title;
  final String summary;
  final String overview;
  final LearningCategory category;
  final LearningDifficulty difficulty;
  final String readTimeLabel;
  final String imageAsset;
  final String semanticLabel;
  final IconData fallbackIcon;
  final List<LearningStep> steps;
  final List<String> tips;
}
