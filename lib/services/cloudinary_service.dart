import 'dart:io';
import 'dart:typed_data';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;

class CloudinaryService {
  // TODO: Replace with your real Cloudinary details or load from a secure source.
  static const String cloudName = 'deues39ot';
  static const String unsignedUploadPreset = 'flutter_uploads';

  static final CloudinaryPublic _cloudinary = CloudinaryPublic(
    cloudName,
    unsignedUploadPreset,
    cache: false,
  );

  static bool get isConfigured =>
      cloudName != 'your_cloud_name' && unsignedUploadPreset != 'your_unsigned_preset';

  /// Upload an image file to Cloudinary and return the secure URL, or null on error.
  static Future<String?> uploadImage(File imageFile) async {
    try {
      if (!isConfigured) {
        // Misconfiguration guard to avoid hanging UI
        throw Exception('Cloudinary is not configured. Set cloudName and unsignedUploadPreset.');
      }
      final response = await _cloudinary
          .uploadFile(
            CloudinaryFile.fromFile(
              imageFile.path,
              resourceType: CloudinaryResourceType.Image,
            ),
          )
          .timeout(const Duration(seconds: 30), onTimeout: () {
        if (kDebugMode) {
          debugPrint('⏱️ Cloudinary upload timed out');
        }
        throw Exception('Upload timed out');
      });
      return response.secureUrl;
    } on CloudinaryException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Cloudinary upload error: ${e.message}');
        debugPrint('Details: ${e.request?.toString()}');
      }
      return null;
    } catch (e) {
      // Catch any other errors (network, file, etc.)
      if (kDebugMode) {
        debugPrint('❌ Upload failed: $e');
      }
      return null;
    }
  }

  /// Upload raw bytes to Cloudinary (useful for camera bytes) and return secure URL.
  /// The cloudinary_public 0.23.x package doesn't expose a fromBytes helper, so we
  /// write to a temporary file and use fromFile.
  static Future<String?> uploadBytes(Uint8List bytes) async {
    try {
      if (!isConfigured) {
        throw Exception('Cloudinary is not configured.');
      }
      // Web: use direct HTTP multipart to Cloudinary unsigned upload endpoint
      if (kIsWeb) {
        final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
        final request = http.MultipartRequest('POST', uri)
          ..fields['upload_preset'] = unsignedUploadPreset;
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: 'after.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );
        final streamed = await request.send().timeout(const Duration(seconds: 30));
        final resp = await http.Response.fromStream(streamed);
        if (resp.statusCode >= 200 && resp.statusCode < 300) {
          final body = resp.body;
          // Minimal parse without json import to keep dependencies small
          // Extract secure_url via a simple regex
          final match = RegExp(r'"secure_url"\s*:\s*"([^"]+)"').firstMatch(body);
          if (match != null) {
            return match.group(1);
          }
          throw Exception('Upload ok but secure_url missing');
        } else {
          if (kDebugMode) {
            debugPrint('❌ Cloudinary web upload failed: ${resp.statusCode} ${resp.body}');
          }
          return null;
        }
      }
      final tmpDir = await Directory.systemTemp.createTemp('cn_after_');
      final tmpFile = File('${tmpDir.path}/after.jpg');
      await tmpFile.writeAsBytes(bytes, flush: true);

      final response = await _cloudinary
          .uploadFile(
            CloudinaryFile.fromFile(
              tmpFile.path,
              resourceType: CloudinaryResourceType.Image,
            ),
          )
          .timeout(const Duration(seconds: 30), onTimeout: () {
        if (kDebugMode) debugPrint('⏱️ Cloudinary upload (bytes->file) timed out');
        throw Exception('Upload timed out');
      });
      // cleanup best-effort
      try { await tmpFile.delete(); await tmpDir.delete(); } catch (_) {}
      return response.secureUrl;
    } on CloudinaryException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Cloudinary upload (bytes->file) error: ${e.message}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Upload (bytes->file) failed: $e');
      return null;
    }
  }
}
