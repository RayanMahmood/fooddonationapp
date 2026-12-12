import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/notification_repository.dart';
import '../data/chat_repository.dart';
import '../data/rating_report_repository.dart';
import '../data/community_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

final ratingReportRepositoryProvider = Provider<RatingReportRepository>((ref) {
  return RatingReportRepository();
});

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository();
});
