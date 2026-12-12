import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import 'common_providers.dart';

class ReportIssueScreen extends ConsumerStatefulWidget {
  final String? donationId;

  const ReportIssueScreen({
    super.key,
    this.donationId,
  });

  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  String _selectedReason = 'Expired food';
  final _detailsController = TextEditingController();
  String? _photoPath;
  bool _isSubmitting = false;
  final _picker = ImagePicker();

  final List<String> _reasons = [
    'Expired food',
    'Fake NGO',
    'No-show',
    'Unsafe packaging',
    'Other',
  ];

  @override
  void dispose() {
    _detailsController.dispose();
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

  void _submitReport() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() {
      _isSubmitting = true;
    });

    final repo = ref.read(ratingReportRepositoryProvider);
    await repo.submitReport(
      reporterId: user.id,
      reason: _selectedReason,
      details: _detailsController.text.trim(),
      photoPath: _photoPath,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted. We will investigate immediately.')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Issue'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Report an Issue',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Help us maintain trust and safety by reporting any violation or food quality issue.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              Text(
                'Reason for report',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _reasons.map((reason) {
                  final isSelected = _selectedReason == reason;
                  return StatusChip(
                    label: reason,
                    isUrgent: isSelected,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedReason = reason),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              CustomTextField(
                controller: _detailsController,
                label: 'Details',
                hint: 'Describe what went wrong in detail...',
                maxLines: 4,
              ),
              const SizedBox(height: 20),

              Text(
                'Add Photo Proof',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickPhoto,
                icon: const Icon(Icons.add_a_photo),
                label: Text(_photoPath == null ? 'Attach Photo' : 'Photo Attached'),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Submit Report',
                isLoading: _isSubmitting,
                onPressed: _submitReport,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
