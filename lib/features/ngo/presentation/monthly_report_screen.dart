import 'package:flutter/material.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';

class MonthlyReportScreen extends StatelessWidget {
  const MonthlyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Impact Report'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Text(
              'October 2024 Report',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),

              // Stat cards grid
              Row(
                children: [
                  Expanded(
                    child: Card(
                      color: AppTokens.chipBg,
                      child: const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              '1,240',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: AppTokens.numberWeight,
                                color: AppTokens.primary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text('Meals Distributed', style: TextStyle(color: AppTokens.chipText, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      color: AppTokens.chipBg,
                      child: const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              '18',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: AppTokens.numberWeight,
                                color: AppTokens.primary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text('Active Volunteers', style: TextStyle(color: AppTokens.chipText, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Weekly Bar Chart
              Text(
                'Weekly Meals Delivered',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    height: 140,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildBar('Week 1', 250, 400),
                        _buildBar('Week 2', 320, 400),
                        _buildBar('Week 3', 380, 400),
                        _buildBar('Week 4', 290, 400),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Top Donor Spotlight
              Text(
                'Top Donor of the Month',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Card(
                child: const ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTokens.primary,
                    child: Icon(Icons.star, color: Colors.amber),
                  ),
                  title: Text('Ali Khan (Donor)', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Contributed 12 surplus food drives this month'),
                ),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Export PDF Report',
                icon: Icons.picture_as_pdf,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Generating PDF Report...')),
                  );
                },
              ),
            ],
          ),
        ),
      );
  }

  Widget _buildBar(String week, int value, int maxValue) {
    final heightRatio = (value / maxValue).clamp(0.1, 1.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: AppTokens.numberWeight,
            color: AppTokens.primary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 32,
          height: 90 * heightRatio,
          decoration: BoxDecoration(
            color: AppTokens.primary,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          week,
          style: const TextStyle(fontSize: 12, color: AppTokens.mutedText),
        ),
      ],
    );
  }
}
