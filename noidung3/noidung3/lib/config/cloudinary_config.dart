// config/cloudinary_config.dart
class CloudinaryConfig {
  static const String CLOUD_NAME = 'dwnzqig9h';
  
  // ⚠️ QUAN TRỌNG: Thay 'ml_default' bằng upload preset bạn vừa tạo
  // Ví dụ: 'social_app_preset' hoặc preset khác bạn tạo
  static const String UPLOAD_PRESET = 'social_app_preset'; // Thay đổi tên này!
  
  // Upload settings
  static const int MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB
  static const List<String> ALLOWED_FORMATS = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
  
  // Transformations
  static String getThumbnailUrl(String originalUrl) {
    return originalUrl.replaceAll('/upload/', '/upload/w_400,h_400,c_fill/');
  }
  
  static String getOptimizedUrl(String originalUrl) {
    return originalUrl.replaceAll('/upload/', '/upload/q_auto,f_auto/');
  }
}