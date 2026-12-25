import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../models/siswa_akademik_model.dart';
import '../../../../models/siswa_dhuha_ekskul_model.dart';

/// Kartu Statistik Bulanan Sholat Dhuha (Tema Amber/Emas)
class DhuhaSiswaStatsCard extends StatelessWidget {
  final SiswaDhuhaMonthlyStats stats;
  final List<String> dayLabels;

  const DhuhaSiswaStatsCard({
    super.key,
    required this.stats,
    this.dayLabels = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB45309), Color(0xFFD97706)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Sholat Dhuha',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stats.attendancePercentage.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    if (dayLabels.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Jadwal: ${dayLabels.join(', ')}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.wb_sunny_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _statBox('Hadir', '${stats.totalHadir}'),
              const SizedBox(width: 8),
              _statBox('Izin', '${stats.totalIjin}'),
              const SizedBox(width: 8),
              _statBox('Tidak Hadir', '${stats.totalTidakHadir}'),
              const SizedBox(width: 8),
              _statBox('Libur', '${stats.totalLibur}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kalender Matriks Sholat Dhuha dengan dukungan Swipe Ganti Bulan (Option A)
class DhuhaSiswaCalendarCard extends StatelessWidget {
  final SiswaSelectedPeriod period;
  final Map<int, SiswaDayDhuha> attendanceMatrix;
  final ValueChanged<int> onDayTap;
  final VoidCallback? onPreviousMonth;
  final VoidCallback? onNextMonth;

  const DhuhaSiswaCalendarCard({
    super.key,
    required this.period,
    required this.attendanceMatrix,
    required this.onDayTap,
    this.onPreviousMonth,
    this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final offset = period.startOfMonthOffset;
    final totalCells = offset + period.daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final now = DateTime.now();
    final isCurrentMonth = now.month == period.month && now.year == period.year;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -180 && onNextMonth != null) {
          onNextMonth!();
        } else if (velocity > 180 && onPreviousMonth != null) {
          onPreviousMonth!();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.wb_sunny_outlined,
                            size: 18,
                            color: Color(0xFFD97706),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Kalender Sholat Dhuha',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1),
                      Text(
                        'Geser kiri/kanan untuk ganti bulan',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onPreviousMonth != null || onNextMonth != null)
                      _navArrow(Icons.chevron_left_rounded, onPreviousMonth),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        period.monthYear,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD97706),
                        ),
                      ),
                    ),
                    if (onPreviousMonth != null || onNextMonth != null)
                      _navArrow(Icons.chevron_right_rounded, onNextMonth),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: dayNames.map((d) {
                final isWeekend = d == 'Sab' || d == 'Min';
                return Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isWeekend
                            ? const Color(0xFFDC2626)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Column(
              children: List.generate(rowCount, (r) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: List.generate(7, (c) {
                      final dayNum = r * 7 + c - offset + 1;
                      if (dayNum < 1 || dayNum > period.daysInMonth) {
                        return const Expanded(child: SizedBox(height: 48));
                      }
                      final att = attendanceMatrix[dayNum];
                      final isToday = isCurrentMonth && dayNum == now.day;
                      return Expanded(
                        child: _dayCell(dayNum, att, isToday, () => onDayTap(dayNum)),
                      );
                    }),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _legend(const Color(0xFFD97706), 'Hadir'),
                _legend(const Color(0xFF2563EB), 'Izin/Sakit'),
                _legend(const Color(0xFFDC2626), 'Tidak Hadir'),
                _legend(const Color(0xFF94A3B8), 'Libur / Non-Jadwal'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _navArrow(IconData icon, VoidCallback? onTap) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? const Color(0xFFD97706) : const Color(0xFFCBD5E1),
        ),
      ),
    );
  }

  Widget _dayCell(int day, SiswaDayDhuha? att, bool isToday, VoidCallback onTap) {
    Color bg = Colors.transparent;
    Color dotColor = Colors.transparent;
    Color textColor = AppColors.textPrimary;
    final st = (att?.status ?? '').toLowerCase();
    final isHoliday = st == 'libur' || st == 'non_jadwal';

    if (isHoliday) {
      bg = const Color(0xFFF1F5F9);
      textColor = const Color(0xFF94A3B8);
    } else if (st == 'hadir' || st == 'berjamaah' || st == 'dhuha') {
      bg = const Color(0xFFFEF3C7);
      dotColor = const Color(0xFFD97706);
      textColor = const Color(0xFFB45309);
    } else if (st == 'ijin' || st == 'izin' || st == 'sakit') {
      bg = const Color(0xFFEFF6FF);
      dotColor = const Color(0xFF2563EB);
      textColor = const Color(0xFF1D4ED8);
    } else if (st == 'tidak_hadir' || st == 'alpa') {
      bg = const Color(0xFFFEE2E2);
      dotColor = const Color(0xFFDC2626);
      textColor = const Color(0xFFB91C1C);
    } else if (st == 'halangan' || st == 'haid') {
      bg = const Color(0xFFF3E8FF);
      dotColor = const Color(0xFF7C3AED);
      textColor = const Color(0xFF6D28D9);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: isToday
                ? Border.all(color: const Color(0xFFD97706), width: 2)
                : Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isToday ? FontWeight.w900 : FontWeight.bold,
                  color: isToday ? const Color(0xFFD97706) : textColor,
                ),
              ),
              const SizedBox(height: 2),
              if (dotColor != Colors.transparent)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                )
              else if (isHoliday)
                Container(
                  width: 6,
                  height: 2,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                )
              else
                const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// Kartu Aktivitas Terbaru Sholat Dhuha
class DhuhaSiswaRecentActivity extends StatelessWidget {
  final List<SiswaDhuhaRecentActivity> activities;

  const DhuhaSiswaRecentActivity({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aktivitas Sholat Dhuha Terbaru',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...activities.map((a) {
            final st = a.status.toLowerCase();
            final Color color = (st == 'hadir' || st == 'berjamaah' || st == 'dhuha')
                ? const Color(0xFFD97706)
                : (st == 'ijin' || st == 'izin' || st == 'sakit')
                    ? const Color(0xFF2563EB)
                    : (st == 'tidak_hadir' || st == 'alpa')
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF64748B);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.formattedDate,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (a.note.isNotEmpty)
                          Text(
                            a.note,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      a.statusLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Tampilan Daftar Ekstrakurikuler & Riwayat Pertemuan Siswa
class EkskulSiswaContentList extends StatelessWidget {
  final List<SiswaEkskulItem> ekskuls;

  const EkskulSiswaContentList({super.key, required this.ekskuls});

  @override
  Widget build(BuildContext context) {
    if (ekskuls.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Column(
          children: [
            Icon(Icons.sports_soccer_rounded, size: 48, color: Color(0xFF94A3B8)),
            SizedBox(height: 12),
            Text(
              'Belum Terdaftar di Ekstrakurikuler',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Jika kamu sudah memilih ekstrakurikuler, data presensi akan tampil otomatis setelah didaftarkan oleh pembina/admin.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
            ),
          ],
        ),
      );
    }

    return Column(
      children: ekskuls.map((item) => _buildEkskulCard(item)).toList(),
    );
  }

  Widget _buildEkskulCard(SiswaEkskulItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Color(0xFF7C3AED),
              size: 24,
            ),
          ),
          title: Text(
            item.namaEkskul,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                'Pembina: ${item.pembinaLabel}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _badge('${item.persentase.toStringAsFixed(0)}%', const Color(0xFF7C3AED)),
                  _badge('H: ${item.hadir}', const Color(0xFF059669)),
                  _badge('I/S: ${item.izin + item.sakit}', const Color(0xFF2563EB)),
                  _badge('A: ${item.alpa}', const Color(0xFFDC2626)),
                ],
              ),
            ],
          ),
          children: [
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            if (item.history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Belum ada riwayat pertemuan pada periode ini.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              )
            else
              ...item.history.map((h) {
                final color = h.status == 'hadir'
                    ? const Color(0xFF059669)
                    : (h.status == 'izin' || h.status == 'sakit')
                        ? const Color(0xFF2563EB)
                        : const Color(0xFFDC2626);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.judulKegiatan,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              h.scanTime != null && h.scanTime!.isNotEmpty
                                  ? '${h.tanggalFormatted} • Scan ${h.scanTime}'
                                  : h.tanggalFormatted,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          h.statusLabel,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
