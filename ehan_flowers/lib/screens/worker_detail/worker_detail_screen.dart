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

class WorkerDetailScreen extends ConsumerWidget {
  final WorkerModel worker;
  const WorkerDetailScreen({super.key, required this.worker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTime = worker.workType == 'time';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Entry Details', style: AppTextStyles.headlineLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddWorkerScreen(initialId: worker.id),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            _buildWorkerHeader(),
            const SizedBox(height: 32),
            _buildSessionDetails(isTime),
            const SizedBox(height: 32),
            _buildActionButtons(context, ref),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkerHeader() {
    return Column(
      children: [
        Hero(
          tag: 'worker-${worker.id}',
          child: WorkerAvatar(name: worker.name, size: 90),
        ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
        const SizedBox(height: 16),
        Text(worker.name, style: AppTextStyles.displayLarge),
        const SizedBox(height: 4),
        Text(
          TimeUtils.formatDate(worker.date),
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildSessionDetails(bool isTime) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Picking Summary', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              if (isTime) ...[
                _buildDetailRow(
                  'Working Period',
                  '${TimeUtils.formatTimeDisplay(worker.startTime)} - ${TimeUtils.formatTimeDisplay(worker.endTime)}',
                  Icons.access_time,
                ),
                const Divider(height: 32),
                _buildDetailRow(
                  'Total Duration',
                  TimeUtils.formatHoursDuration(worker.quantity),
                  Icons.timer_outlined,
                ),
              ] else ...[
                _buildDetailRow(
                  'Total Weight',
                  TimeUtils.formatKg(worker.quantity),
                  Icons.scale_outlined,
                ),
              ],
              const Divider(height: 32),
              _buildDetailRow(
                'Work Type',
                isTime ? 'Calculated by Time' : 'Calculated by Weight',
                Icons.info_outline,
              ),
              const Divider(height: 32),
              _buildDetailRow(
                'Applied Rate',
                '${TimeUtils.formatRupees(worker.rate)} / ${isTime ? 'hr' : 'kg'}',
                Icons.payments_outlined,
              ),
              const Divider(height: 40),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Payment', style: AppTextStyles.headlineSmall),
                    Text(
                      TimeUtils.formatRupees(worker.totalSalary),
                      style: AppTextStyles.moneyMedium.copyWith(fontSize: 24),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Text(label, style: AppTextStyles.bodyMedium),
        const Spacer(),
        Text(value, style: AppTextStyles.headlineSmall),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmDelete(context, ref),
        icon: const Icon(Icons.delete_outline, color: AppColors.error),
        label: Text(
          'Remove this record',
          style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: AppColors.primarySoft),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: const Text(
          'Are you sure you want to remove this work record? This action cannot be undone.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(workerRepositoryProvider).deleteWorker(worker.id);
              if (context.mounted) {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // go back to list
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
