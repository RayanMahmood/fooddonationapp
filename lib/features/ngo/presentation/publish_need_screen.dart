import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import 'ngo_providers.dart';

class PublishNeedScreen extends ConsumerStatefulWidget {
  const PublishNeedScreen({super.key});

  @override
  ConsumerState<PublishNeedScreen> createState() => _PublishNeedScreenState();
}

class _PublishNeedScreenState extends ConsumerState<PublishNeedScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();
  final _noteController = TextEditingController();
  String _category = 'food'; // 'food' | 'funds' | 'items'
  bool _isUrgent = true;
  final int _deadlineHours = 24;
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _publish() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(authProvider).user;
    final ngoId = user?.id ?? 'ngo1';

    setState(() => _isPublishing = true);

    final repo = ref.read(ngoRepositoryProvider);
    await repo.publishNeed(
      ngoId: ngoId,
      title: _titleController.text.trim(),
      category: _category,
      targetAmount: int.tryParse(_targetController.text.trim()) ?? 50,
      deadlineHours: _deadlineHours,
      isUrgent: _isUrgent,
      note: _noteController.text.trim(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Community need published successfully!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Publish Need'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Category',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StatusChip(
                      label: 'Food',
                      isSelected: _category == 'food',
                      onTap: () => setState(() => _category = 'food'),
                    ),
                    StatusChip(
                      label: 'Funds (Rs)',
                      isSelected: _category == 'funds',
                      onTap: () => setState(() => _category = 'funds'),
                    ),
                    StatusChip(
                      label: 'Items',
                      isSelected: _category == 'items',
                      onTap: () => setState(() => _category = 'items'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                CustomTextField(
                  controller: _titleController,
                  label: 'Need Title',
                  hint: 'e.g. Cooked Meals for 50 people / Winter Jackets',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter title';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _targetController,
                  label: _category == 'funds' ? 'Target Amount (Rs)' : 'Target Quantity (Units)',
                  hint: _category == 'funds' ? '50000' : '50',
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter target';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Priority Level',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    StatusChip(
                      label: 'Normal',
                      isSelected: !_isUrgent,
                      onTap: () => setState(() => _isUrgent = false),
                    ),
                    const SizedBox(width: 12),
                    StatusChip(
                      label: 'URGENT',
                      isUrgent: true,
                      isSelected: _isUrgent,
                      onTap: () => setState(() => _isUrgent = true),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                CustomTextField(
                  controller: _noteController,
                  label: 'Additional Note',
                  hint: 'Specific instructions for donors...',
                  maxLines: 2,
                ),
                const SizedBox(height: 24),

                // Live Preview Card
                Text(
                  'Live Card Preview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _titleController.text.isEmpty
                                  ? 'Title Preview'
                                  : _titleController.text,
                              style: const TextStyle(
                                fontWeight: AppTokens.headingWeight,
                                fontSize: 16,
                              ),
                            ),
                            if (_isUrgent) const StatusChip(label: 'URGENT', isUrgent: true),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Organized by ${user?.name ?? "Rizq Foundation"}',
                          style: const TextStyle(color: AppTokens.mutedText, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: 0.0,
                          backgroundColor: AppTokens.progressTrack,
                          color: AppTokens.primary,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '0 / ${_targetController.text.isEmpty ? "50" : _targetController.text}',
                          style: const TextStyle(
                            fontWeight: AppTokens.numberWeight,
                            color: AppTokens.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                CustomButton(
                  label: 'Publish Need',
                  isLoading: _isPublishing,
                  onPressed: _publish,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
