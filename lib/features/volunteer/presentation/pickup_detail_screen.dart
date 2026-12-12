import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../donor/data/donation_repository.dart';
import '../../donor/presentation/donor_providers.dart';
import 'volunteer_providers.dart';

class PickupDetailScreen extends ConsumerStatefulWidget {
  final String donationId;

  const PickupDetailScreen({
    super.key,
    required this.donationId,
  });

  @override
  ConsumerState<PickupDetailScreen> createState() => _PickupDetailScreenState();
}

class _PickupDetailScreenState extends ConsumerState<PickupDetailScreen> {
  DonationModel? _donation;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDonation();
  }

  Future<void> _loadDonation() async {
    final repo = ref.read(donationRepositoryProvider);
    final d = await repo.getDonationById(widget.donationId);
    setState(() {
      _donation = d;
      _isLoading = false;
    });
  }

  void _acceptJob() async {
    final user = ref.read(authProvider).user;
    final volId = user?.id ?? 'vol1';

    final vRepo = ref.read(volunteerRepositoryProvider);
    await vRepo.acceptPickup(widget.donationId, volId);

    if (mounted) {
      context.pushReplacement('/volunteer/navigation/${widget.donationId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pickup Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_donation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pickup Details')),
        body: const Center(child: Text('Pickup job not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pickup Details'),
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
                          Expanded(
                            child: Text(
                              _donation!.title,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                            ),
                          ),
                          StatusChip(
                            label: _donation!.type.toUpperCase().replaceAll('_', ' '),
                            isSelected: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Quantity: ${_donation!.quantity}', style: const TextStyle(fontSize: 15)),
                      const SizedBox(height: 6),
                      Text('Destination NGO: ${_donation!.ngoName ?? "Rizq Foundation"}',
                          style: const TextStyle(color: AppTokens.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Addresses card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.location_on, color: Colors.green),
                        title: const Text('Pickup Address', style: TextStyle(fontSize: 13, color: AppTokens.mutedText)),
                        subtitle: Text(_donation!.address, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.flag, color: AppTokens.primary),
                        title: const Text('Drop-off Address (NGO)', style: TextStyle(fontSize: 13, color: AppTokens.mutedText)),
                        subtitle: const Text('Model Town, Lahore Center', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Food Safety Reminder Card
              if (_donation!.type == 'cooked_food') ...[
                Card(
                  color: AppTokens.chipBg,
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(Icons.shield, color: AppTokens.primary),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Food Safety Reminder: Keep container insulated during transport and deliver within 45 mins.',
                            style: TextStyle(color: AppTokens.chipText, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Route Map Placeholder
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: AppTokens.inputBg,
                  borderRadius: BorderRadius.circular(AppTokens.cardRadius),
                  border: Border.all(color: AppTokens.inputBorder),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.directions_bike, size: 36, color: AppTokens.primary),
                      SizedBox(height: 6),
                      Text('Route Map & Turn Directions', style: TextStyle(color: AppTokens.mutedText)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Calling donor +923001234567...')),
                        );
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text('Call Donor'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: 'Accept & Navigate',
                      onPressed: _acceptJob,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
