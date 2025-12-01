// screens/post/create_post_screen.dart
import 'dart:io';
import 'dart:typed_data'; // THÊM
import 'package:flutter/foundation.dart' show kIsWeb; // THÊM
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/post_repository.dart';

class CreatePostScreen extends StatefulWidget {
  @override
  _CreatePostScreenState createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _descriptionController = TextEditingController();
  final _authRepository = AuthRepository();
  final _postRepository = PostRepository();
  final _imagePicker = ImagePicker();
  
  File? _imageFile;
  Uint8List? _webImage; // THÊM: Cho web
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      if (kIsWeb) {
        // Cho Web: đọc bytes
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
        });
      } else {
        // Cho Mobile: dùng File
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    }
  }

  Future<void> _createPost() async {
    if (_imageFile == null && _webImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng chọn ảnh')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      print('========== BẮT ĐẦU TẠO BÀI ==========');
      
      final user = await _authRepository.getCurrentUser();
      print('User từ repository: $user');
      
      if (user == null) {
        print('❌ User = null');
        throw Exception('Chưa đăng nhập');
      }
      
      print('✅ User UID: ${user.uid}');
      print('✅ User Email: ${user.email}');
      print('✅ User Username: ${user.username}');
      print('✅ User UID: ${user.uid}');
      print('✅ User Email: ${user.email}');
      print('✅ User Username: ${user.username}');

      print('Bắt đầu upload ảnh...');
      String imageUrl;
      if (kIsWeb) {
        print('Upload từ Web (bytes)');
        imageUrl = await _postRepository.uploadImageBytes(_webImage!, user.uid);
      } else {
        print('Upload từ Mobile (file)');
        imageUrl = await _postRepository.uploadImage(_imageFile!, user.uid);
      }
      print('✅ Upload thành công: $imageUrl');

      print('Tạo post trên Firestore...');
      await _postRepository.createPost(
        userId: user.uid,
        username: user.username,
        imageUrl: imageUrl,
        description: _descriptionController.text.trim(),
      );
      print('✅ Tạo post thành công!');

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đăng bài thành công!')),
      );
    } catch (e) {
      print('❌❌❌ LỖI: $e');
      print('Stack trace: ${StackTrace.current}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tạo bài đăng mới'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _createPost,
            child: Text(
              'Đăng',
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _buildImagePreview(),
                    ),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText: 'Mô tả',
                      border: OutlineInputBorder(),
                      hintText: 'Viết gì đó về bức ảnh này...',
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
    );
  }

  // THÊM method này để hiển thị ảnh preview
  Widget _buildImagePreview() {
    if (_webImage != null) {
      // Web: dùng Image.memory
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          _webImage!,
          fit: BoxFit.cover,
        ),
      );
    } else if (_imageFile != null) {
      // Mobile: dùng Image.file
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          _imageFile!,
          fit: BoxFit.cover,
        ),
      );
    } else {
      // Chưa chọn ảnh
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate, size: 80),
          SizedBox(height: 8),
          Text('Chọn ảnh từ thư viện'),
        ],
      );
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}