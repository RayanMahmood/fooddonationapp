import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/db/app_database.dart';
import 'user_model.dart';

class AuthRepository {
  static const String _sessionKey = 'current_user_id';
  FirebaseAuth get _firebaseAuth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    return sha256.convert(bytes).toString();
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(_sessionKey);
    if (userId == null) {
      try {
        final fbUser = _firebaseAuth.currentUser;
        if (fbUser != null) {
          return await getUserById(fbUser.uid);
        }
      } catch (_) {}
      return null;
    }
    return getUserById(userId);
  }

  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .get()
          .timeout(const Duration(seconds: 2));

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        return UserModel(
          id: userId,
          email: data['email'] as String? ?? '',
          name: data['name'] as String? ?? '',
          role: data['role'] as String? ?? 'donor',
          phone: data['phone'] as String?,
          address: data['address'] as String?,
          ngoStatus: data['ngoStatus'] as String?,
          registrationNumber: data['registrationNumber'] as String?,
          certPhotoPath: data['certPhotoPath'] as String?,
          cnicPhotoPath: data['cnicPhotoPath'] as String?,
          createdAt: data['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
        );
      }
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    final results = await db.query('users', where: 'id = ?', whereArgs: [userId]);
    if (results.isEmpty) return null;
    return UserModel.fromMap(results.first);
  }

  Future<UserModel> login(String email, String password) async {
    String? uid;

    try {
      final credential = await _firebaseAuth
          .signInWithEmailAndPassword(
            email: email,
            password: password,
          )
          .timeout(const Duration(seconds: 4));
      uid = credential.user?.uid;
    } on FirebaseAuthException catch (e) {
      // Fallback check in local sqlite for demo accounts
      final db = await AppDatabase.instance.database;
      final results = await db.query('users', where: 'email = ?', whereArgs: [email]);
      if (results.isNotEmpty) {
        final userMap = results.first;
        final salt = userMap['salt'] as String;
        final storedHash = userMap['password_hash'] as String;
        final inputHash = _hashPassword(password, salt);

        if (inputHash == storedHash) {
          final user = UserModel.fromMap(userMap);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_sessionKey, user.id);
          return user;
        }
      }
      throw Exception(e.message ?? 'Invalid email or password.');
    } catch (e) {
      // Offline fallback check in local sqlite for demo accounts
      final db = await AppDatabase.instance.database;
      final results = await db.query('users', where: 'email = ?', whereArgs: [email]);
      if (results.isNotEmpty) {
        final userMap = results.first;
        final salt = userMap['salt'] as String;
        final storedHash = userMap['password_hash'] as String;
        final inputHash = _hashPassword(password, salt);

        if (inputHash == storedHash) {
          final user = UserModel.fromMap(userMap);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_sessionKey, user.id);
          return user;
        }
      }
      throw Exception('Login failed: ${e.toString()}');
    }

    if (uid != null) {
      final user = await getUserById(uid);
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_sessionKey, user.id);
        return user;
      }
    }

    throw Exception('User profile not found.');
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    UserCredential credential;
    try {
      credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Registration failed.');
    }

    final fbUser = credential.user;
    if (fbUser == null) throw Exception('User creation failed.');

    await fbUser.updateDisplayName(name);
    await fbUser.sendEmailVerification();

    final userId = fbUser.uid;
    const salt = 'foodshare_salt_123';
    final passwordHash = _hashPassword(password, salt);
    final ngoStatus = (role == 'ngo') ? 'pending' : null;

    final user = UserModel(
      id: userId,
      email: email,
      name: name,
      role: role,
      ngoStatus: ngoStatus,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    // Save to Firestore
    try {
      await _firestore.collection('users').doc(userId).set({
        'id': userId,
        'email': email,
        'name': name,
        'role': role,
        'ngoStatus': ngoStatus,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      }).timeout(const Duration(seconds: 3));
    } catch (_) {}

    // Save to Local SQLite
    final db = await AppDatabase.instance.database;
    await db.insert('users', user.toMap(passwordHash, salt));

    if (role == 'ngo') {
      await db.insert('ngo_details', {
        'ngo_id': userId,
        'about': 'Newly registered NGO.',
        'rating': 0.0,
        'meals_delivered': 0,
      });
    } else if (role == 'volunteer') {
      await db.insert('volunteer_stats', {
        'volunteer_id': userId,
        'is_available': 1,
        'rating': 5.0,
        'deliveries_count': 0,
        'points': 0,
        'rank': 'Bronze Helper',
      });
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, user.id);
    return user;
  }

  Future<void> submitNgoVerification({
    required String userId,
    required String registrationNumber,
    required String certPhotoPath,
    required String cnicPhotoPath,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'registrationNumber': registrationNumber,
        'certPhotoPath': certPhotoPath,
        'cnicPhotoPath': cnicPhotoPath,
        'ngoStatus': 'pending',
      }).timeout(const Duration(seconds: 3));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {
        'registration_number': registrationNumber,
        'cert_photo_path': certPhotoPath,
        'cnic_photo_path': cnicPhotoPath,
        'ngo_status': 'pending',
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> approveNgoDebug(String ngoId) async {
    try {
      await _firestore.collection('users').doc(ngoId).update({'ngoStatus': 'verified'}).timeout(const Duration(seconds: 3));
    } catch (_) {}

    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {'ngo_status': 'verified'},
      where: 'id = ?',
      whereArgs: [ngoId],
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Failed to send password reset email.');
    }
  }

  Future<void> resetPassword(String email, String newPassword) async {
    await sendPasswordResetEmail(email);
  }

  Future<void> switchAccount(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, userId);
  }

  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await AppDatabase.instance.database;
    final results = await db.query('users');
    return results.map((e) => UserModel.fromMap(e)).toList();
  }
}
