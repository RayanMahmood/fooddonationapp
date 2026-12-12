import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../common/data/community_repository.dart';
import '../../common/presentation/common_providers.dart';

class DonorHomeScreen extends ConsumerStatefulWidget {
  const DonorHomeScreen({super.key});

  @override
  ConsumerState<DonorHomeScreen> createState() => _DonorHomeScreenState();
}

class _DonorHomeScreenState extends ConsumerState<DonorHomeScreen> {
  int _currentIndex = 0;
  String _selectedCategory = 'Food';
  List<UrgentAppeal> _urgentAppeals = [];
  bool _isLoading = true;

  final List<String> _categories = ['Food', 'Clothes', 'Money', 'Items'];

  @override
  void initState() {
    super.initState();
    _loadAppeals();
  }

  Future<void> _loadAppeals() async {
    final repo = ref.read(communityRepositoryProvider);
    final appeals = await repo.getUrgentAppeals();
    setState(() {
      _urgentAppeals = appeals;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${user?.name.split(' ').first ?? 'Donor'} 👋'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            tooltip: 'Notifications',
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Favorite NGOs',
            onPressed: () => context.push('/donor/favorites'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAppeals,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Search bar
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search NGOs, items or needs...',
                  prefixIcon: const Icon(Icons.search, color: AppTokens.mutedText),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map_outlined),
                    onPressed: () => context.push('/donor/map'),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Category chips
              Text(
                'Categories',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _categories.map((cat) {
                  final isSel = _selectedCategory == cat;
                  return StatusChip(
                    label: cat,
                    isSelected: isSel,
                    onTap: () => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Quick Actions Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/donor/my-donations'),
                      icon: const Icon(Icons.history),
                      label: const Text('My Donations'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/donor/impact'),
                      icon: const Icon(Icons.insights),
                      label: const Text('Impact'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Urgent Needs Nearby
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Urgent Needs Nearby',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () => context.push('/donor/ngo-needs'),
                    child: const Text('See All', style: TextStyle(color: AppTokens.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_urgentAppeals.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('No urgent needs nearby right now.', textAlign: TextAlign.center),
                  ),
                )
              else
                ..._urgentAppeals.map((appeal) {
                  final progress = (appeal.currentAmount / appeal.targetAmount).clamp(0.0, 1.0);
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
                                  appeal.title,
                                  style: const TextStyle(
                                    fontWeight: AppTokens.headingWeight,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const StatusChip(label: 'URGENT', isUrgent: true),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${appeal.ngoName} • 2.4 km away',
                            style: const TextStyle(color: AppTokens.mutedText, fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppTokens.progressTrack,
                            color: AppTokens.primary,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${appeal.currentAmount} / ${appeal.targetAmount}',
                                style: const TextStyle(
                                  fontWeight: AppTokens.numberWeight,
                                  color: AppTokens.primary,
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(90, 36),
                                ),
                                onPressed: () {
                                  if (appeal.category == 'funds') {
                                    context.push('/donor/donate-money/${appeal.ngoId}');
                                  } else {
                                    context.push('/donor/create-donation');
                                  }
                                },
                                child: const Text('I Want to Help'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 24),
              CustomButton(
                label: 'Create New Donation',
                icon: Icons.add,
                onPressed: () => context.push('/donor/create-donation'),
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
          if (index == 1) context.push('/donor/ngo-needs');
          if (index == 2) context.push('/community-feed');
          if (index == 3) context.push('/donor/impact');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Needs'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Community'),
          BottomNavigationBarItem(icon: Icon(Icons.insights), label: 'Impact'),
        ],
      ),
    );
  }
}
