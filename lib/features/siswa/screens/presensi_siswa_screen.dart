import 'package:flutter/material.dart';
import '../../../core/config/app_config.dart';
import '../../../core/constants/app_colors.dart';
import '../models/siswa_akademik_model.dart';
import '../models/siswa_dhuha_ekskul_model.dart';
import '../models/siswa_presensi_kbm_model.dart';
import '../models/siswa_sholat_model.dart';
import '../services/siswa_dashboard_service.dart';
import 'widgets/presensi_siswa/modals/sheet_presensi_siswa_day_detail.dart';
import 'widgets/presensi_siswa/modals/sheet_sholat_siswa_day_detail.dart';
import 'widgets/presensi_siswa/sections/dhuha_ekskul_siswa_sections.dart';
import 'widgets/presensi_siswa/sections/kbm_siswa_subject_list.dart';
import 'widgets/presensi_siswa/sections/presensi_siswa_calendar_card.dart';
import 'widgets/presensi_siswa/sections/presensi_siswa_month_selector.dart';
import 'widgets/presensi_siswa/sections/presensi_siswa_recent_activity.dart';
import 'widgets/presensi_siswa/sections/presensi_siswa_stats_card.dart';
import 'widgets/presensi_siswa/sections/sholat_siswa_calendar_card.dart';
import 'widgets/presensi_siswa/sections/sholat_siswa_stats_card.dart';

enum SiswaPresensiTabType {
  harian,
  sholat,
  dhuha,
  kbm,
  ekskul,
}

/// Layar Menu 1: Presensi Kehadiran Siswa
/// Mendukung hingga 5 Tab Dinamis mengikuti pengaturan sekolah:
/// 1. Presensi Harian (Utama)
/// 2. Sholat Dhuhur Berjamaah
/// 3. Sholat Dhuha
/// 4. Presensi KBM / Mapel
/// 5. Ekstrakurikuler
class PresensiSiswaScreen extends StatefulWidget {
  final String identifier;
  final String studentName;
  final String schoolName;
  final String? token;
  final String? schoolLogoUrl;
  final String? schoolLogoBase64;
  final int initialTabIndex;

  const PresensiSiswaScreen({
    super.key,
    required this.identifier,
    required this.studentName,
    this.schoolName = '',
    this.token,
    this.schoolLogoUrl,
    this.schoolLogoBase64,
    this.initialTabIndex = 0,
  });

  @override
  State<PresensiSiswaScreen> createState() => _PresensiSiswaScreenState();
}

