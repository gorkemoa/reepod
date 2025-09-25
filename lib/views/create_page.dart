import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../services/openai_service.dart';
import '../services/gemini_image_service.dart';
import '../services/image_save_service.dart';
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

                    // Quality Selection (sadece ChatGPT seçiliyse göster)
                    if (_selectedModel == 'ChatGPT') ...[
                      const SizedBox(height: 12),
                      _buildQualitySection(),
                    ],

                    const SizedBox(height: 20),

                    // Generate Button
                    _buildGenerateButton(),

                    const SizedBox(height: 12),

                    // Generated Image
                    if (_generatedImage != null) _buildGeneratedImage(),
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
                  _selectedModel == 'Gemini' ? 'Geliştir' : 'Beni Şaşırt',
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
                'OpenAI GPT Image 1',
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
        if (_selectedModel == 'Gemini')
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 16),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Gemini ile mevcut görselleri düzenleyebilir veya prompt geliştirebilirsiniz',
                    style: TextStyle(color: Colors.blue, fontSize: 11),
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
        buttonText = _isGenerating ? 'Düzenleniyor...' : 'AI ile Düzenle';
        buttonIcon = Icons.auto_fix_high;
      } else {
        buttonText = _isGenerating ? 'Geliştiriliyor...' : 'Promptu Geliştir';
        buttonIcon = Icons.edit;
      }
    } else {
      buttonText = _isGenerating ? 'Oluşturuluyor...' : 'Oluştur';
      buttonIcon = Icons.auto_awesome;
    }

    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton.icon(
        onPressed: _isGenerating
            ? null
            : () {
                if (_selectedModel == 'Gemini' && _inputImage == null) {
                  // Gemini seçili ama görsel yok - prompt geliştirme yap
                  _surpriseMe();
                } else {
                  // Normal generate işlemi
                  _generateImage();
                }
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
          backgroundColor: const Color(0xFF6C5CE7),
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
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (mounted) {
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
      if (mounted) {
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
    if (_promptController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen bir prompt girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (mounted) {
      setState(() {
        _isGenerating = true;
      });
    }

    try {
      LoggerUtil.info(
        'Generating image with model: $_selectedModel, aspect ratio: $_selectedAspectRatio, size: $_selectedSize, quality: $_selectedQuality',
      );

      Uint8List? imageData;

      if (_selectedModel == 'ChatGPT') {
        // OpenAI GPT Image 1 kullan
        imageData = await _openAIService.generateImage(
          prompt: _promptController.text.trim(),
          style: _selectedStyle,
          size: _selectedSize, // Seçilen boyutu kullan
          quality: _selectedQuality, // Seçilen kaliteyi kullan
        );
      } else if (_selectedModel == 'Gemini') {
        // Gemini ile görsel düzenleme
        if (_inputImage == null) {
          throw Exception(
            'Gemini ile görsel oluşturmak için önce bir görsel yüklemelisiniz. Görsel düzenleme modunda çalışır.',
          );
        }

        if (_geminiImageService == null) {
          throw Exception(
            'Gemini servisi başlatılamadı. API anahtarını kontrol edin.',
          );
        }

        // Mevcut görseli Gemini ile düzenle
        imageData = await _geminiImageService!.editImage(
          imageBytes: _inputImage!,
          editPrompt:
              '${_selectedStyle} tarzında: ${_promptController.text.trim()}',
          inputMimeType: _inputMimeType ?? 'image/jpeg',
          relaxSafety: true,
        );
      }

      if (imageData != null && mounted) {
        setState(() {
          _generatedImage = imageData;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$_selectedModel ile görsel başarıyla oluşturuldu!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      LoggerUtil.error('Image generation error', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata ($_selectedModel): $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  void _surpriseMe() async {
    if (_selectedModel == 'Gemini' && _geminiImageService != null) {
      // Gemini ile prompt geliştirme
      try {
        setState(() {
          _isGenerating = true;
        });

        final enhancedPrompt = await _enhancePromptWithGemini(
          _promptController.text.trim(),
        );
        if (enhancedPrompt != null) {
          _promptController.text = enhancedPrompt;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gemini ile prompt geliştirildi!'),
              backgroundColor: Color(0xFF6C5CE7),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Prompt geliştirme hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isGenerating = false;
        });
      }
    } else {
      // Rastgele prompt seçimi
      final surprisePrompts = [
        "A magical underwater city with glowing coral reefs",
        "A steampunk flying machine soaring through clouds",
        "A cozy cabin in a snowy forest at twilight",
        "A futuristic cityscape with neon lights reflecting in rain",
        "A peaceful meadow with wildflowers and butterflies",
        "An ancient dragon sleeping on a pile of golden treasure",
        "A floating island in the sky with waterfalls",
        "A cyberpunk street market with holographic signs",
        "A serene Japanese garden with cherry blossoms",
        "A space station orbiting a colorful nebula",
      ];

      final randomPrompt =
          surprisePrompts[DateTime.now().millisecond % surprisePrompts.length];
      _promptController.text = randomPrompt;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Surprise prompt eklendi! Oluşturmaya hazır.'),
          backgroundColor: Color(0xFF6C5CE7),
        ),
      );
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
        return "A detailed, high-quality digital artwork with vibrant colors and professional composition";
      }

      return "$originalPrompt, highly detailed, professional digital art, vibrant colors, perfect lighting, masterpiece quality";
    } catch (e) {
      LoggerUtil.error('Prompt enhancement error', e);
      return null;
    }
  }
}
