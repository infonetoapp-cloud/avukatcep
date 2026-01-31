import 'dart:io';
import 'dart:ui' show Rect;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// OCR (Optik Karakter Tanıma) Servisi
/// Google ML Kit kullanarak on-device text recognition
class OcrService {
  static final OcrService _instance = OcrService._internal();
  factory OcrService() => _instance;
  OcrService._internal();

  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );
  
  final ImagePicker _imagePicker = ImagePicker();

  /// Kameradan fotoğraf çek ve OCR uygula
  Future<OcrResult?> scanFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );
      
      if (image == null) return null;
      
      return await _processImage(File(image.path));
    } catch (e) {
      debugPrint('OCR Camera Error: $e');
      return OcrResult.error('Kamera hatası: $e');
    }
  }

  /// Galeriden fotoğraf seç ve OCR uygula
  Future<OcrResult?> scanFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (image == null) return null;
      
      return await _processImage(File(image.path));
    } catch (e) {
      debugPrint('OCR Gallery Error: $e');
      return OcrResult.error('Galeri hatası: $e');
    }
  }

  /// Çoklu fotoğraf seç ve OCR uygula
  Future<List<OcrResult>> scanMultipleFromGallery() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
      );
      
      if (images.isEmpty) return [];
      
      final results = <OcrResult>[];
      for (final image in images) {
        final result = await _processImage(File(image.path));
        if (result != null) {
          results.add(result);
        }
      }
      
      return results;
    } catch (e) {
      debugPrint('OCR Multiple Gallery Error: $e');
      return [OcrResult.error('Galeri hatası: $e')];
    }
  }

  /// Dosyadan OCR uygula
  Future<OcrResult?> scanFromFile(File file) async {
    try {
      return await _processImage(file);
    } catch (e) {
      debugPrint('OCR File Error: $e');
      return OcrResult.error('Dosya hatası: $e');
    }
  }

  /// Görüntüyü işle ve metin çıkar
  Future<OcrResult?> _processImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      
      // Görüntüyü uygulama dizinine kaydet
      final savedPath = await _saveImage(imageFile);
      
      // Metin bloklarını analiz et
      final blocks = <OcrTextBlock>[];
      for (final block in recognizedText.blocks) {
        blocks.add(OcrTextBlock(
          text: block.text,
          boundingBox: block.boundingBox,
          lines: block.lines.map((l) => l.text).toList(),
          confidence: block.lines.isNotEmpty 
              ? block.lines.first.confidence ?? 0.0 
              : 0.0,
        ));
      }
      
      return OcrResult.success(
        text: recognizedText.text,
        blocks: blocks,
        imagePath: savedPath,
        originalPath: imageFile.path,
      );
    } catch (e) {
      debugPrint('OCR Process Error: $e');
      return OcrResult.error('OCR işlemi başarısız: $e');
    }
  }

  /// Görüntüyü uygulama dizinine kaydet
  Future<String> _saveImage(File imageFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final documentsDir = Directory(p.join(appDir.path, 'documents'));
    
    if (!await documentsDir.exists()) {
      await documentsDir.create(recursive: true);
    }
    
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(imageFile.path)}';
    final savedPath = p.join(documentsDir.path, fileName);
    
    await imageFile.copy(savedPath);
    return savedPath;
  }

  /// Servisi kapat
  void dispose() {
    _textRecognizer.close();
  }
}

/// OCR Sonuç sınıfı
class OcrResult {
  final bool isSuccess;
  final String? text;
  final List<OcrTextBlock>? blocks;
  final String? imagePath;
  final String? originalPath;
  final String? error;

  OcrResult._({
    required this.isSuccess,
    this.text,
    this.blocks,
    this.imagePath,
    this.originalPath,
    this.error,
  });

  factory OcrResult.success({
    required String text,
    required List<OcrTextBlock> blocks,
    required String imagePath,
    required String originalPath,
  }) {
    return OcrResult._(
      isSuccess: true,
      text: text,
      blocks: blocks,
      imagePath: imagePath,
      originalPath: originalPath,
    );
  }

  factory OcrResult.error(String error) {
    return OcrResult._(
      isSuccess: false,
      error: error,
    );
  }

  /// Hata mı?
  bool get isError => !isSuccess;

  /// Metin boş mu?
  bool get hasText => text != null && text!.isNotEmpty;

  /// Toplam kelime sayısı
  int get wordCount => text?.split(RegExp(r'\s+')).length ?? 0;

  /// Toplam karakter sayısı
  int get charCount => text?.length ?? 0;
}

/// OCR Metin Bloğu
class OcrTextBlock {
  final String text;
  final Rect boundingBox;
  final List<String> lines;
  final double confidence;

  OcrTextBlock({
    required this.text,
    required this.boundingBox,
    required this.lines,
    required this.confidence,
  });
}

/// OcrService Provider
final ocrServiceProvider = Provider<OcrService>((ref) {
  final service = OcrService();
  ref.onDispose(() => service.dispose());
  return service;
});
