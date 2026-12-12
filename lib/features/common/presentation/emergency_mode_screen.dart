import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/community_repository.dart';
import 'common_providers.dart';

class EmergencyModeScreen extends ConsumerStatefulWidget {
  const EmergencyModeScreen({super.key});

  @override
  ConsumerState<EmergencyModeScreen> createState() => _EmergencyModeScreenState();
}

class _EmergencyModeScreenState extends ConsumerState<EmergencyModeScreen> {
  List<UrgentAppeal> _emergencyNeeds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNeeds();
  }

  Future<void> _loadNeeds() async {
    final repo = ref.read(communityRepositoryProvider);
    final needs = await repo.getUrgentAppeals();
    setState(() {
      _emergencyNeeds = needs;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Relief'),
        backgroundColor: AppTokens.urgentChipBg,
        foregroundColor: AppTokens.urgentChipText,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // Emergency Warm Banner
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: AppTokens.urgentChipBg,
                      borderRadius: BorderRadius.circular(AppTokens.cardRadius),
                      border: Border.all(color: AppTokens.urgentChipText.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.warning, color: AppTokens.urgentChipText, size: 28),
                            const SizedBox(width: 8),
                            Text(
                              'Emergency: Flood Relief',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    color: AppTokens.urgentChipText,
                                    fontSize: 20,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Heavy rainfall and flash floods require immediate food, clean water, and shelter support across affected areas.',
                          style: TextStyle(
                            color: AppTokens.urgentChipText,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Priority Relief Needs',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),

                  if (_emergencyNeeds.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text(
                          'No priority emergency needs posted right now.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTokens.mutedText),
                        ),
                      ),
                    )
                  else
                    ..._emergencyNeeds.map((need) {
                      final progress = (need.currentAmount / need.targetAmount).clamp(0.0, 1.0);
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
                                  const StatusChip(label: 'PRIORITY', isUrgent: true),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'NGO: ${need.ngoName}',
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
                                    '${need.currentAmount} / ${need.targetAmount}',
                                    style: const TextStyle(
                                      fontWeight: AppTokens.numberWeight,
                                      color: AppTokens.primary,
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(110, 36),
                                      backgroundColor: AppTokens.primary,
                                    ),
                                    onPressed: () {
                                      context.push('/donor/create-donation');
                                    },
                                    child: const Text('Donate Now'),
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
                    label: 'Create Emergency Donation',
                    onPressed: () {
                      context.push('/donor/create-donation');
                    },
                  ),
                ],
              ),
      ),
    );
  }
}
