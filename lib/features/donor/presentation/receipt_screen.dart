import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/donation_repository.dart';
import 'donor_providers.dart';

class ReceiptScreen extends ConsumerStatefulWidget {
  final String donationId;

  const ReceiptScreen({
    super.key,
    required this.donationId,
  });

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Donation Receipt')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final dateStr = _donation != null
        ? DateFormat('MMMM d, yyyy - h:mm a').format(DateTime.fromMillisecondsSinceEpoch(_donation!.createdAt))
        : DateFormat('MMMM d, yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Receipt'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTokens.primary,
                        child: Icon(Icons.check, color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Donation Certified',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Receipt #${widget.donationId.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(color: AppTokens.mutedText, fontSize: 13),
                      ),
                      const Divider(height: 32),

                      _buildRow('Item Name', _donation?.title ?? 'Cooked Food Servings'),
                      _buildRow('Quantity', _donation?.quantity ?? '20 meals'),
                      _buildRow('Receiving NGO', _donation?.ngoName ?? 'Rizq Foundation'),
                      _buildRow('Date & Time', dateStr),
                      _buildRow('Status', _donation?.status.toUpperCase() ?? 'DELIVERED'),
                      const SizedBox(height: 16),

                      // Delivery Photo Placeholder
                      Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppTokens.inputBg,
                          borderRadius: BorderRadius.circular(AppTokens.inputRadius),
                        ),
                        child: const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.photo, color: AppTokens.mutedText),
                              SizedBox(width: 8),
                              Text('Proof of Delivery Verified', style: TextStyle(color: AppTokens.mutedText)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Downloading PDF Receipt...')),
                        );
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Download'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: 'Share',
                      icon: Icons.share,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Receipt shared!')),
                        );
                      },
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

  Widget _buildRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppTokens.mutedText, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}
