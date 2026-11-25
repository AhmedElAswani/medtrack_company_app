import '../models/task_record.dart';

abstract final class MockTasks {
  static final records = <TaskRecord>[
    TaskRecord(
      id: 'task-1',
      customerName: 'Cairo Medical Center',
      representativeName: 'Ahmed Mohamed',
      medicine: 'CardioMax 10mg',
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
    TaskRecord(
      id: 'task-2',
      customerName: 'Delta Pharmacy',
      representativeName: 'Sara Ali',
      medicine: 'GlucoCare Tablets',
      dueDate: DateTime.now().subtract(const Duration(days: 2)),
    ),
    TaskRecord(
      id: 'task-3',
      customerName: 'Modern Pharma',
      representativeName: 'Omar Hassan',
      medicine: 'VitaPlus Capsules',
      dueDate: DateTime.now().add(const Duration(days: 3)),
    ),
    TaskRecord(
      id: 'task-4',
      customerName: 'Health Plus',
      representativeName: 'Fatma Ahmed',
      medicine: 'Respira Syrup',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      isCompleted: true,
    ),
    TaskRecord(
      id: 'task-5',
      customerName: 'Pharma Care',
      representativeName: 'Mariam Nabil',
      medicine: 'Dermasol Cream',
      dueDate: DateTime.now().add(const Duration(days: 5)),
    ),
    TaskRecord(
      id: 'task-6',
      customerName: 'Al Shifa Clinic',
      representativeName: 'Nour Samir',
      medicine: 'CalmRest 5mg',
      dueDate: DateTime.now().subtract(const Duration(days: 3)),
    ),
    TaskRecord(
      id: 'task-7',
      customerName: 'Nile Medical Group',
      representativeName: 'Youssef Adel',
      medicine: 'AllerFree 10mg',
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    TaskRecord(
      id: 'task-8',
      customerName: 'Cairo Medical Center',
      representativeName: 'Ahmed Mohamed',
      medicine: 'OmegaCare Softgels',
      dueDate: DateTime.now().subtract(const Duration(days: 4)),
      isCompleted: true,
    ),
  ];
}
