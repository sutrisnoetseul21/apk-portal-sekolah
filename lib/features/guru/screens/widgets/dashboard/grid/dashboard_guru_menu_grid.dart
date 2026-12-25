import 'package:flutter/material.dart';
import '../cards/portal_menu_box_card.dart';

/// Grid responsif menu portal guru sesuai hak akses (1 kolom di HP, 3 kolom di Tablet)
class DashboardGuruMenuGrid extends StatelessWidget {
  final int kelasAmpuCount;
  final bool enableSholatDhuhur;
  final bool enableSholatDhuha;
  final bool enableEkstrakurikuler;
  final bool canAccessAkademik;
  final bool canAccessIjin;
  final bool canAccessGuruWali;
  final bool canAccessEkskul;
  final int ekskulBinaanCount;
  final int jurnalHariIniCount;
  final int totalJurnalCount;
  final int pendingLeaveCount;
  final int approvedLeaveCount;
  final int rejectedLeaveCount;
  final int pendingProfileChangeCount;
  final int pendingKonsultasiCount;
  final int activeBooksCount;
  final int spikapCount;
  final int spikapDaruratCount;
  final bool canAccessSpikap;

  final VoidCallback onTapPresensi;
  final VoidCallback onTapSholat;
  final VoidCallback onTapEkskul;
  final VoidCallback onTapJurnal;
  final VoidCallback onTapIjin;
  final VoidCallback onTapGuruWali;
  final VoidCallback onTapDataSiswa;
  final VoidCallback onTapSpikap;
  final VoidCallback onTapPerpustakaan;
  final VoidCallback onTapProfil;

  const DashboardGuruMenuGrid({
    super.key,
    required this.kelasAmpuCount,
    required this.enableSholatDhuhur,
    required this.enableSholatDhuha,
    required this.enableEkstrakurikuler,
    required this.canAccessAkademik,
    required this.canAccessIjin,
    required this.canAccessGuruWali,
    required this.canAccessEkskul,
    required this.ekskulBinaanCount,
    required this.jurnalHariIniCount,
    required this.totalJurnalCount,
    required this.pendingLeaveCount,
    required this.approvedLeaveCount,
    required this.rejectedLeaveCount,
    required this.pendingProfileChangeCount,
    required this.pendingKonsultasiCount,
    required this.activeBooksCount,
    required this.spikapCount,
    required this.spikapDaruratCount,
    required this.canAccessSpikap,
    required this.onTapPresensi,
    required this.onTapSholat,
    required this.onTapEkskul,
    required this.onTapJurnal,
    required this.onTapIjin,
    required this.onTapGuruWali,
    required this.onTapDataSiswa,
    required this.onTapSpikap,
    required this.onTapPerpustakaan,
    required this.onTapProfil,
  });

