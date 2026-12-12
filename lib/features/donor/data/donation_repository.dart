import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/db/app_database.dart';

class DonationModel {
  final String id;
  final String donorId;
  final String? ngoId;
  final String? volunteerId;
  final String type; // 'cooked_food' | 'clothes' | 'items' | 'money'
  final String title;
  final String quantity;
  final int? pickupBefore;
  final String address;
  final String? photoPath;
  final bool foodSafetyChecked;
  final String status; // 'posted' | 'accepted' | 'volunteer_assigned' | 'picked_up' | 'delivered'
  final String? deliveryPhotoPath;
  final int? etaMinutes;
  final int createdAt;
  final String? ngoName;
  final String? volunteerName;

  DonationModel({
    required this.id,
    required this.donorId,
    this.ngoId,
    this.volunteerId,
    required this.type,
    required this.title,
    required this.quantity,
    this.pickupBefore,
    required this.address,
    this.photoPath,
    this.foodSafetyChecked = false,
    required this.status,
    this.deliveryPhotoPath,
    this.etaMinutes,
    required this.createdAt,
    this.ngoName,
    this.volunteerName,
  });

  factory DonationModel.fromMap(Map<String, dynamic> map) {
    return DonationModel(
      id: map['id'] as String? ?? '',
      donorId: map['donor_id'] as String? ?? map['donorId'] as String? ?? '',
      ngoId: map['ngo_id'] as String? ?? map['ngoId'] as String?,
      volunteerId: map['volunteer_id'] as String? ?? map['volunteerId'] as String?,
      type: map['type'] as String? ?? 'cooked_food',
      title: map['title'] as String? ?? '',
      quantity: map['quantity'] as String? ?? '',
      pickupBefore: map['pickup_before'] as int? ?? map['pickupBefore'] as int?,
      address: map['address'] as String? ?? '',
      photoPath: map['photo_path'] as String? ?? map['photoPath'] as String?,
      foodSafetyChecked: (map['food_safety_checked'] as int?) == 1 || map['foodSafetyChecked'] == true,
      status: map['status'] as String? ?? 'posted',
      deliveryPhotoPath: map['delivery_photo_path'] as String? ?? map['deliveryPhotoPath'] as String?,
      etaMinutes: map['eta_minutes'] as int? ?? map['etaMinutes'] as int?,
      createdAt: map['created_at'] as int? ?? map['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ngoName: map['ngo_name'] as String? ?? map['ngoName'] as String?,
      volunteerName: map['volunteer_name'] as String? ?? map['volunteerName'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'donorId': donorId,
      'ngoId': ngoId,
      'volunteerId': volunteerId,
      'type': type,
      'title': title,
      'quantity': quantity,
      'pickupBefore': pickupBefore,
      'address': address,
      'photoPath': photoPath,
      'foodSafetyChecked': foodSafetyChecked,
      'status': status,
      'deliveryPhotoPath': deliveryPhotoPath,
      'etaMinutes': etaMinutes,
      'createdAt': createdAt,
      'ngoName': ngoName,
      'volunteerName': volunteerName,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'donor_id': donorId,
      'ngo_id': ngoId,
      'volunteer_id': volunteerId,
      'type': type,
      'title': title,
      'quantity': quantity,
      'pickup_before': pickupBefore,
      'address': address,
      'photo_path': photoPath,
      'food_safety_checked': foodSafetyChecked ? 1 : 0,
      'status': status,
      'delivery_photo_path': deliveryPhotoPath,
      'eta_minutes': etaMinutes,
      'created_at': createdAt,
    };
  }
}

class DonationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> createDonation(DonationModel donation) async {
    try {
      await _firestore.collection('donations').doc(donation.id).set(donation.toFirestore()).timeout(const Duration(seconds: 3));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.insert('donations', donation.toMap());

    // Create initial notification
    final notifId = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    final notifDoc = {
      'id': notifId,
      'userId': donation.donorId,
      'title': 'Donation Posted',
      'text': 'Your donation "${donation.title}" was posted successfully. Matching nearby NGOs...',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'isRead': false,
      'donationId': donation.id,
    };

    try {
      await _firestore.collection('notifications').doc(notifId).set(notifDoc).timeout(const Duration(seconds: 3));
    } catch (_) {}

    await db.insert('notifications', {
      'id': notifId,
      'user_id': donation.donorId,
      'title': 'Donation Posted',
      'text': 'Your donation "${donation.title}" was posted successfully. Matching nearby NGOs...',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'is_read': 0,
      'donation_id': donation.id,
    });

    return donation.id;
  }

  Future<DonationModel?> getDonationById(String id) async {
    try {
      final doc = await _firestore
          .collection('donations')
          .doc(id)
          .get()
          .timeout(const Duration(seconds: 2));

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return DonationModel.fromMap(data);
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery('''
      SELECT d.*, u_ngo.name as ngo_name, u_vol.name as volunteer_name
      FROM donations d
      LEFT JOIN users u_ngo ON d.ngo_id = u_ngo.id
      LEFT JOIN users u_vol ON d.volunteer_id = u_vol.id
      WHERE d.id = ?
    ''', [id]);

    if (results.isEmpty) return null;
    return DonationModel.fromMap(results.first);
  }

  Future<List<DonationModel>> getDonationsForDonor(String donorId, {required bool activeOnly}) async {
    try {
      final snapshot = await _firestore
          .collection('donations')
          .where('donorId', isEqualTo: donorId)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 2));

      if (snapshot.docs.isNotEmpty) {
        final list = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return DonationModel.fromMap(data);
        }).toList();

        if (activeOnly) {
          return list.where((d) => d.status != 'delivered').toList();
        } else {
          return list.where((d) => d.status == 'delivered').toList();
        }
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    final statusFilter = activeOnly
        ? "d.status IN ('posted', 'accepted', 'volunteer_assigned', 'picked_up')"
        : "d.status = 'delivered'";

    final results = await db.rawQuery('''
      SELECT d.*, u_ngo.name as ngo_name, u_vol.name as volunteer_name
      FROM donations d
      LEFT JOIN users u_ngo ON d.ngo_id = u_ngo.id
      LEFT JOIN users u_vol ON d.volunteer_id = u_vol.id
      WHERE d.donor_id = ? AND $statusFilter
      ORDER BY d.created_at DESC
    ''', [donorId]);

    final donations = results.map((e) => DonationModel.fromMap(e)).toList();

    if (activeOnly) {
      return donations.where((d) {
        if (d.type == 'cooked_food' && d.pickupBefore != null && d.status == 'posted') {
          return d.pickupBefore! > now;
        }
        return true;
      }).toList();
    }

    return donations;
  }

  Future<int> getMatchingNgosCount(String type) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'ngo')
          .where('ngoStatus', isEqualTo: 'verified')
          .get()
          .timeout(const Duration(seconds: 2));
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.length;
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.rawQuery(
      "SELECT COUNT(*) as count FROM users WHERE role = 'ngo' AND ngo_status = 'verified'",
    );
    return Sqflite.firstIntValue(results) ?? 3;
  }
}
