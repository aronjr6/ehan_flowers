import 'package:hive_flutter/hive_flutter.dart';
import '../models/worker_model.dart';
import '../core/utils/time_utils.dart';

class WorkerRepository {
  static const String boxName = 'workers';

  Box<WorkerModel> get _box => Hive.box<WorkerModel>(boxName);

  // Create or Update
  Future<void> saveWorker(WorkerModel worker) async {
    if (worker.id.isEmpty) return;
    await _box.put(worker.id, worker);
  }

  // Delete
  Future<void> deleteWorker(String id) async {
    await _box.delete(id);
  }

  // Get all workers (sorted by date desc then created at desc)
  List<WorkerModel> getAllWorkers() {
    final workers = _box.values.toList();
    workers.sort((a, b) {
      final dateCompare = b.date.compareTo(a.date);
      if (dateCompare != 0) return dateCompare;
      return b.createdAt.compareTo(a.createdAt);
    });
    return workers;
  }

  // Get workers for a specific date
  List<WorkerModel> getWorkersForDate(DateTime date) {
    return _box.values.where((w) => TimeUtils.isSameDay(w.date, date)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Get workers for a specific month
  List<WorkerModel> getWorkersForMonth(DateTime month) {
    return _box.values
        .where((w) => TimeUtils.isSameMonth(w.date, month))
        .toList();
  }

  // Search by name
  List<WorkerModel> searchWorkers(String query) {
    return _box.values
        .where((w) => w.name.toLowerCase().contains(query.toLowerCase()))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Get daily total salary for a range
  Map<DateTime, double> getDailyTotalsForRange(DateTime start, DateTime end) {
    final totals = <DateTime, double>{};

    // Initialize map with zeros for every day in range
    for (int i = 0; i <= end.difference(start).inDays; i++) {
      final day = start.add(Duration(days: i));
      totals[DateTime(day.year, day.month, day.day)] = 0.0;
    }

    final workersInRange = _box.values.where(
      (w) =>
          (w.date.isAfter(start) || TimeUtils.isSameDay(w.date, start)) &&
          (w.date.isBefore(end) || TimeUtils.isSameDay(w.date, end)),
    );

    for (final worker in workersInRange) {
      final key = DateTime(
        worker.date.year,
        worker.date.month,
        worker.date.day,
      );
      totals[key] = (totals[key] ?? 0.0) + worker.totalSalary;
    }

    return totals;
  }

  double getMonthlyTotal(DateTime month) {
    return getWorkersForMonth(month).fold(0.0, (sum, w) => sum + w.totalSalary);
  }

  int getUniqueWorkerCountForMonth(DateTime month) {
    return getWorkersForMonth(month).map((w) => w.name).toSet().length;
  }
}
