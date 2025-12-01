// services/cloudinary_service.dart
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data'; // THÊM
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import '../config/cloudinary_config.dart';

class CloudinaryService {
  static const String API_KEY = '372766111767658';
  static const String API_SECRET = '_qKaqnFab41xIRGRaS3J6WwUN2E';

  final cloudinary = CloudinaryPublic(
    CloudinaryConfig.CLOUD_NAME,
    CloudinaryConfig.UPLOAD_PRESET,
    cache: false,
  );

  Future<String> uploadImage(File imageFile, String userId) async {
    final fileSize = await imageFile.length();
    if (fileSize > CloudinaryConfig.MAX_FILE_SIZE) {
      throw Exception('Kích thước ảnh vượt quá 10MB');
    }

    final extension = imageFile.path.split('.').last.toLowerCase();
    if (!CloudinaryConfig.ALLOWED_FORMATS.contains(extension)) {
      throw Exception('Định dạng ảnh không được hỗ trợ');
    }

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${userId}_$timestamp';

      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: 'social_app/posts',
          resourceType: CloudinaryResourceType.Image,
          publicId: fileName,
        ),
      );

      return CloudinaryConfig.getOptimizedUrl(response.secureUrl);
    } catch (e) {
      throw Exception('Lỗi tải ảnh lên Cloudinary: ${e.toString()}');
    }
  }

  // THÊM method này cho Web
  Future<String> uploadImageBytes(Uint8List imageBytes, String userId) async {
    if (imageBytes.length > CloudinaryConfig.MAX_FILE_SIZE) {
      throw Exception('Kích thước ảnh vượt quá 10MB');
    }

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${userId}_$timestamp';

      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          imageBytes,
          identifier: fileName,
          folder: 'social_app/posts',
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      return CloudinaryConfig.getOptimizedUrl(response.secureUrl);
    } catch (e) {
      throw Exception('Lỗi tải ảnh lên Cloudinary: ${e.toString()}');
    }
  }

  Future<void> deleteImage(String imageUrl) async {
    try {
      final publicId = _extractPublicId(imageUrl);
      if (publicId == null) {
        print('Không thể lấy public_id từ URL');
        return;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final signature = _generateSignature(publicId, timestamp);

      final url = Uri.parse(
          'https://api.cloudinary.com/v1_1/${CloudinaryConfig.CLOUD_NAME}/image/destroy');

      final response = await http.post(
        url,
        body: {
          'public_id': publicId,
          'signature': signature,
          'api_key': API_KEY,
          'timestamp': timestamp,
        },
      );

      if (response.statusCode == 200) {
        print('Đã xóa ảnh thành công');
      } else {
        print('Lỗi xóa ảnh: ${response.body}');
      }
    } catch (e) {
      print('Lỗi xóa ảnh: ${e.toString()}');
    }
  }

  String _generateSignature(String publicId, String timestamp) {
    final toSign = 'public_id=$publicId&timestamp=$timestamp$API_SECRET';
    final bytes = utf8.encode(toSign);
    final digest = sha1.convert(bytes);
    return digest.toString();
  }

  String? _extractPublicId(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;

      final index = pathSegments.indexOf('upload');
      if (index != -1 && pathSegments.length > index + 2) {
        int startIndex = index + 1;
        if (pathSegments[startIndex].startsWith('v')) {
          startIndex++;
        }

        final publicIdWithFolder = pathSegments.sublist(startIndex).join('/');
        return publicIdWithFolder.split('.').first;
      }
    } catch (e) {
      print('Lỗi extract public_id: $e');
    }
    return null;
  }

  String getThumbnailUrl(String originalUrl) {
    return CloudinaryConfig.getThumbnailUrl(originalUrl);
  }
}