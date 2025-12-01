// repositories/auth_repository.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/usermodel.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> signUp(String email, String password, String username) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        uid: credential.user!.uid,
        email: email,
        username: username,
      );

      await _firestore.collection('users').doc(user.uid).set(user.toJson());
      print('✅ Đã tạo user trong Firestore: ${user.username}');
      return user;
    } catch (e) {
      throw Exception('Đăng ký thất bại: ${e.toString()}');
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ Đăng nhập thành công: ${credential.user?.uid}');
      
      // Kiểm tra xem user có trong Firestore chưa
      final doc = await _firestore.collection('users').doc(credential.user!.uid).get();
      if (!doc.exists) {
        print('⚠️ User không có trong Firestore, tạo mới...');
        // Tạo user document nếu chưa có
        final defaultUsername = email.split('@').first;
        final user = UserModel(
          uid: credential.user!.uid,
          email: email,
          username: defaultUsername,
        );
        await _firestore.collection('users').doc(user.uid).set(user.toJson());
        print('✅ Đã tạo user document: $defaultUsername');
      }
    } catch (e) {
      throw Exception('Đăng nhập thất bại: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    print('👋 Đã đăng xuất');
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      print('========== GET CURRENT USER ==========');
      
      // Kiểm tra Firebase Auth
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ Firebase Auth: Không có user đăng nhập');
        return null;
      }
      
      print('✅ Firebase Auth UID: ${user.uid}');
      print('✅ Firebase Auth Email: ${user.email}');

      // Lấy data từ Firestore
      final doc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!doc.exists) {
        print('⚠️ Firestore: User document không tồn tại');
        print('🔧 Tạo user document mới...');
        
        // Tạo user document mới
        final defaultUsername = user.email?.split('@').first ?? 'user_${user.uid.substring(0, 6)}';
        final newUser = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          username: defaultUsername,
        );
        
        await _firestore.collection('users').doc(user.uid).set(newUser.toJson());
        print('✅ Đã tạo user: $defaultUsername');
        
        return newUser;
      }

      final userData = doc.data();
      if (userData == null) {
        print('❌ Firestore data is null');
        return null;
      }

      print('✅ Firestore data: $userData');
      final userModel = UserModel.fromJson(userData);
      print('✅ UserModel: ${userModel.username}');
      
      return userModel;
    } catch (e, stackTrace) {
      print('❌❌❌ Error in getCurrentUser: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }
}