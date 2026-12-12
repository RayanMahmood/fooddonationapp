import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/volunteer_repository.dart';
import 'volunteer_providers.dart';

class PointsScreen extends ConsumerStatefulWidget {
  const PointsScreen({super.key});

  @override
  ConsumerState<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends ConsumerState<PointsScreen> {
  VolunteerStatsModel? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final user = ref.read(authProvider).user;
    final repo = ref.read(volunteerRepositoryProvider);
    final data = await repo.getStats(user?.id ?? 'vol1');
    setState(() {
      _stats = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pts = _stats?.points ?? 450;
    final rank = _stats?.rank ?? 'Gold Hero';
    final progress = (pts / 1000).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Points & Rewards'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  Card(
                    color: AppTokens.chipBg,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 48),
                          const SizedBox(height: 8),
                          Text(
                            '$pts Points',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: AppTokens.numberWeight,
                              color: AppTokens.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rank: $rank',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: AppTokens.headingWeight,
                              color: AppTokens.chipText,
                            ),
                          ),
                          const SizedBox(height: 16),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppTokens.progressTrack,
                            color: AppTokens.primary,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${1000 - pts} points to Platinum Master',
                            style: const TextStyle(color: AppTokens.chipText, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Available Community Rewards',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),

                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTokens.primary,
                        child: Icon(Icons.local_gas_station, color: Colors.white),
                      ),
                      title: const Text('Rs 500 Fuel Coupon', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Redeem for 500 Points'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(80, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: pts >= 500
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Fuel coupon claimed! Check email.')),
                                );
                              }
                            : null,
                        child: const Text('Redeem'),
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTokens.primary,
                        child: Icon(Icons.restaurant, color: Colors.white),
                      ),
                      title: const Text('Free Meal Voucher', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Redeem for 300 Points'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(80, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: pts >= 300
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Meal voucher claimed!')),
                                );
                              }
                            : null,
                        child: const Text('Redeem'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Badges Earned',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      StatusChip(label: '🏆 10+ Deliveries', isSelected: true),
                      StatusChip(label: '⚡ Fast Responder', isSelected: true),
                      StatusChip(label: '⭐ 5-Star Rated', isSelected: true),
                      StatusChip(label: '🌙 Night Helper', isSelected: false),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
