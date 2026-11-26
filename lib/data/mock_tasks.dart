import '../models/task_record.dart';

abstract final class MockTasks {
  static final records = <TaskRecord>[
    TaskRecord(
      id: 'task-1',
      customerId: 'customer-1',
      representativeId: 'rep-1',
      medicine: 'CardioMax 10mg',
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
    TaskRecord(
      id: 'task-2',
      customerId: 'customer-2',
      representativeId: 'rep-2',
      medicine: 'GlucoCare Tablets',
      dueDate: DateTime.now().subtract(const Duration(days: 2)),
    ),
    TaskRecord(
      id: 'task-3',
      customerId: 'customer-3',
      representativeId: 'rep-3',
      medicine: 'VitaPlus Capsules',
      dueDate: DateTime.now().add(const Duration(days: 3)),
    ),
    TaskRecord(
      id: 'task-4',
      customerId: 'customer-4',
      representativeId: 'rep-4',
      medicine: 'Respira Syrup',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      isCompleted: true,
    ),
    TaskRecord(
      id: 'task-5',
      customerId: 'customer-5',
      representativeId: 'rep-6',
      medicine: 'Dermasol Cream',
      dueDate: DateTime.now().add(const Duration(days: 5)),
    ),
    TaskRecord(
      id: 'task-6',
      customerId: 'customer-6',
      representativeId: 'rep-8',
      medicine: 'CalmRest 5mg',
      dueDate: DateTime.now().subtract(const Duration(days: 3)),
    ),
    TaskRecord(
      id: 'task-7',
      customerId: 'customer-7',
      representativeId: 'rep-7',
      medicine: 'AllerFree 10mg',
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    TaskRecord(
      id: 'task-8',
      customerId: 'customer-1',
      representativeId: 'rep-1',
      medicine: 'OmegaCare Softgels',
      dueDate: DateTime.now().subtract(const Duration(days: 4)),
      isCompleted: true,
    ),
  ];
}
