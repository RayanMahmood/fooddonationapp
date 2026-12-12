import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../donor/data/donation_repository.dart';
import '../../donor/presentation/donor_providers.dart';
import 'volunteer_providers.dart';

class ActiveDeliveryScreen extends ConsumerStatefulWidget {
  final String donationId;

  const ActiveDeliveryScreen({
    super.key,
    required this.donationId,
  });

  @override
  ConsumerState<ActiveDeliveryScreen> createState() => _ActiveDeliveryScreenState();
}

class _ActiveDeliveryScreenState extends ConsumerState<ActiveDeliveryScreen> {
  DonationModel? _donation;
  String? _deliveryPhotoPath;
  bool _isLoading = true;
  bool _isDelivering = false;

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final repo = ref.read(donationRepositoryProvider);
    final d = await repo.getDonationById(widget.donationId);
    setState(() {
      _donation = d;
      _isLoading = false;
    });
  }

  Future<void> _pickDeliveryPhoto() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _deliveryPhotoPath = image.path;
      });
    }
  }

  void _markDelivered() async {
    if (_deliveryPhotoPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please attach a proof photo of the delivery.')),
      );
      return;
    }

    setState(() => _isDelivering = true);

    final vRepo = ref.read(volunteerRepositoryProvider);
    await vRepo.markDelivered(widget.donationId, _deliveryPhotoPath);

    final user = ref.read(authProvider).user;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delivery completed! You earned +50 Points 🎉')),
      );
      context.pushReplacement('/rating/${widget.donationId}/${user?.id ?? "vol1"}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Active Delivery')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Delivery'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _donation?.title ?? 'Cooked Food Servings',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const StatusChip(label: 'IN TRANSIT', isSelected: true),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Quantity: ${_donation?.quantity ?? "20 meals"}'),
                      const SizedBox(height: 4),
                      Text('Drop-off NGO: ${_donation?.ngoName ?? "Rizq Foundation"}',
                          style: const TextStyle(color: AppTokens.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Delivery Checklist',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: const [
                    ListTile(
                      leading: Icon(Icons.check_circle, color: AppTokens.primary),
                      title: Text('Picked up item from Donor'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.directions_bike, color: AppTokens.primary),
                      title: Text('Transport to NGO Drop Center'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.camera_alt, color: AppTokens.primary),
                      title: Text('Take Proof Photo at handover'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Attach Handover Photo',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickDeliveryPhoto,
                icon: const Icon(Icons.camera_alt),
                label: Text(_deliveryPhotoPath == null ? 'Take Delivery Photo' : 'Delivery Photo Captured'),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Mark Delivered',
                isLoading: _isDelivering,
                onPressed: _markDelivered,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
