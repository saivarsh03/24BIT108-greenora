import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/models/gardening_task_item.dart';

void main() {
  group('GardeningTaskItem domain logic', () {
    test('detects overdue status only when pending and due before today', () {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 1));
      final tomorrow =
          DateTime(now.year, now.month, now.day).add(const Duration(days: 1));

      final overduePending = GardeningTaskItem(
        id: 't1',
        title: 'Water rosemary',
        description: '',
        dueDate: yesterday,
        category: GardeningTaskCategory.watering,
      );
      final overdueCompleted = overduePending.copyWith(isCompleted: true);
      final upcomingPending = overduePending.copyWith(dueDate: tomorrow);

      expect(overduePending.isOverdue, isTrue);
      expect(overdueCompleted.isOverdue, isFalse);
      expect(upcomingPending.isOverdue, isFalse);
    });

    test('round-trips JSON cleanly and recovers from unknown category', () {
      final original = GardeningTaskItem(
        id: 'task_42',
        title: 'Turn compost pile',
        description: 'Mix dry leaves evenly',
        dueDate: DateTime(2027, 3, 14),
        category: GardeningTaskCategory.compost,
        isCompleted: true,
      );

      final restored = GardeningTaskItem.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.dueDate, original.dueDate);
      expect(restored.category, GardeningTaskCategory.compost);
      expect(restored.isCompleted, isTrue);

      final fallback = GardeningTaskItem.fromJson({
        'id': 'task_fallback',
        'category': 'not_a_real_category',
        'dueDate': 'invalid-date',
      });
      expect(fallback.category, GardeningTaskCategory.general);
      expect(fallback.title, 'Gardening Task');
    });
  });
}
