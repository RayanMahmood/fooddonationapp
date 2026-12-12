import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../common/data/notification_repository.dart';
import '../../common/presentation/common_providers.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final repo = ref.read(notificationRepositoryProvider);
    final list = await repo.getNotifications(user.id);
    setState(() {
      _notifications = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _notifications.isEmpty
                ? const EmptyStateWidget(
                    message: 'No notifications yet.',
                    icon: Icons.notifications_none,
                  )
                : RefreshIndicator(
                    onRefresh: _loadNotifications,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _notifications.length,
                      itemBuilder: (context, index) {
                        final notif = _notifications[index];
                        final dateStr = DateFormat('MMM d, h:mm a')
                            .format(DateTime.fromMillisecondsSinceEpoch(notif.timestamp));

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          color: notif.isRead ? AppTokens.card : AppTokens.chipBg,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppTokens.primary.withValues(alpha: 0.1),
                              child: const Icon(
                                Icons.notifications_active,
                                color: AppTokens.primary,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              notif.title,
                              style: const TextStyle(
                                fontWeight: AppTokens.headingWeight,
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  notif.text,
                                  style: const TextStyle(color: AppTokens.text, fontSize: 13),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  dateStr,
                                  style: const TextStyle(color: AppTokens.mutedText, fontSize: 11),
                                ),
                              ],
                            ),
                            onTap: () {
                              ref
                                  .read(notificationRepositoryProvider)
                                  .markAsRead(notif.id);
                              _loadNotifications();
                            },
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}
