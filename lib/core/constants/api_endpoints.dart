/// Daftar Endpoint REST API Laravel Sanctum
class ApiEndpoints {
  // Informasi Publik Sekolah
  static const String schoolInfo = '/school-info';

  // Autentikasi & FCM Token
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String logout = '/auth/logout';
  static const String fcmToken = '/auth/fcm-token';

  // Notifikasi Inbox (Pusat Notifikasi In-App)
  static const String notifications = '/notifications';
  static String notificationMarkAsRead(String id) => '/notifications/$id/read';
  static const String notificationMarkAllAsRead = '/notifications/read-all';

  // Modul Siswa & Pelajar
  static const String siswaDashboardSummary = '/siswa/dashboard-summary';
  static const String siswaAkademikDashboard = '/siswa/akademik/dashboard';
  static const String siswaSholatDhuhurDashboard = '/siswa/sholat-dhuhur/dashboard';
  static const String siswaSholatDhuhaDashboard = '/siswa/sholat-dhuha/dashboard';
  static const String siswaPresensiKbmDashboard = '/siswa/presensi-kbm/dashboard';
  static const String siswaEkstrakurikulerDashboard = '/siswa/ekstrakurikuler/dashboard';
  static const String siswaIjinKehadiran = '/siswa/ijin-kehadiran';
  static const String siswaIjinCheckHolidays = '/siswa/ijin-kehadiran/check-holidays';
  static String siswaIjinDetail(String id) => '/siswa/ijin-kehadiran/$id';
  static String siswaIjinDelete(String id) => '/siswa/ijin-kehadiran/$id';
  static const String siswaGuruWaliDashboard = '/siswa/guru-wali/dashboard';
  static const String siswaGuruWaliKonsultasi = '/siswa/guru-wali/konsultasi';
  static String siswaGuruWaliKonsultasiDetail(String id) => '/siswa/guru-wali/konsultasi/$id';
  static String siswaGuruWaliKonsultasiPesan(String id) => '/siswa/guru-wali/konsultasi/$id/pesan';
  static String siswaGuruWaliKonsultasiCancel(String id) => '/siswa/guru-wali/konsultasi/$id';
  static String siswaGuruWaliKonsultasiFeedback(String id) => '/siswa/guru-wali/konsultasi/$id/feedback';
  static const String siswaGuruWaliKlasikal = '/siswa/guru-wali/pendampingan-klasikal';

  // Menu 4: SPIKAP Siswa (/siswa/spikap/*)
  static const String siswaSpikapDashboard = '/siswa/spikap/dashboard';
  static const String siswaSpikapList = '/siswa/spikap/laporan';
  static const String siswaSpikapSubmit = '/siswa/spikap/laporan';
  static String siswaSpikapDetail(int id) => '/siswa/spikap/laporan/$id';
  static String siswaSpikapLampiran(int id) => '/siswa/spikap/lampiran/$id';
  static String siswaSpikapDownloadLampiran(int id) => '/siswa/spikap/lampiran/$id/download';

  // Menu 5: Perpustakaan Siswa (/siswa/perpustakaan/*)
  static const String siswaPerpustakaanSummary = '/siswa/perpustakaan/summary';
  static const String siswaPerpustakaanPinjamanAktif = '/siswa/perpustakaan/pinjaman-aktif';
  static const String siswaPerpustakaanRiwayatPinjam = '/siswa/perpustakaan/riwayat-pinjam';
  static const String siswaPerpustakaanRiwayatKunjungan = '/siswa/perpustakaan/riwayat-kunjungan';

  // Menu 6: Kartu Pelajar Siswa (/siswa/kartu/*)
  static const String siswaKartuDigitalInfo = '/siswa/kartu/digital-info';
  static const String siswaKartuDownloadPdf = '/siswa/kartu/download-pdf';
  static const String siswaKartuBiodataPdf = '/siswa/kartu/biodata-pdf';

  // Menu 7: Profil Saya & Akun Pelajar (/siswa/profil/*)
  static const String siswaProfilInfo = '/siswa/profil/info';
  static const String siswaProfilUpdateKontak = '/siswa/profil/update-kontak';
  static const String siswaProfilUpdateFoto = '/siswa/profil/update-foto';
  static const String siswaProfilHapusFoto = '/siswa/profil/hapus-foto';
  static const String siswaProfilUpdatePassword = '/siswa/profil/update-password';

