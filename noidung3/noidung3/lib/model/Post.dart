// models/post_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String userId;
  final String username;
  final String imageUrl;
  final String description;
  final DateTime createdAt;
  final int likes;

  Post({
    required this.id,
    required this.userId,
    required this.username,
    required this.imageUrl,
    required this.description,
    required this.createdAt,
    this.likes = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'imageUrl': imageUrl,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'likes': likes,
    };
  }

  factory Post.fromJson(String id, Map<String, dynamic> json) {
    return Post(
      id: id,
      userId: json['userId'],
      username: json['username'],
      imageUrl: json['imageUrl'],
      description: json['description'],
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      likes: json['likes'] ?? 0,
    );
  }
}