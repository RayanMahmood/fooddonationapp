import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/status_chip.dart';
import 'donor_providers.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(donorProfileRepositoryProvider);
    final badges = repo.getBadges();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Badges & Achievements'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: badges.length,
          itemBuilder: (context, index) {
            final badge = badges[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12.0),
              color: badge.isEarned ? AppTokens.card : AppTokens.inputBg,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: badge.isEarned
                            ? AppTokens.primary
                            : AppTokens.progressTrack,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        badge.isEarned ? Icons.verified : Icons.lock_outline,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                badge.title,
                                style: TextStyle(
                                  fontWeight: AppTokens.headingWeight,
                                  fontSize: 16,
                                  color: badge.isEarned
                                      ? AppTokens.text
                                      : AppTokens.mutedText,
                                ),
                              ),
                              StatusChip(
                                label: badge.isEarned ? 'UNLOCKED' : 'LOCKED',
                                isSelected: badge.isEarned,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            badge.description,
                            style: const TextStyle(color: AppTokens.mutedText, fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: badge.progress,
                            backgroundColor: AppTokens.progressTrack,
                            color: AppTokens.primary,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
