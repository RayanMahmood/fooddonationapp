import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../donor/data/donation_repository.dart';
import 'volunteer_providers.dart';

class VolunteerHomeScreen extends ConsumerStatefulWidget {
  const VolunteerHomeScreen({super.key});

  @override
  ConsumerState<VolunteerHomeScreen> createState() => _VolunteerHomeScreenState();
}

class _VolunteerHomeScreenState extends ConsumerState<VolunteerHomeScreen> {
  int _currentIndex = 0;
  bool _isAvailable = true;
  List<DonationModel> _pickups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = ref.read(authProvider).user;
    final repo = ref.read(volunteerRepositoryProvider);

    final stats = await repo.getStats(user?.id ?? 'vol1');
    final pickups = await repo.getNearbyPickups();

    setState(() {
      _isAvailable = stats?.isAvailable ?? true;
      _pickups = pickups;
      _isLoading = false;
    });
  }

  void _toggleAvailability(bool val) async {
    final user = ref.read(authProvider).user;
    final repo = ref.read(volunteerRepositoryProvider);

    setState(() => _isAvailable = val);
    await repo.setAvailability(user?.id ?? 'vol1', val);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.name ?? 'Volunteer Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.star, color: Colors.amber),
            tooltip: 'My Points',
            onPressed: () => context.push('/volunteer/points'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Availability Switch Card
              Card(
                color: _isAvailable ? AppTokens.chipBg : AppTokens.inputBg,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    thumbColor: WidgetStateProperty.all(
                      _isAvailable ? AppTokens.primary : AppTokens.mutedText,
                    ),
                    title: Text(
                      _isAvailable ? 'Status: Available for Pickups' : 'Status: Off Duty',
                      style: const TextStyle(
                        fontWeight: AppTokens.headingWeight,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: const Text('Toggle to receive pickup jobs nearby'),
                    value: _isAvailable,
                    onChanged: _toggleAvailability,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nearby Available Pickups',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  StatusChip(
                    label: '${_pickups.length} Nearby',
                    isSelected: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (!_isAvailable)
                const EmptyStateWidget(
                  message: 'You are currently Off Duty. Turn on availability above to see jobs.',
                  icon: Icons.pause_circle_outline,
                )
              else if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_pickups.isEmpty)
                const EmptyStateWidget(
                  message: 'No available pickups nearby right now.',
                  icon: Icons.local_shipping_outlined,
                )
              else
                ..._pickups.map((pickup) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12.0),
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
                                  pickup.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              StatusChip(
                                label: pickup.type.toUpperCase().replaceAll('_', ' '),
                                isUrgent: pickup.type == 'cooked_food',
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'NGO: ${pickup.ngoName ?? "Rizq Foundation"}',
                            style: const TextStyle(color: AppTokens.primary, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Quantity: ${pickup.quantity} • 1.8 km pickup',
                            style: const TextStyle(color: AppTokens.mutedText, fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => context.push('/volunteer/pickup-detail/${pickup.id}'),
                                  child: const Text('View Details'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomButton(
                                  label: 'Accept Job',
                                  onPressed: () async {
                                    final volId = user?.id ?? 'vol1';
                                    final repo = ref.read(volunteerRepositoryProvider);
                                    await repo.acceptPickup(pickup.id, volId);
                                    if (context.mounted) {
                                      context.push('/volunteer/navigation/${pickup.id}');
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppTokens.primary,
        unselectedItemColor: AppTokens.mutedText,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) context.push('/volunteer/profile');
          if (index == 2) context.push('/volunteer/points');
          if (index == 3) context.push('/volunteer/history');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Feed'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Points'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}
