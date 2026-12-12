import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/donor_profile_repository.dart';
import 'donor_providers.dart';

class FavoriteNgosScreen extends ConsumerStatefulWidget {
  const FavoriteNgosScreen({super.key});

  @override
  ConsumerState<FavoriteNgosScreen> createState() => _FavoriteNgosScreenState();
}

class _FavoriteNgosScreenState extends ConsumerState<FavoriteNgosScreen> {
  List<NgoPublicProfile> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final repo = ref.read(donorProfileRepositoryProvider);
    final favs = await repo.getFavoriteNgos(user.id);
    setState(() {
      _favorites = favs;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite NGOs'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _favorites.isEmpty
                ? const EmptyStateWidget(
                    message: 'No favorite NGOs saved yet.',
                    icon: Icons.favorite_border,
                  )
                : RefreshIndicator(
                    onRefresh: _loadFavorites,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _favorites.length,
                      itemBuilder: (context, index) {
                        final ngo = _favorites[index];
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
                                        ngo.name,
                                        style: Theme.of(context).textTheme.titleLarge,
                                      ),
                                    ),
                                    const StatusChip(label: 'VERIFIED', isSelected: true),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  ngo.about,
                                  style: const TextStyle(color: AppTokens.text, fontSize: 13),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '⭐ ${ngo.rating} • ${ngo.mealsDelivered} meals delivered • ${ngo.address}',
                                  style: const TextStyle(color: AppTokens.mutedText, fontSize: 12),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => context.push('/donor/ngo-profile/${ngo.id}'),
                                        child: const Text('View Profile'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => context.push('/donor/create-donation'),
                                        child: const Text('Donate'),
                                      ),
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