  @override
  Widget build(BuildContext context) {
    int nextNumber = 1;
    final bool canOpenSholat =
        canAccessAkademik && (enableSholatDhuhur || enableSholatDhuha);
    final String sholatTitle = enableSholatDhuhur && enableSholatDhuha
        ? 'Presensi Sholat'
        : (enableSholatDhuha
            ? 'Presensi Sholat Dhuha'
            : 'Presensi Sholat Dhuhur');
    final String sholatBadge = enableSholatDhuhur && enableSholatDhuha
        ? 'Dhuhur & Dhuha'
        : (enableSholatDhuha ? 'Ibadah Dhuha' : 'Ibadah Berjamaah');

    final cards = <Widget>[
      // 1. Persetujuan Ijin (khusus Wali Kelas murni / Guru BK kelas pantau / Admin)
      if (canAccessIjin)
        PortalMenuBoxCard(
          number: nextNumber++,
          title: 'Persetujuan Ijin',
          description:
              'Tinjau dan proses permohonan izin sakit atau keperluan siswa (Diterima: $approvedLeaveCount • Ditolak: $rejectedLeaveCount • Menunggu: $pendingLeaveCount).',
          badgeText: pendingLeaveCount > 0
              ? '$pendingLeaveCount Menunggu'
              : 'Bersih',
          icon: Icons.assignment_turned_in_outlined,
          accentColor: const Color(0xFFE11D48),
          primaryActionLabel: pendingLeaveCount > 0
              ? 'Tinjau Permohonan'
              : 'Buka Persetujuan',
          isReady: true,
          onTap: onTapIjin,
        ),

      // 2. Jurnal Mengajar (semua guru)
      PortalMenuBoxCard(
        number: nextNumber++,
        title: 'Jurnal Mengajar',
        description:
            'Dokumentasi materi pembelajaran harian, pencatatan kehadiran siswa per jam pelajaran, dan unduh rekap PDF.',
        badgeText: jurnalHariIniCount > 0
            ? '$jurnalHariIniCount Terisi Hari Ini'
            : '$totalJurnalCount Total Jurnal',
        icon: Icons.menu_book_rounded,
        accentColor: const Color(0xFF4F46E5),
        primaryActionLabel: 'Buka Jurnal Mengajar',
        isReady: true,
        onTap: onTapJurnal,
      ),

      // 3. Presensi Kehadiran (khusus Wali Kelas / Guru BK kelas pantau / Admin)
      if (canAccessAkademik)
        PortalMenuBoxCard(
          number: nextNumber++,
          title: 'Presensi Kehadiran',
          description:
              'Pantau absensi harian siswa, matriks bulanan, input manual, kirim WA ortu, dan unduh laporan presensi kelas.',
          badgeText: '$kelasAmpuCount Kelas',
          icon: Icons.verified_user_outlined,
          accentColor: const Color(0xFF059669),
          primaryActionLabel: 'Buka Presensi Kehadiran',
          isReady: true,
          onTap: onTapPresensi,
        ),

      // 4. Presensi Sholat (Dhuhur & Dhuha dinamis sesuai pengaturan sekolah)
      if (canOpenSholat)
        PortalMenuBoxCard(
          number: nextNumber++,
          title: sholatTitle,
          description: enableSholatDhuhur && enableSholatDhuha
              ? 'Pencatatan kehadiran sholat Dhuhur & Dhuha, sinkron presensi pagi, serta unduh rekap ibadah.'
              : 'Pencatatan kehadiran sholat berjamaah, sinkron izin/alpa presensi pagi, serta rekapitulasi kepatuhan ibadah.',
          badgeText: sholatBadge,
          icon: Icons.mosque_outlined,
          accentColor: const Color(0xFF0D9488),
          primaryActionLabel: 'Buka Presensi Sholat',
          isReady: true,
          onTap: onTapSholat,
        ),

      // 5. Guru Wali / SI-WALI (khusus guru dengan kelompok dampingan aktif)
      if (canAccessGuruWali)
        PortalMenuBoxCard(
          number: nextNumber++,
          title: 'Guru Wali (SI-WALI)',
          description:
              'Kelola kelompok dampingan Permen 11/2025, tulis jurnal klasikal/individu, ruang aman bercerita, dan pantau murid.',
          badgeText: pendingKonsultasiCount > 0
              ? '$pendingKonsultasiCount Menunggu Cerita'
              : 'Permen 11/2025',
          icon: Icons.favorite_border_rounded,
          accentColor: const Color(0xFF2563EB),
          primaryActionLabel: 'Buka SI-WALI',
          isReady: true,
          onTap: onTapGuruWali,
        ),

      // 6. SPIKAP (khusus Admin / KS / BK / Wali Kelas murni / Waka Kesiswaan)
      if (canAccessSpikap)
        PortalMenuBoxCard(
          number: nextNumber++,
          title: 'SPIKAP (Anti-Perundungan)',
          description:
              'Layanan penanganan perundungan siswa, pantau aduan masuk, dan investigasi tindak lanjut.',
          badgeText: spikapDaruratCount > 0
              ? '$spikapDaruratCount Darurat 🚨'
              : '$spikapCount Laporan',
          icon: Icons.shield_outlined,
          accentColor: const Color(0xFFDC2626),
          primaryActionLabel: spikapDaruratCount == 1
              ? 'Buka Laporan Darurat'
              : (spikapDaruratCount > 1
                  ? 'Lihat $spikapDaruratCount Darurat'
                  : 'Buka SPIKAP'),
          isReady: true,
          onTap: onTapSpikap,
        ),

      // 7. Presensi Ekstrakurikuler (khusus Pembina Ekskul / Admin jika fitur aktif)
      if (enableEkstrakurikuler && canAccessEkskul)
        PortalMenuBoxCard(
          number: nextNumber++,
          title: 'Presensi Ekstrakurikuler',
          description:
              'Kelola sesi pertemuan kegiatan ekstrakurikuler binaan, catat jurnal kegiatan, dan input presensi anggota.',
          badgeText: '$ekskulBinaanCount Ekskul Binaan',
          icon: Icons.sports_handball_rounded,
          accentColor: const Color(0xFF9333EA),
          primaryActionLabel: 'Buka Presensi Ekskul',
          isReady: true,
          onTap: onTapEkskul,
        ),

      // 8. Data Siswa (khusus Wali Kelas / Guru BK kelas pantau / Admin)
      if (canAccessAkademik)
        PortalMenuBoxCard(
          number: nextNumber++,
          title: 'Data Siswa',
          description: pendingProfileChangeCount > 0
              ? 'Kelola data siswa binaan, tinjau $pendingProfileChangeCount ajuan perubahan alamat/No. HP, dan unduh kartu pelajar.'
              : 'Kelola data siswa binaan Anda, lihat informasi kontak orang tua, dan unduh kartu pelajar QR/Barcode.',
          badgeText: pendingProfileChangeCount > 0
              ? '$pendingProfileChangeCount Ajuan Data'
              : 'QR & Barcode',
          icon: Icons.badge_outlined,
          accentColor: const Color(0xFF7C3AED),
          primaryActionLabel: 'Buka Data Siswa',
          isReady: true,
          onTap: onTapDataSiswa,
        ),

      // 9. Perpustakaan (semua guru)
      PortalMenuBoxCard(
        number: nextNumber++,
        title: 'Perpustakaan',
        description:
            'Cari koleksi katalog perpustakaan sekolah, pantau pinjaman buku aktif, riwayat kunjungan, dan peminjaman siswa kelas binaan.',
        badgeText: activeBooksCount > 0
            ? '$activeBooksCount Dipinjam'
            : 'Katalog & Koleksi',
        icon: Icons.local_library_outlined,
        accentColor: const Color(0xFFD97706),
        primaryActionLabel: 'Buka Perpustakaan',
        isReady: true,
        onTap: onTapPerpustakaan,
      ),

      // 10. Profil Saya (semua guru)
      PortalMenuBoxCard(
        number: nextNumber++,
        title: 'Profil Saya',
        description:
            'Lihat informasi NIP, penugasan akademik, perbarui foto, email, tautan microsite, dan ganti kata sandi akun.',
        badgeText: 'Biodata & Akun',
        icon: Icons.person_outline_rounded,
        accentColor: const Color(0xFF0284C7),
        primaryActionLabel: 'Lihat Profil',
        isReady: true,
        onTap: onTapProfil,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Mode Smartphone Portrait: 1 Kolom
        if (constraints.maxWidth < 650) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cards,
          );
        }

        // Mode Tablet / Layar Lebar: Grid 3 Kolom per Baris
        const int crossAxisCount = 3;
        final List<Widget> rows = [];
        for (int i = 0; i < cards.length; i += crossAxisCount) {
          final List<Widget> rowItems = [];
          for (int j = 0; j < crossAxisCount; j++) {
            if (i + j < cards.length) {
              rowItems.add(
                Expanded(child: cards[i + j]),
              );
            } else {
              rowItems.add(const Expanded(child: SizedBox.shrink()));
            }
            if (j < crossAxisCount - 1) {
              rowItems.add(const SizedBox(width: 12));
            }
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rowItems,
              ),
            ),
          );
          rows.add(const SizedBox(height: 12));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Pop-up Dialog Pilihan Cepat Menu Jurnal Mengajar (Tambah Jurnal Baru vs Lihat Riwayat Jurnal)
class DialogPilihanJurnalMengajar extends StatelessWidget {
  final int jurnalHariIniCount;
  final int totalJurnalCount;
  final VoidCallback onTambahJurnal;
  final VoidCallback onLihatJurnal;

