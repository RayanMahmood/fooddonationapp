import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/donor_profile_repository.dart';
import 'donor_providers.dart';

class RecurringDonationScreen extends ConsumerStatefulWidget {
  const RecurringDonationScreen({super.key});

  @override
  ConsumerState<RecurringDonationScreen> createState() => _RecurringDonationScreenState();
}

class _RecurringDonationScreenState extends ConsumerState<RecurringDonationScreen> {
  bool _repeatEnabled = true;
  final _itemController = TextEditingController(text: 'Excess Dinner Meals (15 packs)');
  TimeOfDay _pickupTime = const TimeOfDay(hour: 20, minute: 0);
  final Set<String> _selectedDays = {'Fri', 'Sat', 'Sun'};
  bool _isSaving = false;

  final List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  void _saveSchedule() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() {
      _isSaving = true;
    });

    final repo = ref.read(donorProfileRepositoryProvider);
    final model = RecurringDonationModel(
      id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
      donorId: user.id,
      item: _itemController.text.trim(),
      pickupTime: _pickupTime.format(context),
      weekdays: _selectedDays.join(','),
      isActive: _repeatEnabled,
      autoNgoId: 'ngo1',
    );

    await repo.saveRecurringDonation(model);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recurring donation schedule saved!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring Donation'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Enable Recurring Schedule',
                  style: TextStyle(fontWeight: AppTokens.headingWeight, fontSize: 16),
                ),
                subtitle: const Text('Automatically request pickup on selected days'),
                value: _repeatEnabled,
                onChanged: (val) => setState(() => _repeatEnabled = val),
              ),
              const SizedBox(height: 20),

              CustomTextField(
                controller: _itemController,
                label: 'Item / Meal Description',
                hint: 'e.g. Daily surplus bakery or dinner meals',
              ),
              const SizedBox(height: 20),

              Text(
                'Pickup Days',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _weekdays.map((day) {
                  final isSelected = _selectedDays.contains(day);
                  return StatusChip(
                    label: day,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedDays.remove(day);
                        } else {
                          _selectedDays.add(day);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              Text(
                'Preferred Pickup Time',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _pickupTime,
                  );
                  if (time != null) {
                    setState(() => _pickupTime = time);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTokens.inputBg,
                    borderRadius: BorderRadius.circular(AppTokens.inputRadius),
                    border: Border.all(color: AppTokens.inputBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_pickupTime.format(context), style: const TextStyle(fontSize: 16)),
                      const Icon(Icons.access_time, color: AppTokens.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Card(
                color: AppTokens.chipBg,
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppTokens.primary),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Auto-match: Nearest verified NGO (Rizq Foundation) will be automatically assigned.',
                          style: TextStyle(color: AppTokens.chipText, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Save Schedule',
                isLoading: _isSaving,
                onPressed: _saveSchedule,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
