import 'siswa_akademik_model.dart';

/// Model Statistik Bulanan Sholat Dhuha Siswa
class SiswaDhuhaMonthlyStats {
  final int totalHadir;
  final int totalIjin;
  final int totalTidakHadir;
  final int totalLibur;
  final double attendancePercentage;
  final int effectiveDays;

  const SiswaDhuhaMonthlyStats({
    this.totalHadir = 0,
    this.totalIjin = 0,
    this.totalTidakHadir = 0,
    this.totalLibur = 0,
    this.attendancePercentage = 0,
    this.effectiveDays = 0,
  });

  factory SiswaDhuhaMonthlyStats.fromJson(Map<String, dynamic> json) {
    return SiswaDhuhaMonthlyStats(
      totalHadir: (json['total_hadir'] as num?)?.toInt() ?? 0,
      totalIjin: (json['total_ijin'] as num?)?.toInt() ?? 0,
      totalTidakHadir: (json['total_tidak_hadir'] as num?)?.toInt() ?? 0,
      totalLibur: (json['total_libur'] as num?)?.toInt() ?? 0,
      attendancePercentage: (json['attendance_percentage'] as num?)?.toDouble() ?? 0,
      effectiveDays: (json['effective_days'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Model Kehadiran Harian Sholat Dhuha pada Matriks Kalender
class SiswaDayDhuha {
  final int day;
  final String date;
  final String status;
  final String statusLabel;
  final String keterangan;
  final String dayName;

  const SiswaDayDhuha({
    required this.day,
    required this.date,
    required this.status,
    required this.statusLabel,
    this.keterangan = '',
    this.dayName = '',
  });

  factory SiswaDayDhuha.fromJson(Map<String, dynamic> json) {
    return SiswaDayDhuha(
      day: (json['day'] as num?)?.toInt() ?? 1,
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'belum',
      statusLabel: json['status_label']?.toString() ?? '-',
      keterangan: json['keterangan']?.toString() ?? '',
      dayName: json['day_name']?.toString() ?? '',
    );
  }
}

/// Model Riwayat Aktivitas Sholat Dhuha
class SiswaDhuhaRecentActivity {
  final String date;
  final String formattedDate;
  final String status;
  final String statusLabel;
  final String note;

  const SiswaDhuhaRecentActivity({
    required this.date,
    required this.formattedDate,
    required this.status,
    required this.statusLabel,
    this.note = '',
  });

  factory SiswaDhuhaRecentActivity.fromJson(Map<String, dynamic> json) {
    return SiswaDhuhaRecentActivity(
      date: json['date']?.toString() ?? '',
      formattedDate: json['formatted_date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      statusLabel: json['status_label']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
    );
  }
}

/// Model Response Dashboard Sholat Dhuha Siswa
class SiswaDhuhaDashboardResponse {
  final bool enableSholatDhuha;
  final List<String> dayLabels;
  final bool isNonMuslim;
  final String religion;
  final SiswaSelectedPeriod selectedPeriod;
  final List<SiswaAvailableMonth> availableMonths;
  final SiswaDhuhaMonthlyStats stats;
  final Map<int, SiswaDayDhuha> attendanceMatrix;
  final List<SiswaDhuhaRecentActivity> recentActivity;

  const SiswaDhuhaDashboardResponse({
    this.enableSholatDhuha = false,
    this.dayLabels = const [],
    this.isNonMuslim = false,
    this.religion = 'Islam',
    required this.selectedPeriod,
    required this.availableMonths,
    required this.stats,
    required this.attendanceMatrix,
    required this.recentActivity,
  });

  factory SiswaDhuhaDashboardResponse.fromJson(Map<String, dynamic> json) {
    final studentJson = json['student'] is Map<String, dynamic>
        ? json['student'] as Map<String, dynamic>
        : <String, dynamic>{};
    final periodJson = json['selected_period'] is Map<String, dynamic>
        ? json['selected_period'] as Map<String, dynamic>
        : <String, dynamic>{};
    final statsJson = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : <String, dynamic>{};
    final monthsList =
        (json['available_months'] is List ? json['available_months'] as List : [])
            .whereType<Map<String, dynamic>>()
            .map((e) => SiswaAvailableMonth.fromJson(e))
            .toList();
    final labelsList = (json['sholat_dhuha_day_labels'] is List
            ? json['sholat_dhuha_day_labels'] as List
            : [])
        .map((e) => e.toString())
        .toList();

    final matrixMap = <int, SiswaDayDhuha>{};
    if (json['attendance_matrix'] is Map) {
      (json['attendance_matrix'] as Map).forEach((key, val) {
        final dayInt = int.tryParse(key.toString());
        if (dayInt != null && val is Map<String, dynamic>) {
          matrixMap[dayInt] = SiswaDayDhuha.fromJson(val);
        }
      });
    }

    final recentList =
        (json['recent_activity'] is List ? json['recent_activity'] as List : [])
            .whereType<Map<String, dynamic>>()
            .map((e) => SiswaDhuhaRecentActivity.fromJson(e))
            .toList();

    return SiswaDhuhaDashboardResponse(
      enableSholatDhuha: json['enable_sholat_dhuha'] == true,
      dayLabels: labelsList,
      isNonMuslim: json['is_non_muslim'] == true,
      religion: studentJson['religion']?.toString() ?? 'Islam',
      selectedPeriod: SiswaSelectedPeriod.fromJson(periodJson),
      availableMonths: monthsList,
      stats: SiswaDhuhaMonthlyStats.fromJson(statsJson),
      attendanceMatrix: matrixMap,
      recentActivity: recentList,
    );
  }
}

/// Model Ringkasan Statistik Ekstrakurikuler
class SiswaEkskulSummary {
  final int totalEkskul;
  final int totalPertemuan;
  final int totalHadir;
  final int totalIzin;
  final int totalSakit;
  final int totalAlpa;
  final double persentaseKehadiran;

  const SiswaEkskulSummary({
    this.totalEkskul = 0,
    this.totalPertemuan = 0,
    this.totalHadir = 0,
    this.totalIzin = 0,
    this.totalSakit = 0,
    this.totalAlpa = 0,
    this.persentaseKehadiran = 0,
  });

  factory SiswaEkskulSummary.fromJson(Map<String, dynamic> json) {
    return SiswaEkskulSummary(
      totalEkskul: (json['total_ekskul'] as num?)?.toInt() ?? 0,
      totalPertemuan: (json['total_pertemuan'] as num?)?.toInt() ?? 0,
      totalHadir: (json['total_hadir'] as num?)?.toInt() ?? 0,
      totalIzin: (json['total_izin'] as num?)?.toInt() ?? 0,
      totalSakit: (json['total_sakit'] as num?)?.toInt() ?? 0,
      totalAlpa: (json['total_alpa'] as num?)?.toInt() ?? 0,
      persentaseKehadiran: (json['persentase_kehadiran'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Model Riwayat Pertemuan per Ekskul
class SiswaEkskulHistoryItem {
  final String pertemuanId;
  final int pertemuanKe;
  final String tanggalFormatted;
  final String judulKegiatan;
  final String status;
  final String statusLabel;
  final String? scanTime;
  final String? keterangan;

  const SiswaEkskulHistoryItem({
    required this.pertemuanId,
    required this.pertemuanKe,
    required this.tanggalFormatted,
    required this.judulKegiatan,
    required this.status,
    required this.statusLabel,
    this.scanTime,
    this.keterangan,
  });

  factory SiswaEkskulHistoryItem.fromJson(Map<String, dynamic> json) {
    return SiswaEkskulHistoryItem(
      pertemuanId: json['pertemuan_id']?.toString() ?? '',
      pertemuanKe: (json['pertemuan_ke'] as num?)?.toInt() ?? 1,
      tanggalFormatted: json['tanggal_formatted']?.toString() ?? '-',
      judulKegiatan: json['judul_kegiatan']?.toString() ?? '-',
      status: json['status']?.toString() ?? 'alpa',
      statusLabel: json['status_label']?.toString() ?? '-',
      scanTime: json['scan_time']?.toString(),
      keterangan: json['keterangan']?.toString(),
    );
  }
}

/// Model Item Ekskul yang diikuti siswa
class SiswaEkskulItem {
  final String id;
  final String namaEkskul;
  final String? keterangan;
  final String pembinaLabel;
  final String? tanggalGabung;
  final int totalPertemuan;
  final int hadir;
  final int izin;
  final int sakit;
  final int alpa;
  final double persentase;
  final List<SiswaEkskulHistoryItem> history;

  const SiswaEkskulItem({
    required this.id,
    required this.namaEkskul,
    this.keterangan,
    this.pembinaLabel = '-',
    this.tanggalGabung,
    this.totalPertemuan = 0,
    this.hadir = 0,
    this.izin = 0,
    this.sakit = 0,
    this.alpa = 0,
    this.persentase = 0,
    this.history = const [],
  });

  factory SiswaEkskulItem.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : <String, dynamic>{};
    final historyList = (json['history'] is List ? json['history'] as List : [])
        .whereType<Map<String, dynamic>>()
        .map((e) => SiswaEkskulHistoryItem.fromJson(e))
        .toList();

    return SiswaEkskulItem(
      id: json['id']?.toString() ?? '',
      namaEkskul: json['nama_ekskul']?.toString() ?? 'Ekstrakurikuler',
      keterangan: json['keterangan']?.toString(),
      pembinaLabel: json['pembina_label']?.toString() ?? '-',
      tanggalGabung: json['tanggal_gabung']?.toString(),
      totalPertemuan: (stats['total_pertemuan'] as num?)?.toInt() ?? 0,
      hadir: (stats['hadir'] as num?)?.toInt() ?? 0,
      izin: (stats['izin'] as num?)?.toInt() ?? 0,
      sakit: (stats['sakit'] as num?)?.toInt() ?? 0,
      alpa: (stats['alpa'] as num?)?.toInt() ?? 0,
      persentase: (stats['persentase'] as num?)?.toDouble() ?? 0,
      history: historyList,
    );
  }
}

/// Model Response Dashboard Ekstrakurikuler Siswa
class SiswaEkskulDashboardResponse {
  final bool enableEkstrakurikuler;
  final String selectedMonthYear;
  final List<SiswaAvailableMonth> availableMonths;
  final SiswaEkskulSummary summary;
  final List<SiswaEkskulItem> ekskuls;

  const SiswaEkskulDashboardResponse({
    this.enableEkstrakurikuler = false,
    this.selectedMonthYear = 'all',
    this.availableMonths = const [],
    required this.summary,
    this.ekskuls = const [],
  });

  factory SiswaEkskulDashboardResponse.fromJson(Map<String, dynamic> json) {
    final periodJson = json['selected_period'] is Map<String, dynamic>
        ? json['selected_period'] as Map<String, dynamic>
        : <String, dynamic>{};
    final summaryJson = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : <String, dynamic>{};
    final monthsList =
        (json['available_months'] is List ? json['available_months'] as List : [])
            .whereType<Map<String, dynamic>>()
            .map((e) => SiswaAvailableMonth(
                  key: e['value']?.toString() ?? e['key']?.toString() ?? '',
                  month: 0,
                  year: 0,
                  label: e['label']?.toString() ?? '',
                ))
            .where((m) => m.key.isNotEmpty)
            .toList();
    final ekskulsList = (json['ekskuls'] is List ? json['ekskuls'] as List : [])
        .whereType<Map<String, dynamic>>()
        .map((e) => SiswaEkskulItem.fromJson(e))
        .toList();

    return SiswaEkskulDashboardResponse(
      enableEkstrakurikuler: json['enable_ekstrakurikuler'] == true,
      selectedMonthYear: periodJson['month_year']?.toString() ?? 'all',
      availableMonths: monthsList,
      summary: SiswaEkskulSummary.fromJson(summaryJson),
      ekskuls: ekskulsList,
    );
  }
}
