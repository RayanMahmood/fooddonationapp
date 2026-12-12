import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/donation_repository.dart';
import 'donor_providers.dart';

class CreateDonationScreen extends ConsumerStatefulWidget {
  const CreateDonationScreen({super.key});

  @override
  ConsumerState<CreateDonationScreen> createState() => _CreateDonationScreenState();
}

class _CreateDonationScreenState extends ConsumerState<CreateDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedType = 'cooked_food'; // 'cooked_food' | 'clothes' | 'other'
  final _titleController = TextEditingController();
  final _quantityController = TextEditingController();
  final _addressController = TextEditingController();
  DateTime? _pickupBeforeTime;
  bool _foodSafetyChecked = false;
  String? _photoPath;
  final int _matchingNgosCount = 3;
  bool _isPosting = false;

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _pickupBeforeTime = DateTime.now().add(const Duration(hours: 4));
    final user = ref.read(authProvider).user;
    if (user != null) {
      _addressController.text = user.address ?? 'Gulberg III, Lahore';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quantityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _photoPath = image.path;
      });
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_pickupBeforeTime!),
    );
    if (time != null) {
      final now = DateTime.now();
      setState(() {
        _pickupBeforeTime = DateTime(
          now.year,
          now.month,
          now.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  void _postDonation() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType == 'cooked_food' && !_foodSafetyChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please confirm the food safety checkbox.')),
      );
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() {
      _isPosting = true;
    });

    final repo = ref.read(donationRepositoryProvider);
    final donationId = 'don_${DateTime.now().millisecondsSinceEpoch}';

    final donation = DonationModel(
      id: donationId,
      donorId: user.id,
      ngoId: 'ngo1', // Auto-matched nearby NGO
      type: _selectedType,
      title: _titleController.text.trim(),
      quantity: _quantityController.text.trim(),
      pickupBefore: _pickupBeforeTime?.millisecondsSinceEpoch,
      address: _addressController.text.trim(),
      photoPath: _photoPath,
      foodSafetyChecked: _foodSafetyChecked,
      status: 'posted',
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await repo.createDonation(donation);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Donation posted successfully!')),
      );
      context.pushReplacement('/donor/tracker/$donationId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = _pickupBeforeTime != null
        ? DateFormat('h:mm a').format(_pickupBeforeTime!)
        : 'Select Time';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Donation'),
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
                  'Item Type',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StatusChip(
                      label: 'Cooked Food',
                      isSelected: _selectedType == 'cooked_food',
                      onTap: () => setState(() => _selectedType = 'cooked_food'),
                    ),
                    StatusChip(
                      label: 'Clothes',
                      isSelected: _selectedType == 'clothes',
                      onTap: () => setState(() => _selectedType = 'clothes'),
                    ),
                    StatusChip(
                      label: 'Other Items',
                      isSelected: _selectedType == 'other',
                      onTap: () => setState(() => _selectedType = 'other'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                CustomTextField(
                  controller: _titleController,
                  label: 'Item Title',
                  hint: 'e.g. Chicken Rice & Rotis',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter item title';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _quantityController,
                  label: 'Quantity',
                  hint: 'e.g. 20 meals / 5 jackets',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter quantity';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                if (_selectedType == 'cooked_food') ...[
                  Text(
                    'Pickup-Before Time',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _selectTime,
                    borderRadius: BorderRadius.circular(AppTokens.inputRadius),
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
                          Text(timeStr, style: const TextStyle(fontSize: 16)),
                          const Icon(Icons.access_time, color: AppTokens.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                CustomTextField(
                  controller: _addressController,
                  label: 'Pickup Address',
                  hint: 'Full street address...',
                  maxLines: 2,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter pickup address';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Item Photo',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: _pickPhoto,
                  icon: const Icon(Icons.add_a_photo),
                  label: Text(_photoPath == null ? 'Attach Photo' : 'Photo Attached'),
                ),
                const SizedBox(height: 16),

                if (_selectedType == 'cooked_food')
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppTokens.primary,
                    title: const Text(
                      'Food Safety Guarantee: Freshly prepared, covered, and hygienically packed.',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    value: _foodSafetyChecked,
                    onChanged: (val) => setState(() => _foodSafetyChecked = val ?? false),
                  ),

                const SizedBox(height: 16),
                Card(
                  color: AppTokens.chipBg,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: AppTokens.primary),
                        const SizedBox(width: 12),
                        Text(
                          'Matching NGOs nearby: $_matchingNgosCount verified',
                          style: const TextStyle(
                            color: AppTokens.chipText,
                            fontWeight: AppTokens.headingWeight,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                CustomButton(
                  label: 'Post Donation',
                  isLoading: _isPosting,
                  onPressed: _postDonation,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
