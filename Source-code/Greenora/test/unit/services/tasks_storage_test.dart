import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/tracker/providers/tasks_provider.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists create, edit, complete, and delete across sessions', () async {
    final container1 = ProviderContainer();
    final notifier1 = container1.read(tasksManagerProvider.notifier);
    await notifier1.hydrate();

    notifier1.addTask(
      title: 'Sow Radish Seeds',
      description: 'Space seeds 2 cm apart in loose compost.',
      dueDate: DateTime(2027, 1, 15),
      category: GardeningTaskCategory.planting,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final created = container1
        .read(tasksManagerProvider)
        .firstWhere((t) => t.title == 'Sow Radish Seeds');
    container1.dispose();

    // Fresh container hydrates created task.
    final container2 = ProviderContainer();
    await container2.read(tasksManagerProvider.notifier).hydrate();
    expect(
      container2.read(pendingTasksProvider).any((t) => t.id == created.id),
      isTrue,
    );

    // Edit & complete.
    container2.read(tasksManagerProvider.notifier).updateTask(
          taskId: created.id,
          title: 'Sow Organic Radishes',
          description: 'Updated bed notes.',
          dueDate: DateTime(2027, 1, 20),
          category: GardeningTaskCategory.planting,
        );
    container2.read(tasksManagerProvider.notifier).toggleTask(created.id);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container2.dispose();

    final container3 = ProviderContainer();
    await container3.read(tasksManagerProvider.notifier).hydrate();
    expect(
      container3
          .read(completedTasksProvider)
          .any((t) => t.title == 'Sow Organic Radishes'),
      isTrue,
    );

    // Delete persists.
    container3.read(tasksManagerProvider.notifier).deleteTask(created.id);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container3.dispose();

    final container4 = ProviderContainer();
    addTearDown(container4.dispose);
    await container4.read(tasksManagerProvider.notifier).hydrate();
    expect(
      container4.read(tasksManagerProvider).any((t) => t.id == created.id),
      isFalse,
    );
  });
}
