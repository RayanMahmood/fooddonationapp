import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/db/app_database.dart';

class RatingReportRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> submitRating({
    required String donationId,
    required String raterId,
    required String ratedUserId,
    required int rating,
    required List<String> tags,
    String? comment,
  }) async {
    final id = 'rate_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().millisecondsSinceEpoch;

    try {
      await _firestore.collection('ratings').doc(id).set({
        'id': id,
        'donationId': donationId,
        'raterId': raterId,
        'ratedUserId': ratedUserId,
        'rating': rating,
        'tags': tags,
        'comment': comment,
        'timestamp': now,
      });
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('ratings', {
      'id': id,
      'donation_id': donationId,
      'rater_id': raterId,
      'rated_user_id': ratedUserId,
      'rating': rating,
      'tags': tags.join(','),
      'comment': comment,
      'timestamp': now,
    });
  }

  Future<void> submitReport({
    required String reporterId,
    required String reason,
    String? details,
    String? photoPath,
  }) async {
    final id = 'rep_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().millisecondsSinceEpoch;

    try {
      await _firestore.collection('reports').doc(id).set({
        'id': id,
        'reporterId': reporterId,
        'reason': reason,
        'details': details,
        'photoPath': photoPath,
        'timestamp': now,
      });
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('reports', {
      'id': id,
      'reporter_id': reporterId,
      'reason': reason,
      'details': details,
      'photo_path': photoPath,
      'timestamp': now,
    });
  }
}
