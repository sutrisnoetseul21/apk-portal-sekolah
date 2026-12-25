import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/config/app_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/widgets/logout_confirmation_dialog.dart';
import '../../../core/widgets/school_logo_widget.dart';
import '../../notification/screens/notification_inbox_screen.dart';
import '../models/guru_profil_model.dart';
import 'data_siswa_screen.dart';
import 'form_jurnal_mengajar_screen.dart';
import 'guru_wali_screen.dart';
import 'ijin_kehadiran_screen.dart';
import 'jurnal_mengajar_screen.dart';
import 'perpustakaan_screen.dart';
import 'presensi_ekskul_guru_screen.dart';
import 'presensi_kelas_screen.dart';
import 'presensi_sholat_dhuha_screen.dart';
import 'presensi_sholat_dhuhur_screen.dart';
import 'profil_guru_screen.dart';
import 'spikap_detail_screen.dart';
import 'spikap_screen.dart';
import 'widgets/dashboard/dialogs/dialog_pilihan_menu_guru.dart';
import 'widgets/dashboard/grid/dashboard_guru_menu_grid.dart';
import 'widgets/dashboard/sections/dashboard_guru_hero_banner.dart';
import 'widgets/dashboard/sections/dashboard_guru_notification_banners.dart';
import 'widgets/dialog_akses_spikap_ditolak.dart';

/// Beranda Utama Portal Guru (Tanpa Navigasi Kiri / Sidebar)
/// Menampilkan 9 Menu Kotak-Kotak mengacu pada /portal-guru
class DashboardGuruScreen extends StatefulWidget {
  final String teacherName;
  final String identifier;
  final String roleLabel;
  final String schoolName;
  final String? token;
  final String? schoolLogoUrl;
  final String? schoolLogoBase64;
  final String? teacherPhotoUrl;

  const DashboardGuruScreen({
    super.key,
    required this.teacherName,
    required this.identifier,
    this.roleLabel = 'Wali Kelas / Guru',
    this.schoolName = '',
    this.token,
    this.schoolLogoUrl,
    this.schoolLogoBase64,
    this.teacherPhotoUrl,
  });

  @override
  State<DashboardGuruScreen> createState() => _DashboardGuruScreenState();
}

class _DashboardGuruScreenState extends State<DashboardGuruScreen> {
  int _kelasAmpuCount = 0;
  int _jurnalHariIniCount = 0;
  int _totalJurnalCount = 0;
  int _pendingLeaveCount = 0;
  int _approvedLeaveCount = 0;
  int _rejectedLeaveCount = 0;
  int _pendingProfileChangeCount = 0;
  int _activeBooksCount = 0;
  int _pendingKonsultasiCount = 0;
  int _spikapCount = 0;
  bool _canAccessAkademik = false;
  bool _canAccessIjin = false;
  bool _canAccessGuruWali = false;
  bool _canAccessSpikap = false;
  bool _canAccessEkskul = false;
  int _ekskulBinaanCount = 0;
  String _spikapRoleLabel = 'Guru Mata Pelajaran';
  int _spikapDaruratCount = 0;
  int? _spikapSingleDaruratId;
  String? _spikapSingleDaruratTicket;
  bool _enableSholatDhuhur = true;
  bool _enableSholatDhuha = false;
  bool _enableEkstrakurikuler = true;
  String? _resolvedTeacherName;
  String? _schoolLogoUrl;
  String? _schoolLogoBase64;
  String? _teacherPhotoUrl;

  late final Dio _dio;

