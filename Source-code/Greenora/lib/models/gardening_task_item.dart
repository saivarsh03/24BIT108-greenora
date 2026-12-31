import 'package:material_ui/material_ui.dart';

/// Categories for personal gardening tasks.
enum GardeningTaskCategory {
  watering('Watering', Icons.water_drop_outlined),
  compost('Compost', Icons.recycling_rounded),
  pruning('Pruning', Icons.content_cut_rounded),
  planting('Planting', Icons.spa_outlined),
  general('General', Icons.eco_outlined);

  const GardeningTaskCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Immutable personal gardening task with full JSON serialization.
@immutable
class GardeningTaskItem {
  const GardeningTaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.category,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final GardeningTaskCategory category;
  final bool isCompleted;

  bool get isOverdue {
    if (isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(today);
  }

  GardeningTaskItem copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    GardeningTaskCategory? category,
    bool? isCompleted,
  }) {
    return GardeningTaskItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'category': category.name,
      'isCompleted': isCompleted,
    };
  }

  factory GardeningTaskItem.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String?;
    final category = GardeningTaskCategory.values.firstWhere(
      (value) => value.name == categoryName,
      orElse: () => GardeningTaskCategory.general,
    );

    final parsedDate = DateTime.tryParse((json['dueDate'] as String?) ?? '') ??
        DateTime.now();

    return GardeningTaskItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Gardening Task',
      description: (json['description'] as String?) ?? '',
      dueDate: parsedDate,
      category: category,
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }
}
