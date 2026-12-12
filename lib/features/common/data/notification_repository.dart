import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/db/app_database.dart';

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String text;
  final int timestamp;
  final bool isRead;
  final String? donationId;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.text,
    required this.timestamp,
    this.isRead = false,
    this.donationId,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String? ?? '',
      userId: map['user_id'] as String? ?? map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      text: map['text'] as String? ?? '',
      timestamp: map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      isRead: map['is_read'] == 1 || map['isRead'] == true,
      donationId: map['donation_id'] as String? ?? map['donationId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'text': text,
      'timestamp': timestamp,
      'isRead': isRead,
      'donationId': donationId,
    };
  }
}

class NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<AppNotification>> getNotifications(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return AppNotification.fromMap(data);
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.query(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
    return results.map((e) => AppNotification.fromMap(e)).toList();
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({'isRead': true}).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [notificationId],
    );
  }

  Future<void> addNotification({
    required String userId,
    required String title,
    required String text,
    String? donationId,
  }) async {
    final id = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    final notif = AppNotification(
      id: id,
      userId: userId,
      title: title,
      text: text,
      timestamp: timestamp,
      isRead: false,
      donationId: donationId,
    );

    try {
      await _firestore.collection('notifications').doc(id).set(notif.toFirestore()).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('notifications', {
      'id': id,
      'user_id': userId,
      'title': title,
      'text': text,
      'timestamp': timestamp,
      'is_read': 0,
      'donation_id': donationId,
    });
  }
}
