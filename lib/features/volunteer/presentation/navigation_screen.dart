import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../donor/data/donation_repository.dart';
import '../../donor/presentation/donor_providers.dart';
import 'volunteer_providers.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  final String donationId;

  const NavigationScreen({
    super.key,
    required this.donationId,
  });

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  DonationModel? _donation;
  bool _isLoading = true;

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

  void _onArrived() async {
    final vRepo = ref.read(volunteerRepositoryProvider);
    await vRepo.confirmPickup(widget.donationId);

    if (mounted) {
      context.pushReplacement('/volunteer/active-delivery/${widget.donationId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Route Navigation')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Next-turn Direction Header Card
            Container(
              color: AppTokens.primary,
              padding: const EdgeInsets.all(16.0),
              child: const Row(
                children: [
                  Icon(Icons.turn_right, color: Colors.white, size: 36),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'In 200m, Turn Right',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Onto Main Boulevard, Gulberg III',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Large Interactive Map Placeholder
            Expanded(
              child: Container(
                color: AppTokens.inputBg,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.navigation, size: 64, color: AppTokens.primary),
                      const SizedBox(height: 12),
                      Text(
                        'Navigating to Pickup Address',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _donation?.address ?? 'Gulberg III, Lahore',
                        style: const TextStyle(color: AppTokens.mutedText),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTokens.chipBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'ETA: 12 mins • 3.2 km',
                          style: TextStyle(color: AppTokens.chipText, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Actions Card
            Container(
              padding: const EdgeInsets.all(16.0),
              color: AppTokens.surface,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Calling Donor...')),
                            );
                          },
                          icon: const Icon(Icons.phone),
                          label: const Text('Call Donor'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            context.push('/chat/${widget.donationId}');
                          },
                          icon: const Icon(Icons.chat),
                          label: const Text('Chat'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    label: 'I Have Arrived',
                    icon: Icons.pin_drop,
                    onPressed: _onArrived,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
