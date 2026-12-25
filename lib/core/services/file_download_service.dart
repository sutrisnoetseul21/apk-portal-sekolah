import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'fcm_service.dart';

/// Hasil penyimpanan berkas ke penyimpanan perangkat (Downloads / Pictures).
class SavedFileResult {
  final String uri;
  final String fileName;
  final String mimeType;
  final String location;

  const SavedFileResult({
    required this.uri,
    required this.fileName,
    required this.mimeType,
    required this.location,
  });
}

/// Service native Android MediaStore (API 29+) & FileProvider (API <=28)
/// untuk menyimpan berkas langsung ke folder Download / Pictures,
/// memicu notifikasi selesai yang bisa diklik, dan membuka berkas langsung di Viewer.
class FileDownloadService {
  FileDownloadService._();

  static const MethodChannel _channel =
      MethodChannel('id.haflaitsolution.portal/file_download');

  /// Menyimpan bytes berkas ke penyimpanan publik perangkat dan menampilkan notifikasi selesai.
  static Future<SavedFileResult> saveToDownloads({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subDir,
    bool showNotification = true,
    String? notificationTitle,
  }) async {
    final cleanName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

    SavedFileResult result;
    if (Platform.isAndroid) {
      final dynamic raw = await _channel.invokeMethod('saveToDownloads', {
        'bytes': bytes,
        'fileName': cleanName,
        'mimeType': mimeType,
        'subDir': subDir,
      });

      if (raw is Map) {
        result = SavedFileResult(
          uri: raw['uri']?.toString() ?? '',
          fileName: raw['fileName']?.toString() ?? cleanName,
          mimeType: raw['mimeType']?.toString() ?? mimeType,
          location: raw['location']?.toString() ?? 'Download',
        );
      } else {
        throw Exception('Respons penyimpanan native tidak valid.');
      }
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$cleanName');
      await file.writeAsBytes(bytes, flush: true);
      result = SavedFileResult(
        uri: file.uri.toString(),
        fileName: cleanName,
        mimeType: mimeType,
        location: file.path,
      );
    }

    if (showNotification && result.uri.isNotEmpty) {
      try {
        await FcmService.instance.showDownloadNotification(
          title: notificationTitle ?? 'Unduhan Selesai',
          fileName: result.fileName,
          uri: result.uri,
          mimeType: result.mimeType,
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('FileDownloadService: Gagal menampilkan notifikasi unduhan: $e');
        }
      }
    }

    return result;
  }

  /// Membuka berkas dari content:// URI (atau file:// URI) menggunakan aplikasi Viewer bawaan.
  static Future<bool> openFileUri({
    required String uri,
    required String mimeType,
  }) async {
    if (!Platform.isAndroid) return false;
    try {
      final dynamic res = await _channel.invokeMethod('openFileUri', {
        'uri': uri,
        'mimeType': mimeType,
      });
      return res == true;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('FileDownloadService: Gagal membuka berkas: ${e.code} - ${e.message}');
      }
      rethrow;
    }
  }
}
