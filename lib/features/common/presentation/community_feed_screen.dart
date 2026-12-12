import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/community_repository.dart';
import 'common_providers.dart';

class CommunityFeedScreen extends ConsumerStatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  ConsumerState<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends ConsumerState<CommunityFeedScreen> {
  List<UrgentAppeal> _appeals = [];
  List<CommunityStory> _stories = [];
  VolunteerOfTheMonth? _volunteer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final repo = ref.read(communityRepositoryProvider);
    final appeals = await repo.getUrgentAppeals();
    final stories = await repo.getSuccessStories();
    final vol = await repo.getVolunteerOfTheMonth();

    setState(() {
      _appeals = appeals;
      _stories = stories;
      _volunteer = vol;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning_amber_rounded, color: AppTokens.error),
            tooltip: 'Emergency Relief',
            onPressed: () => context.push('/emergency-mode'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // Urgent Appeal Card
                    if (_appeals.isNotEmpty) ...[
                      Text(
                        'Urgent Appeals',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      ..._appeals.map((appeal) {
                        final progress = (appeal.currentAmount / appeal.targetAmount).clamp(0.0, 1.0);
                        return Card(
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
                                const SizedBox(height: 6),
                                Text(
                                  'By ${appeal.ngoName}',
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
                                        minimumSize: const Size(80, 36),
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                      ),
                                      onPressed: () => context.push('/emergency-mode'),
                                      child: const Text('Help'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],

                    // Volunteer of the Month Card
                    if (_volunteer != null) ...[
                      Text(
                        'Volunteer of the Month',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Card(
                        color: AppTokens.chipBg,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: AppTokens.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.star, color: Colors.amber, size: 32),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _volunteer!.name,
                                      style: const TextStyle(
                                        fontWeight: AppTokens.headingWeight,
                                        fontSize: 17,
                                        color: AppTokens.chipText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_volunteer!.deliveriesCount} successful deliveries • ${_volunteer!.badgeName}',
                                      style: const TextStyle(
                                        color: AppTokens.chipText,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Success Stories
                    Text(
                      'Success Stories & Impact',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    ..._stories.map((story) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.verified, color: AppTokens.primary, size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    story.ngoName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTokens.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                story.title,
                                style: const TextStyle(
                                  fontWeight: AppTokens.headingWeight,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                story.text,
                                style: const TextStyle(color: AppTokens.text, fontSize: 14),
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
    );
  }
}
