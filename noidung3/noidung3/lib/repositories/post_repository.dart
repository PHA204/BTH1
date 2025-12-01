// repositories/post_repository.dart
import 'dart:io';
import 'dart:typed_data'; // THÊM
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/post.dart';
import '../services/cloudinary_service.dart';

class PostRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CloudinaryService _cloudinaryService = CloudinaryService();

  Stream<List<Post>> getPosts() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Post.fromJson(doc.id, doc.data());
      }).toList();
    });
  }

  Future<String> uploadImage(File imageFile, String userId) async {
    try {
      return await _cloudinaryService.uploadImage(imageFile, userId);
    } catch (e) {
      throw Exception('Lỗi tải ảnh: ${e.toString()}');
    }
  }

  // THÊM method này cho Web
  Future<String> uploadImageBytes(Uint8List imageBytes, String userId) async {
    try {
      return await _cloudinaryService.uploadImageBytes(imageBytes, userId);
    } catch (e) {
      throw Exception('Lỗi tải ảnh: ${e.toString()}');
    }
  }

  Future<void> createPost({
    required String userId,
    required String username,
    required String imageUrl,
    required String description,
  }) async {
    try {
      final post = Post(
        id: '',
        userId: userId,
        username: username,
        imageUrl: imageUrl,
        description: description,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('posts').add(post.toJson());
    } catch (e) {
      throw Exception('Lỗi tạo bài đăng: ${e.toString()}');
    }
  }

  Future<void> likePost(String postId, int currentLikes) async {
    await _firestore.collection('posts').doc(postId).update({
      'likes': currentLikes + 1,
    });
  }

  Future<void> deletePost(String postId, String imageUrl) async {
    try {
      await _cloudinaryService.deleteImage(imageUrl);
      await _firestore.collection('posts').doc(postId).delete();
    } catch (e) {
      throw Exception('Lỗi xóa bài đăng: ${e.toString()}');
    }
  }
}