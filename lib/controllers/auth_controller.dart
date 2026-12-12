import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/auth/data/user_model.dart';

class AuthController extends GetxController {
  static AuthController get instance => Get.find();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rxn<UserModel> rxUser = Rxn<UserModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    isLoading.value = true;
    try {
      final fbUser = _auth.currentUser;
      if (fbUser != null) {
        final user = await fetchUserProfile(fbUser.uid);
        rxUser.value = user;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<UserModel?> fetchUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        return UserModel(
          id: uid,
          email: data['email'] as String? ?? '',
          name: data['name'] as String? ?? '',
          role: data['role'] as String? ?? 'donor',
          ngoStatus: data['ngoStatus'] as String?,
          createdAt: data['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
        );
      }
    } catch (e) {
      errorMessage.value = e.toString();
    }
    return null;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String role,
  }) async {
    if (password != confirmPassword) {
      Get.snackbar('Validation Error', 'Passwords do not match');
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final fbUser = credential.user;
      if (fbUser == null) throw Exception('Failed to create account.');

      await fbUser.updateDisplayName(name);
      await fbUser.sendEmailVerification();

      final userId = fbUser.uid;
      final ngoStatus = (role == 'ngo') ? 'pending' : null;

      final user = UserModel(
        id: userId,
        email: email,
        name: name,
        role: role,
        ngoStatus: ngoStatus,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

      await _firestore.collection('users').doc(userId).set({
        'id': userId,
        'email': email,
        'name': name,
        'role': role,
        'ngoStatus': ngoStatus,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });

      rxUser.value = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user_id', userId);

      Get.snackbar(
        'Account Registered',
        'Verification email sent to $email. Logged in as ${role.toUpperCase()}',
      );
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Registration failed.';
      Get.snackbar('Registration Error', errorMessage.value);
      return false;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', errorMessage.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid != null) {
        final user = await fetchUserProfile(uid);
        rxUser.value = user;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user_id', uid);

        Get.snackbar('Welcome Back', 'Logged in as ${user?.name ?? email}');
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Login failed.';
      Get.snackbar('Login Error', errorMessage.value);
      return false;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', errorMessage.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    isLoading.value = true;
    try {
      await _auth.sendPasswordResetEmail(email: email);
      Get.snackbar('Password Reset', 'Password reset email sent to $email');
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'Failed to send reset email.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
      rxUser.value = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('current_user_id');
      Get.snackbar('Logged Out', 'You have been logged out successfully.');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }
}
