import 'dart:typed_data';
import 'package:logger/logger.dart';
import 'gemini_image_service.dart';
import '../utils/logger_util.dart';

/// Resim düzenleme servisi
/// Sadece Gemini modelini kullanarak resim düzenleme işlemlerini yönetir
class ImageEditService {
  static final Logger _logger = Logger();

  final GeminiImageService _geminiImageService =
      GeminiImageService.fromConfig();

  /// Gemini ile resim düzenleme
  /// [imageBytes] - Düzenlenecek resim
  /// [editPrompt] - Düzenleme açıklaması
  Future<Uint8List?> editImageWithGemini({
    required Uint8List imageBytes,
    required String editPrompt,
  }) async {
    try {
      _logger.i('=== Gemini ile Resim Düzenleme Başlatıldı ===');
      _logger.i('Düzenleme Prompt: $editPrompt');
      _logger.i('Resim Boyutu: ${imageBytes.length} bytes');

      // Gemini'nin resim düzenleme özelliğini kullan
      final result = await _geminiImageService.editImage(
        imageBytes: imageBytes,
        editPrompt: editPrompt,
      );

      _logger.i('Gemini ile resim düzenleme başarılı');
      _logger.i('Düzenlenmiş resim boyutu: ${result.length} bytes');

      return result;
    } catch (e) {
      _logger.e('Gemini resim düzenleme hatası: $e');
      LoggerUtil.error('Gemini resim düzenleme hatası', e);
      return null;
    }
  }

  /// Mevcut düzenleme modellerini döndürür
  static List<String> getAvailableModels() {
    return ['Gemini'];
  }

  /// Düzenleme önerilerini döndürür
  static List<String> getEditSuggestions() {
    return [
      'Renkleri değiştir',
      'Arka planı değiştir',
      'Nesne ekle',
      'Nesne kaldır',
      'Boyutu değiştir',
      'Stil değiştir',
      'Işıklandırmayı düzenle',
      'Gölge ekle',
      'Metin ekle',
      'Filtre uygula',
    ];
  }

  /// Servisi temizle
  void dispose() {
    // Gemini servisi dispose metodu yok, gerekirse eklenebilir
  }
}
