import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/time_utils.dart';
import '../../models/worker_model.dart';
import '../../providers/worker_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/worker_avatar.dart';
import '../add_worker/add_worker_screen.dart';
import '../worker_detail/worker_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final workers = ref.watch(workersForDateProvider);
    final dailyTotal = ref.watch(dailyTotalProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context),
          _buildHeroBanner(),
          _buildDateSelector(context, ref, selectedDate),
          _buildDailySummary(dailyTotal, workers.length),
          _buildWorkerList(context, ref, workers),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      floatingActionButton:
          FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddWorkerScreen(),
                ),
              );
            },
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text('New Entry', style: AppTextStyles.onDarkTitle),
            elevation: 8,
          ).animate().scale(
            delay: 400.ms,
            duration: 400.ms,
            curve: Curves.easeOutBack,
          ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      floating: true,
      pinned: true,
      elevation: 0,
      centerTitle: false,
      title: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ehan_Flowers',
              style: AppTextStyles.displayMedium.copyWith(
                color: AppColors.primary,
              ),
            ),
            Text('Jasmine Picking Tracker', style: AppTextStyles.bodySmall),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: CircleAvatar(
            backgroundColor: AppColors.primarySoft,
            child: const Icon(Icons.person, color: AppColors.primary, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: AppCard(
          padding: EdgeInsets.zero,
          radius: 24,
          color: AppColors.primary,
          child: Stack(
            children: [
              // Safe Gradient Placeholder (No 404)
              Container(
                height: 160,
                width: double.infinity,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                ),
              ),
              // Subtle Pattern
              Positioned.fill(
                child: Opacity(
                  opacity: 0.1,
                  child: GridView.count(
                    crossAxisCount: 10,
                    physics: const NeverScrollableScrollPhysics(),
                    children: List.generate(
                      100,
                      (index) =>
                          const Icon(Icons.star, color: Colors.white, size: 10),
                    ),
                  ),
                ),
              ),
              // Jasmine Flower - Top Right
              Positioned(
                top: 16,
                right: 24,
                child: Icon(
                  Icons.local_florist,
                  size: 80,
                  color: Colors.white.withOpacity(0.25),
                ),
              ),
              // Clickable Active Picking Section
              Positioned(
                bottom: 24,
                left: 24,
                right: 80,
                child: Consumer(
                  builder: (context, ref, child) {
                    return GestureDetector(
                      onTap: () {
                        final selectedDate = ref.read(selectedDateProvider);
                        final workers =
                            ref.read(workersForDateProvider);
                        _showPickersDialog(context, selectedDate, workers);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ACTIVE PICKING',
                            style: AppTextStyles.labelUpper.copyWith(
                              color: Colors.white.withAlpha(150),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Jasmine Collection',
                            style: AppTextStyles.displayMedium.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to view pickers',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withAlpha(180),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ).animate().fadeIn().slideY(begin: 0.1, end: 0),
        ),
      ),
    );
  }

  void _showPickersDialog(
    BuildContext context,
    DateTime selectedDate,
    List<WorkerModel> workers,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Active Pickers',
                  style: AppTextStyles.displayMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  TimeUtils.formatShortDate(selectedDate),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (workers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64,
                    color: AppColors.textMuted.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No pickers recorded for this date',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: workers.length,
                itemBuilder: (context, index) {
                  final worker = workers[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Row(
                        children: [
                          WorkerAvatar(name: worker.name, size: 48),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  worker.name,
                                  style: AppTextStyles.headlineSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${worker.startTime} - ${worker.endTime} | ₹${worker.totalSalary.toStringAsFixed(0)}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDateSelector(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedDate,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Daily Records', style: AppTextStyles.headlineLarge),
            GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: AppColors.primary,
                          onPrimary: Colors.white,
                          onSurface: AppColors.textPrimary,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (date != null) {
                  ref.read(selectedDateProvider.notifier).update(date);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primarySoft),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: AppColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      TimeUtils.formatShortDate(selectedDate),
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailySummary(double total, int count) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            _buildSummaryCard(
              'Total Spend',
              TimeUtils.formatRupees(total),
              Icons.payments,
              AppColors.primary,
            ),
            const SizedBox(width: 12),
            _buildSummaryCard(
              'Workers',
              '$count People',
              Icons.people,
              AppColors.success,
            ),
          ],
        ).animate().fadeIn(delay: 200.ms),
      ),
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 12),
            Text(label, style: AppTextStyles.bodySmall),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTextStyles.headlineLarge.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkerList(BuildContext context, WidgetRef ref, List workers) {
    if (workers.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: AppColors.textMuted.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text('No entries for today', style: AppTextStyles.bodyMedium),
          ],
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final worker = workers[index];
          final isTime = worker.workType == 'time';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WorkerDetailScreen(worker: worker),
                  ),
                );
              },
              child: Row(
                children: [
                  WorkerAvatar(name: worker.name, size: 44),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(worker.name, style: AppTextStyles.headlineSmall),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              isTime ? Icons.schedule : Icons.scale,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isTime
                                  ? '${TimeUtils.formatTimeDisplay(worker.startTime)} - ${TimeUtils.formatTimeDisplay(worker.endTime)}'
                                  : TimeUtils.formatKg(worker.quantity),
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        TimeUtils.formatRupees(worker.totalSalary),
                        style: AppTextStyles.moneyMedium,
                      ),
                      Text(
                        isTime
                            ? '${worker.quantity.toStringAsFixed(1)} hrs'
                            : 'Verified',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.05, end: 0),
          );
        }, childCount: workers.length),
      ),
    );
  }
}