  static const String siswaKartu = '/siswa/kartu';
  static const String siswaDashboard = '/siswa/dashboard';
  static const String siswaRiwayat = '/siswa/presensi/riwayat';
  static const String siswaIzin = '/siswa/izin';
  static const String siswaSpikap = '/siswa/spikap';

  // Modul Guru & Wali Kelas
  static const String guruClasses = '/guru/classes';
  static const String guruPresensiToday = '/guru/presensi/today';
  static const String guruPresensiUpdate = '/guru/presensi/update';
  static const String guruSholatToday = '/guru/sholat-dhuhur/today';
  static const String guruSholatBulk = '/guru/sholat-dhuhur/bulk';
  static const String guruIzinPending = '/guru/izin/pending';
  static String guruIzinApprove(String id) => '/guru/izin/$id/approve';

  // Menu 3: Jurnal Mengajar (/portal-guru/jurnal-mengajar)
  static const String guruJurnalList = '/guru/jurnal-mengajar';
  static const String guruJurnalFormOptions =
      '/guru/jurnal-mengajar/form-options';
  static const String guruJurnalStudents = '/guru/jurnal-mengajar/students';
  static const String guruJurnalExport = '/guru/jurnal-mengajar/export';
  static String guruJurnalDetail(String id) => '/guru/jurnal-mengajar/$id';
  static const String guruJurnalCreate = '/guru/jurnal-mengajar';

  // Menu 4: Persetujuan Ijin (/portal-guru/ijin-kehadiran)
  static const String guruIjinList = '/guru/ijin-kehadiran';
  static const String guruIjinNotifCheck =
      '/guru/ijin-kehadiran/notification-check';
  static String guruIjinDetail(String id) => '/guru/ijin-kehadiran/$id';
  static String guruIjinApprove(String id) =>
      '/guru/ijin-kehadiran/$id/approve';
  static String guruIjinReject(String id) => '/guru/ijin-kehadiran/$id/reject';
  static String guruIjinReset(String id) => '/guru/ijin-kehadiran/$id/reset';

  // Menu 5: Guru Wali (SI-WALI) (/portal-guru/guru-wali/*)
  static const String guruWaliDashboard = '/guru/guru-wali/dashboard';
  static const String guruWaliJurnalList = '/guru/guru-wali/jurnal';
  static const String guruWaliJurnalIndividual =
      '/guru/guru-wali/jurnal/individual';
  static const String guruWaliJurnalKlasikal = '/guru/guru-wali/jurnal/klasikal';
  static String guruWaliJurnalDetail(String id) => '/guru/guru-wali/jurnal/$id';
  static String guruWaliJurnalRujukBk(String id) =>
      '/guru/guru-wali/jurnal/$id/rujuk-bk';

  static const String guruWaliKonsultasiList = '/guru/guru-wali/konsultasi';
  static String guruWaliKonsultasiDetail(String id) =>
      '/guru/guru-wali/konsultasi/$id';
  static String guruWaliKonsultasiPesan(String id) =>
      '/guru/guru-wali/konsultasi/$id/pesan';
  static String guruWaliKonsultasiJadwalkan(String id) =>
      '/guru/guru-wali/konsultasi/$id/jadwalkan';
  static String guruWaliKonsultasiBalas(String id) =>
      '/guru/guru-wali/konsultasi/$id/balas';
  static String guruWaliKonsultasiTolak(String id) =>
      '/guru/guru-wali/konsultasi/$id/tolak';
  static String guruWaliKonsultasiKonversiJurnal(String id) =>
      '/guru/guru-wali/konsultasi/$id/konversi-jurnal';

  static const String guruWaliPemantauan = '/guru/guru-wali/pemantauan';
  static const String guruWaliCetakPdf = '/guru/guru-wali/cetak/pdf';

