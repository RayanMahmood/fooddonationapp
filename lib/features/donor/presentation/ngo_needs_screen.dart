import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/status_chip.dart';
import '../../common/data/community_repository.dart';
import '../../common/presentation/common_providers.dart';

class NgoNeedsScreen extends ConsumerStatefulWidget {
  const NgoNeedsScreen({super.key});

  @override
  ConsumerState<NgoNeedsScreen> createState() => _NgoNeedsScreenState();
}

class _NgoNeedsScreenState extends ConsumerState<NgoNeedsScreen> {
  String _selectedFilter = 'All';
  List<UrgentAppeal> _allNeeds = [];
  bool _isLoading = true;

  final List<String> _filters = ['All', 'Food', 'Funds', 'Items'];

  @override
  void initState() {
    super.initState();
    _loadNeeds();
  }

  Future<void> _loadNeeds() async {
    final repo = ref.read(communityRepositoryProvider);
    final needs = await repo.getUrgentAppeals();
    setState(() {
      _allNeeds = needs;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredNeeds = _allNeeds.where((n) {
      if (_selectedFilter == 'All') return true;
      return n.category.toLowerCase() == _selectedFilter.toLowerCase();
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('NGO Needs'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _filters.map((f) {
                  return StatusChip(
                    label: f,
                    isSelected: _selectedFilter == f,
                    onTap: () => setState(() => _selectedFilter = f),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredNeeds.isEmpty
                      ? const Center(child: Text('No needs found for this category.'))
                      : RefreshIndicator(
                          onRefresh: _loadNeeds,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16.0),
                            itemCount: filteredNeeds.length,
                            itemBuilder: (context, index) {
                              final need = filteredNeeds[index];
                              final progress =
                                  (need.currentAmount / need.targetAmount).clamp(0.0, 1.0);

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
                                              need.title,
                                              style: const TextStyle(
                                                fontWeight: AppTokens.headingWeight,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                          const StatusChip(label: 'URGENT', isUrgent: true),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Organized by ${need.ngoName}',
                                        style: const TextStyle(
                                            color: AppTokens.mutedText, fontSize: 13),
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
                                            '${need.currentAmount} / ${need.targetAmount}',
                                            style: const TextStyle(
                                              fontWeight: AppTokens.numberWeight,
                                              color: AppTokens.primary,
                                              fontSize: 15,
                                            ),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(100, 36),
                                            ),
                                            onPressed: () {
                                              if (need.category == 'funds') {
                                                context.push('/donor/donate-money/${need.ngoId}');
                                              } else {
                                                context.push('/donor/create-donation');
                                              }
                                            },
                                            child: const Text('I want to help'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
