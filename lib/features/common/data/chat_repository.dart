import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/db/app_database.dart';

class ChatMessage {
  final String id;
  final String donationId;
  final String senderId;
  final String message;
  final int timestamp;

  ChatMessage({
    required this.id,
    required this.donationId,
    required this.senderId,
    required this.message,
    required this.timestamp,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String? ?? '',
      donationId: map['donation_id'] as String? ?? map['donationId'] as String? ?? '',
      senderId: map['sender_id'] as String? ?? map['senderId'] as String? ?? '',
      message: map['message'] as String? ?? '',
      timestamp: map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'donationId': donationId,
      'senderId': senderId,
      'message': message,
      'timestamp': timestamp,
    };
  }
}

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<ChatMessage>> getMessages(String donationId) async {
    try {
      final snapshot = await _firestore
          .collection('chats')
          .where('donationId', isEqualTo: donationId)
          .orderBy('timestamp', descending: false)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return ChatMessage.fromMap(data);
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.query(
      'chats',
      where: 'donation_id = ?',
      whereArgs: [donationId],
      orderBy: 'timestamp ASC',
    );
    return results.map((e) => ChatMessage.fromMap(e)).toList();
  }

  Future<ChatMessage> sendMessage({
    required String donationId,
    required String senderId,
    required String messageText,
  }) async {
    final id = 'msg_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().millisecondsSinceEpoch;

    final msg = ChatMessage(
      id: id,
      donationId: donationId,
      senderId: senderId,
      message: messageText,
      timestamp: now,
    );

    try {
      await _firestore.collection('chats').doc(id).set(msg.toFirestore()).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('chats', {
      'id': id,
      'donation_id': donationId,
      'sender_id': senderId,
      'message': messageText,
      'timestamp': now,
    });

    return msg;
  }
}
