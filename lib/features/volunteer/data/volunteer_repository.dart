import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/db/app_database.dart';
import '../../donor/data/donation_repository.dart';

class VolunteerStatsModel {
  final String volunteerId;
  final bool isAvailable;
  final double rating;
  final int deliveriesCount;
  final int points;
  final String rank;

  VolunteerStatsModel({
    required this.volunteerId,
    required this.isAvailable,
    required this.rating,
    required this.deliveriesCount,
    required this.points,
    required this.rank,
  });

  factory VolunteerStatsModel.fromMap(Map<String, dynamic> map) {
    return VolunteerStatsModel(
      volunteerId: map['volunteer_id'] as String? ?? map['volunteerId'] as String? ?? '',
      isAvailable: (map['is_available'] as int?) == 1 || map['isAvailable'] == true,
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      deliveriesCount: map['deliveries_count'] as int? ?? map['deliveriesCount'] as int? ?? 0,
      points: map['points'] as int? ?? 0,
      rank: map['rank'] as String? ?? 'Bronze Helper',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'volunteerId': volunteerId,
      'isAvailable': isAvailable,
      'rating': rating,
      'deliveriesCount': deliveriesCount,
      'points': points,
      'rank': rank,
    };
  }
}

class VolunteerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<VolunteerStatsModel?> getStats(String volunteerId) async {
    try {
      final doc = await _firestore
          .collection('volunteer_stats')
          .doc(volunteerId)
          .get()
          .timeout(const Duration(seconds: 2));

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        data['volunteerId'] = doc.id;
        return VolunteerStatsModel.fromMap(data);
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.query('volunteer_stats', where: 'volunteer_id = ?', whereArgs: [volunteerId]);
    if (results.isEmpty) {
      return VolunteerStatsModel(
        volunteerId: volunteerId,
        isAvailable: true,
        rating: 4.9,
        deliveriesCount: 38,
        points: 450,
        rank: 'Gold Hero',
      );
    }
    return VolunteerStatsModel.fromMap(results.first);
  }

  Future<void> setAvailability(String volunteerId, bool isAvailable) async {
    try {
      await _firestore.collection('volunteer_stats').doc(volunteerId).set({
        'volunteerId': volunteerId,
        'isAvailable': isAvailable,
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'volunteer_stats',
      {'is_available': isAvailable ? 1 : 0},
      where: 'volunteer_id = ?',
      whereArgs: [volunteerId],
    );
  }

  Future<List<DonationModel>> getNearbyPickups() async {
    try {
      final snapshot = await _firestore
          .collection('donations')
          .where('status', whereIn: ['posted', 'accepted'])
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return DonationModel.fromMap(data);
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT d.*, u_ngo.name as ngo_name
      FROM donations d
      LEFT JOIN users u_ngo ON d.ngo_id = u_ngo.id
      WHERE d.status IN ('posted', 'accepted') AND d.volunteer_id IS NULL
      ORDER BY d.created_at DESC
    ''');

    return results.map((e) => DonationModel.fromMap(e)).toList();
  }

  Future<void> acceptPickup(String donationId, String volunteerId) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({
        'volunteerId': volunteerId,
        'status': 'volunteer_assigned',
        'etaMinutes': 15,
      }).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'donations',
      {
        'volunteer_id': volunteerId,
        'status': 'volunteer_assigned',
        'eta_minutes': 15,
      },
      where: 'id = ?',
      whereArgs: [donationId],
    );
  }

  Future<void> confirmPickup(String donationId) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({'status': 'picked_up'}).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'donations',
      {'status': 'picked_up'},
      where: 'id = ?',
      whereArgs: [donationId],
    );
  }

  Future<void> markDelivered(String donationId, String? proofPhotoPath) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({
        'status': 'delivered',
        'deliveryPhotoPath': proofPhotoPath,
      }).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'donations',
      {
        'status': 'delivered',
        'delivery_photo_path': proofPhotoPath,
      },
      where: 'id = ?',
      whereArgs: [donationId],
    );

    // Update stats
    final d = await db.query('donations', where: 'id = ?', whereArgs: [donationId]);
    if (d.isNotEmpty) {
      final volId = d.first['volunteer_id'] as String?;
      if (volId != null) {
        try {
          await _firestore.collection('volunteer_stats').doc(volId).update({
            'deliveriesCount': FieldValue.increment(1),
            'points': FieldValue.increment(50),
          }).timeout(const Duration(seconds: 2));
        } catch (_) {}

        await db.rawUpdate('''
          UPDATE volunteer_stats
          SET deliveries_count = deliveries_count + 1, points = points + 50
          WHERE volunteer_id = ?
        ''', [volId]);
      }
    }
  }

  Future<List<DonationModel>> getDeliveryHistory(String volunteerId) async {
    try {
      final snapshot = await _firestore
          .collection('donations')
          .where('volunteerId', isEqualTo: volunteerId)
          .where('status', isEqualTo: 'delivered')
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return DonationModel.fromMap(data);
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT d.*, u_ngo.name as ngo_name
      FROM donations d
      LEFT JOIN users u_ngo ON d.ngo_id = u_ngo.id
      WHERE d.volunteer_id = ? AND d.status = 'delivered'
      ORDER BY d.created_at DESC
    ''', [volunteerId]);

    return results.map((e) => DonationModel.fromMap(e)).toList();
  }
}
