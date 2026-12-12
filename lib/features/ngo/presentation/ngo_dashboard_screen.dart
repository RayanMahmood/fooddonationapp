import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../donor/data/donation_repository.dart';
import 'ngo_providers.dart';

class NgoDashboardScreen extends ConsumerStatefulWidget {
  const NgoDashboardScreen({super.key});

  @override
  ConsumerState<NgoDashboardScreen> createState() => _NgoDashboardScreenState();
}

class _NgoDashboardScreenState extends ConsumerState<NgoDashboardScreen> {
  int _currentIndex = 0;
  List<DonationModel> _incomingDonations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final user = ref.read(authProvider).user;
    final ngoId = user?.id ?? 'ngo1';

    final repo = ref.read(ngoRepositoryProvider);
    final donations = await repo.getIncomingDonations(ngoId);

    setState(() {
      _incomingDonations = donations;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isVerified = user?.ngoStatus == 'verified';

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.name ?? 'NGO Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboard,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // NGO Header Card
              Card(
                color: AppTokens.chipBg,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTokens.primary,
                        child: Icon(Icons.corporate_fare, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Rizq Foundation',
                              style: const TextStyle(
                                fontWeight: AppTokens.headingWeight,
                                fontSize: 16,
                                color: AppTokens.chipText,
                              ),
                            ),
                            Text(
                              isVerified ? 'Verified Organization' : 'Pending Review',
                              style: const TextStyle(color: AppTokens.chipText, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      StatusChip(
                        label: isVerified ? 'VERIFIED' : 'PENDING',
                        isSelected: isVerified,
                        isUrgent: !isVerified,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Stat cards
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              '${_incomingDonations.length}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: AppTokens.numberWeight,
                                color: AppTokens.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text('Incoming Requests', style: TextStyle(color: AppTokens.mutedText, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const Text(
                              '3',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: AppTokens.numberWeight,
                                color: AppTokens.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text('Active Drives', style: TextStyle(color: AppTokens.mutedText, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Quick Actions Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/ngo/inventory'),
                      icon: const Icon(Icons.inventory_2),
                      label: const Text('Inventory'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/ngo/volunteers'),
                      icon: const Icon(Icons.people),
                      label: const Text('Volunteers'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/ngo/updates'),
                      icon: const Icon(Icons.post_add),
                      label: const Text('Updates Posts'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/ngo/monthly-report'),
                      icon: const Icon(Icons.assessment),
                      label: const Text('Report'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                'Incoming Donation Requests',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_incomingDonations.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('No new incoming requests.', textAlign: TextAlign.center),
                  ),
                )
              else
                ..._incomingDonations.map((item) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    child: ListTile(
                      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Quantity: ${item.quantity} • ${item.type.replaceAll('_', ' ')}'),
                          const SizedBox(height: 4),
                          Text(
                            'Address hidden until accepted',
                            style: TextStyle(color: Colors.amber.shade900, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(70, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () => context.push('/ngo/request-detail/${item.id}'),
                        child: const Text('Review'),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 24),
              CustomButton(
                label: 'Publish a Need',
                icon: Icons.add_alert,
                onPressed: () => context.push('/ngo/publish-need'),
              ),
              const SizedBox(height: 16),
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
          if (index == 1) context.push('/ngo/inventory');
          if (index == 2) context.push('/ngo/volunteers');
          if (index == 3) context.push('/ngo/monthly-report');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Inventory'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Volunteers'),
          BottomNavigationBarItem(icon: Icon(Icons.assessment), label: 'Report'),
        ],
      ),
    );
  }
}
