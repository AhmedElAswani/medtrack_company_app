enum TaskStatus { pending, overdue, completed }

enum TaskFilter { all, pending, overdue, completed }

class TaskRecord {
  const TaskRecord({
    required this.id,
    required this.customerId,
    required this.representativeId,
    required this.medicine,
    required this.dueDate,
    this.isCompleted = false,
    this.archived = false,
    this.customerName,
    this.representativeName,
    this.medicineIds = const [],
  });

  final String id;
  final String customerId;
  final String representativeId;
  final String medicine;
  final DateTime dueDate;
  final bool isCompleted;
  final bool archived;
  final String? customerName;
  final String? representativeName;
  final List<int> medicineIds;

  TaskStatus get status {
    if (isCompleted) {
      return TaskStatus.completed;
    }
    final today = DateTime.now();
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final currentDay = DateTime(today.year, today.month, today.day);
    return dueDay.isBefore(currentDay)
        ? TaskStatus.overdue
        : TaskStatus.pending;
  }

  TaskRecord copyWith({
    String? id,
    String? customerId,
    String? representativeId,
    String? medicine,
    DateTime? dueDate,
    bool? isCompleted,
    bool? archived,
    String? customerName,
    String? representativeName,
    List<int>? medicineIds,
  }) {
    return TaskRecord(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      representativeId: representativeId ?? this.representativeId,
      medicine: medicine ?? this.medicine,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      archived: archived ?? this.archived,
      customerName: customerName ?? this.customerName,
      representativeName: representativeName ?? this.representativeName,
      medicineIds: medicineIds ?? this.medicineIds,
    );
  }
}

extension TaskFilterLabel on TaskFilter {
  String get label => switch (this) {
    TaskFilter.all => 'All',
    TaskFilter.pending => 'Pending',
    TaskFilter.overdue => 'Overdue',
    TaskFilter.completed => 'Completed',
  };
}
