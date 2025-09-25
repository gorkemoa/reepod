import 'package:flutter_dotenv/flutter_dotenv.dart';

/// API Configuration
/// Güvenlik için API anahtarlarını yönetir
class ApiConfig {
  // OpenAI API Key - .env dosyasından alınır
  static String get openaiApiKey {
    final key = dotenv.env['OPENAI_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception(
        'OPENAI_API_KEY not found in .env file. Please set it before running the app.',
      );
    }
    return key;
  }

  // Google Gemini API Key - .env dosyasından alınır
  static String get geminiApiKey {
    final key = dotenv.env['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception(
        'GEMINI_API_KEY not found in .env file. Please set it before running the app.',
      );
    }
    return key;
  }

  // API Base URLs
  static const String openaiBaseUrl = 'https://api.openai.com/v1';
  static String get takaslyBaseUrl {
    final url = dotenv.env['TAKASLY_BASE_URL'] ?? 'https://api.takasly.tr/';
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  // Takasly Basic Auth
  static String get takaslyBasicUser {
    final user = dotenv.env['TAKASLY_BASIC_USER'];
    if (user == null || user.isEmpty) {
      throw Exception('TAKASLY_BASIC_USER not found in .env');
    }
    return user;
  }

  static String get takaslyBasicPass {
    final pass = dotenv.env['TAKASLY_BASIC_PASS'];
    if (pass == null || pass.isEmpty) {
      throw Exception('TAKASLY_BASIC_PASS not found in .env');
    }
    return pass;
  }

  // OpenAI Model configurations
  static const String imageGenerationModel = 'gpt-image-1'; // GPT Image 1 için
  static const String imageEditingModel = 'gpt-4o'; // Resim düzenleme için
  static const String defaultImageSize = '1024x1024';
  static const String defaultImageQuality = 'hd';
  static const String defaultImageStyle = 'vivid';

  // Gemini Model configurations
  static const String geminiImageModel = 'gemini-2.5-flash-image-preview';
  static const String geminiTextModel = 'gemini-2.5-flash';
  static const String geminiVisionModel = 'gemini-2.5-flash-vision';

  // Request timeouts
  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration imageDownloadTimeout = Duration(seconds: 60);

  // Rate limiting
  static const int maxRequestsPerMinute = 10;
  static const int maxImageSize = 10 * 1024 * 1024; // 10MB
}