  @override
  void initState() {
    super.initState();
    _resolvedTeacherName = widget.teacherName;
    _schoolLogoUrl = widget.schoolLogoUrl;
    _schoolLogoBase64 = widget.schoolLogoBase64;
    _teacherPhotoUrl = widget.teacherPhotoUrl;

    _loadStoredLogo();

    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: {
          'Accept': 'application/json',
          if (widget.token != null && widget.token!.isNotEmpty)
            'Authorization': 'Bearer ${widget.token}',
          if (widget.identifier.isNotEmpty)
            'X-User-Identifier': widget.identifier,
        },
      ),
    );
    _fetchSummary();
  }

  Future<void> _loadStoredLogo() async {
    try {
      final session = await SessionStorage.getSession();
      if (session != null && mounted) {
        setState(() {
          _schoolLogoUrl ??= session.schoolLogoUrl;
          _schoolLogoBase64 ??= session.schoolLogoBase64;
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchSummary() async {
    try {
      final response = await _dio.get(
        '${AppConfig.baseUrl}/guru/dashboard-summary',
        queryParameters: {'identifier': widget.identifier},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final d = response.data['data'] as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            if (d['teacher_name'] != null &&
                d['teacher_name'].toString().isNotEmpty) {
              _resolvedTeacherName = d['teacher_name'].toString();
            }
            if (d['photo_url'] != null &&
                d['photo_url'].toString().isNotEmpty) {
              _teacherPhotoUrl = d['photo_url'].toString();
            }
            _kelasAmpuCount = (d['kelas_ampu_count'] as num?)?.toInt() ?? 0;
            _jurnalHariIniCount =
                (d['jurnal_hari_ini_count'] as num?)?.toInt() ?? 0;
            _totalJurnalCount =
                (d['total_jurnal_count'] as num?)?.toInt() ?? 0;
            _pendingLeaveCount =
                (d['pending_leave_count'] as num?)?.toInt() ?? 0;
            _approvedLeaveCount =
                (d['approved_leave_count'] as num?)?.toInt() ?? 0;
            _rejectedLeaveCount =
                (d['rejected_leave_count'] as num?)?.toInt() ?? 0;
            _pendingProfileChangeCount =
                (d['pending_profile_change_count'] as num?)?.toInt() ?? 0;
            _activeBooksCount =
                (d['active_books_count'] as num?)?.toInt() ?? 0;
            _pendingKonsultasiCount =
                (d['pending_konsultasi_count'] as num?)?.toInt() ?? 0;
            _spikapCount = (d['spikap_count'] as num?)?.toInt() ?? 0;
            _canAccessAkademik = d.containsKey('can_access_akademik')
                ? d['can_access_akademik'] == true
                : _kelasAmpuCount > 0;
            _canAccessIjin = d.containsKey('can_access_ijin')
                ? d['can_access_ijin'] == true
                : _kelasAmpuCount > 0;
            _canAccessGuruWali = d.containsKey('can_access_guru_wali')
                ? d['can_access_guru_wali'] == true
                : false;
            _canAccessSpikap = d['can_access_spikap'] == true;
            _spikapRoleLabel =
                d['spikap_role_label']?.toString() ?? 'Guru Mata Pelajaran';
            _spikapDaruratCount =
                (d['spikap_darurat_count'] as num?)?.toInt() ?? 0;
            _spikapSingleDaruratId =
                (d['spikap_single_darurat_id'] as num?)?.toInt();
            _spikapSingleDaruratTicket =
                d['spikap_single_darurat_ticket']?.toString();
            _enableSholatDhuhur = d['enable_sholat_dhuhur'] != false;
            _enableSholatDhuha = d['enable_sholat_dhuha'] == true;
            _enableEkstrakurikuler = d['enable_ekstrakurikuler'] != false;
            _canAccessEkskul = d['can_access_ekskul'] == true;
            _ekskulBinaanCount =
                (d['ekskul_binaan_count'] as num?)?.toInt() ?? 0;
          });
        }
      }
    } catch (_) {}
  }

  void _openPresensiMenu() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => PresensiKelasScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openSholatMenu() {
    if (_enableSholatDhuhur && _enableSholatDhuha) {
      DialogPilihanPresensiSholat.show(
        context,
        onPilihDhuhur: _openSholatDhuhurScreen,
        onPilihDhuha: _openSholatDhuhaScreen,
      );
    } else if (_enableSholatDhuha) {
      _openSholatDhuhaScreen();
    } else {
      _openSholatDhuhurScreen();
    }
  }

  void _openSholatDhuhurScreen() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => PresensiSholatDhuhurScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openSholatDhuhaScreen() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => PresensiSholatDhuhaScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openEkskulMenu() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => PresensiEkskulGuruScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openJurnalMengajarMenu() {
    final teacherName = _resolvedTeacherName ?? widget.teacherName;
    DialogPilihanJurnalMengajar.show(
      context,
      jurnalHariIniCount: _jurnalHariIniCount,
      totalJurnalCount: _totalJurnalCount,
      onTambahJurnal: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => FormJurnalMengajarScreen(
                  teacherName: teacherName,
                  token: widget.token,
                  identifier: widget.identifier,
                ),
              ),
            )
            .then((_) => _fetchSummary());
      },
      onLihatJurnal: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => JurnalMengajarScreen(
                  teacherName: teacherName,
                  token: widget.token,
                  identifier: widget.identifier,
                  schoolName: widget.schoolName,
                ),
              ),
            )
            .then((_) => _fetchSummary());
      },
    );
  }

  void _openIjinMenu() {
    // Jika ada permohonan menunggu -> langsung arahkan ke tab pending;
    // jika tidak ada -> langsung buka menu biasa (semua daftar) tanpa pop-up.
    final targetTab = _pendingLeaveCount > 0 ? 'pending' : 'all';
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => IjinKehadiranScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
              initialTab: targetTab,
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openGuruWaliMenu() {
    DialogPilihanGuruWali.show(
      context,
      pendingKonsultasiCount: _pendingKonsultasiCount,
      onTambahJurnalKlasikal: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => GuruWaliScreen(
                  teacherName: _resolvedTeacherName ?? widget.teacherName,
                  token: widget.token,
                  identifier: widget.identifier,
                  schoolName: widget.schoolName,
                  openKlasikalOnStart: true,
                ),
              ),
            )
            .then((_) => _fetchSummary());
      },
      onBukaMenuGuruWali: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => GuruWaliScreen(
                  teacherName: _resolvedTeacherName ?? widget.teacherName,
                  token: widget.token,
                  identifier: widget.identifier,
                  schoolName: widget.schoolName,
                ),
              ),
            )
            .then((_) => _fetchSummary());
      },
    );
  }

  void _openKonsultasiGuruWaliDirect() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => GuruWaliScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
              initialTabIndex: 2, // Tab Ruang Aman Cerita
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openDataSiswaMenu({bool openProfileChangeReview = false}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => DataSiswaScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
              openProfileChangeReview: openProfileChangeReview,
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openSpikapMenu() {
    if (!_canAccessSpikap) {
      DialogAksesSpikapDitolak.show(
        context,
        currentRoleLabel: _spikapRoleLabel,
      );
      return;
    }

    // Jika ada tepat 1 laporan darurat aktif -> langsung buka detail siswa tersebut
    if (_spikapDaruratCount == 1 && _spikapSingleDaruratId != null) {
      Navigator.of(context)
          .push(
            MaterialPageRoute(
              builder: (_) => SpikapDetailScreen(
                laporanId: _spikapSingleDaruratId!,
                ticketNumber:
                    _spikapSingleDaruratTicket ?? 'SPIKAP-#$_spikapSingleDaruratId',
                teacherName: _resolvedTeacherName ?? widget.teacherName,
                token: widget.token,
                identifier: widget.identifier,
                schoolName: widget.schoolName,
              ),
            ),
          )
          .then((_) => _fetchSummary());
      return;
    }

    // Jika ada >= 2 laporan darurat aktif -> buka Kotak Masuk dengan filter Darurat aktif
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => SpikapScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
              initialSifat: _spikapDaruratCount >= 2 ? 'darurat' : '',
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openPerpustakaanMenu() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => PerpustakaanScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
            ),
          ),
        )
        .then((_) => _fetchSummary());
  }

  void _openProfilMenu({int initialTab = 0}) {
    Navigator.of(context)
        .push<GuruProfilData?>(
          MaterialPageRoute(
            builder: (_) => ProfilGuruScreen(
              teacherName: _resolvedTeacherName ?? widget.teacherName,
              token: widget.token,
              identifier: widget.identifier,
              schoolName: widget.schoolName,
              initialTab: initialTab,
            ),
          ),
        )
        .then((updated) {
          if (updated != null && mounted) {
            setState(() {
              _resolvedTeacherName = updated.displayName;
            });
          }
          _fetchSummary();
        });
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _resolvedTeacherName ?? widget.teacherName;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SchoolLogoWidget(
              size: 36,
              logoUrl: _schoolLogoUrl,
              logoBase64: _schoolLogoBase64,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Portal Guru',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.schoolName.isNotEmpty ? widget.schoolName : AppConfig.appName,
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Pusat Notifikasi',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationInboxScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan',
            onPressed: _fetchSummary,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Profil Saya',
            onPressed: () => _openProfilMenu(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Keluar Portal',
            onPressed: () => LogoutConfirmationDialog.confirmAndLogout(
              context,
              portalLabel: 'Portal Guru',
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSummary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Hero Welcome Card Guru
              DashboardGuruHeroBanner(
                displayName: displayName,
                teacherPhotoUrl: _teacherPhotoUrl,
                onTapProfile: () => _openProfilMenu(),
              ),

              // 2. In-App Notification Banners (SPIKAP Darurat, Izin, Perubahan Profil, & Konsultasi)
              DashboardGuruNotificationBanners(
                spikapDaruratCount: _canAccessSpikap ? _spikapDaruratCount : 0,
                pendingLeaveCount: _canAccessIjin ? _pendingLeaveCount : 0,
                pendingProfileChangeCount:
                    _canAccessAkademik ? _pendingProfileChangeCount : 0,
                pendingKonsultasiCount:
                    _canAccessGuruWali ? _pendingKonsultasiCount : 0,
                onTapSpikapDarurat: _openSpikapMenu,
                onTapLeave: _openIjinMenu,
                onTapProfileChange: () =>
                    _openDataSiswaMenu(openProfileChangeReview: true),
                onTapKonsultasi: _openKonsultasiGuruWaliDirect,
              ),

              const SizedBox(height: 20),

              // 3. Header Pintasan Menu Utama
              const Row(
                children: [
                  Icon(
                    Icons.grid_view_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Pintasan Menu Utama Guru',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              const Text(
                'Akses cepat ke modul sesuai tugas dan peran Anda:',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 14),

              // 4. Grid Menu Portal Guru Sesuai Peran (1 Kolom HP / 3 Kolom Tablet)
              DashboardGuruMenuGrid(
                kelasAmpuCount: _kelasAmpuCount,
                enableSholatDhuhur: _enableSholatDhuhur,
                enableSholatDhuha: _enableSholatDhuha,
                enableEkstrakurikuler: _enableEkstrakurikuler,
                canAccessAkademik: _canAccessAkademik,
                canAccessIjin: _canAccessIjin,
                canAccessGuruWali: _canAccessGuruWali,
                canAccessEkskul: _canAccessEkskul,
                ekskulBinaanCount: _ekskulBinaanCount,
                jurnalHariIniCount: _jurnalHariIniCount,
                totalJurnalCount: _totalJurnalCount,
                pendingLeaveCount: _pendingLeaveCount,
                approvedLeaveCount: _approvedLeaveCount,
                rejectedLeaveCount: _rejectedLeaveCount,
                pendingProfileChangeCount: _pendingProfileChangeCount,
                pendingKonsultasiCount: _pendingKonsultasiCount,
                activeBooksCount: _activeBooksCount,
                spikapCount: _spikapCount,
                spikapDaruratCount: _spikapDaruratCount,
                canAccessSpikap: _canAccessSpikap,
                onTapPresensi: _openPresensiMenu,
                onTapSholat: _openSholatMenu,
                onTapEkskul: _openEkskulMenu,
                onTapJurnal: _openJurnalMengajarMenu,
                onTapIjin: _openIjinMenu,
                onTapGuruWali: _openGuruWaliMenu,
                onTapDataSiswa: _openDataSiswaMenu,
                onTapSpikap: _openSpikapMenu,
                onTapPerpustakaan: _openPerpustakaanMenu,
                onTapProfil: () => _openProfilMenu(),
              ),

              const SizedBox(height: 24),

              // Footer Aplikasi (Portal Digital • Nama Sekolah + Powered by Hafla IT Solution)
              Center(
                child: Column(
                  children: [
                    Text(
                      'Portal Digital • ${widget.schoolName.isNotEmpty ? widget.schoolName : AppConfig.appName}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Powered by ',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Hafla IT Solution',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Versi ${AppConfig.appVersion}',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
