import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/time_utils.dart';
import '../../models/worker_model.dart';
import '../../providers/worker_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/worker_avatar.dart';

class AddWorkerScreen extends ConsumerStatefulWidget {
  final String? initialId;
  const AddWorkerScreen({super.key, this.initialId});

  @override
  ConsumerState<AddWorkerScreen> createState() => _AddWorkerScreenState();
}

class _AddWorkerScreenState extends ConsumerState<AddWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rateController = TextEditingController();
  final _weightController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String _workType = 'time'; // 'time' or 'kg'
  String _startTime = "06:00";
  String _endTime = "11:00";
  double _currentRate = 100.0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    if (widget.initialId != null) {
      final repo = ref.read(workerRepositoryProvider);
      final workers = repo.getAllWorkers();
      final worker = workers.firstWhere((w) => w.id == widget.initialId);
      _nameController.text = worker.name;
      _selectedDate = worker.date;
      _workType = worker.workType;
      _currentRate = worker.rate;
      _rateController.text = _currentRate.toStringAsFixed(0);

      if (_workType == 'time') {
        _startTime = worker.startTime;
        _endTime = worker.endTime;
      } else {
        _weightController.text = worker.quantity.toStringAsFixed(1);
      }
    } else {
      _currentRate = ref.read(lastUsedRateProvider);
      _rateController.text = _currentRate.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rateController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  double get _quantity {
    if (_workType == 'time') {
      return TimeUtils.calculateHours(_startTime, _endTime);
    } else {
      return double.tryParse(_weightController.text) ?? 0.0;
    }
  }

  double get _totalSalary => _quantity * _currentRate;

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final initialTimeValue = isStart ? _startTime : _endTime;
    final initialTime = TimeOfDay(
      hour: int.parse(initialTimeValue.split(':')[0]),
      minute: int.parse(initialTimeValue.split(':')[1]),
    );

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final timeStr =
            "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
        if (isStart) {
          _startTime = timeStr;
        } else {
          _endTime = timeStr;
        }
      });
    }
  }

  Future<void> _saveWorker() async {
    if (!_formKey.currentState!.validate()) return;

    final repo = ref.read(workerRepositoryProvider);
    final rate = double.tryParse(_rateController.text) ?? 100.0;

    final worker = WorkerModel(
      id: widget.initialId ?? const Uuid().v4(),
      name: _nameController.text,
      date: _selectedDate,
      startTime: _workType == 'time' ? _startTime : '',
      endTime: _workType == 'time' ? _endTime : '',
      rate: rate,
      quantity: _quantity,
      totalSalary: _quantity * rate,
      createdAt: DateTime.now(),
      workType: _workType,
    );

    try {
      await repo.saveWorker(worker);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.initialId == null ? 'New Entry' : 'Edit Entry',
          style: AppTextStyles.headlineLarge,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTypeToggle(),
              const SizedBox(height: 24),

              Text('Picker Details', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 12),

              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        WorkerAvatar(
                          name: _nameController.text.isEmpty
                              ? "?"
                              : _nameController.text,
                          size: 48,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _nameController,
                            style: AppTextStyles.headlineSmall,
                            onChanged: (v) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Worker Name',
                              border: InputBorder.none,
                              isDense: true,
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Name required' : null,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    _buildRateInput(),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              if (_workType == 'time')
                _buildTimeInputs()
              else
                _buildWeightInput(),

              const SizedBox(height: 24),
              _buildTotalCard(),

              const SizedBox(height: 32),
              _buildSubmitButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildToggleItem('time', 'By Time', Icons.access_time_filled),
          _buildToggleItem('kg', 'By Weight', Icons.scale),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String type, String label, IconData icon) {
    final isSelected = _workType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _workType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.titleMedium.copyWith(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRateInput() {
    return Row(
      children: [
        const Icon(Icons.payments_outlined, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Text(
          'Rate per ${_workType == 'time' ? 'hour' : 'kg'}',
          style: AppTextStyles.bodyMedium,
        ),
        const Spacer(),
        SizedBox(
          width: 80,
          child: TextFormField(
            controller: _rateController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.right,
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.primary,
            ),
            decoration: const InputDecoration(
              hintText: '0',
              prefixText: '₹',
              border: InputBorder.none,
              isDense: true,
            ),
            onChanged: (v) => setState(() {
              _currentRate = double.tryParse(v) ?? 0.0;
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeInputs() {
    return Row(
      children: [
        _buildTimeBox(
          'Start Time',
          _startTime,
          () => _selectTime(context, true),
        ),
        const SizedBox(width: 16),
        _buildTimeBox('End Time', _endTime, () => _selectTime(context, false)),
      ],
    );
  }

  Widget _buildTimeBox(String label, String time, VoidCallback onTap) {
    return Expanded(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(label.toUpperCase(), style: AppTextStyles.labelUpper),
            const SizedBox(height: 8),
            Text(
              TimeUtils.formatTimeDisplay(time),
              style: AppTextStyles.headlineLarge,
            ),
            const SizedBox(height: 4),
            const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightInput() {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text('TOTAL WEIGHT COLLECTED', style: AppTextStyles.labelUpper),
          const SizedBox(height: 12),
          TextFormField(
            controller: _weightController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: AppTextStyles.displayLarge.copyWith(fontSize: 40),
            onChanged: (v) => setState(() {}),
            decoration: const InputDecoration(
              hintText: '0.0',
              suffixText: 'kg',
              border: InputBorder.none,
            ),
          ),
          Text(
            'Enter weight in Kilograms',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard() {
    return AppCard(
      color: AppColors.primary,
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOTAL ${_workType == 'time' ? 'HOURS' : 'WEIGHT'}',
                style: AppTextStyles.labelUpper.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _workType == 'time'
                    ? TimeUtils.formatHoursDuration(_quantity)
                    : TimeUtils.formatKg(_quantity),
                style: AppTextStyles.headlineLarge.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'ESTIMATED PAY',
                style: AppTextStyles.labelUpper.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                TimeUtils.formatRupees(_totalSalary),
                style: AppTextStyles.displayMedium.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveWorker,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: AppColors.primary.withOpacity(0.4),
        ),
        child: Text(
          widget.initialId == null ? 'Confirm Session' : 'Update Entry',
          style: AppTextStyles.headlineMedium.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
