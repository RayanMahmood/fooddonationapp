import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/db/app_database.dart';

class BadgeItem {
  final String title;
  final String description;
  final bool isEarned;
  final double progress;
  final String iconName;

  BadgeItem({
    required this.title,
    required this.description,
    required this.isEarned,
    required this.progress,
    required this.iconName,
  });
}

class RecurringDonationModel {
  final String id;
  final String donorId;
  final String item;
  final String pickupTime;
  final String weekdays;
  final bool isActive;
  final String? autoNgoId;

  RecurringDonationModel({
    required this.id,
    required this.donorId,
    required this.item,
    required this.pickupTime,
    required this.weekdays,
    required this.isActive,
    this.autoNgoId,
  });

  factory RecurringDonationModel.fromMap(Map<String, dynamic> map) {
    return RecurringDonationModel(
      id: map['id'] as String? ?? '',
      donorId: map['donor_id'] as String? ?? map['donorId'] as String? ?? '',
      item: map['item'] as String? ?? '',
      pickupTime: map['pickup_time'] as String? ?? map['pickupTime'] as String? ?? '',
      weekdays: map['weekdays'] as String? ?? '',
      isActive: (map['is_active'] as int?) == 1 || map['isActive'] == true,
      autoNgoId: map['auto_ngo_id'] as String? ?? map['autoNgoId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'donorId': donorId,
      'item': item,
      'pickupTime': pickupTime,
      'weekdays': weekdays,
      'isActive': isActive,
      'autoNgoId': autoNgoId,
    };
  }
}

class NgoPublicProfile {
  final String id;
  final String name;
  final String about;
  final double rating;
  final int mealsDelivered;
  final String address;
  final String phone;
  final String jazzcash;
  final String easypaisa;
  final String bank;
  final bool isFavorite;

  NgoPublicProfile({
    required this.id,
    required this.name,
    required this.about,
    required this.rating,
    required this.mealsDelivered,
    required this.address,
    required this.phone,
    required this.jazzcash,
    required this.easypaisa,
    required this.bank,
    required this.isFavorite,
  });
}

class DonorProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> getImpactStats(String donorId) async {
    int count = 0;
    try {
      final snapshot = await _firestore
          .collection('donations')
          .where('donorId', isEqualTo: donorId)
          .get();
      count = snapshot.docs.length;
    } catch (_) {
      final db = await AppDatabase.instance.database;
      final countResult = await db.rawQuery(
        "SELECT COUNT(*) as count FROM donations WHERE donor_id = ?",
        [donorId],
      );
      count = Sqflite.firstIntValue(countResult) ?? 0;
    }

    return {
      'totalDonations': count,
      'mealsProvided': count * 15 + 45,
      'jacketsShared': count * 3 + 10,
      'monthlyData': [4, 8, 12, 15, 22, 18],
    };
  }

  List<BadgeItem> getBadges() {
    return [
      BadgeItem(
        title: 'First Step Hero',
        description: 'Complete your 1st donation',
        isEarned: true,
        progress: 1.0,
        iconName: 'volunteer_activism',
      ),
      BadgeItem(
        title: 'Community Champion',
        description: 'Donate 10 times to verified NGOs',
        isEarned: false,
        progress: 0.4,
        iconName: 'workspace_premium',
      ),
      BadgeItem(
        title: 'Food Saver Legend',
        description: 'Save 50+ cooked meals from waste',
        isEarned: false,
        progress: 0.6,
        iconName: 'restaurant',
      ),
      BadgeItem(
        title: 'Winter Warmth',
        description: 'Donate 5+ warm clothing items',
        isEarned: true,
        progress: 1.0,
        iconName: 'checkroom',
      ),
    ];
  }

