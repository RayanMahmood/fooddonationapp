import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../donor/data/donation_repository.dart';
import '../../donor/presentation/donor_providers.dart';
import '../data/ngo_repository.dart';
import 'ngo_providers.dart';

class AssignVolunteerScreen extends ConsumerStatefulWidget {
  final String donationId;

  const AssignVolunteerScreen({
    super.key,
    required this.donationId,
  });

  @override
  ConsumerState<AssignVolunteerScreen> createState() => _AssignVolunteerScreenState();
}

class _AssignVolunteerScreenState extends ConsumerState<AssignVolunteerScreen> {
  DonationModel? _donation;
  List<VolunteerItem> _volunteers = [];
  String? _selectedVolunteerId;
  bool _isLoading = true;
  bool _isAssigning = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final dRepo = ref.read(donationRepositoryProvider);
    final nRepo = ref.read(ngoRepositoryProvider);

    final d = await dRepo.getDonationById(widget.donationId);
    final vols = await nRepo.getVolunteers();

    setState(() {
      _donation = d;
      _volunteers = vols;
      if (vols.isNotEmpty) {
        _selectedVolunteerId = vols.first.id;
      }
      _isLoading = false;
    });
  }

  void _assign() async {
    if (_selectedVolunteerId == null) return;

    setState(() => _isAssigning = true);

    final nRepo = ref.read(ngoRepositoryProvider);
    await nRepo.assignVolunteer(widget.donationId, _selectedVolunteerId!);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Volunteer assigned successfully!')),
      );
      context.go('/ngo/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Assign Volunteer')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assign Volunteer'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Donation summary
              Card(
                color: AppTokens.chipBg,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Donation Summary',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTokens.chipText,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _donation?.title ?? 'Cooked Food Servings',
                        style: const TextStyle(
                          fontWeight: AppTokens.headingWeight,
                          fontSize: 16,
                          color: AppTokens.chipText,
                        ),
                      ),
                      Text(
                        'Quantity: ${_donation?.quantity ?? "20 meals"}',
                        style: const TextStyle(color: AppTokens.chipText, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Available Nearby Volunteers',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              ..._volunteers.map((vol) {
                final isSelected = _selectedVolunteerId == vol.id;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  color: isSelected ? AppTokens.chipBg : AppTokens.card,
                  child: ListTile(
                    onTap: () => setState(() => _selectedVolunteerId = vol.id),
                    leading: Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: isSelected ? AppTokens.primary : AppTokens.mutedText,
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(vol.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        StatusChip(
                          label: vol.isAvailable ? 'AVAILABLE' : 'BUSY',
                          isSelected: vol.isAvailable,
                        ),
                      ],
                    ),
                    subtitle: Text('⭐ ${vol.rating} • ${vol.deliveriesCount} deliveries • ${vol.distanceStr}'),
                  ),
                );
              }),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Assign Volunteer',
                isLoading: _isAssigning,
                onPressed: _assign,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
