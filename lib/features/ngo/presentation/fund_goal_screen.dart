import 'package:flutter/material.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';

class FundGoalScreen extends StatefulWidget {
  const FundGoalScreen({super.key});

  @override
  State<FundGoalScreen> createState() => _FundGoalScreenState();
}

class _FundGoalScreenState extends State<FundGoalScreen> {
  int _targetAmount = 100000;
  final int _currentAmount = 65000;

  final List<Map<String, String>> _recentDonors = [
    {'name': 'Ali Khan', 'amount': 'Rs 5,000', 'time': '2 hrs ago'},
    {'name': 'Fatima Ahmed', 'amount': 'Rs 10,000', 'time': '5 hrs ago'},
    {'name': 'Omer Farooq', 'amount': 'Rs 1,000', 'time': '1 day ago'},
  ];

  void _showEditGoalDialog() {
    final controller = TextEditingController(text: _targetAmount.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Fund Drive Goal'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Target Goal Amount (Rs)'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _targetAmount = int.tryParse(controller.text) ?? _targetAmount;
                });
                Navigator.pop(context);
              },
              child: const Text('Save Goal'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ratio = (_currentAmount / _targetAmount).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fund Drive Goal'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Card(
              color: AppTokens.chipBg,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Flood Relief Ration Drive 2024',
                      style: TextStyle(
                        fontWeight: AppTokens.headingWeight,
                        fontSize: 18,
                        color: AppTokens.chipText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: ratio,
                      backgroundColor: AppTokens.progressTrack,
                      color: AppTokens.primary,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rs $_currentAmount / Rs $_targetAmount',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: AppTokens.numberWeight,
                            color: AppTokens.primary,
                          ),
                        ),
                        const Text(
                          '4 Days Left',
                          style: TextStyle(color: AppTokens.chipText, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Donors',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: _showEditGoalDialog,
                  child: const Text('Edit Goal', style: TextStyle(color: AppTokens.primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            ..._recentDonors.map((donor) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8.0),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTokens.primary,
                    child: Icon(Icons.volunteer_activism, color: Colors.white, size: 20),
                  ),
                  title: Text(donor['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(donor['time']!),
                  trailing: Text(
                    donor['amount']!,
                    style: const TextStyle(
                      fontWeight: AppTokens.numberWeight,
                      color: AppTokens.primary,
                      fontSize: 15,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 32),

            CustomButton(
              label: 'Edit Target Goal',
              onPressed: _showEditGoalDialog,
            ),
          ],
        ),
      ),
    );
  }
}
