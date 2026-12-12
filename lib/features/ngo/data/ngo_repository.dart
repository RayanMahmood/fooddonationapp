import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/db/app_database.dart';
import '../../donor/data/donation_repository.dart';

class InventoryItem {
  final String id;
  final String ngoId;
  final String itemName;
  final int quantity;
  final int targetQuantity;
  final String unit;
  final bool isLow;

  InventoryItem({
    required this.id,
    required this.ngoId,
    required this.itemName,
    required this.quantity,
    required this.targetQuantity,
    required this.unit,
    required this.isLow,
  });

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as String? ?? '',
      ngoId: map['ngo_id'] as String? ?? map['ngoId'] as String? ?? '',
      itemName: map['item_name'] as String? ?? map['itemName'] as String? ?? '',
      quantity: map['quantity'] as int? ?? 0,
      targetQuantity: map['target_quantity'] as int? ?? map['targetQuantity'] as int? ?? 100,
      unit: map['unit'] as String? ?? 'units',
      isLow: (map['is_low'] as int?) == 1 || map['isLow'] == true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'ngoId': ngoId,
      'itemName': itemName,
      'quantity': quantity,
      'targetQuantity': targetQuantity,
      'unit': unit,
      'isLow': isLow,
    };
  }
}

class NgoPost {
  final String id;
  final String ngoId;
  final String title;
  final String text;
  final String? photoPath;
  final int createdAt;

  NgoPost({
    required this.id,
    required this.ngoId,
    required this.title,
    required this.text,
    this.photoPath,
    required this.createdAt,
  });

