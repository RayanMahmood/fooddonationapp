import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/ngo_repository.dart';
import 'ngo_providers.dart';

class UpdatesPostsScreen extends ConsumerStatefulWidget {
  const UpdatesPostsScreen({super.key});

  @override
  ConsumerState<UpdatesPostsScreen> createState() => _UpdatesPostsScreenState();
}

class _UpdatesPostsScreenState extends ConsumerState<UpdatesPostsScreen> {
  List<NgoPost> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final user = ref.read(authProvider).user;
    final ngoId = user?.id ?? 'ngo1';

    final repo = ref.read(ngoRepositoryProvider);
    final list = await repo.getPosts(ngoId);
    setState(() {
      _posts = list;
      _isLoading = false;
    });
  }

  void _showNewPostDialog() {
    final titleController = TextEditingController();
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create Community Update'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: titleController,
                label: 'Title',
                hint: 'e.g. Distributed 200 Ration Packs!',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: textController,
                label: 'Story Text',
                hint: 'Share the impact details...',
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final user = ref.read(authProvider).user;
                final ngoId = user?.id ?? 'ngo1';

                if (titleController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  final repo = ref.read(ngoRepositoryProvider);
                  await repo.createPost(
                    ngoId: ngoId,
                    title: titleController.text.trim(),
                    text: textController.text.trim(),
                  );
                  _loadPosts();
                }
              },
              child: const Text('Publish Post'),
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
        title: const Text('Updates & Stories'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _posts.isEmpty
                ? const EmptyStateWidget(
                    message: 'No update posts published yet.',
                    icon: Icons.post_add,
                  )
                : RefreshIndicator(
                    onRefresh: _loadPosts,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _posts.length,
                      itemBuilder: (context, index) {
                        final post = _posts[index];
                        final dateStr = DateFormat('MMM d, yyyy')
                            .format(DateTime.fromMillisecondsSinceEpoch(post.createdAt));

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
                                        post.title,
                                        style: Theme.of(context).textTheme.titleLarge,
                                      ),
                                    ),
                                    Text(
                                      dateStr,
                                      style: const TextStyle(color: AppTokens.mutedText, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  post.text,
                                  style: const TextStyle(color: AppTokens.text, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        onPressed: _showNewPostDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Post'),
      ),
    );
  }
}
