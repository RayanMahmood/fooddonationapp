import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../donor/data/donation_repository.dart';
import '../../donor/presentation/donor_providers.dart';
import 'ngo_providers.dart';

class RequestDetailScreen extends ConsumerStatefulWidget {
  final String donationId;

  const RequestDetailScreen({
    super.key,
    required this.donationId,
  });

  @override
  ConsumerState<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends ConsumerState<RequestDetailScreen> {
  DonationModel? _donation;
  bool _isLoading = true;
  bool _isProcessing = false;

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

  void _acceptAndAssign() async {
    setState(() => _isProcessing = true);
    final repo = ref.read(ngoRepositoryProvider);
    await repo.acceptDonation(widget.donationId);
    if (mounted) {
      context.pushReplacement('/ngo/assign-volunteer/${widget.donationId}');
    }
  }

  void _decline() async {
    setState(() => _isProcessing = true);
    final repo = ref.read(ngoRepositoryProvider);
    await repo.declineDonation(widget.donationId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Donation request declined.')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Request Detail')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_donation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Request Detail')),
        body: const Center(child: Text('Donation request not found.')),
      );
    }

    final isAccepted = _donation!.status != 'posted';
    final pickupStr = _donation!.pickupBefore != null
        ? DateFormat('h:mm a').format(DateTime.fromMillisecondsSinceEpoch(_donation!.pickupBefore!))
        : 'Anytime today';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Detail'),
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
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 18, color: AppTokens.primary),
                          const SizedBox(width: 6),
                          Text(
                            'Pickup Before: $pickupStr',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Quantity: ${_donation!.quantity}',
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            _donation!.foodSafetyChecked ? Icons.verified : Icons.info_outline,
                            size: 18,
                            color: _donation!.foodSafetyChecked ? AppTokens.success : AppTokens.mutedText,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _donation!.foodSafetyChecked
                                ? 'Food Safety Guaranteed by Donor'
                                : 'Standard Packaging',
                            style: const TextStyle(fontSize: 13, color: AppTokens.mutedText),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Address privacy warning box
              Card(
                color: isAccepted ? AppTokens.chipBg : AppTokens.urgentChipBg,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        isAccepted ? Icons.lock_open : Icons.lock,
                        color: isAccepted ? AppTokens.primary : AppTokens.urgentChipText,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isAccepted
                              ? 'Donor Address: ${_donation!.address}'
                              : 'Exact address is hidden for donor privacy until you accept.',
                          style: TextStyle(
                            color: isAccepted ? AppTokens.chipText : AppTokens.urgentChipText,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Photo Placeholder
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: AppTokens.inputBg,
                  borderRadius: BorderRadius.circular(AppTokens.cardRadius),
                ),
                child: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_outlined, color: AppTokens.mutedText),
                      SizedBox(width: 8),
                      Text('Donor Item Photo', style: TextStyle(color: AppTokens.mutedText)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              if (!isAccepted) ...[
                CustomButton(
                  label: 'Accept & Assign Volunteer',
                  isLoading: _isProcessing,
                  onPressed: _acceptAndAssign,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Decline Request',
                  isOutlined: true,
                  onPressed: _decline,
                ),
              ] else ...[
                CustomButton(
                  label: 'Assign Volunteer Now',
                  onPressed: () {
                    context.push('/ngo/assign-volunteer/${_donation!.id}');
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
