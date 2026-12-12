import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import 'auth_controller.dart';

class NgoVerificationScreen extends ConsumerStatefulWidget {
  const NgoVerificationScreen({super.key});

  @override
  ConsumerState<NgoVerificationScreen> createState() => _NgoVerificationScreenState();
}

class _NgoVerificationScreenState extends ConsumerState<NgoVerificationScreen> {
  final _regNumController = TextEditingController();
  String? _certPath;
  String? _cnicPath;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _regNumController.text = user.registrationNumber ?? '';
      _certPath = user.certPhotoPath;
      _cnicPath = user.cnicPhotoPath;
    }
  }

  @override
  void dispose() {
    _regNumController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isCert) async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (isCert) {
          _certPath = image.path;
        } else {
          _cnicPath = image.path;
        }
      });
    }
  }

  void _onSubmit() async {
    if (_regNumController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter registration number')),
      );
      return;
    }

    final success = await ref.read(authProvider.notifier).submitNgoVerification(
          regNum: _regNumController.text.trim(),
          certPath: _certPath ?? 'assets/placeholder.png',
          cnicPath: _cnicPath ?? 'assets/placeholder.png',
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification details submitted!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final status = user?.ngoStatus ?? 'pending';

    return Scaffold(
      appBar: AppBar(
        title: const Text('NGO Verification'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: AppStrings.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    user?.name ?? 'NGO Account',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  StatusChip(
                    label: status == 'verified'
                        ? AppStrings.verified
                        : status == 'rejected'
                            ? AppStrings.rejected
                            : AppStrings.pendingReview,
                    isUrgent: status == 'rejected',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'To accept donations and publish community needs, verified NGO documents are required according to safety policy.',
                    style: TextStyle(color: AppTokens.mutedText, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              CustomTextField(
                controller: _regNumController,
                label: AppStrings.registrationNumber,
                hint: 'e.g. REG-2024-XXXX',
              ),
              const SizedBox(height: 16),

              // Upload Certificate
              Text(
                AppStrings.uploadCert,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () => _pickImage(true),
                icon: const Icon(Icons.upload_file),
                label: Text(_certPath == null ? 'Choose Certificate Image' : 'Certificate Selected'),
              ),
              const SizedBox(height: 16),

              // Upload Head CNIC
              Text(
                AppStrings.uploadCnic,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () => _pickImage(false),
                icon: const Icon(Icons.credit_card),
                label: Text(_cnicPath == null ? 'Choose CNIC Image' : 'CNIC Selected'),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: AppStrings.submitForReview,
                isLoading: authState.isLoading,
                onPressed: _onSubmit,
              ),
              const SizedBox(height: 16),

              // Debug Approve button for testing
              CustomButton(
                label: AppStrings.approveNgoDebug,
                isOutlined: true,
                onPressed: () async {
                  if (user != null) {
                    final router = GoRouter.of(context);
                    await ref.read(authProvider.notifier).approveNgoDebug(user.id);
                    router.go('/ngo/dashboard');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