  Future<List<RecurringDonationModel>> getRecurringDonations(String donorId) async {
    try {
      final snapshot = await _firestore
          .collection('recurring_donations')
          .where('donorId', isEqualTo: donorId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return RecurringDonationModel.fromMap(data);
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.query(
      'recurring_donations',
      where: 'donor_id = ?',
      whereArgs: [donorId],
    );
    return results.map((e) => RecurringDonationModel.fromMap(e)).toList();
  }

  Future<void> saveRecurringDonation(RecurringDonationModel model) async {
    try {
      await _firestore.collection('recurring_donations').doc(model.id).set(model.toFirestore());
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('recurring_donations', {
      'id': model.id,
      'donor_id': model.donorId,
      'item': model.item,
      'pickup_time': model.pickupTime,
      'weekdays': model.weekdays,
      'is_active': model.isActive ? 1 : 0,
      'auto_ngo_id': model.autoNgoId,
    });
  }

  Future<List<NgoPublicProfile>> getFavoriteNgos(String donorId) async {
    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT u.id, u.name, u.address, u.phone, nd.about, nd.rating, nd.meals_delivered, nd.jazzcash_number, nd.easypaisa_number, nd.bank_details
      FROM favorite_ngos f
      JOIN users u ON f.ngo_id = u.id
      JOIN ngo_details nd ON u.id = nd.ngo_id
      WHERE f.donor_id = ?
    ''', [donorId]);

    return results
        .map((e) => NgoPublicProfile(
              id: e['id'] as String,
              name: e['name'] as String,
              about: e['about'] as String? ?? 'Verified NGO Partner',
              rating: (e['rating'] as num?)?.toDouble() ?? 4.8,
              mealsDelivered: e['meals_delivered'] as int? ?? 500,
              address: e['address'] as String? ?? 'Lahore',
              phone: e['phone'] as String? ?? '+923000000000',
              jazzcash: e['jazzcash_number'] as String? ?? '03001234567',
              easypaisa: e['easypaisa_number'] as String? ?? '03001234567',
              bank: e['bank_details'] as String? ?? 'Meezan Bank: PK36MEZN0001234567',
              isFavorite: true,
            ))
        .toList();
  }

  Future<NgoPublicProfile?> getNgoProfile(String ngoId, String donorId) async {
    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT u.id, u.name, u.address, u.phone, nd.about, nd.rating, nd.meals_delivered, nd.jazzcash_number, nd.easypaisa_number, nd.bank_details
      FROM users u
      JOIN ngo_details nd ON u.id = nd.ngo_id
      WHERE u.id = ?
    ''', [ngoId]);

    if (results.isEmpty) return null;
    final e = results.first;

    final favs = await db.query(
      'favorite_ngos',
      where: 'donor_id = ? AND ngo_id = ?',
      whereArgs: [donorId, ngoId],
    );

    return NgoPublicProfile(
      id: e['id'] as String,
      name: e['name'] as String,
      about: e['about'] as String? ?? 'Verified NGO Partner',
      rating: (e['rating'] as num?)?.toDouble() ?? 4.8,
      mealsDelivered: e['meals_delivered'] as int? ?? 500,
      address: e['address'] as String? ?? 'Lahore',
      phone: e['phone'] as String? ?? '+923000000000',
      jazzcash: e['jazzcash_number'] as String? ?? '03001234567',
      easypaisa: e['easypaisa_number'] as String? ?? '03001234567',
      bank: e['bank_details'] as String? ?? 'Meezan Bank: PK36MEZN0001234567',
      isFavorite: favs.isNotEmpty,
    );
  }

  Future<void> toggleFavorite(String donorId, String ngoId) async {
    try {
      final docRef = _firestore.collection('favorite_ngos').doc('${donorId}_$ngoId');
      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.delete();
      } else {
        await docRef.set({'donorId': donorId, 'ngoId': ngoId});
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final existing = await db.query(
      'favorite_ngos',
      where: 'donor_id = ? AND ngo_id = ?',
      whereArgs: [donorId, ngoId],
    );

    if (existing.isNotEmpty) {
      await db.delete(
        'favorite_ngos',
        where: 'donor_id = ? AND ngo_id = ?',
        whereArgs: [donorId, ngoId],
      );
    } else {
      await db.insert('favorite_ngos', {
        'id': 'fav_${DateTime.now().millisecondsSinceEpoch}',
        'donor_id': donorId,
        'ngo_id': ngoId,
      });
    }
  }
}
