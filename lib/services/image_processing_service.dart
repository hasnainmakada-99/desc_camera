import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ImageProcessingService {
  Future<Uint8List> addNoteToImage({
    required Uint8List imageBytes,
    required String note,
  }) async {
    try {
      // Decode image using Flutter's codec (faster and more reliable)
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final uiImage = frame.image;

      // Create canvas to draw on
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final paint = Paint();

      // Draw original image
      canvas.drawImage(uiImage, Offset.zero, paint);

      // Calculate text dimensions with enhanced styling
      final sanitizedNote = note.trim().isEmpty ? 'Note' : note.trim();
      final maxWidth = uiImage.width.toDouble() * 0.88;

      // Larger font size - increased from 4.5% to 6.5% of image width
      final fontSize = (uiImage.width * 0.065).clamp(28.0, 72.0);

      final textPainter = TextPainter(
        text: TextSpan(
          text: sanitizedNote,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            height: 1.4,
            fontWeight: FontWeight.bold, // Changed from w600 to bold
            letterSpacing: 0.5, // Added letter spacing for better readability
            fontFamily: 'Roboto', // Use Roboto for clean, modern look
            shadows: [
              // Enhanced shadow for better contrast
              const Shadow(
                offset: Offset(2, 2),
                blurRadius: 6,
                color: Colors.black87,
              ),
              const Shadow(
                offset: Offset(-1, -1),
                blurRadius: 4,
                color: Colors.black54,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: null,
      );
      textPainter.layout(maxWidth: maxWidth);

      // Draw background box with enhanced padding
      const padding = 28.0; // Increased from 24.0
      const margin = 20.0;
      final backgroundWidth = (textPainter.width + padding * 2).clamp(
        0.0,
        uiImage.width.toDouble(),
      );
      final backgroundHeight = (textPainter.height + padding * 2).clamp(
        0.0,
        uiImage.height.toDouble() * 0.6,
      );

      final boxLeft = ((uiImage.width - backgroundWidth) / 2).clamp(
        margin,
        uiImage.width - backgroundWidth - margin,
      );
      final boxTop = (uiImage.height - backgroundHeight - margin).clamp(
        margin,
        uiImage.height.toDouble(),
      );

      final rect = Rect.fromLTWH(
        boxLeft,
        boxTop,
        backgroundWidth,
        backgroundHeight,
      );

      // Draw background with better opacity and rounded corners
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          const Radius.circular(20),
        ), // Increased from 16
        Paint()
          ..color = Colors.black.withOpacity(
            0.75,
          ), // Increased from 0.7 for better contrast
      );

      // Draw text
      final textOffset = Offset(boxLeft + padding, boxTop + padding);
      textPainter.paint(canvas, textOffset);

      // Convert to image
      final picture = recorder.endRecording();
      final annotated = await picture.toImage(uiImage.width, uiImage.height);
      final byteData = await annotated.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Failed to convert image to bytes');
      }

      // Convert PNG to JPEG for smaller file size
      final pngBytes = byteData.buffer.asUint8List();
      final decoded = img.decodeImage(pngBytes);

      if (decoded == null) {
        throw Exception('Failed to decode PNG image');
      }

      // Apply orientation correction and encode to JPEG
      final oriented = img.bakeOrientation(decoded);
      final jpgBytes = img.encodeJpg(oriented, quality: 95);

      return Uint8List.fromList(jpgBytes);
    } catch (e) {
      throw Exception('Image processing failed: $e');
    }
  }

  String sanitizeFileName(String note) {
    final sanitized = note
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]+'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .trim();
    return sanitized.isEmpty ? 'photo' : sanitized;
  }

  String generateFileName(String note, DateTime timestamp) {
    final sanitized = sanitizeFileName(note);
    final dateStr = timestamp
        .toIso8601String()
        .replaceAll(RegExp(r'[:.\-]'), '')
        .split('T')
        .join('_')
        .substring(0, 15);
    return '${sanitized}_$dateStr.jpg';
  }

  Future<File> saveAnnotatedImage({
    required Uint8List imageBytes,
    required String filePath,
  }) async {
    final file = File(filePath);
    await file.writeAsBytes(imageBytes, flush: true);
    return file;
  }
}
