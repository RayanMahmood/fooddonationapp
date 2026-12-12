import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../donor/data/donation_repository.dart';
import 'volunteer_providers.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  List<DonationModel> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final user = ref.read(authProvider).user;
    final repo = ref.read(volunteerRepositoryProvider);
    final list = await repo.getDeliveryHistory(user?.id ?? 'vol1');
    setState(() {
      _history = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery History'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _history.isEmpty
                ? const EmptyStateWidget(
                    message: 'No completed delivery jobs in history yet.',
                    icon: Icons.history,
                  )
                : RefreshIndicator(
                    onRefresh: _loadHistory,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        final item = _history[index];
                        final dateStr = DateFormat('MMM d, yyyy')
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
                                    const StatusChip(label: 'DELIVERED', isSelected: true),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Delivered to ${item.ngoName ?? "Rizq Foundation"}',
                                  style: const TextStyle(
                                      color: AppTokens.primary, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Quantity: ${item.quantity}', style: const TextStyle(fontSize: 13)),
                                    Text(dateStr, style: const TextStyle(color: AppTokens.mutedText, fontSize: 12)),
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
    );
  }
}
