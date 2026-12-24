/// Konfigurasi Utama Aplikasi Mobile
///
/// Nilai konstanta di bawah ini diinjeksi saat build APK (Beda Sekolah Beda APK).
/// Contoh: flutter build apk --dart-define=BASE_URL="https://smpn1sampang.sch.id/api/v1"
class AppConfig {
  /// Base URL API Laravel Backend
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://smpn3kedungreja.sch.id/api/v1',
  );

  /// Nama Aplikasi yang ditampilkan di UI
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Portal SMPN3 Kedungreja',
  );

  /// Kode Unik / NPSN Sekolah
  static const String schoolCode = String.fromEnvironment(
    'SCHOOL_CODE',
    defaultValue: '20331747',
  );

  /// Warna Primer Sekolah (Format Hex: 0xFF1E40AF)
  static const int primaryColorHex = int.fromEnvironment(
    'PRIMARY_COLOR',
    defaultValue: 0xFF1E40AF, // Biru Navy Elegan
  );

  /// Versi Aplikasi
  static const String appVersion = '1.0.1';

  /// URL Kebijakan Privasi (wajib untuk kepatuhan Google Play Store)
  static const String _privacyPolicyOverride = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '',
  );

  static String get privacyPolicyUrl {
    if (_privacyPolicyOverride.isNotEmpty) {
      return _privacyPolicyOverride;
    }
    final uri = Uri.tryParse(baseUrl);
    if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
      return '${uri.scheme}://${uri.host}/kebijakan-privasi';
    }
    return 'https://smpn3kedungreja.sch.id/kebijakan-privasi';
  }

  /// Timeout Jaringan (Milidetik)
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}

