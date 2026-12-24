import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../constants/api_endpoints.dart';
import '../storage/session_storage.dart';
import 'fcm_service.dart';

/// Layanan terpusat untuk manajemen siklus hidup sesi autentikasi
/// (validasi token ke server & pencabutan token Sanctum saat logout).
class AuthSessionService {
  static Dio _createDio({String? token}) {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 6),
        headers: {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  /// Memvalidasi apakah token sesi yang tersimpan masih aktif di server.
  /// - Mengembalikan `false` jika token kosong atau server membalas HTTP 401.
  /// - Mengembalikan `true` jika token valid atau saat perangkat sedang offline/timeout.
  static Future<bool> isSessionTokenValid(String? token) async {
    if (token == null || token.trim().isEmpty) {
      return false;
    }

    try {
      final dio = _createDio(token: token);
      final response = await dio.get(ApiEndpoints.me);
      return response.statusCode == 200;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        return false;
      }
      // Jangan memaksa logout jika hanya gangguan jaringan sementara
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Logout penuh: cabut FCM token, cabut token Sanctum di server, lalu hapus sesi lokal.
  static Future<void> logout() async {
    final session = await SessionStorage.getSession();
    final token = session?.token;

    try {
      await FcmService.instance.unregisterTokenWithBackend();
    } catch (_) {}

    if (token != null && token.trim().isNotEmpty) {
      try {
        final dio = _createDio(token: token);
        await dio.post(ApiEndpoints.logout);
      } catch (_) {
        // Tetap bersihkan sesi lokal walau server sedang tidak terjangkau
      }
    }

    await SessionStorage.clearSession();
  }
}
