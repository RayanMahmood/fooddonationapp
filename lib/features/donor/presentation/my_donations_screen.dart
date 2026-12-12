import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/donation_repository.dart';
import 'donor_providers.dart';

class MyDonationsScreen extends ConsumerStatefulWidget {
  const MyDonationsScreen({super.key});

  @override
  ConsumerState<MyDonationsScreen> createState() => _MyDonationsScreenState();
}

class _MyDonationsScreenState extends ConsumerState<MyDonationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<DonationModel> _activeDonations = [];
  List<DonationModel> _completedDonations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadDonations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDonations() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final repo = ref.read(donationRepositoryProvider);
    final active = await repo.getDonationsForDonor(user.id, activeOnly: true);
    final completed = await repo.getDonationsForDonor(user.id, activeOnly: false);

    setState(() {
      _activeDonations = active;
      _completedDonations = completed;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Donations'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTokens.primary,
          unselectedLabelColor: AppTokens.mutedText,
          indicatorColor: AppTokens.primary,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildList(_activeDonations, isActive: true),
                  _buildList(_completedDonations, isActive: false),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/donor/create-donation'),
        icon: const Icon(Icons.add),
        label: const Text('New Donation'),
      ),
    );
  }

  Widget _buildList(List<DonationModel> list, {required bool isActive}) {
    if (list.isEmpty) {
      return EmptyStateWidget(
        message: isActive ? 'No active donations right now.' : 'No completed donations yet.',
        icon: Icons.inventory_2_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDonations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];
          final dateStr = DateFormat('MMM d, h:mm a')
              .format(DateTime.fromMillisecondsSinceEpoch(item.createdAt));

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
                          item.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      StatusChip(
                        label: item.status.toUpperCase().replaceAll('_', ' '),
                        isSelected: !isActive,
                        isUrgent: item.status == 'posted',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'NGO: ${item.ngoName ?? "Rizq Foundation"} • Quantity: ${item.quantity}',
                    style: const TextStyle(color: AppTokens.text, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Posted on $dateStr',
                    style: const TextStyle(color: AppTokens.mutedText, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (isActive)
                        ElevatedButton.icon(
                          onPressed: () => context.push('/donor/tracker/${item.id}'),
                          icon: const Icon(Icons.track_changes, size: 18),
                          label: const Text('Tracker'),
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: () => context.push('/donor/receipt/${item.id}'),
                          icon: const Icon(Icons.receipt_long, size: 18),
                          label: const Text('Receipt'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
