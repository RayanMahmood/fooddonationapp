import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/donation_repository.dart';
import 'donor_providers.dart';

class DonationTrackerScreen extends ConsumerStatefulWidget {
  final String donationId;

  const DonationTrackerScreen({
    super.key,
    required this.donationId,
  });

  @override
  ConsumerState<DonationTrackerScreen> createState() => _DonationTrackerScreenState();
}

class _DonationTrackerScreenState extends ConsumerState<DonationTrackerScreen> {
  DonationModel? _donation;
  bool _isLoading = true;

  final List<Map<String, String>> _steps = [
    {'key': 'posted', 'label': '1. Posted'},
    {'key': 'accepted', 'label': '2. NGO Accepted'},
    {'key': 'volunteer_assigned', 'label': '3. Volunteer Assigned'},
    {'key': 'picked_up', 'label': '4. Picked Up'},
    {'key': 'delivered', 'label': '5. Delivered'},
  ];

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

  int _getStepIndex(String status) {
    switch (status) {
      case 'posted':
        return 0;
      case 'accepted':
        return 1;
      case 'volunteer_assigned':
        return 2;
      case 'picked_up':
        return 3;
      case 'delivered':
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Donation Tracker')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_donation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Donation Tracker')),
        body: const Center(child: Text('Donation not found.')),
      );
    }

    final currentStepIndex = _getStepIndex(_donation!.status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'View Receipt',
            onPressed: () => context.push('/donor/receipt/${_donation!.id}'),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDonation,
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _donation!.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          StatusChip(
                            label: _donation!.status.toUpperCase().replaceAll('_', ' '),
                            isUrgent: _donation!.status == 'posted',
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Assigned NGO: ${_donation!.ngoName ?? "Rizq Foundation"}',
                        style: const TextStyle(color: AppTokens.mutedText, fontSize: 14),
                      ),
                      Text(
                        'Quantity: ${_donation!.quantity}',
                        style: const TextStyle(color: AppTokens.text, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Status Tracker',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              // 5 Steps Visualizer
              Column(
                children: List.generate(_steps.length, (index) {
                  final isPassed = index <= currentStepIndex;
                  final isCurrent = index == currentStepIndex;

                  return Row(
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: isPassed ? AppTokens.primary : AppTokens.progressTrack,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isPassed ? Icons.check : Icons.circle,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          if (index < _steps.length - 1)
                            Container(
                              width: 3,
                              height: 32,
                              color: isPassed ? AppTokens.primary : AppTokens.progressTrack,
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Text(
                        _steps[index]['label']!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isCurrent ? AppTokens.headingWeight : FontWeight.normal,
                          color: isCurrent
                              ? AppTokens.primary
                              : isPassed
                                  ? AppTokens.text
                                  : AppTokens.mutedText,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Volunteer Card (if assigned)
              if (_donation!.volunteerId != null || currentStepIndex >= 2) ...[
                Card(
                  color: AppTokens.chipBg,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppTokens.primary,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _donation!.volunteerName ?? 'Usman Raza (Volunteer)',
                                    style: const TextStyle(
                                      fontWeight: AppTokens.headingWeight,
                                      fontSize: 16,
                                      color: AppTokens.chipText,
                                    ),
                                  ),
                                  Text(
                                    'ETA: ${_donation!.etaMinutes ?? 20} mins',
                                    style: const TextStyle(
                                      color: AppTokens.chipText,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Calling volunteer +923129876543...')),
                                  );
                                },
                                icon: const Icon(Icons.phone),
                                label: const Text('Call'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  context.push('/chat/${_donation!.id}');
                                },
                                icon: const Icon(Icons.chat),
                                label: const Text('Chat'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Map Placeholder
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: AppTokens.inputBg,
                  borderRadius: BorderRadius.circular(AppTokens.cardRadius),
                  border: Border.all(color: AppTokens.inputBorder),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.map, size: 36, color: AppTokens.primary),
                      const SizedBox(height: 6),
                      Text(
                        'Route Map Preview',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              CustomButton(
                label: 'Track on Map',
                icon: Icons.navigation_outlined,
                onPressed: () => context.push('/donor/map'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