  const DialogPilihanJurnalMengajar({
    super.key,
    required this.jurnalHariIniCount,
    required this.totalJurnalCount,
    required this.onTambahJurnal,
    required this.onLihatJurnal,
  });

  static Future<void> show(
    BuildContext context, {
    required int jurnalHariIniCount,
    required int totalJurnalCount,
    required VoidCallback onTambahJurnal,
    required VoidCallback onLihatJurnal,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => DialogPilihanJurnalMengajar(
        jurnalHariIniCount: jurnalHariIniCount,
        totalJurnalCount: totalJurnalCount,
        onTambahJurnal: () {
          Navigator.of(ctx).pop();
          onTambahJurnal();
        },
        onLihatJurnal: () {
          Navigator.of(ctx).pop();
          onLihatJurnal();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Pop-up
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFF4F46E5),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Jurnal Mengajar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          jurnalHariIniCount > 0
                              ? '$jurnalHariIniCount jurnal terisi hari ini • $totalJurnalCount total'
                              : '$totalJurnalCount total jurnal tercatat',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF94A3B8),
                      size: 20,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Tutup',
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 16),

              const Text(
                'Pilih aksi yang ingin Anda lakukan:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),

              const SizedBox(height: 12),

              // Opsi 1: Tambah / Tulis Jurnal Baru (Utama)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTambahJurnal,
                  borderRadius: BorderRadius.circular(18),
                  child: Ink(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4338CA), Color(0xFF4F46E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4F46E5).withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.edit_note_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tambah Jurnal Baru',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Langsung isi materi & presensi KBM kelas',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Opsi 2: Lihat Riwayat Jurnal
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onLihatJurnal,
                  borderRadius: BorderRadius.circular(18),
                  child: Ink(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.fact_check_outlined,
                            color: Color(0xFF4F46E5),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lihat Riwayat Jurnal',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Daftar jurnal mengajar, edit, & cetak rekap',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Color(0xFF64748B),
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


