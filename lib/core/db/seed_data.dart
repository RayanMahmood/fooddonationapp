import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

class SeedData {
  static String hashPassword(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    return sha256.convert(bytes).toString();
  }

  static Future<void> seed(Database db) async {
    const salt = 'foodshare_salt_123';
    final now = DateTime.now().millisecondsSinceEpoch;

    // Clear existing data
    await db.delete('users');
    await db.delete('ngo_details');
    await db.delete('donations');
    await db.delete('ngo_needs');
    await db.delete('notifications');
    await db.delete('chats');
    await db.delete('ratings');
    await db.delete('reports');
    await db.delete('recurring_donations');
    await db.delete('inventory');
    await db.delete('ngo_posts');
    await db.delete('volunteer_stats');
    await db.delete('favorite_ngos');

    // 1. Users
    // Donor 1
    await db.insert('users', {
      'id': 'donor1',
      'email': 'donor@foodshare.org',
      'password_hash': hashPassword('password123', salt),
      'salt': salt,
      'name': 'Ali Khan (Donor)',
      'role': 'donor',
      'phone': '+923001234567',
      'address': 'Gulberg III, Lahore',
      'ngo_status': null,
      'registration_number': null,
      'cert_photo_path': null,
      'cnic_photo_path': null,
      'created_at': now,
    });

    // NGO 1: Rizq Foundation (Verified)
    await db.insert('users', {
      'id': 'ngo1',
      'email': 'rizq@foodshare.org',
      'password_hash': hashPassword('password123', salt),
      'salt': salt,
      'name': 'Rizq Foundation',
      'role': 'ngo',
      'phone': '+923007654321',
      'address': 'Model Town, Lahore',
      'ngo_status': 'verified',
      'registration_number': 'REG-2023-9941',
      'cert_photo_path': 'assets/placeholder.png',
      'cnic_photo_path': 'assets/placeholder.png',
      'created_at': now,
    });

    await db.insert('ngo_details', {
      'ngo_id': 'ngo1',
      'about': 'Fighting hunger through community food banking and zero-waste initiatives.',
      'rating': 4.9,
      'meals_delivered': 12400,
      'jazzcash_number': '03007654321',
      'easypaisa_number': '03007654321',
      'bank_details': 'Meezan Bank: PK36MEZN00012345678901',
    });

    // NGO 2: Edhi Welfare (Verified)
    await db.insert('users', {
      'id': 'ngo2',
      'email': 'edhi@foodshare.org',
      'password_hash': hashPassword('password123', salt),
      'salt': salt,
      'name': 'Edhi Foundation Lahore',
      'role': 'ngo',
      'phone': '+923008889990',
      'address': 'Johar Town, Lahore',
      'ngo_status': 'verified',
      'registration_number': 'REG-1998-1002',
      'cert_photo_path': 'assets/placeholder.png',
      'cnic_photo_path': 'assets/placeholder.png',
      'created_at': now,
    });

    await db.insert('ngo_details', {
      'ngo_id': 'ngo2',
      'about': 'Serving humanity selflessly with food centers and emergency relief.',
      'rating': 4.8,
      'meals_delivered': 45000,
      'jazzcash_number': '03008889990',
      'easypaisa_number': '03008889990',
      'bank_details': 'HBL: PK99HABB000987654321',
    });

    // NGO 3: Al-Khidmat (Verified)
    await db.insert('users', {
      'id': 'ngo3',
      'email': 'alkhidmat@foodshare.org',
      'password_hash': hashPassword('password123', salt),
      'salt': salt,
      'name': 'Al-Khidmat Foundation',
      'role': 'ngo',
      'phone': '+923004445556',
      'address': 'Ferozepur Road, Lahore',
      'ngo_status': 'verified',
      'registration_number': 'REG-2010-4420',
      'cert_photo_path': 'assets/placeholder.png',
      'cnic_photo_path': 'assets/placeholder.png',
      'created_at': now,
    });

    await db.insert('ngo_details', {
      'ngo_id': 'ngo3',
      'about': 'Dedicated to disaster relief, orphan care, and community food distribution.',
      'rating': 4.7,
      'meals_delivered': 31000,
      'jazzcash_number': '03004445556',
      'easypaisa_number': '03004445556',
      'bank_details': 'Bank Alfalah: PK11ALFH000456123789',
    });

    // NGO 4: Hope Shelter (Pending)
    await db.insert('users', {
      'id': 'ngo4',
      'email': 'hope@foodshare.org',
      'password_hash': hashPassword('password123', salt),
      'salt': salt,
      'name': 'Hope Shelter',
      'role': 'ngo',
      'phone': '+923001112233',
      'address': 'DHA Phase 5, Lahore',
      'ngo_status': 'pending',
      'registration_number': 'REG-2024-0012',
      'cert_photo_path': 'assets/placeholder.png',
      'cnic_photo_path': 'assets/placeholder.png',
      'created_at': now,
    });

    await db.insert('ngo_details', {
      'ngo_id': 'ngo4',
      'about': 'Shelter and daily meals for homeless individuals.',
      'rating': 0.0,
      'meals_delivered': 0,
      'jazzcash_number': '03001112233',
      'easypaisa_number': '03001112233',
      'bank_details': 'Standard Chartered: PK55SCBL000111222333',
    });

    // Volunteer 1
    await db.insert('users', {
      'id': 'vol1',
      'email': 'volunteer@foodshare.org',
      'password_hash': hashPassword('password123', salt),
      'salt': salt,
      'name': 'Usman Raza (Volunteer)',
      'role': 'volunteer',
      'phone': '+923129876543',
      'address': 'Garden Town, Lahore',
      'ngo_status': null,
      'registration_number': null,
      'cert_photo_path': null,
      'cnic_photo_path': null,
      'created_at': now,
    });

    await db.insert('volunteer_stats', {
      'volunteer_id': 'vol1',
      'is_available': 1,
      'rating': 4.9,
      'deliveries_count': 38,
      'points': 450,
      'rank': 'Gold Hero',
    });

    // Volunteer 2
    await db.insert('users', {
      'id': 'vol2',
      'email': 'zara@foodshare.org',
      'password_hash': hashPassword('password123', salt),
      'salt': salt,
      'name': 'Zara Ahmed (Volunteer)',
      'role': 'volunteer',
      'phone': '+923135556677',
      'address': 'Liberty, Lahore',
      'ngo_status': null,
      'registration_number': null,
      'cert_photo_path': null,
      'cnic_photo_path': null,
      'created_at': now,
    });

    await db.insert('volunteer_stats', {
      'volunteer_id': 'vol2',
      'is_available': 1,
      'rating': 4.7,
      'deliveries_count': 19,
      'points': 220,
      'rank': 'Silver Helper',
    });

    // 2. NGO Needs
    await db.insert('ngo_needs', {
      'id': 'need1',
      'ngo_id': 'ngo1',
      'title': 'Biryani & Cooked Meals for 50 people',
      'category': 'food',
      'target_amount': 50,
      'current_amount': 30,
      'deadline': now + (5 * 3600 * 1000), // in 5 hours
      'is_urgent': 1,
      'note': 'Urgent requirement for evening ration pack distribution.',
      'created_at': now,
    });

    await db.insert('ngo_needs', {
      'id': 'need2',
      'ngo_id': 'ngo2',
      'title': 'Winter Jackets & Sweaters',
      'category': 'items',
      'target_amount': 100,
      'current_amount': 65,
      'deadline': now + (48 * 3600 * 1000),
      'is_urgent': 0,
      'note': 'Collecting warm clothes for winter drive.',
      'created_at': now,
    });

    await db.insert('ngo_needs', {
      'id': 'need3',
      'ngo_id': 'ngo3',
      'title': 'Flood Relief Ration Fund',
      'category': 'funds',
      'target_amount': 50000,
      'current_amount': 32000,
      'deadline': now + (72 * 3600 * 1000),
      'is_urgent': 1,
      'note': 'Emergency flood assistance drive.',
      'created_at': now,
    });

    // 3. Sample Donations in different statuses
    // Donation 1: Posted
    await db.insert('donations', {
      'id': 'don1',
      'donor_id': 'donor1',
      'ngo_id': 'ngo1',
      'volunteer_id': null,
      'type': 'cooked_food',
      'title': 'Chicken Rice & Naan (20 Servings)',
      'quantity': '20 meals',
      'pickup_before': now + (3 * 3600 * 1000),
      'address': 'Main Market, Gulberg III, Lahore',
      'photo_path': null,
      'food_safety_checked': 1,
      'status': 'posted',
      'delivery_photo_path': null,
      'eta_minutes': null,
      'created_at': now - 1800000,
    });

    // Donation 2: Accepted (waiting for volunteer)
    await db.insert('donations', {
      'id': 'don2',
      'donor_id': 'donor1',
      'ngo_id': 'ngo1',
      'volunteer_id': null,
      'type': 'cooked_food',
      'title': 'Fresh Vegetable Curry & Bread',
      'quantity': '15 meals',
      'pickup_before': now + (4 * 3600 * 1000),
      'address': 'Hblock, DHA Phase 1, Lahore',
      'photo_path': null,
      'food_safety_checked': 1,
      'status': 'accepted',
      'delivery_photo_path': null,
      'eta_minutes': null,
      'created_at': now - 3600000,
    });

    // Donation 3: Volunteer Assigned
    await db.insert('donations', {
      'id': 'don3',
      'donor_id': 'donor1',
      'ngo_id': 'ngo2',
      'volunteer_id': 'vol1',
      'type': 'clothes',
      'title': '10 Warm Jackets (Medium/Large)',
      'quantity': '10 items',
      'pickup_before': now + (12 * 3600 * 1000),
      'address': 'Zaman Park, Lahore',
      'photo_path': null,
      'food_safety_checked': 0,
      'status': 'volunteer_assigned',
      'delivery_photo_path': null,
      'eta_minutes': 25,
      'created_at': now - 7200000,
    });

    // Donation 4: Delivered
    await db.insert('donations', {
      'id': 'don4',
      'donor_id': 'donor1',
      'ngo_id': 'ngo1',
      'volunteer_id': 'vol1',
      'type': 'cooked_food',
      'title': 'Packed Dinner Boxes',
      'quantity': '25 meals',
      'pickup_before': now - 3600000,
      'address': 'Ferozepur Road, Lahore',
      'photo_path': null,
      'food_safety_checked': 1,
      'status': 'delivered',
      'delivery_photo_path': null,
      'eta_minutes': 0,
      'created_at': now - 86400000,
    });

    // 4. Notifications
    await db.insert('notifications', {
      'id': 'notif1',
      'user_id': 'donor1',
      'title': 'Donation Accepted',
      'text': 'Rizq Foundation accepted your donation: Fresh Vegetable Curry & Bread.',
      'timestamp': now - 3600000,
      'is_read': 0,
      'donation_id': 'don2',
    });

    await db.insert('notifications', {
      'id': 'notif2',
      'user_id': 'donor1',
      'title': 'Volunteer Assigned',
      'text': 'Usman Raza (Volunteer) is on the way to pick up 10 Warm Jackets.',
      'timestamp': now - 7200000,
      'is_read': 1,
      'donation_id': 'don3',
    });

    // 5. Chat messages for donation don3
    await db.insert('chats', {
      'id': 'msg1',
      'donation_id': 'don3',
      'sender_id': 'donor1',
      'message': 'Hi, I have packed the jackets in two boxes.',
      'timestamp': now - 5000000,
    });

    await db.insert('chats', {
      'id': 'msg2',
      'donation_id': 'don3',
      'sender_id': 'vol1',
      'message': 'Thank you! I will arrive in around 20 minutes.',
      'timestamp': now - 4800000,
    });

    // 6. Inventory for NGO 1
    await db.insert('inventory', {
      'id': 'inv1',
      'ngo_id': 'ngo1',
      'item_name': 'Rice Bags (20kg)',
      'quantity': 4,
      'target_quantity': 20,
      'unit': 'bags',
      'is_low': 1,
    });

    await db.insert('inventory', {
      'id': 'inv2',
      'ngo_id': 'ngo1',
      'item_name': 'Cooking Oil (5L)',
      'quantity': 15,
      'target_quantity': 25,
      'unit': 'cans',
      'is_low': 0,
    });

    // 7. NGO Posts
    await db.insert('ngo_posts', {
      'id': 'post1',
      'ngo_id': 'ngo1',
      'title': 'Distributed 200 Ration Packs Today!',
      'text': 'Thanks to our generous donors and hardworking volunteers, 200 families received ration boxes in Lahore today.',
      'photo_path': null,
      'created_at': now - 172800000,
    });

    // 8. Favorite NGOs
    await db.insert('favorite_ngos', {
      'id': 'fav1',
      'donor_id': 'donor1',
      'ngo_id': 'ngo1',
    });
  }
}
