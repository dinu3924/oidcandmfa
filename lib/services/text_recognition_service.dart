import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

class TextRecognitionService {
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  /// Accepts a Base64 image and returns extracted text.
  Future<String> recognizeBase64Image(String base64String) async {
    File? imageFile;

    try {
      // 1. Remove Base64 data URL prefix if present.
      String cleanBase64 = base64String.trim();

      if (cleanBase64.startsWith('data:')) {
        final commaIndex = cleanBase64.indexOf(',');

        if (commaIndex == -1) {
          throw const FormatException('Invalid Base64 image format');
        }

        cleanBase64 = cleanBase64.substring(commaIndex + 1);
      }

      // 2. Remove whitespace and decode Base64.
      cleanBase64 = cleanBase64.replaceAll(RegExp(r'\s+'), '');

      final imageBytes = base64Decode(cleanBase64);

      if (imageBytes.isEmpty) {
        throw const FormatException('Image data is empty');
      }

      // 3. Get temporary directory.
      final directory = await getTemporaryDirectory();

      // 4. Create a temporary image file.
      final extension = _getImageExtension(imageBytes);

      final fileName =
          'ocr_${DateTime.now().microsecondsSinceEpoch}.$extension';

      imageFile = File('${directory.path}/$fileName');

      await imageFile.writeAsBytes(imageBytes, flush: true);

      // 5. Convert file into InputImage.
      final inputImage = InputImage.fromFilePath(imageFile.path);

      // 6. Perform text recognition.
      final RecognizedText recognizedText = await _textRecognizer.processImage(
        inputImage,
      );

      // 7. Return extracted text.
      return recognizedText.text;
    } catch (e) {
      debugPrint('Text recognition failed: $e');
      rethrow;
    } finally {
      // 8. Delete temporary image.
      if (imageFile != null && await imageFile.exists()) {
        await imageFile.delete();
      }
    }
  }

  /// Identifies common image formats from their file signatures.
  String _getImageExtension(Uint8List bytes) {
    // PNG
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }

    // JPEG
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }

    // WebP
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'webp';
    }

    // Default to JPEG.
    return 'jpg';
  }

  /// Release ML Kit resources when no longer needed.
  Future<void> dispose() async {
    await _textRecognizer.close();
  }

  Future<void> testOCR(String base64Image) async {
    try {
      final textService = TextRecognitionService();

      final extractedText = await textService.recognizeBase64Image(base64Image);

      debugPrint('Extracted Text:');
      debugPrint(extractedText);
    } catch (e) {
      debugPrint('OCR Error: $e');
    } finally {}
  }
}
