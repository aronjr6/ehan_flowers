import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/worker_model.dart';
import '../repositories/worker_repository.dart';

// ─── Repository Provider ──────────────────────────────────────────────────────

final workerRepositoryProvider = Provider<WorkerRepository>((ref) {
  return WorkerRepository();
});

// ─── Selected Date Provider ───────────────────────────────────────────────────

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void update(DateTime date) => state = date;
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

// ─── Selected Month Provider ──────────────────────────────────────────────────

class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  void update(DateTime month) => state = month;
}

final selectedMonthProvider = NotifierProvider<SelectedMonthNotifier, DateTime>(
  SelectedMonthNotifier.new,
);

// ─── Search Query Provider ────────────────────────────────────────────────────

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

// ─── Hive Box Listenable ──────────────────────────────────────────────────────

final workersBoxProvider = StreamProvider<List<WorkerModel>>((ref) async* {
  final box = Hive.box<WorkerModel>('workers');
  yield box.values.toList();
  await for (final _ in box.watch()) {
    yield box.values.toList();
  }
});

// ─── Workers for selected date ────────────────────────────────────────────────

final workersForDateProvider = Provider<List<WorkerModel>>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  return repo.getWorkersForDate(date);
});

// ─── All workers (sorted by date) ─────────────────────────────────────────────

final allWorkersProvider = Provider<List<WorkerModel>>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return repo.getAllWorkers();
  return repo.searchWorkers(query);
});

// ─── All workers Notifier (for mutations like updating advances) ──────────────

class AllWorkersNotifier extends Notifier<List<WorkerModel>> {
  @override
  List<WorkerModel> build() {
    final repo = ref.read(workerRepositoryProvider);
    return repo.getAllWorkers();
  }

  Future<void> updateWorker(WorkerModel worker) async {
    final repo = ref.read(workerRepositoryProvider);
    await repo.saveWorker(worker);
    // Rebuild state after update
    state = ref.read(workerRepositoryProvider).getAllWorkers();
  }
}

final allWorkersNotifierProvider =
    NotifierProvider<AllWorkersNotifier, List<WorkerModel>>(
  AllWorkersNotifier.new,
);

// ─── Daily total salary ───────────────────────────────────────────────────────

final dailyTotalProvider = Provider<double>((ref) {
  final workers = ref.watch(workersForDateProvider);
  return workers.fold(0.0, (sum, w) => sum + w.totalSalary);
});

// ─── Monthly total salary ─────────────────────────────────────────────────────

final monthlyTotalProvider = Provider<double>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getMonthlyTotal(month);
});

// ─── Daily chart data (last 7 days) ──────────────────────────────────────────

final weeklyChartDataProvider = Provider<Map<DateTime, double>>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final start = today.subtract(const Duration(days: 6));
  return repo.getDailyTotalsForRange(start, today);
});

// ─── Monthly chart data (days in month) ──────────────────────────────────────

final monthlyChartDataProvider = Provider<Map<DateTime, double>>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  final lastDay = DateTime(month.year, month.month + 1, 0);
  return repo.getDailyTotalsForRange(month, lastDay);
});

// ─── Unique worker count this month ──────────────────────────────────────────

final monthlyWorkerCountProvider = Provider<int>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getUniqueWorkerCountForMonth(month);
});

// ─── Workers for current month ────────────────────────────────────────────────

final workersForMonthProvider = Provider<List<WorkerModel>>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getWorkersForMonth(month);
});

// ─── Last used hourly rate ────────────────────────────────────────────────────

final lastUsedRateProvider = Provider<double>((ref) {
  ref.watch(workersBoxProvider);
  final repo = ref.read(workerRepositoryProvider);
  final all = repo.getAllWorkers();
  if (all.isEmpty) return 100.0;
  return all.first.rate;
});
