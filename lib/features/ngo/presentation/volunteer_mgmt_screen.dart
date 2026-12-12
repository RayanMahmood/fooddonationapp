import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/ngo_repository.dart';
import 'ngo_providers.dart';

class VolunteerMgmtScreen extends ConsumerStatefulWidget {
  const VolunteerMgmtScreen({super.key});

  @override
  ConsumerState<VolunteerMgmtScreen> createState() => _VolunteerMgmtScreenState();
}

class _VolunteerMgmtScreenState extends ConsumerState<VolunteerMgmtScreen> {
  List<VolunteerItem> _volunteers = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadVolunteers();
  }

  Future<void> _loadVolunteers() async {
    final repo = ref.read(ngoRepositoryProvider);
    final list = await repo.getVolunteers();
    setState(() {
      _volunteers = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _volunteers.where((v) {
      return v.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Volunteer Management'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Search volunteers...',
                  prefixIcon: Icon(Icons.search, color: AppTokens.mutedText),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? const Center(child: Text('No volunteers found.'))
                      : RefreshIndicator(
                          onRefresh: _loadVolunteers,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final vol = filtered[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12.0),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Row(
                                    children: [
                                      const CircleAvatar(
                                        radius: 24,
                                        backgroundColor: AppTokens.primary,
                                        child: Icon(Icons.person, color: Colors.white),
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
                                                  vol.name,
                                                  style: Theme.of(context).textTheme.titleLarge,
                                                ),
                                                StatusChip(
                                                  label: vol.isAvailable ? 'AVAILABLE' : 'BUSY',
                                                  isSelected: vol.isAvailable,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '⭐ ${vol.rating} • ${vol.deliveriesCount} deliveries • ${vol.distanceStr}',
                                              style: const TextStyle(
                                                  color: AppTokens.mutedText, fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.send, color: AppTokens.primary),
                                        tooltip: 'Invite Volunteer',
                                        onPressed: () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Invitation sent to ${vol.name}')),
                                          );
                                        },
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
