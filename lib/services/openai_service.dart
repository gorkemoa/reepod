import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../config/api_config.dart';
import '../utils/logger_util.dart';

/// OpenAI API Service
/// AI görsel oluşturma ve düzenleme işlemlerini yönetir
class OpenAIService {
  static final Logger _logger = Logger();

  final http.Client _client = http.Client();

  /// GPT Image 1 ile görsel oluştur
  /// [prompt] - Görsel açıklaması
  /// [style] - Stil (opsiyonel)
  /// [size] - Görsel boyutu (varsayılan: 1024x1024)
  /// [quality] - Görsel kalitesi (high/low/medium)
  Future<Uint8List?> generateImage({
    required String prompt,
    String? style,
    String size = '1024x1024',
    String quality = 'high',
  }) async {
    try {
      _logger.i('=== GPT Image 1 ile Görsel Oluşturma Başlatıldı ===');
      _logger.i('Orijinal Prompt: $prompt');
      _logger.i('Seçilen Stil: $style');
      _logger.i('Görsel Boyutu: $size');
      _logger.i('Görsel Kalitesi: $quality');
      _logger.i('Kullanılan Model: ${ApiConfig.imageGenerationModel}');
      _logger.i('API Key: ${ApiConfig.openaiApiKey.substring(0, 20)}...');

      final enhancedPrompt = _enhancePrompt(prompt, style);
      _logger.i('Geliştirilmiş Prompt: $enhancedPrompt');

      _logger.i('OpenAI GPT Image 1 API\'ye istek gönderiliyor...');
      final response = await _client.post(
        Uri.parse('${ApiConfig.openaiBaseUrl}/images/generations'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${ApiConfig.openaiApiKey}',
        },
        body: jsonEncode({
          'model': ApiConfig.imageGenerationModel,
          'prompt': enhancedPrompt,
          'n': 1,
          'size': size,
          'quality': quality,
        }),
      );

      _logger.i('API Response Status: ${response.statusCode}');
      _logger.i('Response Headers: ${response.headers}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;
        if (data == null) {
          _logger.e('API Response parse edilemedi!');
          return null;
        }
        _logger.i('API Response Data: $data');

        // Token kullanımı ve maliyet bilgisi
        if (data.containsKey('usage')) {
          final usage = data['usage'];
          _logger.i('=== Token Kullanımı ===');
          _logger.i('Prompt Tokens: ${usage['prompt_tokens'] ?? 'N/A'}');
          _logger.i(
            'Completion Tokens: ${usage['completion_tokens'] ?? 'N/A'}',
          );
          _logger.i('Total Tokens: ${usage['total_tokens'] ?? 'N/A'}');

          // Tahmini maliyet hesaplama (GPT Image 1 için)
          final totalTokens = usage['total_tokens'] ?? 0;
          final estimatedCost = totalTokens * 0.0001; // Yaklaşık maliyet
          _logger.i('Tahmini Maliyet: \$${estimatedCost.toStringAsFixed(4)}');
        }

        final dataArray = data['data'] as List<dynamic>?;
        if (dataArray == null || dataArray.isEmpty) {
          _logger.e('API Response\'da data array bulunamadı!');
          return null;
        }

        final firstItem = dataArray[0] as Map<String, dynamic>?;
        if (firstItem == null) {
          _logger.e('First data item is not a map!');
          return null;
        }

        // GPT Image 1 base64 formatında görsel döndürüyor
        _logger.i('First item keys: ${firstItem.keys.toList()}');
        final base64Data = firstItem['b64_json'] as String?;
        _logger.i('Base64 data is null: ${base64Data == null}');
        if (base64Data != null) {
          _logger.i(
            'Base64 görsel verisi alındı, uzunluk: ${base64Data.length}',
          );
          final imageData = _decodeBase64Image(base64Data);
          return imageData;
        }

        // Fallback: URL varsa indir
        final imageUrl = firstItem['url'] as String?;
        if (imageUrl != null) {
          _logger.i('Görsel URL: $imageUrl');
          _logger.i('Görsel indiriliyor...');
          final imageData = await _downloadImage(imageUrl);
          return imageData;
        }

        _logger.e('API Response\'da ne URL ne de base64 veri bulunamadı!');
        return null;
      } else {
        _logger.e('OpenAI API Error: ${response.statusCode}');
        _logger.e('Error Response: ${response.body}');
        return null;
      }
    } catch (e) {
      _logger.e('OpenAI Service Error: $e');
      _logger.e('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  /// Prompt'u stil ile geliştir
  String _enhancePrompt(String prompt, String? style) {
    String enhancedPrompt = prompt;

    if (style != null && style.isNotEmpty) {
      switch (style) {
        case 'AI Maceracı':
          enhancedPrompt =
              'Epic adventure scene, $prompt, dramatic lighting, cinematic composition, high quality, detailed';
          break;
        case 'AI Fantastik':
          enhancedPrompt =
              'Fantasy art, magical, $prompt, mystical atmosphere, ethereal lighting, digital art style';
          break;
        case 'AI Portre':
          enhancedPrompt =
              'Portrait photography, $prompt, professional lighting, high resolution, detailed facial features';
          break;
        case 'AI Bilim Kurgu':
          enhancedPrompt =
              'Sci-fi art, futuristic, $prompt, cyberpunk style, neon lights, high tech atmosphere';
          break;
        case 'AI Sanat':
          enhancedPrompt =
              'Artistic painting, $prompt, creative interpretation, artistic style, beautiful composition';
          break;
        case 'AI Mimari':
          enhancedPrompt =
              'Architectural photography, $prompt, modern design, clean lines, professional photography';
          break;
        default:
          enhancedPrompt =
              'High quality, detailed, $prompt, professional photography';
      }
    } else {
      enhancedPrompt =
          'High quality, detailed, $prompt, professional photography';
    }

    return enhancedPrompt;
  }

  /// Base64 görsel verisini decode et
  Uint8List? _decodeBase64Image(String base64Data) {
    try {
      _logger.i('Base64 görsel decode ediliyor...');
      final imageBytes = base64Decode(base64Data);
      _logger.i('Base64 decode başarılı. Boyut: ${imageBytes.length} bytes');
      return imageBytes;
    } catch (e) {
      _logger.e('Base64 decode hatası: $e');
      LoggerUtil.error('Base64 decode error', e);
      return null;
    }
  }

  /// Görseli URL'den indir
  Future<Uint8List?> _downloadImage(String imageUrl) async {
    try {
      final response = await _client.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (e) {
      LoggerUtil.error('Image download error', e);
      return null;
    }
  }

  /// GPT-4o ile görsel düzenleme
  /// [imageBytes] - Düzenlenecek görsel
  /// [prompt] - Düzenleme açıklaması
  /// [maskBytes] - Maskeleme için görsel (opsiyonel)
  Future<Uint8List?> editImage({
    required Uint8List imageBytes,
    required String prompt,
    Uint8List? maskBytes,
    String size = '1024x1024',
  }) async {
    try {
      _logger.i('=== GPT-4o ile Görsel Düzenleme Başlatıldı ===');
      _logger.i('Düzenleme Prompt: $prompt');
      _logger.i('Görsel Boyutu: ${imageBytes.length} bytes');
      _logger.i('Maske Kullanılıyor: ${maskBytes != null}');
      _logger.i('Kullanılan Model: ${ApiConfig.imageEditingModel}');

      // Multipart form data oluştur
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.openaiBaseUrl}/images/edits'),
      );

      request.headers['Authorization'] = 'Bearer ${ApiConfig.openaiApiKey}';

      // Görsel dosyasını ekle
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: 'image.png',
        ),
      );

      // Maske dosyasını ekle (varsa)
      if (maskBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes('mask', maskBytes, filename: 'mask.png'),
        );
      }

      // Diğer parametreleri ekle
      request.fields['prompt'] = prompt;
      request.fields['n'] = '1';
      request.fields['size'] = size;

      _logger.i('GPT-4o API\'ye düzenleme isteği gönderiliyor...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      _logger.i('API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _logger.i('API Response Data: $data');

        final imageUrl = data['data'][0]['url'];
        _logger.i('Düzenlenmiş Görsel URL: $imageUrl');

        // Düzenlenmiş görseli indir
        _logger.i('Düzenlenmiş görsel indiriliyor...');
        final editedImageData = await _downloadImage(imageUrl);

        if (editedImageData != null) {
          _logger.i(
            'Düzenlenmiş görsel başarıyla indirildi. Boyut: ${editedImageData.length} bytes',
          );
          _logger.i('=== GPT-4o ile Görsel Düzenleme Tamamlandı ===');
        } else {
          _logger.e('Düzenlenmiş görsel indirilemedi!');
        }

        return editedImageData;
      } else {
        _logger.e('GPT-4o API Error: ${response.statusCode}');
        _logger.e('Error Response: ${response.body}');
        return null;
      }
    } catch (e) {
      _logger.e('GPT-4o Service Error: $e');
      _logger.e('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  /// API kullanım durumunu kontrol et
  Future<bool> checkApiStatus() async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConfig.openaiBaseUrl}/models'),
        headers: {'Authorization': 'Bearer ${ApiConfig.openaiApiKey}'},
      );
      return response.statusCode == 200;
    } catch (e) {
      LoggerUtil.error('API Status Check Error', e);
      return false;
    }
  }

  /// Servisi temizle
  void dispose() {
    _client.close();
  }
}
