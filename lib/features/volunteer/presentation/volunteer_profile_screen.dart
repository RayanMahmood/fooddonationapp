import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/volunteer_repository.dart';
import 'volunteer_providers.dart';

class VolunteerProfileScreen extends ConsumerStatefulWidget {
  const VolunteerProfileScreen({super.key});

  @override
  ConsumerState<VolunteerProfileScreen> createState() => _VolunteerProfileScreenState();
}

class _VolunteerProfileScreenState extends ConsumerState<VolunteerProfileScreen> {
  VolunteerStatsModel? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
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
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Volunteer Profile'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  Center(
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 40,
                          backgroundColor: AppTokens.primary,
                          child: Icon(Icons.person, color: Colors.white, size: 48),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user?.name ?? 'Usman Raza',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        const StatusChip(label: 'ID VERIFIED VOLUNTEER', isSelected: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          color: AppTokens.chipBg,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  '${_stats?.deliveriesCount ?? 38}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: AppTokens.numberWeight,
                                    color: AppTokens.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text('Deliveries Completed', style: TextStyle(color: AppTokens.chipText, fontSize: 12)),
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
                                Text(
                                  '⭐ ${_stats?.rating ?? 4.9}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: AppTokens.headingWeight,
                                    color: AppTokens.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text('Rating Score', style: TextStyle(color: AppTokens.chipText, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  ListTile(
                    leading: const Icon(Icons.history, color: AppTokens.primary),
                    title: const Text('Delivery History', style: TextStyle(fontWeight: FontWeight.bold)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/volunteer/history'),
                  ),
                  const Divider(),

                  ListTile(
                    leading: const Icon(Icons.emoji_events, color: Colors.amber),
                    title: const Text('Points & Rank Badges', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Rank: ${_stats?.rank ?? "Gold Hero"} • ${_stats?.points ?? 450} Pts'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/volunteer/points'),
                  ),
                  const Divider(),

                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Settings'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/settings'),
                  ),
                ],
              ),
      ),
    );
  }
}
