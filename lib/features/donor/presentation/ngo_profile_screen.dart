import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/donor_profile_repository.dart';
import 'donor_providers.dart';

class NgoProfileScreen extends ConsumerStatefulWidget {
  final String ngoId;

  const NgoProfileScreen({
    super.key,
    required this.ngoId,
  });

  @override
  ConsumerState<NgoProfileScreen> createState() => _NgoProfileScreenState();
}

class _NgoProfileScreenState extends ConsumerState<NgoProfileScreen> {
  NgoPublicProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = ref.read(authProvider).user;
    final repo = ref.read(donorProfileRepositoryProvider);
    final p = await repo.getNgoProfile(widget.ngoId, user?.id ?? 'donor1');
    setState(() {
      _profile = p;
      _isLoading = false;
    });
  }

  void _toggleFavorite() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final repo = ref.read(donorProfileRepositoryProvider);
    await repo.toggleFavorite(user.id, widget.ngoId);
    await _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('NGO Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('NGO Profile')),
        body: const Center(child: Text('NGO Profile not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_profile!.name),
        actions: [
          IconButton(
            icon: Icon(
              _profile!.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _profile!.isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: AppTokens.primary,
                  child: Icon(Icons.corporate_fare, color: Colors.white, size: 36),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _profile!.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          const StatusChip(label: 'VERIFIED', isSelected: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _profile!.address,
                        style: const TextStyle(color: AppTokens.mutedText, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: AppTokens.chipBg,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Text(
                            '⭐ ${_profile!.rating}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: AppTokens.headingWeight,
                              color: AppTokens.primary,
                            ),
                          ),
                          const Text('Rating', style: TextStyle(color: AppTokens.chipText, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: AppTokens.chipBg,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Text(
                            '${_profile!.mealsDelivered}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: AppTokens.numberWeight,
                              color: AppTokens.primary,
                            ),
                          ),
                          const Text('Meals Delivered', style: TextStyle(color: AppTokens.chipText, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Text(
              'About NGO',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _profile!.about,
              style: const TextStyle(color: AppTokens.text, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 24),

            Text(
              'Contact & Payment Channels',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildRow('Phone', _profile!.phone),
                    _buildRow('JazzCash', _profile!.jazzcash),
                    _buildRow('Easypaisa', _profile!.easypaisa),
                    _buildRow('Bank', _profile!.bank),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: 'Donate Food',
                    onPressed: () => context.push('/donor/create-donation'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label: 'Donate Money',
                    isOutlined: true,
                    onPressed: () => context.push('/donor/donate-money/${_profile!.id}'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String title, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppTokens.mutedText, fontSize: 13)),
          Expanded(
            child: Text(
              val,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
