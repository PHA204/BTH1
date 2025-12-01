// test/models/post_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:noidung3/model/post.dart';


void main() {
  group('Post Model Tests', () {
    test('Post.toJson() should return correct map', () {
      final post = Post(
        id: '1',
        userId: 'user123',
        username: 'testuser',
        imageUrl: 'https://example.com/image.jpg',
        description: 'Test description',
        createdAt: DateTime(2024, 1, 1),
        likes: 5,
      );

      final json = post.toJson();

      expect(json['userId'], 'user123');
      expect(json['username'], 'testuser');
      expect(json['imageUrl'], 'https://example.com/image.jpg');
      expect(json['description'], 'Test description');
      expect(json['likes'], 5);
    });

    test('Post.fromJson() should create correct Post object', () {
      final json = {
        'userId': 'user123',
        'username': 'testuser',
        'imageUrl': 'https://example.com/image.jpg',
        'description': 'Test description',
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'likes': 5,
      };

      final post = Post.fromJson('1', json);

      expect(post.id, '1');
      expect(post.userId, 'user123');
      expect(post.username, 'testuser');
      expect(post.imageUrl, 'https://example.com/image.jpg');
      expect(post.description, 'Test description');
      expect(post.likes, 5);
    });
  });
}