  // Menu 6: Data Siswa (/portal-guru/data-siswa/*)
  static const String guruDataSiswaOptions = '/guru/data-siswa/options';
  static const String guruDataSiswaStudents = '/guru/data-siswa/students';
  static String guruDataSiswaDetail(String id) => '/guru/data-siswa/student/$id';
  static String guruDataSiswaUpdateBiodata(String id) =>
      '/guru/data-siswa/student/$id/biodata';
  static String guruDataSiswaUpdateNoHp(String id) =>
      '/guru/data-siswa/student/$id/no-hp';
  static String guruDataSiswaGantiPassword(String id) =>
      '/guru/data-siswa/student/$id/ganti-password';
  static String guruDataSiswaUploadFoto(String id) =>
      '/guru/data-siswa/student/$id/upload-foto';
  static String guruDataSiswaCetakKartu(String id) =>
      '/guru/data-siswa/student/$id/cetak-kartu';
  static String guruDataSiswaCetakBiodata(String id) =>
      '/guru/data-siswa/student/$id/cetak-biodata';
  static const String guruDataSiswaCetakKartuMassal =
      '/guru/data-siswa/cetak-kartu-massal';
  static const String guruDataSiswaCetakBiodataMassal =
      '/guru/data-siswa/cetak-biodata-massal';
  static const String guruDataSiswaChangeRequests =
      '/guru/data-siswa/change-requests';
  static String guruDataSiswaChangeRequestApprove(String id) =>
      '/guru/data-siswa/change-requests/$id/approve';
  static String guruDataSiswaChangeRequestReject(String id) =>
      '/guru/data-siswa/change-requests/$id/reject';

  // Menu 2B: Presensi Sholat Dhuha (/guru/sholat-dhuha/*)
  static const String guruSholatDhuhaDashboard = '/guru/sholat-dhuha/dashboard';
  static const String guruSholatDhuhaManualInput =
      '/guru/sholat-dhuha/manual-input';
  static const String guruSholatDhuhaSyncMorning =
      '/guru/sholat-dhuha/sync-morning';
  static const String guruSholatDhuhaSendWa = '/guru/sholat-dhuha/send-wa';
  static const String guruSholatDhuhaExport = '/guru/sholat-dhuha/export';

  // Menu 2C: Presensi Ekstrakurikuler Pembina (/guru/ekstrakurikuler/*)
  static const String guruEkskulDashboard = '/guru/ekstrakurikuler/dashboard';
  static const String guruEkskulPertemuan = '/guru/ekstrakurikuler/pertemuan';
  static String guruEkskulPertemuanDetail(String id) =>
      '/guru/ekstrakurikuler/pertemuan/$id';
  static String guruEkskulPertemuanPresensi(String id) =>
      '/guru/ekstrakurikuler/pertemuan/$id/presensi';

  // Menu 7: SPIKAP (/portal-guru/spikap/*)
  static const String guruSpikapCheckAccess = '/guru/spikap/check-access';
  static const String guruSpikapInbox = '/guru/spikap/inbox';
  static String guruSpikapDetail(String id) => '/guru/spikap/laporan/$id';
  static String guruSpikapUpdateStatus(String id) =>
      '/guru/spikap/laporan/$id/status';
  static String guruSpikapLampiran(String id) => '/guru/spikap/lampiran/$id';
  static const String guruSpikapAnalitik = '/guru/spikap/analitik';

  // Menu 8: Perpustakaan (/guru/perpustakaan/*)
  static const String guruPerpustakaanSummary = '/guru/perpustakaan/summary';
  static const String guruPerpustakaanKategori = '/guru/perpustakaan/kategori';
  static const String guruPerpustakaanKatalog = '/guru/perpustakaan/katalog';
  static String guruPerpustakaanDetailBuku(String id) =>
      '/guru/perpustakaan/katalog/$id';
  static const String guruPerpustakaanPinjamanSaya =
      '/guru/perpustakaan/pinjaman-saya';
  static const String guruPerpustakaanRiwayatPinjaman =
      '/guru/perpustakaan/riwayat-pinjaman';
  static const String guruPerpustakaanKunjunganSaya =
      '/guru/perpustakaan/kunjungan-saya';
  static const String guruPerpustakaanKelasAmpu =
      '/guru/perpustakaan/kelas-ampu';
  static const String guruPerpustakaanPinjamanSiswa =
      '/guru/perpustakaan/pinjaman-siswa';

  // Menu 9: Profil Saya (/guru/profil/*)
  static const String guruProfil = '/guru/profil';
  static const String guruProfilKontak = '/guru/profil/kontak';
  static const String guruProfilFoto = '/guru/profil/foto';
  static const String guruProfilPassword = '/guru/profil/password';
}

