import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../auth/presentation/auth_controller.dart';
import 'donor_providers.dart';

class ImpactDashboardScreen extends ConsumerStatefulWidget {
  const ImpactDashboardScreen({super.key});

  @override
  ConsumerState<ImpactDashboardScreen> createState() => _ImpactDashboardScreenState();
}

class _ImpactDashboardScreenState extends ConsumerState<ImpactDashboardScreen> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImpact();
  }

  Future<void> _loadImpact() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final repo = ref.read(donorProfileRepositoryProvider);
    final data = await repo.getImpactStats(user.id);
    setState(() {
      _stats = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Impact Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.workspace_premium),
            tooltip: 'Badges',
            onPressed: () => context.push('/donor/badges'),
          ),
          IconButton(
            icon: const Icon(Icons.repeat),
            tooltip: 'Recurring Donations',
            onPressed: () => context.push('/donor/recurring'),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  Text(
                    'Your Total Contribution',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),

                  // Stat cards grid
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          color: AppTokens.chipBg,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                const Icon(Icons.restaurant, color: AppTokens.primary, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  '${_stats!["mealsProvided"]}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: AppTokens.numberWeight,
                                    color: AppTokens.primary,
                                  ),
                                ),
                                const Text('Meals Shared', style: TextStyle(color: AppTokens.chipText)),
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
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                const Icon(Icons.checkroom, color: AppTokens.primary, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  '${_stats!["jacketsShared"]}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: AppTokens.numberWeight,
                                    color: AppTokens.primary,
                                  ),
                                ),
                                const Text('Clothing Items', style: TextStyle(color: AppTokens.chipText)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          const Icon(Icons.favorite, color: AppTokens.primary, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_stats!["totalDonations"]} Total Donations',
                                  style: const TextStyle(
                                    fontWeight: AppTokens.headingWeight,
                                    fontSize: 16,
                                  ),
                                ),
                                const Text(
                                  'Successfully delivered to verified NGOs',
                                  style: TextStyle(color: AppTokens.mutedText, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bar Chart Visualization
                  Text(
                    'Monthly Contributions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 140,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildBar('Jan', 4, 22),
                                _buildBar('Feb', 8, 22),
                                _buildBar('Mar', 12, 22),
                                _buildBar('Apr', 15, 22),
                                _buildBar('May', 22, 22),
                                _buildBar('Jun', 18, 22),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  CustomButton(
                    label: 'Share My Impact',
                    icon: Icons.share,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Impact card copied to clipboard!')),
                      );
                    },
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildBar(String month, int value, int maxValue) {
    final heightRatio = (value / maxValue).clamp(0.1, 1.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: AppTokens.numberWeight,
            color: AppTokens.primary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 24,
          height: 90 * heightRatio,
          decoration: BoxDecoration(
            color: AppTokens.primary,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          month,
          style: const TextStyle(fontSize: 12, color: AppTokens.mutedText),
        ),
      ],
    );
  }
}
