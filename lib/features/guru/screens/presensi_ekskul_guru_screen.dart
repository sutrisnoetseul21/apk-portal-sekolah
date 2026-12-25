import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/config/app_config.dart';
import '../../../core/constants/api_endpoints.dart';

/// Halaman Presensi Ekstrakurikuler untuk Guru Pembina / Admin
class PresensiEkskulGuruScreen extends StatefulWidget {
  final String teacherName;
  final String? token;
  final String? identifier;
  final String schoolName;

  const PresensiEkskulGuruScreen({
    super.key,
    required this.teacherName,
    this.token,
    this.identifier,
    this.schoolName = '',
  });

  @override
  State<PresensiEkskulGuruScreen> createState() =>
      _PresensiEkskulGuruScreenState();
}

class _PresensiEkskulGuruScreenState extends State<PresensiEkskulGuruScreen> {
  static const Color _purplePrimary = Color(0xFF9333EA);
  static const Color _purpleDark = Color(0xFF6B21A8);

  late final Dio _dio;
  bool _isLoading = true;
  String? _errorMessage;

  String _academicYearName = '-';
  List<Map<String, dynamic>> _ekskuls = [];
  String? _selectedEkskulId;
  List<Map<String, dynamic>> _pertemuans = [];

  @override
  void initState() {
    super.initState();
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          if (widget.token != null && widget.token!.isNotEmpty)
            'Authorization': 'Bearer ${widget.token}',
          if (widget.identifier != null && widget.identifier!.isNotEmpty)
            'X-User-Identifier': widget.identifier,
        },
      ),
    );
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _dio.get(
        ApiEndpoints.guruEkskulDashboard,
        queryParameters: {
          if (_selectedEkskulId != null) 'ekskul_id': _selectedEkskulId,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final d = Map<String, dynamic>.from(response.data['data'] as Map);
        if (mounted) {
          setState(() {
            _academicYearName =
                (d['academic_year'] as Map?)?['name']?.toString() ?? '-';
            _ekskuls = List<Map<String, dynamic>>.from(
              (d['ekskuls'] as List? ?? [])
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e)),
            );
            _selectedEkskulId = d['selected_ekskul_id']?.toString();
            _pertemuans = List<Map<String, dynamic>>.from(
              (d['pertemuans'] as List? ?? [])
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e)),
            );
            _isLoading = false;
          });
        }
      } else {
        throw Exception(
          response.data['message']?.toString() ??
              'Gagal memuat data ekstrakurikuler',
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.response?.data is Map
              ? (e.response?.data['message']?.toString() ??
                  'Gagal memuat data ekstrakurikuler')
              : 'Koneksi bermasalah. Silakan coba lagi.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _createNewPertemuan() async {
    if (_selectedEkskulId == null) return;
    DateTime selectedDate = DateTime.now();
    final judulController = TextEditingController();
    final catatanController = TextEditingController();
    bool isSubmitting = false;

    final createdId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Buat / Buka Sesi Pertemuan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Jika tanggal sudah memiliki sesi, aplikasi akan langsung membuka sesi tersebut.',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime(selectedDate.year - 1),
                      lastDate: DateTime(selectedDate.year + 1),
                    );
                    if (picked != null) {
                      setModalState(() => selectedDate = picked);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Tanggal Pertemuan',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      isDense: true,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('EEEE, dd MMM yyyy', 'id_ID')
                              .format(selectedDate),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Icon(Icons.calendar_today_rounded,
                            size: 16, color: _purplePrimary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: judulController,
                  decoration: InputDecoration(
                    labelText: 'Judul / Materi Kegiatan (Opsional)',
                    hintText: 'Contoh: Latihan PBB Dasar & Semaphore',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: catatanController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Catatan Pembina (Opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          setModalState(() => isSubmitting = true);
                          try {
                            final res = await _dio.post(
                              ApiEndpoints.guruEkskulPertemuan,
                              data: {
                                'ekskul_id': _selectedEkskulId,
                                'tanggal': DateFormat('yyyy-MM-dd')
                                    .format(selectedDate),
                                'judul_kegiatan': judulController.text.trim(),
                                'catatan_pembina':
                                    catatanController.text.trim(),
                              },
                            );
                            final id = res.data['data']?['id']?.toString();
                            if (ctx.mounted) Navigator.pop(ctx, id);
                          } catch (e) {
                            setModalState(() => isSubmitting = false);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal membuat sesi: $e'),
                                  backgroundColor: const Color(0xFFDC2626),
                                ),
                              );
                            }
                          }
                        },
                  icon: const Icon(Icons.add_task_rounded, size: 18),
                  label: Text(
                    isSubmitting ? 'Menyiapkan...' : 'Buka & Isi Presensi',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _purplePrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    judulController.dispose();
    catatanController.dispose();

    if (createdId != null && createdId.isNotEmpty) {
      await _loadDashboard();
      if (mounted) {
        await _openPertemuanAttendanceSheet(createdId);
      }
    }
  }

  Future<void> _openPertemuanAttendanceSheet(String pertemuanId) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PertemuanPresensiSheet(
        dio: _dio,
        pertemuanId: pertemuanId,
        onSaved: _loadDashboard,
      ),
    );
  }

  Future<void> _deletePertemuan(Map<String, dynamic> pt) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Sesi Pertemuan?'),
        content: Text(
          'Hapus Pertemuan ke-${pt['pertemuan_ke']} (${pt['tanggal_label']}) beserta catatan presensinya?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _dio.delete(
        ApiEndpoints.guruEkskulPertemuanDetail(pt['id'].toString()),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi pertemuan dihapus.'),
            backgroundColor: Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _loadDashboard();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  Map<String, dynamic>? get _selectedEkskul {
    for (final e in _ekskuls) {
      if (e['id']?.toString() == _selectedEkskulId) return e;
    }
    return _ekskuls.isNotEmpty ? _ekskuls.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final ekskul = _selectedEkskul;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _purplePrimary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Presensi Ekstrakurikuler',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.schoolName.isNotEmpty
                  ? widget.schoolName
                  : _academicYearName,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan',
          ),
        ],
      ),
      floatingActionButton: _ekskuls.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _createNewPertemuan,
              backgroundColor: _purplePrimary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Sesi Baru',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sports_handball_rounded,
                            size: 52, color: _purplePrimary),
                        const SizedBox(height: 10),
                        Text(_errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: _loadDashboard,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : _ekskuls.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          'Anda belum ditugaskan sebagai pembina ekstrakurikuler aktif pada tahun ajaran ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadDashboard,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                        children: [
                          if (_ekskuls.length > 1) ...[
                            DropdownButtonFormField<String>(
                              initialValue: _selectedEkskulId,
                              decoration: InputDecoration(
                                labelText: 'Pilih Ekstrakurikuler Binaan',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: _ekskuls
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e['id']?.toString(),
                                      child: Text(
                                        e['nama_ekskul']?.toString() ?? '-',
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedEkskulId = val);
                                  _loadDashboard();
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Header Card Ekskul Terpilih
                          if (ekskul != null)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF7E22CE), _purplePrimary],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ekskul['nama_ekskul']?.toString() ?? '-',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${ekskul['anggota_count'] ?? 0} Anggota Aktif • ${ekskul['pertemuan_count'] ?? 0} Pertemuan • $_academicYearName',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 16),
                          Text(
                            'Daftar Sesi Pertemuan',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 10),

                          if (_pertemuans.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.event_note_rounded,
                                      size: 46, color: Colors.purple.shade200),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Belum Ada Sesi Pertemuan',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Tekan tombol "+ Sesi Baru" di bawah untuk mulai mencatat presensi kegiatan.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ..._pertemuans.map(_buildPertemuanCard),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildPertemuanCard(Map<String, dynamic> pt) {
    final stats = Map<String, dynamic>.from((pt['stats'] as Map?) ?? {});
    final isSelesai = pt['status_sesi']?.toString() == 'selesai';
    final judul = pt['judul_kegiatan']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: () => _openPertemuanAttendanceSheet(pt['id'].toString()),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Pertemuan #${pt['pertemuan_ke'] ?? '-'}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _purpleDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pt['tanggal_label']?.toString() ?? '-',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isSelesai
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isSelesai ? 'Selesai' : 'Aktif',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isSelesai
                            ? const Color(0xFF059669)
                            : const Color(0xFFD97706),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded,
                        size: 18, color: Color(0xFF94A3B8)),
                    onPressed: () => _deletePertemuan(pt),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Hapus Sesi',
                  ),
                ],
              ),
              if (judul != null && judul.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  judul,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _statChip('Hadir: ${stats['hadir'] ?? 0}',
                      const Color(0xFF059669), const Color(0xFFECFDF5)),
                  _statChip('Izin: ${stats['izin'] ?? 0}',
                      const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
                  _statChip('Sakit: ${stats['sakit'] ?? 0}',
                      const Color(0xFFD97706), const Color(0xFFFFFBEB)),
                  _statChip('Alpa: ${stats['alpa'] ?? 0}',
                      const Color(0xFFDC2626), const Color(0xFFFEF2F2)),
                  if (((stats['belum'] as num?)?.toInt() ?? 0) > 0)
                    _statChip('Belum: ${stats['belum']}',
                        const Color(0xFF475569), const Color(0xFFF1F5F9)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statChip(String text, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

/// Bottom sheet input presensi & jurnal untuk satu pertemuan ekstrakurikuler
class _PertemuanPresensiSheet extends StatefulWidget {
  final Dio dio;
  final String pertemuanId;
  final VoidCallback onSaved;

  const _PertemuanPresensiSheet({
    required this.dio,
    required this.pertemuanId,
    required this.onSaved,
  });

  @override
  State<_PertemuanPresensiSheet> createState() =>
      _PertemuanPresensiSheetState();
}

class _PertemuanPresensiSheetState extends State<_PertemuanPresensiSheet> {
  static const Color _purplePrimary = Color(0xFF9333EA);

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  Map<String, dynamic> _pertemuan = {};
  List<Map<String, dynamic>> _students = [];
  String _searchQuery = '';
  String _statusSesi = 'aktif';

  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await widget.dio.get(
        ApiEndpoints.guruEkskulPertemuanDetail(widget.pertemuanId),
      );
      if (res.statusCode == 200 && res.data['success'] == true) {
        final d = Map<String, dynamic>.from(res.data['data'] as Map);
        final pt = Map<String, dynamic>.from((d['pertemuan'] as Map?) ?? {});
        if (mounted) {
          setState(() {
            _pertemuan = pt;
            _judulController.text = pt['judul_kegiatan']?.toString() ?? '';
            _catatanController.text = pt['catatan_pembina']?.toString() ?? '';
            _statusSesi = pt['status_sesi']?.toString() ?? 'aktif';
            _students = List<Map<String, dynamic>>.from(
              (d['students'] as List? ?? [])
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e)),
            );
            _isLoading = false;
          });
        }
      } else {
        throw Exception(res.data['message']?.toString() ?? 'Gagal memuat sesi');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveAll() async {
    setState(() => _isSaving = true);
    try {
      final res = await widget.dio.post(
        ApiEndpoints.guruEkskulPertemuanPresensi(widget.pertemuanId),
        data: {
          'judul_kegiatan': _judulController.text.trim(),
          'catatan_pembina': _catatanController.text.trim(),
          'status_sesi': _statusSesi,
          'students': _students
              .map((s) => {
                    'student_id': s['student_id'],
                    'status': s['status'] ?? '',
                    'keterangan': s['keterangan'] ?? '',
                  })
              .toList(),
        },
      );
      if (mounted) {
        widget.onSaved();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res.data['message']?.toString() ?? 'Presensi ekskul tersimpan.',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _markAllUnfilledHadir() {
    setState(() {
      for (final s in _students) {
        if ((s['status']?.toString() ?? '').isEmpty) {
          s['status'] = 'hadir';
        }
      }
    });
  }

  Widget _pill(
    String label,
    String value,
    Color color,
    Map<String, dynamic> row,
  ) {
    final active = row['status']?.toString() == value;
    return InkWell(
      onTap: () => setState(() => row['status'] = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? color : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? color : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _students.where((s) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return (s['name']?.toString() ?? '').toLowerCase().contains(q) ||
          (s['class_name']?.toString() ?? '').toLowerCase().contains(q);
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_errorMessage!, textAlign: TextAlign.center),
                  ),
                )
              : Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(24)),
                        border:
                            Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_pertemuan['nama_ekskul'] ?? 'Ekskul'} — Pertemuan #${_pertemuan['pertemuan_ke'] ?? '-'}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  _pertemuan['tanggal_label']?.toString() ?? '-',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _markAllUnfilledHadir,
                            icon: const Icon(Icons.done_all_rounded, size: 16),
                            label: const Text('Semua Hadir'),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),

                    // Body
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          // Jurnal Pertemuan
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: _judulController,
                                  decoration: InputDecoration(
                                    labelText: 'Judul / Materi Kegiatan',
                                    isDense: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _catatanController,
                                  maxLines: 2,
                                  decoration: InputDecoration(
                                    labelText: 'Catatan Pembina',
                                    isDense: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Text(
                                      'Status Sesi:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    ChoiceChip(
                                      label: const Text('Aktif'),
                                      selected: _statusSesi == 'aktif',
                                      selectedColor: const Color(0xFFF59E0B),
                                      labelStyle: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: _statusSesi == 'aktif'
                                            ? Colors.white
                                            : const Color(0xFF475569),
                                      ),
                                      showCheckmark: false,
                                      onSelected: (_) => setState(
                                          () => _statusSesi = 'aktif'),
                                    ),
                                    const SizedBox(width: 8),
                                    ChoiceChip(
                                      label: const Text('Selesai'),
                                      selected: _statusSesi == 'selesai',
                                      selectedColor: const Color(0xFF059669),
                                      labelStyle: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: _statusSesi == 'selesai'
                                            ? Colors.white
                                            : const Color(0xFF475569),
                                      ),
                                      showCheckmark: false,
                                      onSelected: (_) => setState(
                                          () => _statusSesi = 'selesai'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Pencarian Anggota
                          TextField(
                            onChanged: (v) => setState(() => _searchQuery = v),
                            decoration: InputDecoration(
                              hintText: 'Cari nama anggota / kelas...',
                              prefixIcon: const Icon(Icons.search_rounded, size: 18),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Daftar Anggota
                          ...filtered.map(
                            (row) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          row['name']?.toString() ?? '-',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        Text(
                                          'Kelas ${row['class_name'] ?? '-'}${row['scan_time'] != null ? ' • Scan ${row['scan_time']}' : ''}',
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _pill('H', 'hadir', const Color(0xFF059669),
                                      row),
                                  const SizedBox(width: 4),
                                  _pill('I', 'izin', const Color(0xFF2563EB),
                                      row),
                                  const SizedBox(width: 4),
                                  _pill('S', 'sakit', const Color(0xFFD97706),
                                      row),
                                  const SizedBox(width: 4),
                                  _pill('A', 'alpa', const Color(0xFFDC2626),
                                      row),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Sticky Save Button
                    SafeArea(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border:
                              Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isSaving ? null : _saveAll,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_rounded, size: 18),
                            label: Text(
                              _isSaving
                                  ? 'Menyimpan...'
                                  : 'Simpan Presensi & Jurnal',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _purplePrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
