import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/config/app_config.dart';
import 'core/constants/app_colors.dart';
import 'core/services/fcm_service.dart';
import 'core/utils/notification_router.dart';
import 'features/auth/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale simbol tanggal bahasa Indonesia
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi Firebase Cloud Messaging & Channel Notifikasi Lokal secara aman (Crash-Proof)
  try {
    await FcmService.instance.initialize();
  } catch (e) {
    debugPrint("FcmService initialization skipped or failed: $e");
  }

  // Konfigurasi Navigasi Sistem Android: Edge-to-Edge modern agar kompatibel
  // dengan Android 10–16 (termasuk navigasi 3 tombol, auto-hide, dan gesture bar).
  // Inset bawah ditangani terpusat via SafeArea pada MaterialApp.builder sehingga
  // seluruh halaman, tombol bawah, SnackBar, dan BottomSheet otomatis naik di atas
  // bilah navigasi saat muncul.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(SmartSchoolApp.defaultOverlayStyle);

  runApp(const SmartSchoolApp());
}

class SmartSchoolApp extends StatelessWidget {
  static const SystemUiOverlayStyle defaultOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
  );

  final SystemUiOverlayStyle overlayStyle;

  const SmartSchoolApp({
    super.key,
    this.overlayStyle = defaultOverlayStyle,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      navigatorKey: NotificationRouter.navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: ColoredBox(
            color: Colors.white,
            child: SafeArea(
              top: false,
              bottom: true,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}
