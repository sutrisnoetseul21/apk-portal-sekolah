import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/notification_item_model.dart';

/// Pop-up detail notifikasi di dalam aplikasi agar isi pesan panjang dapat dibaca utuh
/// sebelum pengguna memilih membuka halaman terkait atau menutup pop-up.
class NotificationDetailDialog extends StatelessWidget {
  final NotificationItemModel item;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final VoidCallback? onOpenAction;

  const NotificationDetailDialog({
    super.key,
    required this.item,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.onOpenAction,
  });

  /// Mengembalikan label tombol aksi kontekstual sesuai tipe notifikasi,
  /// atau `null` jika notifikasi hanya bersifat informasi (mis. pengumuman umum).
  static String? getActionLabel(String type) {
    switch (type) {
      case 'leave_approval':
      case 'leave_request':
      case 'leave_result':
        return 'Buka Surat Ijin';
      case 'attendance_status':
      case 'jurnal_tidak_mengikuti':
        return 'Buka Presensi';
      case 'spikap':
      case 'spikap_laporan':
      case 'spikap_status_update':
        return 'Buka SPIKAP';
      case 'consultation':
      case 'konsultasi_guru_wali':
        return 'Buka Konsultasi';
      case 'profile_change_result':
        return 'Buka Profil';
      case 'profile_change_request':
        return 'Tinjau Ajuan';
      case 'broadcast_school':
      default:
        return null;
    }
  }

  static String _getCategoryLabel(String type) {
    switch (type) {
      case 'leave_approval':
      case 'leave_request':
      case 'leave_result':
        return 'Ijin Kehadiran';
      case 'attendance_status':
        return 'Presensi Harian';
      case 'jurnal_tidak_mengikuti':
        return 'Presensi KBM';
      case 'spikap':
      case 'spikap_laporan':
      case 'spikap_status_update':
        return 'SPIKAP';
      case 'consultation':
      case 'konsultasi_guru_wali':
        return 'Guru Wali';
      case 'profile_change_result':
      case 'profile_change_request':
        return 'Perubahan Profil';
      case 'broadcast_school':
        return 'Pengumuman Sekolah';
      default:
        return 'Pemberitahuan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionLabel = onOpenAction != null ? getActionLabel(item.type) : null;
    final formattedDate =
        DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(item.createdAt);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header ikon + badge kategori
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: iconBgColor.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getCategoryLabel(item.type),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: iconColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formattedDate,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Color(0xFF94A3B8), size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Judul Lengkap
              Text(
                item.title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),

              // Isi Pesan Lengkap (Scrollable bila panjang)
              Flexible(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: SelectableText(
                      item.body,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: const Color(0xFF334155),
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Tombol Aksi
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Tutup',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                  if (actionLabel != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onOpenAction?.call();
                        },
                        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                        label: Text(
                          actionLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: iconColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
