// test/widgets/post_card_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noidung3/model/post.dart';
import 'package:noidung3/screen/home_screen.dart';


void main() {
  testWidgets('PostCard displays post information correctly', (WidgetTester tester) async {
    final testPost = Post(
      id: '1',
      userId: 'user123',
      username: 'Test User',
      imageUrl: 'https://picsum.photos/400/300',
      description: 'Test Description',
      createdAt: DateTime.now(),
      likes: 10,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PostCard(post: testPost),
        ),
      ),
    );

    // Kiểm tra username hiển thị
    expect(find.text('Test User'), findsOneWidget);
    
    // Kiểm tra description hiển thị
    expect(find.text('Test Description'), findsOneWidget);
    
    // Kiểm tra số likes hiển thị
    expect(find.text('10'), findsOneWidget);
    
    // Kiểm tra nút like tồn tại
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('PostCard like button is tappable', (WidgetTester tester) async {
    final testPost = Post(
      id: '1',
      userId: 'user123',
      username: 'Test User',
      imageUrl: 'https://picsum.photos/400/300',
      description: 'Test Description',
      createdAt: DateTime.now(),
      likes: 10,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PostCard(post: testPost),
        ),
      ),
    );

    // Tìm và tap vào nút like
    final likeButton = find.byIcon(Icons.favorite_border);
    expect(likeButton, findsOneWidget);
    
    await tester.tap(likeButton);
    await tester.pump();
    
    // Kiểm tra không có lỗi xảy ra
    expect(tester.takeException(), isNull);
  });
}