  factory NgoPost.fromMap(Map<String, dynamic> map) {
    return NgoPost(
      id: map['id'] as String? ?? '',
      ngoId: map['ngo_id'] as String? ?? map['ngoId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      text: map['text'] as String? ?? '',
      photoPath: map['photo_path'] as String? ?? map['photoPath'] as String?,
      createdAt: map['created_at'] as int? ?? map['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'ngoId': ngoId,
      'title': title,
      'text': text,
      'photoPath': photoPath,
      'createdAt': createdAt,
    };
  }
}

class VolunteerItem {
  final String id;
  final String name;
  final String phone;
  final double rating;
  final int deliveriesCount;
  final bool isAvailable;
  final String distanceStr;

  VolunteerItem({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    required this.deliveriesCount,
    required this.isAvailable,
    required this.distanceStr,
  });
}

class NgoRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<DonationModel>> getIncomingDonations(String ngoId) async {
    try {
      final snapshot = await _firestore
          .collection('donations')
          .where('ngoId', isEqualTo: ngoId)
          .where('status', whereIn: ['posted', 'accepted', 'volunteer_assigned'])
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
      SELECT d.*, u_donor.name as donor_name, u_vol.name as volunteer_name
      FROM donations d
      LEFT JOIN users u_donor ON d.donor_id = u_donor.id
      LEFT JOIN users u_vol ON d.volunteer_id = u_vol.id
      WHERE d.ngo_id = ? AND d.status IN ('posted', 'accepted', 'volunteer_assigned')
      ORDER BY d.created_at DESC
    ''', [ngoId]);

    return results.map((e) => DonationModel.fromMap(e)).toList();
  }

  Future<void> acceptDonation(String donationId) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({'status': 'accepted'}).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'donations',
      {'status': 'accepted'},
      where: 'id = ?',
      whereArgs: [donationId],
    );

    // Notify donor
    final dResult = await db.query('donations', where: 'id = ?', whereArgs: [donationId]);
    if (dResult.isNotEmpty) {
      final donorId = dResult.first['donor_id'] as String;
      final title = dResult.first['title'] as String;
      final notifId = 'notif_${DateTime.now().millisecondsSinceEpoch}';

      try {
        await _firestore.collection('notifications').doc(notifId).set({
          'id': notifId,
          'userId': donorId,
          'title': 'Donation Accepted',
          'text': 'An NGO has accepted your donation: "$title". A volunteer will be assigned shortly.',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'isRead': false,
          'donationId': donationId,
        }).timeout(const Duration(seconds: 2));
      } catch (_) {}

      await db.insert('notifications', {
        'id': notifId,
        'user_id': donorId,
        'title': 'Donation Accepted',
        'text': 'An NGO has accepted your donation: "$title". A volunteer will be assigned shortly.',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'is_read': 0,
        'donation_id': donationId,
      });
    }
  }

  Future<void> declineDonation(String donationId) async {
    try {
      await _firestore.collection('donations').doc(donationId).delete().timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.delete('donations', where: 'id = ?', whereArgs: [donationId]);
  }

  Future<void> assignVolunteer(String donationId, String volunteerId) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({
        'volunteerId': volunteerId,
        'status': 'volunteer_assigned',
        'etaMinutes': 20,
      }).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'donations',
      {
        'volunteer_id': volunteerId,
        'status': 'volunteer_assigned',
        'eta_minutes': 20,
      },
      where: 'id = ?',
      whereArgs: [donationId],
    );

    final notifId = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    try {
      await _firestore.collection('notifications').doc(notifId).set({
        'id': notifId,
        'userId': volunteerId,
        'title': 'New Pickup Assignment',
        'text': 'You have been assigned a new pickup donation!',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'isRead': false,
        'donationId': donationId,
      }).timeout(const Duration(seconds: 2));
    } catch (_) {}

    await db.insert('notifications', {
      'id': notifId,
      'user_id': volunteerId,
      'title': 'New Pickup Assignment',
      'text': 'You have been assigned a new pickup donation!',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'is_read': 0,
      'donation_id': donationId,
    });
  }

  Future<void> publishNeed({
    required String ngoId,
    required String title,
    required String category,
    required int targetAmount,
    required int deadlineHours,
    required bool isUrgent,
    String? note,
  }) async {
    final id = 'need_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().millisecondsSinceEpoch;

    final needDoc = {
      'id': id,
      'ngoId': ngoId,
      'title': title,
      'category': category,
      'targetAmount': targetAmount,
      'currentAmount': 0,
      'deadline': now + (deadlineHours * 3600 * 1000),
      'isUrgent': isUrgent,
      'note': note,
      'createdAt': now,
    };

    try {
      await _firestore.collection('ngo_needs').doc(id).set(needDoc).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('ngo_needs', {
      'id': id,
      'ngo_id': ngoId,
      'title': title,
      'category': category,
      'target_amount': targetAmount,
      'current_amount': 0,
      'deadline': now + (deadlineHours * 3600 * 1000),
      'is_urgent': isUrgent ? 1 : 0,
      'note': note,
      'created_at': now,
    });
  }

  Future<List<InventoryItem>> getInventory(String ngoId) async {
    try {
      final snapshot = await _firestore
          .collection('inventory')
          .where('ngoId', isEqualTo: ngoId)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return InventoryItem.fromMap(data);
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.query('inventory', where: 'ngo_id = ?', whereArgs: [ngoId]);
    return results.map((e) => InventoryItem.fromMap(e)).toList();
  }

  Future<void> updateInventoryQuantity(String itemId, int newQuantity) async {
    final db = await AppDatabase.instance.database;
    final results = await db.query('inventory', where: 'id = ?', whereArgs: [itemId]);
    if (results.isNotEmpty) {
      final target = results.first['target_quantity'] as int;
      final isLow = newQuantity < (target * 0.3);

      try {
        await _firestore.collection('inventory').doc(itemId).update({
          'quantity': newQuantity,
          'isLow': isLow,
        }).timeout(const Duration(seconds: 2));
      } catch (_) {}

      await db.update(
        'inventory',
        {'quantity': newQuantity, 'is_low': isLow ? 1 : 0},
        where: 'id = ?',
        whereArgs: [itemId],
      );
    }
  }

  Future<List<NgoPost>> getPosts(String ngoId) async {
    try {
      final snapshot = await _firestore
          .collection('ngo_posts')
          .where('ngoId', isEqualTo: ngoId)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return NgoPost.fromMap(data);
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.query('ngo_posts', where: 'ngo_id = ?', whereArgs: [ngoId], orderBy: 'created_at DESC');
    return results.map((e) => NgoPost.fromMap(e)).toList();
  }

  Future<void> createPost({
    required String ngoId,
    required String title,
    required String text,
    String? photoPath,
  }) async {
    final id = 'post_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().millisecondsSinceEpoch;

    final post = NgoPost(
      id: id,
      ngoId: ngoId,
      title: title,
      text: text,
      photoPath: photoPath,
      createdAt: now,
    );

    try {
      await _firestore.collection('ngo_posts').doc(id).set(post.toFirestore()).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('ngo_posts', {
      'id': id,
      'ngo_id': ngoId,
      'title': title,
      'text': text,
      'photo_path': photoPath,
      'created_at': now,
    });
  }

  Future<List<VolunteerItem>> getVolunteers() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'volunteer')
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return VolunteerItem(
            id: doc.id,
            name: data['name'] as String? ?? 'Volunteer',
            phone: data['phone'] as String? ?? '+923129876543',
            rating: (data['rating'] as num?)?.toDouble() ?? 4.9,
            deliveriesCount: data['deliveriesCount'] as int? ?? 20,
            isAvailable: data['isAvailable'] as bool? ?? true,
            distanceStr: '1.5 km away',
          );
        }).toList();
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT u.id, u.name, u.phone, v.rating, v.deliveries_count, v.is_available
      FROM volunteer_stats v
      JOIN users u ON v.volunteer_id = u.id
    ''');

    return results
        .map((e) => VolunteerItem(
              id: e['id'] as String,
              name: e['name'] as String,
              phone: e['phone'] as String? ?? '+923129876543',
              rating: (e['rating'] as num?)?.toDouble() ?? 4.9,
              deliveriesCount: e['deliveries_count'] as int? ?? 20,
              isAvailable: (e['is_available'] as int) == 1,
              distanceStr: '1.5 km away',
            ))
        .toList();
  }
}
