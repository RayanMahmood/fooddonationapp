import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/ngo_repository.dart';
import 'ngo_providers.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  List<InventoryItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInventory();
  }

  Future<void> _loadInventory() async {
    final user = ref.read(authProvider).user;
    final ngoId = user?.id ?? 'ngo1';

    final repo = ref.read(ngoRepositoryProvider);
    final list = await repo.getInventory(ngoId);
    setState(() {
      _items = list;
      _isLoading = false;
    });
  }

  void _showUpdateDialog(InventoryItem item) {
    final controller = TextEditingController(text: item.quantity.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Update Stock: ${item.itemName}'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Current Quantity (${item.unit})',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newQty = int.tryParse(controller.text) ?? item.quantity;
                Navigator.pop(context);
                final repo = ref.read(ngoRepositoryProvider);
                await repo.updateInventoryQuantity(item.id, newQty);
                _loadInventory();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Inventory'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? const EmptyStateWidget(
                    message: 'No stock inventory items found.',
                    icon: Icons.inventory_2_outlined,
                  )
                : RefreshIndicator(
                    onRefresh: _loadInventory,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        final ratio = (item.quantity / item.targetQuantity).clamp(0.0, 1.0);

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
                                    Text(
                                      item.itemName,
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    if (item.isLow)
                                      const StatusChip(label: 'LOW STOCK', isUrgent: true),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                LinearProgressIndicator(
                                  value: ratio,
                                  backgroundColor: AppTokens.progressTrack,
                                  color: item.isLow ? AppTokens.error : AppTokens.primary,
                                  minHeight: 8,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${item.quantity} / ${item.targetQuantity} ${item.unit}',
                                      style: TextStyle(
                                        fontWeight: AppTokens.numberWeight,
                                        color: item.isLow ? AppTokens.error : AppTokens.primary,
                                      ),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () => _showUpdateDialog(item),
                                      icon: const Icon(Icons.edit, size: 16),
                                      label: const Text('Update Stock'),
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
    );
  }
}
