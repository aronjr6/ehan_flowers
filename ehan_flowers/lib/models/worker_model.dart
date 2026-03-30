import 'package:hive/hive.dart';

part 'worker_model.g.dart';

@HiveType(typeId: 0)
class WorkerModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late DateTime date;

  @HiveField(3)
  late String startTime; // "HH:mm" format

  @HiveField(4)
  late String endTime; // "HH:mm" format

  @HiveField(5)
  late double rate;

  @HiveField(6)
  late double quantity; // totalHours OR weight in kg

  @HiveField(7)
  late double totalSalary;

  @HiveField(8)
  late DateTime createdAt;

  @HiveField(9)
  late String workType; // 'time' or 'kg'

  @HiveField(10)
  late double totalAdvance; // Total advance given to worker

  @HiveField(11)
  late DateTime? lastAdvanceDate; // Track when last advance was given

  WorkerModel({
    required this.id,
    required this.name,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.rate,
    required this.quantity,
    required this.totalSalary,
    required this.createdAt,
    this.workType = 'time',
    this.totalAdvance = 0.0,
    this.lastAdvanceDate,
  });

  WorkerModel copyWith({
    String? id,
    String? name,
    DateTime? date,
    String? startTime,
    String? endTime,
    double? rate,
    double? quantity,
    double? totalSalary,
    DateTime? createdAt,
    String? workType,
    double? totalAdvance,
    DateTime? lastAdvanceDate,
  }) {
    return WorkerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      rate: rate ?? this.rate,
      quantity: quantity ?? this.quantity,
      totalSalary: totalSalary ?? this.totalSalary,
      createdAt: createdAt ?? this.createdAt,
      workType: workType ?? this.workType,
      totalAdvance: totalAdvance ?? this.totalAdvance,
      lastAdvanceDate: lastAdvanceDate ?? this.lastAdvanceDate,
    );
  }

  @override
  String toString() {
    return 'WorkerModel(id: $id, name: $name, date: $date, '
        'workType: $workType, rate: $rate, quantity: $quantity, '
        'totalSalary: $totalSalary)';
  }
}
