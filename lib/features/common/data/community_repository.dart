import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/db/app_database.dart';

class CommunityStory {
  final String title;
  final String ngoName;
  final String text;
  final String? photoPath;

  CommunityStory({
    required this.title,
    required this.ngoName,
    required this.text,
    this.photoPath,
  });
}

class UrgentAppeal {
  final String id;
  final String ngoId;
  final String ngoName;
  final String title;
  final String category;
  final int targetAmount;
  final int currentAmount;
  final int deadline;

  UrgentAppeal({
    required this.id,
    required this.ngoId,
    required this.ngoName,
    required this.title,
    required this.category,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
  });
}

class VolunteerOfTheMonth {
  final String name;
  final int deliveriesCount;
  final String badgeName;

  VolunteerOfTheMonth({
    required this.name,
    required this.deliveriesCount,
    required this.badgeName,
  });
}

class CommunityRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<UrgentAppeal>> getUrgentAppeals() async {
    try {
      final snapshot = await _firestore
          .collection('ngo_needs')
          .where('isUrgent', isEqualTo: true)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return UrgentAppeal(
            id: doc.id,
            ngoId: data['ngoId'] as String? ?? 'ngo1',
            ngoName: data['ngoName'] as String? ?? 'Rizq Foundation',
            title: data['title'] as String? ?? 'Urgent Need',
            category: data['category'] as String? ?? 'food',
            targetAmount: data['targetAmount'] as int? ?? 50,
            currentAmount: data['currentAmount'] as int? ?? 0,
            deadline: data['deadline'] as int? ?? DateTime.now().millisecondsSinceEpoch,
          );
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT n.id, n.ngo_id, u.name as ngo_name, n.title, n.category, n.target_amount, n.current_amount, n.deadline
      FROM ngo_needs n
      JOIN users u ON n.ngo_id = u.id
      WHERE n.is_urgent = 1
      ORDER BY n.created_at DESC
    ''');

    return results
        .map((e) => UrgentAppeal(
              id: e['id'] as String,
              ngoId: e['ngo_id'] as String,
              ngoName: e['ngo_name'] as String,
              title: e['title'] as String,
              category: e['category'] as String,
              targetAmount: e['target_amount'] as int,
              currentAmount: e['current_amount'] as int,
              deadline: e['deadline'] as int,
            ))
        .toList();
  }

  Future<List<CommunityStory>> getSuccessStories() async {
    try {
      final snapshot = await _firestore
          .collection('ngo_posts')
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return CommunityStory(
            title: data['title'] as String? ?? 'Impact Post',
            ngoName: data['ngoName'] as String? ?? 'Verified NGO Partner',
            text: data['text'] as String? ?? '',
            photoPath: data['photoPath'] as String?,
          );
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT p.title, p.text, p.photo_path, u.name as ngo_name
      FROM ngo_posts p
      JOIN users u ON p.ngo_id = u.id
      ORDER BY p.created_at DESC
    ''');

    return results
        .map((e) => CommunityStory(
              title: e['title'] as String,
              ngoName: e['ngo_name'] as String,
              text: e['text'] as String,
              photoPath: e['photo_path'] as String?,
            ))
        .toList();
  }

  Future<VolunteerOfTheMonth> getVolunteerOfTheMonth() async {
    try {
      final snapshot = await _firestore
          .collection('volunteer_stats')
          .orderBy('deliveriesCount', descending: true)
          .limit(1)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        return VolunteerOfTheMonth(
          name: data['name'] as String? ?? 'Usman Raza',
          deliveriesCount: data['deliveriesCount'] as int? ?? 38,
          badgeName: data['rank'] as String? ?? 'Gold Hero',
        );
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT u.name, v.deliveries_count, v.rank
      FROM volunteer_stats v
      JOIN users u ON v.volunteer_id = u.id
      ORDER BY v.deliveries_count DESC
      LIMIT 1
    ''');

    if (results.isNotEmpty) {
      final row = results.first;
      return VolunteerOfTheMonth(
        name: row['name'] as String,
        deliveriesCount: row['deliveries_count'] as int,
        badgeName: row['rank'] as String,
      );
    }

    return VolunteerOfTheMonth(
      name: 'Usman Raza',
      deliveriesCount: 38,
      badgeName: 'Gold Hero',
    );
  }
}
