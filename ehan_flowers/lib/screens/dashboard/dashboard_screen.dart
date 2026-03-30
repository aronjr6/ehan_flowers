import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/time_utils.dart';
import '../../providers/worker_provider.dart';
import '../../widgets/app_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final monthlyTotal = ref.watch(monthlyTotalProvider);
    final workerCount = ref.watch(monthlyWorkerCountProvider);
    final chartData = ref.watch(weeklyChartDataProvider);
    final monthWorkers = ref.watch(workersForMonthProvider);

    // Calculate total kg and total hours for the month
    double totalKg = 0;
    double totalHours = 0;
    for (var w in monthWorkers) {
      if (w.workType == 'kg') {
        totalKg += w.quantity;
      } else {
        totalHours += w.quantity;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Analytics',
          style: AppTextStyles.displayMedium.copyWith(color: AppColors.primary),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Monthly Summary Card (Purple)
            _buildMonthlyHero(selectedMonth, monthlyTotal, workerCount),

            const SizedBox(height: 32),
            Text('Spending Trend', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 16),
            _buildMainChart(chartData),

            const SizedBox(height: 32),
            Text('Picking Metrics', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatCard(
                  'Total Weight',
                  TimeUtils.formatKg(totalKg),
                  Icons.scale,
                  Colors.orange,
                ),
                const SizedBox(width: 16),
                _buildStatCard(
                  'Total Time',
                  TimeUtils.formatHoursDuration(totalHours),
                  Icons.timer,
                  Colors.blue,
                ),
              ],
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyHero(DateTime month, double total, int workers) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      radius: 32,
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TimeUtils.formatMonth(month).toUpperCase(),
                    style: AppTextStyles.labelUpper.copyWith(
                      color: Colors.white.withAlpha(160),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Current Month Spend', style: AppTextStyles.onDarkBody),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.analytics,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            TimeUtils.formatRupees(total),
            style: AppTextStyles.displayLarge.copyWith(
              color: Colors.white,
              fontSize: 36,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(20),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.groups, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Text(
                  '$workers active pickers this month',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildMainChart(Map<DateTime, double> chartData) {
    final maxVal = chartData.values.isEmpty
        ? 1000.0
        : chartData.values.fold(0.0, (a, b) => a > b ? a : b) * 1.3;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 32, 12, 12),
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.primary,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        TimeUtils.formatRupees(rod.toY),
                        AppTextStyles.bodySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value < 0 || value >= chartData.length)
                          return const SizedBox();
                        final date = chartData.keys.elementAt(value.toInt());
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            TimeUtils.formatShortDate(date).split(' ')[0],
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: chartData.entries.toList().asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.value,
                        color: AppColors.primary,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxVal,
                          color: AppColors.primarySoft,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Last 7 Days Activity', style: AppTextStyles.bodySmall),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 16),
            Text(label, style: AppTextStyles.bodySmall),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.headlineLarge),
          ],
        ),
      ),
    );
  }
}
