import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../services/openai_service.dart';
import '../services/gemini_image_service.dart';
import '../services/image_save_service.dart';
import '../services/notification_service.dart';
import '../utils/logger_util.dart';
import 'package:image_picker/image_picker.dart';

class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  final TextEditingController _promptController = TextEditingController(
    text:
        "Parkta karlı bir günü keyifle geçiren bir karakterin yer aldığı, huzurlu ve sıcak bir kış hikayesi oluştur. Nazikçe süzülen kar taneleri, ellerinden kar üflediği anlar ve dingin bir kış manzarası gibi sahneler ekle.",
  );
  final OpenAIService _openAIService = OpenAIService();
  final ImageSaveService _imageSaveService = ImageSaveService();
  GeminiImageService? _geminiImageService;

  String _selectedAspectRatio = '16:9';
  String _selectedStyle = 'Realistic';
  String _selectedModel = 'ChatGPT';
  String _selectedQuality =
      'high'; // GPT Image 1 kalite seçimi (high/low/medium)
  String _selectedSize = '1024x1024'; // GPT Image 1 boyut seçimi
  bool _isGenerating = false;
  bool _isDisposed = false;
  Uint8List? _generatedImage;
  Uint8List? _inputImage;
  String? _inputMimeType;

  @override
  void initState() {
    super.initState();
    _initializeGeminiService();
  }

  void _initializeGeminiService() {
    try {
      _geminiImageService = GeminiImageService.fromConfig();
      LoggerUtil.info('Gemini Image Service initialized successfully');
    } catch (e) {
      LoggerUtil.error('Gemini Image Service initialization failed', e);
      try {
        _geminiImageService = GeminiImageService.fromEnv();
        LoggerUtil.info('Gemini Image Service initialized from .env file');
      } catch (e2) {
        LoggerUtil.error(
          'Failed to initialize Gemini Image Service from .env file',
          e2,
        );
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _promptController.dispose();
    _openAIService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Prompt input
                    _buildPromptInput(),

                    const SizedBox(height: 12),

                    // Image upload area
                    _buildImageUploadArea(),

                    const SizedBox(height: 12),

                    // Aspect Ratio
                    _buildAspectRatioSection(),

                    const SizedBox(height: 12),

                    // Choose Style
                    _buildStyleSection(),

                    const SizedBox(height: 12),

                    // AI Model Selection
                    _buildModelSection(),

                    // Quality Selection (sadece ChatGPT seçiliyse ve görsel yüklü değilse göster)
                    if (_selectedModel == 'ChatGPT' && _inputImage == null) ...[
                      const SizedBox(height: 12),
                      _buildQualitySection(),
                    ],

                    const SizedBox(height: 20),

                    // Generate Button
                    _buildGenerateButton(),

                    const SizedBox(height: 12),

                    // Generated Image
                    if (_generatedImage != null) _buildGeneratedImage(),

                    // Processing message and other works section
                    if (_isGenerating) _buildProcessingMessage(),
                  ],
                ),
              ),
            ),

            // Bottom Navigation
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo/Icon
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF6C5CE7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.star, color: Colors.white, size: 14),
          ),

          // Title
          const Text(
            'Görsel Üretici',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          // PRO Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C5CE7), Color(0xFF9B59B6)],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: Colors.white, size: 12),
                SizedBox(width: 3),
                Text(
                  'PRO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _promptController,
        maxLines: 4,
        style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Hayal gücünüzü yazın...',
          hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildImageUploadArea() {
    return Row(
      children: [
        // Yüklenen görsel önizleme veya yükleme butonu
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
            ),
            child: _inputImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(_inputImage!, fit: BoxFit.cover),
                  )
                : const Icon(
                    Icons.image_outlined,
                    color: Colors.grey,
                    size: 24,
                  ),
          ),
        ),

        const SizedBox(width: 16),

        // Ekle butonu
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 18),
          ),
        ),

        const Spacer(),

        // Promptu Geliştir butonu (sadece Gemini seçiliyken)
        if (_selectedModel == 'Gemini' && _inputImage == null)
          GestureDetector(
            onTap: _enhancePrompt,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2D2D),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.edit, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  const Text(
                    'Promptu Geliştir',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (_selectedModel == 'Gemini' && _inputImage == null)
          const SizedBox(width: 8),

        // Beni Şaşırt butonu
        GestureDetector(
          onTap: _surpriseMe,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Beni Şaşırt',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAspectRatioSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'En/Boy Oranı',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildAspectRatioChip('16:9', _selectedAspectRatio == '16:9'),
            const SizedBox(width: 12),
            _buildAspectRatioChip('9:16', _selectedAspectRatio == '9:16'),
            const SizedBox(width: 12),
            _buildAspectRatioChip('1:1', _selectedAspectRatio == '1:1'),
            const SizedBox(width: 12),
            _buildAspectRatioChip('3:2', _selectedAspectRatio == '3:2'),
          ],
        ),
      ],
    );
  }

  Widget _buildAspectRatioChip(String ratio, bool isSelected) {
    final bool actualIsSelected = _selectedAspectRatio == ratio;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAspectRatio = ratio;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: actualIsSelected
              ? const Color(0xFF6C5CE7)
              : const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: actualIsSelected
                ? const Color(0xFF6C5CE7)
                : Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 10,
              decoration: BoxDecoration(
                border: Border.all(
                  color: actualIsSelected ? Colors.white : Colors.grey,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              ratio,
              style: TextStyle(
                color: actualIsSelected ? Colors.white : Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStyleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Stil Seçin',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          '(Opsiyonel)',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildStyleOption(
                'Gerçekçi',
                'assets/realistic.png',
                _selectedStyle == 'Gerçekçi',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStyleOption(
                '3B',
                'assets/3d.png',
                _selectedStyle == '3B',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStyleOption(
                'Anime',
                'assets/anime.png',
                _selectedStyle == 'Anime',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStyleOption(
                'Siber',
                'assets/cyber.png',
                _selectedStyle == 'Siber',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStyleOption(String title, String imagePath, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStyle = title;
        });
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF6C5CE7)
                    : Colors.grey.withOpacity(0.3),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: title == 'Realistic'
                        ? [Colors.brown.shade300, Colors.brown.shade600]
                        : title == '3D'
                        ? [Colors.orange.shade300, Colors.orange.shade600]
                        : title == 'Anime'
                        ? [Colors.green.shade300, Colors.green.shade600]
                        : [Colors.blue.shade300, Colors.blue.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 24)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              color: isSelected ? const Color(0xFF6C5CE7) : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Yapay Zekâ Modeli',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildModelChip(
                'ChatGPT',
                'GPT Image 1',
                Icons.psychology,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildModelChip(
                'Gemini',
                'Image Editor',
                Icons.auto_awesome,
              ),
            ),
          ],
        ),
        if (_selectedModel == 'ChatGPT')
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.purple.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.purple, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _inputImage == null
                        ? 'GPT Image 1 ile yeni görsel oluşturur (text-to-image)'
                        : 'GPT Image 1 ile görsel düzenleme artık desteklenmiyor. Gemini kullanın.',
                    style: const TextStyle(color: Colors.purple, fontSize: 11),
                  ),
                ),
              ],
            ),
          )
        else if (_selectedModel == 'Gemini')
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _inputImage == null
                        ? 'Gemini ile yeni görsel oluşturabilir veya prompt geliştirebilirsiniz'
                        : 'Gemini ile mevcut görselleri düzenleyebilirsiniz',
                    style: const TextStyle(color: Colors.blue, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildModelChip(
    String model,
    String description,
    IconData icon, {
    bool isDisabled = false,
  }) {
    final bool isSelected = _selectedModel == model;
    return GestureDetector(
      onTap: isDisabled
          ? null
          : () {
              setState(() {
                _selectedModel = model;
              });
            },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDisabled
              ? const Color(0xFF1A1A1A)
              : isSelected
              ? const Color(0xFF6C5CE7)
              : const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDisabled
                ? Colors.grey.withOpacity(0.2)
                : isSelected
                ? const Color(0xFF6C5CE7)
                : Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isDisabled
                  ? Colors.grey.withOpacity(0.5)
                  : isSelected
                  ? Colors.white
                  : Colors.grey[400],
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              model,
              style: TextStyle(
                color: isDisabled
                    ? Colors.grey.withOpacity(0.6)
                    : isSelected
                    ? Colors.white
                    : Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDisabled
                    ? Colors.grey.withOpacity(0.4)
                    : isSelected
                    ? Colors.white70
                    : Colors.grey[500],
                fontSize: 10,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQualitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kalite Seçimi',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        // Boyut Seçimi
        const Text(
          'Boyut',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildSizeChip(
                'Kare',
                '1024x1024',
                _selectedSize == '1024x1024',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSizeChip(
                'Yatay',
                '1792x1024',
                _selectedSize == '1792x1024',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSizeChip(
                'Dikey',
                '1024x1792',
                _selectedSize == '1024x1792',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Kalite Seçimi
        const Text(
          'Kalite',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildQualityChip(
                'Düşük',
                'low',
                'Hızlı',
                _selectedQuality == 'low',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildQualityChip(
                'Orta',
                'medium',
                'Dengeli',
                _selectedQuality == 'medium',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildQualityChip(
                'Yüksek',
                'high',
                'Premium',
                _selectedQuality == 'high',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.orange.withOpacity(0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange, size: 16),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'GPT Image 1 hem boyut hem kalite parametrelerini destekler. Boyut ve kalite arttıkça maliyet artar.',
                  style: TextStyle(color: Colors.orange, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQualityChip(
    String title,
    String resolution,
    String description,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedQuality = resolution;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C5CE7) : const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6C5CE7)
                : Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[400],
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              resolution,
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.grey[500],
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              description,
              style: TextStyle(
                color: isSelected ? Colors.white60 : Colors.grey[600],
                fontSize: 10,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSizeChip(String title, String size, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSize = size;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C5CE7) : const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6C5CE7)
                : Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[400],
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              size,
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.grey[500],
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateButton() {
    String buttonText = 'Oluştur';
    IconData buttonIcon = Icons.auto_awesome;

    if (_selectedModel == 'Gemini') {
      if (_inputImage != null) {
        buttonText = _isGenerating ? 'Düzenleniyor...' : 'Gemini ile Düzenle';
        buttonIcon = Icons.auto_fix_high;
      } else {
        buttonText = _isGenerating ? 'Oluşturuluyor...' : 'Gemini ile Oluştur';
        buttonIcon = Icons.auto_awesome;
      }
    } else {
      // ChatGPT için - sadece text-to-image
      if (_inputImage != null) {
        buttonText = 'Görsel Düzenleme Desteklenmiyor';
        buttonIcon = Icons.block;
      } else {
        buttonText = _isGenerating
            ? 'Oluşturuluyor...'
            : 'GPT Image 1 ile Oluştur';
        buttonIcon = Icons.auto_awesome;
      }
    }

    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton.icon(
        onPressed: _isGenerating
            ? null
            : (_selectedModel == 'ChatGPT' && _inputImage != null)
            ? null // ChatGPT ile görsel düzenleme devre dışı
            : () {
                // Normal generate işlemi
                _generateImage();
              },
        icon: _isGenerating
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Icon(buttonIcon, color: Colors.white, size: 18),
        label: Text(
          buttonText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: (_selectedModel == 'ChatGPT' && _inputImage != null)
              ? Colors.grey
              : const Color(0xFF6C5CE7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneratedImage() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            color: const Color(0xFF2D2D2D),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(_generatedImage!, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _saveImage(_generatedImage!),
            icon: const Icon(Icons.download),
            label: const Text('Save to Gallery'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF6C5CE7).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Ana mesaj
          Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Color(0xFF6C5CE7),
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _selectedModel == 'ChatGPT'
                      ? 'Görseliniz oluşturuluyor...'
                      : 'Görseliniz düzenleniyor...',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Alt mesaj
          Text(
            'Diğer eserleri görebilirsiniz',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),

          // Diğer eserler bölümü (örnek görseller)
          _buildOtherWorksPreview(),
        ],
      ),
    );
  }

  Widget _buildOtherWorksPreview() {
    // Örnek eserler - gerçek uygulamada API'den gelecek
    final sampleWorks = [
      {'title': 'Fantastik Şehir', 'style': '3B'},
      {'title': 'Doğa Manzarası', 'style': 'Gerçekçi'},
      {'title': 'Anime Karakter', 'style': 'Anime'},
      {'title': 'Siber Dünya', 'style': 'Siber'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popüler Eserler',
          style: TextStyle(
            color: Colors.grey[300],
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: sampleWorks.length,
            itemBuilder: (context, index) {
              final work = sampleWorks[index];
              return Container(
                width: 80,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getStyleColor(work['style']!),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.image,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      work['title']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getStyleColor(String style) {
    switch (style) {
      case 'Gerçekçi':
        return Colors.brown.shade400;
      case '3B':
        return Colors.orange.shade400;
      case 'Anime':
        return Colors.green.shade400;
      case 'Siber':
        return Colors.blue.shade400;
      default:
        return Colors.purple.shade400;
    }
  }

  Future<void> _saveImage(Uint8List imageData) async {
    try {
      final success = await _imageSaveService.saveToGallery(
        imageData: imageData,
        fileName: 'ai_generated_${DateTime.now().millisecondsSinceEpoch}.png',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'Görsel galeriye kaydedildi!' : 'Görsel kaydedilemedi',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      LoggerUtil.error('Save image error', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    if (_isDisposed) return;

    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (mounted && !_isDisposed) {
        setState(() {
          _inputImage = bytes;
          final lower = file.name.toLowerCase();
          if (lower.endsWith('.png')) {
            _inputMimeType = 'image/png';
          } else if (lower.endsWith('.webp')) {
            _inputMimeType = 'image/webp';
          } else if (lower.endsWith('.gif')) {
            _inputMimeType = 'image/gif';
          } else {
            _inputMimeType = 'image/jpeg';
          }
        });

        LoggerUtil.info('Image loaded with mime type: $_inputMimeType');
      }
    } catch (e) {
      LoggerUtil.error('Image picking error', e);
      if (mounted && !_isDisposed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Görsel yüklenemedi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _generateImage() async {
    if (_isDisposed) return;

    if (_promptController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lütfen bir prompt girin'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (mounted && !_isDisposed) {
      setState(() {
        _isGenerating = true;
      });
    }

    // Bildirim gönder - işlem başladı
    if (_inputImage != null) {
      await NotificationService.showImageEditingStarted(
        model: _selectedModel,
        prompt: _promptController.text.trim(),
      );
    } else {
      await NotificationService.showImageGenerationStarted(
        model: _selectedModel,
        prompt: _promptController.text.trim(),
      );
    }

    try {
      if (_inputImage != null) {
        LoggerUtil.info(
          'Image-to-image with model: $_selectedModel, aspect ratio: $_selectedAspectRatio',
        );
      } else {
        LoggerUtil.info(
          'Text-to-image with model: $_selectedModel, aspect ratio: $_selectedAspectRatio, size: $_selectedSize, quality: $_selectedQuality',
        );
      }

      Uint8List? imageData;

      if (_selectedModel == 'ChatGPT') {
        // ChatGPT sadece text-to-image için kullanılır
        if (_inputImage != null) {
          throw Exception(
            'ChatGPT ile görsel düzenleme artık desteklenmiyor. Lütfen Gemini modelini kullanın.',
          );
        } else {
          // GPT Image 1 ile görsel oluşturma
          imageData = await _openAIService.generateImage(
            prompt: _promptController.text.trim(),
            style: _selectedStyle,
            size: _selectedSize, // Seçilen boyutu kullan
            quality: _selectedQuality, // Seçilen kaliteyi kullan
          );
        }
      } else if (_selectedModel == 'Gemini') {
        if (_geminiImageService == null) {
          throw Exception(
            'Gemini servisi başlatılamadı. API anahtarını kontrol edin.',
          );
        }

        if (_inputImage != null) {
          // Gemini ile görsel düzenleme
          imageData = await _geminiImageService!.editImage(
            imageBytes: _inputImage!,
            editPrompt:
                '${_selectedStyle} tarzında: ${_promptController.text.trim()}',
            inputMimeType: _inputMimeType ?? 'image/jpeg',
            relaxSafety: true,
          );
        } else {
          // Gemini ile görsel üretimi
          imageData = await _geminiImageService!.generateImage(
            prompt:
                '${_selectedStyle} tarzında: ${_promptController.text.trim()}',
            relaxSafety: true,
          );
        }
      }

      if (imageData != null && mounted && !_isDisposed) {
        setState(() {
          _generatedImage = imageData;
        });

        // Başarı bildirimi gönder
        if (_inputImage != null) {
          await NotificationService.showImageEditingCompleted(
            model: _selectedModel,
            success: true,
          );
        } else {
          await NotificationService.showImageGenerationCompleted(
            model: _selectedModel,
            success: true,
          );
        }

        if (mounted && !_isDisposed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '$_selectedModel ile görsel başarıyla oluşturuldu!',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      LoggerUtil.error('Image generation error', e);

      // Hata bildirimi gönder
      if (_inputImage != null) {
        await NotificationService.showImageEditingCompleted(
          model: _selectedModel,
          success: false,
          errorMessage: e.toString(),
        );
      } else {
        await NotificationService.showImageGenerationCompleted(
          model: _selectedModel,
          success: false,
          errorMessage: e.toString(),
        );
      }

      if (mounted && !_isDisposed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata ($_selectedModel): $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted && !_isDisposed) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  void _surpriseMe() async {
    if (_isDisposed) return;

    // Rastgele prompt seçimi
    final surprisePrompts = [
      "Büyülü bir sualtı şehri, parlayan mercan resifleri ile dolu",
      "Buharlı punk tarzında bulutların arasında süzülen uçan makine",
      "Alacakaranlıkta karlı ormanda sıcak bir kulübe",
      "Yağmurda yansıyan neon ışıkları olan fütüristik şehir manzarası",
      "Vahşi çiçekler ve kelebeklerle dolu huzurlu bir çayır",
      "Altın hazine yığını üzerinde uyuyan antik bir ejder",
      "Gökyüzünde şelaleler olan yüzen ada",
      "Holografik işaretlerle dolu siberpunk sokak pazarı",
      "Kiraz çiçekleri olan huzurlu bir Japon bahçesi",
      "Renkli bulutsu yörüngesinde dönen uzay istasyonu",
      "Gün batımında altın ışıklarla aydınlatılmış dağ manzarası",
      "Buz kristalleri ve kar taneleri ile süslenmiş kış sarayı",
      "Tropik ormanda gizli bir şelale ve egzotik kuşlar",
      "Uzayda yüzen dev kristal şehir",
      "Ortaçağ kalesi ve etrafında uçan ejderler",
      "Deniz feneri ve fırtınalı deniz manzarası",
      "Büyülü ormanda ışık saçan ağaçlar ve periler",
      "Çöl vahası ve palmiye ağaçları",
      "Buzul gölü ve etrafında yükselen dağlar",
      "Gece gökyüzünde dans eden aurora borealis",
    ];

    final randomPrompt =
        surprisePrompts[DateTime.now().millisecond % surprisePrompts.length];
    _promptController.text = randomPrompt;

    if (mounted && !_isDisposed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Surprise prompt eklendi! Oluşturmaya hazır.'),
          backgroundColor: Color(0xFF6C5CE7),
        ),
      );
    }
  }

  Future<void> _enhancePrompt() async {
    if (_isDisposed) return;

    if (_geminiImageService == null) {
      if (mounted && !_isDisposed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gemini servisi başlatılamadı'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      if (mounted && !_isDisposed) {
        setState(() {
          _isGenerating = true;
        });
      }

      // Prompt geliştir
      final enhancedPrompt = await _enhancePromptWithGemini(
        _promptController.text.trim(),
      );

      if (enhancedPrompt != null && mounted && !_isDisposed) {
        _promptController.text = enhancedPrompt;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Prompt başarıyla geliştirildi!'),
            backgroundColor: Color(0xFF6C5CE7),
          ),
        );
      }
    } catch (e) {
      if (mounted && !_isDisposed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Prompt geliştirme hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted && !_isDisposed) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<String?> _enhancePromptWithGemini(String originalPrompt) async {
    if (_geminiImageService == null) return null;

    try {
      // Gemini servisini metin üretimi için kullanacağız
      // Bu geçici bir çözüm - normalde ayrı bir Gemini text service olmalı

      // Burada normalde Gemini text API'sini çağırırdık
      // Şimdilik basit bir geliştirme yapalım
      if (originalPrompt.isEmpty) {
        return "Detaylı, yüksek kaliteli dijital sanat eseri, canlı renkler ve profesyonel kompozisyon ile";
      }

      return "$originalPrompt, yüksek detaylı, profesyonel dijital sanat, canlı renkler, mükemmel ışıklandırma, başyapıt kalitesinde";
    } catch (e) {
      LoggerUtil.error('Prompt enhancement error', e);
      return null;
    }
  }
}