class _PresensiSiswaScreenState extends State<PresensiSiswaScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late SiswaDashboardService _service;

  // State Tab 1: Presensi Harian
  bool _isLoading = true;
  String? _errorMessage;
  SiswaAkademikDashboardResponse? _data;
  String? _selectedMonthYearKey;

  // State Tab 2: Sholat Dhuhur
  bool _isSholatLoading = true;
  String? _sholatErrorMessage;
  SiswaSholatDashboardResponse? _sholatData;
  String? _selectedSholatMonthYearKey;

  // State Tab 3: Sholat Dhuha
  bool _isDhuhaLoading = false;
  bool _dhuhaFetched = false;
  String? _dhuhaErrorMessage;
  SiswaDhuhaDashboardResponse? _dhuhaData;
  String? _selectedDhuhaMonthYearKey;

  // State Tab 4: Presensi KBM (per Mapel)
  bool _isKbmLoading = true;
  String? _kbmErrorMessage;
  SiswaPresensiKbmResponse? _kbmData;
  String? _selectedKbmMonthYearKey;

  // State Tab 5: Ekstrakurikuler
  bool _isEkskulLoading = false;
  bool _ekskulFetched = false;
  String? _ekskulErrorMessage;
  SiswaEkskulDashboardResponse? _ekskulData;
  String _selectedEkskulMonthYearKey = 'all';

  // Saklar Fitur dari Admin
  bool _enableSholatDhuhur = true;
  bool _enableSholatDhuha = false;
  bool _enablePresensiKbm = true;
  bool _enableEkstrakurikuler = false;

  List<SiswaPresensiTabType> get _activeTabs {
    final tabs = <SiswaPresensiTabType>[SiswaPresensiTabType.harian];
    if (_enableSholatDhuhur) {
      tabs.add(SiswaPresensiTabType.sholat);
    }
    if (_enableSholatDhuha) {
      tabs.add(SiswaPresensiTabType.dhuha);
    }
    if (_enablePresensiKbm) {
      tabs.add(SiswaPresensiTabType.kbm);
    }
    if (_enableEkstrakurikuler) {
      tabs.add(SiswaPresensiTabType.ekskul);
    }
    return tabs;
  }

  @override
  void initState() {
    super.initState();
    _service = SiswaDashboardService.create(
      token: widget.token,
      identifier: widget.identifier,
    );

    final tabs = _activeTabs;
    final initialIdx = widget.initialTabIndex.clamp(0, tabs.length - 1);

    _tabController = TabController(
      length: tabs.length,
      vsync: this,
      initialIndex: initialIdx,
    );

    _loadData();
    _loadSholatData();
    _loadKbmData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _updateSettings({
    bool? enableSholat,
    bool? enableDhuha,
    bool? enableKbm,
    bool? enableEkskul,
  }) {
    bool changed = false;
    if (enableSholat != null && enableSholat != _enableSholatDhuhur) {
      _enableSholatDhuhur = enableSholat;
      changed = true;
    }
    if (enableDhuha != null && enableDhuha != _enableSholatDhuha) {
      _enableSholatDhuha = enableDhuha;
      changed = true;
      if (_enableSholatDhuha && !_dhuhaFetched) {
        _loadDhuhaData();
      }
    }
    if (enableKbm != null && enableKbm != _enablePresensiKbm) {
      _enablePresensiKbm = enableKbm;
      changed = true;
    }
    if (enableEkskul != null && enableEkskul != _enableEkstrakurikuler) {
      _enableEkstrakurikuler = enableEkskul;
      changed = true;
      if (_enableEkstrakurikuler && !_ekskulFetched) {
        _loadEkskulData();
      }
    }
    if (changed) {
      final activeCount = _activeTabs.length;
      if (_tabController.length != activeCount) {
        final currentIdx = _tabController.index.clamp(0, activeCount - 1);
        final oldController = _tabController;
        _tabController = TabController(
          length: activeCount,
          vsync: this,
          initialIndex: currentIdx,
        );
        oldController.dispose();
      }
    }
  }

  /// Helper untuk menghitung kunci bulan sebelumnya/berikutnya berdasarkan daftar availableMonths
  String? _resolveAdjacentMonthKey(
    List<SiswaAvailableMonth> months,
    String? currentKey,
    int delta,
  ) {
    if (months.isEmpty || currentKey == null) return null;
    final currentIndex = months.indexWhere((m) => m.key == currentKey);
    if (currentIndex == -1) return null;
    final targetIndex = currentIndex + delta;
    if (targetIndex < 0 || targetIndex >= months.length) return null;
    return months[targetIndex].key;
  }

  /// Memuat data presensi harian akademik siswa (Tab 1)
  Future<void> _loadData({String? monthYearKey}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _service.getAkademikDashboard(
        monthYear: monthYearKey,
        identifier: widget.identifier,
      );

      if (mounted) {
        setState(() {
          _data = response;
          _selectedMonthYearKey = response.selectedPeriod.monthYear;
          _isLoading = false;
          _updateSettings(
            enableSholat: response.enableSholatDhuhur,
            enableDhuha: response.enableSholatDhuha,
            enableKbm: response.enablePresensiKbm,
            enableEkskul: response.enableEkstrakurikuler,
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  /// Memuat data kalender sholat dhuhur siswa (Tab 2)
  Future<void> _loadSholatData({String? monthYearKey}) async {
    setState(() {
      _isSholatLoading = true;
      _sholatErrorMessage = null;
    });

    try {
      final response = await _service.getSholatDhuhurDashboard(
        monthYear: monthYearKey,
        identifier: widget.identifier,
      );

      if (mounted) {
        setState(() {
          _sholatData = response;
          _selectedSholatMonthYearKey = response.selectedPeriod.monthYear;
          _isSholatLoading = false;
          _updateSettings(
            enableSholat: response.enableSholatDhuhur,
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _sholatErrorMessage = e.toString().replaceFirst('Exception: ', '');
          _isSholatLoading = false;
        });
      }
    }
  }

  /// Memuat data kalender sholat dhuha siswa (Tab 3 Dinamis)
  Future<void> _loadDhuhaData({String? monthYearKey}) async {
    _dhuhaFetched = true;
    setState(() {
      _isDhuhaLoading = true;
      _dhuhaErrorMessage = null;
    });

    try {
      final response = await _service.getSholatDhuhaDashboard(
        monthYear: monthYearKey,
        identifier: widget.identifier,
      );

      if (mounted) {
        setState(() {
          _dhuhaData = response;
          _selectedDhuhaMonthYearKey = response.selectedPeriod.monthYear;
          _isDhuhaLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _dhuhaErrorMessage = e.toString().replaceFirst('Exception: ', '');
          _isDhuhaLoading = false;
        });
      }
    }
  }

  /// Memuat data presensi KBM per mapel siswa (Tab 4)
  Future<void> _loadKbmData({String? monthYearKey}) async {
    setState(() {
      _isKbmLoading = true;
      _kbmErrorMessage = null;
    });

    try {
      final response = await _service.getPresensiKbmDashboard(
        monthYear: monthYearKey,
        identifier: widget.identifier,
      );

      if (mounted) {
        setState(() {
          _kbmData = response;
          _selectedKbmMonthYearKey = response.selectedPeriod.monthYear;
          _isKbmLoading = false;
          _updateSettings(
            enableKbm: response.enablePresensiKbm,
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _kbmErrorMessage = e.toString().replaceFirst('Exception: ', '');
          _isKbmLoading = false;
        });
      }
    }
  }

  /// Memuat data presensi ekstrakurikuler siswa (Tab 5 Dinamis)
  Future<void> _loadEkskulData({String? monthYearKey}) async {
    _ekskulFetched = true;
    final targetKey = monthYearKey ?? _selectedEkskulMonthYearKey;
    setState(() {
      _isEkskulLoading = true;
      _ekskulErrorMessage = null;
    });

    try {
      final response = await _service.getEkstrakurikulerDashboard(
        monthYear: targetKey,
        identifier: widget.identifier,
      );

      if (mounted) {
        setState(() {
          _ekskulData = response;
          _selectedEkskulMonthYearKey = response.selectedMonthYear;
          _isEkskulLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _ekskulErrorMessage = e.toString().replaceFirst('Exception: ', '');
          _isEkskulLoading = false;
        });
      }
    }
  }

  void _showDayDetail(int day) {
    if (_data == null) return;
    final period = _data!.selectedPeriod;
    final att = _data!.attendanceMatrix[day];
    final isHoliday = _data!.holidays[day] ?? false;

    SheetPresensiSiswaDayDetail.show(
      context: context,
      day: day,
      period: period,
      att: att,
      isHoliday: isHoliday,
    );
  }

  void _showSholatDayDetail(int day) {
    if (_sholatData == null) return;
    final period = _sholatData!.selectedPeriod;
    final att = _sholatData!.attendanceMatrix[day];

    SheetSholatSiswaDayDetail.show(
      context: context,
      day: day,
      period: period,
      att: att,
    );
  }

  void _showDhuhaDayDetail(int day) {
    if (_dhuhaData == null) return;
    final att = _dhuhaData!.attendanceMatrix[day];
    if (att == null) return;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Sholat Dhuha • ${att.dayName}, ${att.date}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    att.statusLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFB45309),
                    ),
                  ),
                  if (att.keterangan.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      att.keterangan,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(String? error, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 54, color: Color(0xFFDC2626)),
            const SizedBox(height: 14),
            Text(
              error ?? 'Terjadi kesalahan saat memuat data presensi.',
              style:
                  const TextStyle(fontSize: 14, color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  /// Tampilan Tab 1: Presensi Harian (Masuk & Pulang)
  Widget _buildPresensiHarianTab() {
    if (_isLoading && _data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _data == null) {
      return _buildErrorView(
        _errorMessage,
        () => _loadData(monthYearKey: _selectedMonthYearKey),
      );
    }

    final months = _data?.availableMonths ?? [];
    final prevKey = _resolveAdjacentMonthKey(months, _selectedMonthYearKey, -1);
    final nextKey = _resolveAdjacentMonthKey(months, _selectedMonthYearKey, 1);

    return RefreshIndicator(
      onRefresh: () => _loadData(monthYearKey: _selectedMonthYearKey),
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_data != null)
              PresensiSiswaMonthSelector(
                availableMonths: _data!.availableMonths,
                selectedMonthYearKey: _selectedMonthYearKey,
                onMonthChanged: (val) => _loadData(monthYearKey: val),
              ),
            const SizedBox(height: 16),
            if (_data != null) PresensiSiswaStatsCard(stats: _data!.stats),
            const SizedBox(height: 20),
            if (_data != null)
              PresensiSiswaCalendarCard(
                period: _data!.selectedPeriod,
                attendanceMatrix: _data!.attendanceMatrix,
                holidays: _data!.holidays,
                onDayTap: _showDayDetail,
                monthLabel: _data!.selectedPeriod.monthYear,
                onPreviousMonth:
                    prevKey != null ? () => _loadData(monthYearKey: prevKey) : null,
                onNextMonth:
                    nextKey != null ? () => _loadData(monthYearKey: nextKey) : null,
              ),
            const SizedBox(height: 20),
            if (_data != null && _data!.recentActivity.isNotEmpty)
              PresensiSiswaRecentActivity(
                activities: _data!.recentActivity,
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Tampilan Tab 2: Sholat Dhuhur Berjamaah
  Widget _buildSholatDhuhurTab() {
    if (_isSholatLoading && _sholatData == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0D9488)),
      );
    }

    if (_sholatErrorMessage != null && _sholatData == null) {
      return _buildErrorView(
        _sholatErrorMessage,
        () => _loadSholatData(monthYearKey: _selectedSholatMonthYearKey),
      );
    }

    final months = _sholatData?.availableMonths ?? [];
    final prevKey =
        _resolveAdjacentMonthKey(months, _selectedSholatMonthYearKey, -1);
    final nextKey =
        _resolveAdjacentMonthKey(months, _selectedSholatMonthYearKey, 1);

    return RefreshIndicator(
      onRefresh: () =>
          _loadSholatData(monthYearKey: _selectedSholatMonthYearKey),
      color: const Color(0xFF0D9488),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_sholatData?.isNonMuslim == true) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: Color(0xFF2563EB), size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Siswa tercatat beragama ${_sholatData!.religion}. Presensi Sholat Dhuhur tidak diwajibkan.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF1E40AF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_sholatData != null)
              PresensiSiswaMonthSelector(
                availableMonths: _sholatData!.availableMonths,
                selectedMonthYearKey: _selectedSholatMonthYearKey,
                onMonthChanged: (val) => _loadSholatData(monthYearKey: val),
              ),
            const SizedBox(height: 16),
            if (_sholatData != null)
              SholatSiswaStatsCard(stats: _sholatData!.stats),
            const SizedBox(height: 20),
            if (_sholatData != null)
              SholatSiswaCalendarCard(
                period: _sholatData!.selectedPeriod,
                attendanceMatrix: _sholatData!.attendanceMatrix,
                onDayTap: _showSholatDayDetail,
                onPreviousMonth: prevKey != null
                    ? () => _loadSholatData(monthYearKey: prevKey)
                    : null,
                onNextMonth: nextKey != null
                    ? () => _loadSholatData(monthYearKey: nextKey)
                    : null,
              ),
            const SizedBox(height: 20),
            if (_sholatData != null && _sholatData!.recentActivity.isNotEmpty)
              SholatSiswaRecentActivity(
                activities: _sholatData!.recentActivity,
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Tampilan Tab 3 Dinamis: Sholat Dhuha
  Widget _buildSholatDhuhaTab() {
    if (_isDhuhaLoading && _dhuhaData == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFD97706)),
      );
    }

    if (_dhuhaErrorMessage != null && _dhuhaData == null) {
      return _buildErrorView(
        _dhuhaErrorMessage,
        () => _loadDhuhaData(monthYearKey: _selectedDhuhaMonthYearKey),
      );
    }

    final months = _dhuhaData?.availableMonths ?? [];
    final prevKey =
        _resolveAdjacentMonthKey(months, _selectedDhuhaMonthYearKey, -1);
    final nextKey =
        _resolveAdjacentMonthKey(months, _selectedDhuhaMonthYearKey, 1);

    return RefreshIndicator(
      onRefresh: () =>
          _loadDhuhaData(monthYearKey: _selectedDhuhaMonthYearKey),
      color: const Color(0xFFD97706),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_dhuhaData?.isNonMuslim == true) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: Color(0xFF2563EB), size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Siswa tercatat beragama ${_dhuhaData!.religion}. Presensi Sholat Dhuha tidak diwajibkan.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF1E40AF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_dhuhaData != null && _dhuhaData!.availableMonths.isNotEmpty)
              PresensiSiswaMonthSelector(
                availableMonths: _dhuhaData!.availableMonths,
                selectedMonthYearKey: _selectedDhuhaMonthYearKey,
                onMonthChanged: (val) => _loadDhuhaData(monthYearKey: val),
              ),
            const SizedBox(height: 16),
            if (_dhuhaData != null)
              DhuhaSiswaStatsCard(
                stats: _dhuhaData!.stats,
                dayLabels: _dhuhaData!.dayLabels,
              ),
            const SizedBox(height: 20),
            if (_dhuhaData != null)
              DhuhaSiswaCalendarCard(
                period: _dhuhaData!.selectedPeriod,
                attendanceMatrix: _dhuhaData!.attendanceMatrix,
                onDayTap: _showDhuhaDayDetail,
                onPreviousMonth: prevKey != null
                    ? () => _loadDhuhaData(monthYearKey: prevKey)
                    : null,
                onNextMonth: nextKey != null
                    ? () => _loadDhuhaData(monthYearKey: nextKey)
                    : null,
              ),
            const SizedBox(height: 20),
            if (_dhuhaData != null && _dhuhaData!.recentActivity.isNotEmpty)
              DhuhaSiswaRecentActivity(
                activities: _dhuhaData!.recentActivity,
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Tampilan Tab 4: Presensi KBM (per Mata Pelajaran)
  Widget _buildPresensiKbmTab() {
    if (_isKbmLoading && _kbmData == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
      );
    }

    if (_kbmErrorMessage != null && _kbmData == null) {
      return _buildErrorView(
        _kbmErrorMessage,
        () => _loadKbmData(monthYearKey: _selectedKbmMonthYearKey),
      );
    }

    final availableMonths = _kbmData?.availableMonths ?? [];

    return RefreshIndicator(
      onRefresh: () => _loadKbmData(monthYearKey: _selectedKbmMonthYearKey),
      color: const Color(0xFF4F46E5),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_kbmData != null && availableMonths.isNotEmpty)
              PresensiSiswaMonthSelector(
                availableMonths: availableMonths
                    .map((m) => SiswaAvailableMonth(
                          key: m.key,
                          month: m.month,
                          year: m.year,
                          label: m.label,
                        ))
                    .toList(),
                selectedMonthYearKey: _selectedKbmMonthYearKey ??
                    _kbmData!.selectedPeriod.monthYear,
                onMonthChanged: (val) => _loadKbmData(monthYearKey: val),
              ),
            const SizedBox(height: 16),
            if (_kbmData != null)
              KbmSiswaSubjectList(subjects: _kbmData!.subjects),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Tampilan Tab 5 Dinamis: Ekstrakurikuler
  Widget _buildEkskulTab() {
    if (_isEkskulLoading && _ekskulData == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF7C3AED)),
      );
    }

    if (_ekskulErrorMessage != null && _ekskulData == null) {
      return _buildErrorView(
        _ekskulErrorMessage,
        () => _loadEkskulData(monthYearKey: _selectedEkskulMonthYearKey),
      );
    }

    final monthOptions = <SiswaAvailableMonth>[
      const SiswaAvailableMonth(
        key: 'all',
        month: 0,
        year: 0,
        label: 'Semua Bulan',
      ),
      ...(_ekskulData?.availableMonths ?? []),
    ];

    final summary = _ekskulData?.summary;

    return RefreshIndicator(
      onRefresh: () =>
          _loadEkskulData(monthYearKey: _selectedEkskulMonthYearKey),
      color: const Color(0xFF7C3AED),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PresensiSiswaMonthSelector(
              availableMonths: monthOptions,
              selectedMonthYearKey: _selectedEkskulMonthYearKey,
              onMonthChanged: (val) => _loadEkskulData(monthYearKey: val),
            ),
            const SizedBox(height: 16),
            if (summary != null)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6D28D9), Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kehadiran Ekstrakurikuler',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${summary.persentaseKehadiran.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${summary.totalEkskul} Ekskul Aktif • ${summary.totalPertemuan} Pertemuan',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            if (_ekskulData != null)
              EkskulSiswaContentList(ekskuls: _ekskulData!.ekskuls),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final schoolDisplayName =
        widget.schoolName.isNotEmpty ? widget.schoolName : AppConfig.appName;
    final activeTabs = _activeTabs;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Presensi Kehadiran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              schoolDisplayName,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan',
            onPressed: () {
              if (activeTabs.isEmpty) return;
              final currentIdx =
                  _tabController.index.clamp(0, activeTabs.length - 1);
              final activeType = activeTabs[currentIdx];
              switch (activeType) {
                case SiswaPresensiTabType.harian:
                  _loadData(monthYearKey: _selectedMonthYearKey);
                  break;
                case SiswaPresensiTabType.sholat:
                  _loadSholatData(monthYearKey: _selectedSholatMonthYearKey);
                  break;
                case SiswaPresensiTabType.dhuha:
                  _loadDhuhaData(monthYearKey: _selectedDhuhaMonthYearKey);
                  break;
                case SiswaPresensiTabType.kbm:
                  _loadKbmData(monthYearKey: _selectedKbmMonthYearKey);
                  break;
                case SiswaPresensiTabType.ekskul:
                  _loadEkskulData(monthYearKey: _selectedEkskulMonthYearKey);
                  break;
              }
            },
          ),
        ],
        bottom: activeTabs.length > 1
            ? TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                isScrollable: activeTabs.length > 2,
                tabAlignment: activeTabs.length > 2 ? TabAlignment.start : null,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
                tabs: activeTabs.map((type) {
                  switch (type) {
                    case SiswaPresensiTabType.harian:
                      return const Tab(
                        icon: Icon(Icons.calendar_today_rounded, size: 18),
                        text: 'Presensi Harian',
                      );
                    case SiswaPresensiTabType.sholat:
                      return const Tab(
                        icon: Icon(Icons.mosque_rounded, size: 18),
                        text: 'Sholat Dhuhur',
                      );
                    case SiswaPresensiTabType.dhuha:
                      return const Tab(
                        icon: Icon(Icons.wb_sunny_rounded, size: 18),
                        text: 'Sholat Dhuha',
                      );
                    case SiswaPresensiTabType.kbm:
                      return const Tab(
                        icon: Icon(Icons.menu_book_rounded, size: 18),
                        text: 'Presensi Mapel',
                      );
                    case SiswaPresensiTabType.ekskul:
                      return const Tab(
                        icon: Icon(Icons.emoji_events_rounded, size: 18),
                        text: 'Ekskul',
                      );
                  }
                }).toList(),
              )
            : null,
      ),
      body: activeTabs.length > 1
          ? TabBarView(
              controller: _tabController,
              children: activeTabs.map((type) {
                switch (type) {
                  case SiswaPresensiTabType.harian:
                    return _buildPresensiHarianTab();
                  case SiswaPresensiTabType.sholat:
                    return _buildSholatDhuhurTab();
                  case SiswaPresensiTabType.dhuha:
                    return _buildSholatDhuhaTab();
                  case SiswaPresensiTabType.kbm:
                    return _buildPresensiKbmTab();
                  case SiswaPresensiTabType.ekskul:
                    return _buildEkskulTab();
                }
              }).toList(),
            )
          : _buildPresensiHarianTab(),
    );
  }
}
