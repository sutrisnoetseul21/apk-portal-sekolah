import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/config/app_config.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/pdf_print_util.dart';

/// Halaman Presensi Sholat Dhuha Portal Guru (Wali Kelas / Guru BK / Admin)
class PresensiSholatDhuhaScreen extends StatefulWidget {
  final String teacherName;
  final String? token;
  final String? identifier;
  final String schoolName;

  const PresensiSholatDhuhaScreen({
    super.key,
    required this.teacherName,
    this.token,
    this.identifier,
    this.schoolName = '',
  });

  @override
  State<PresensiSholatDhuhaScreen> createState() =>
      _PresensiSholatDhuhaScreenState();
}

class _PresensiSholatDhuhaScreenState extends State<PresensiSholatDhuhaScreen> {
  static const Color _amberPrimary = Color(0xFFD97706);
  static const Color _amberDark = Color(0xFF92400E);

  late final Dio _dio;
  bool _isLoading = true;
  bool _isSyncing = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _classes = [];
  String? _selectedClassId;
  String _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  String _academicYearName = '-';
  List<String> _scheduledDayLabels = [];
  bool _isHariSholatDhuha = true;

  Map<String, dynamic> _todayStats = {};
  List<Map<String, dynamic>> _students = [];

  String _statusFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dateObj = DateTime.tryParse(_selectedDate) ?? DateTime.now();
      final monthYear = DateFormat('MM-yyyy').format(dateObj);

      final response = await _dio.get(
        ApiEndpoints.guruSholatDhuhaDashboard,
        queryParameters: {
          if (_selectedClassId != null) 'class_id': _selectedClassId,
          'month_year': monthYear,
          'date': _selectedDate,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final d = Map<String, dynamic>.from(response.data['data'] as Map);
        if (mounted) {
          setState(() {
            _academicYearName =
                (d['academic_year'] as Map?)?['name']?.toString() ?? '-';
            _classes = List<Map<String, dynamic>>.from(
              (d['classes'] as List? ?? [])
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e)),
            );
            _selectedClassId = d['selected_class_id']?.toString();
            _scheduledDayLabels = (d['sholat_dhuha_day_labels'] as List? ?? [])
                .map((e) => e.toString())
                .toList();
            _isHariSholatDhuha = d['is_hari_sholat_dhuha'] != false;
            _todayStats = Map<String, dynamic>.from(
              (d['today_stats'] as Map?) ?? {},
            );
            _students = List<Map<String, dynamic>>.from(
              (d['students'] as List? ?? [])
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e)),
            );
            _isLoading = false;
          });
        }
      } else {
        throw Exception(
          response.data['message']?.toString() ??
              'Gagal memuat data Sholat Dhuha',
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.response?.data is Map
              ? (e.response?.data['message']?.toString() ??
                  'Gagal memuat data Sholat Dhuha')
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

  Future<void> _pickDate() async {
    final current = DateTime.tryParse(_selectedDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(current.year - 1),
      lastDate: DateTime(current.year + 1),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
      _loadDashboard();
    }
  }

  Future<void> _syncMorning() async {
    setState(() => _isSyncing = true);
    try {
      final res = await _dio.post(
        ApiEndpoints.guruSholatDhuhaSyncMorning,
        data: {'date': _selectedDate},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res.data['message']?.toString() ?? 'Sinkronisasi berhasil.',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
          ),
        );
        await _loadDashboard();
      }
    } on DioException catch (e) {
      if (mounted) {
        final msg = e.response?.data is Map
            ? e.response?.data['message']?.toString()
            : null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg ?? 'Gagal melakukan sinkronisasi pagi.'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _downloadRekapPdf(String type, String title) async {
    final base = AppConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final ep = ApiEndpoints.guruSholatDhuhaExport.replaceAll(RegExp(r'^/+'), '');
    final url = '$base/$ep?type=$type&date=$_selectedDate';
    await PdfPrintUtil.downloadPdf(
      context: context,
      url: url,
      title: '$title ($_selectedDate)',
      token: widget.token,
      identifier: widget.identifier,
    );
  }

  void _showExportOptions() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Unduh Rekap Sholat Dhuha (PDF)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tanggal: $_selectedDate • Tersimpan langsung di folder Download',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFEF3C7),
                  child: Icon(Icons.description_rounded, color: _amberPrimary),
                ),
                title: const Text(
                  'Rekap Harian Sholat Dhuha',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                subtitle: const Text(
                  'Ringkasan harian & daftar siswa belum melaksanakan',
                  style: TextStyle(fontSize: 11.5),
                ),
                trailing: const Icon(Icons.download_rounded, color: _amberPrimary),
                onTap: () {
                  Navigator.pop(ctx);
                  _downloadRekapPdf(
                    'rekap_harian_pdf',
                    'Rekap_Sholat_Dhuha_Harian',
                  );
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFCCFBF1),
                  child: Icon(Icons.table_chart_rounded, color: Color(0xFF0D9488)),
                ),
                title: const Text(
                  'Rekap Sholat Dhuha Per Kelas',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                subtitle: const Text(
                  'Perbandingan capaian kehadiran Dhuha tiap kelas',
                  style: TextStyle(fontSize: 11.5),
                ),
                trailing: const Icon(Icons.download_rounded, color: Color(0xFF0D9488)),
                onTap: () {
                  Navigator.pop(ctx);
                  _downloadRekapPdf(
                    'rekap_kelas_pdf',
                    'Rekap_Sholat_Dhuha_Per_Kelas',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSingleStudentModal(Map<String, dynamic> student) async {
    if (student['is_non_muslim'] == true || _selectedClassId == null) return;
    String selectedStatus = student['today_status']?.toString() ?? 'belum';
    final ket = student['keterangan']?.toString() ?? '';
    if (ket.contains('Halangan') || ket.contains('Haid')) {
      selectedStatus = 'haid';
    }
    if (selectedStatus == 'belum') selectedStatus = 'hadir';
    final ketController = TextEditingController(text: ket);
    bool isSaving = false;

    await showModalBottomSheet<void>(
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
                  student['name']?.toString() ?? 'Siswa',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'NISN: ${student['nisn'] ?? '-'} • Tanggal: $_selectedDate',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _statusChoice('hadir', 'Hadir', const Color(0xFF059669),
                        selectedStatus, (v) => setModalState(() => selectedStatus = v)),
                    _statusChoice('ijin', 'Ijin', const Color(0xFF2563EB),
                        selectedStatus, (v) => setModalState(() => selectedStatus = v)),
                    _statusChoice('haid', 'Halangan / Haid', const Color(0xFF9333EA),
                        selectedStatus, (v) => setModalState(() => selectedStatus = v)),
                    _statusChoice('tidak_hadir', 'Tidak Hadir', const Color(0xFFDC2626),
                        selectedStatus, (v) => setModalState(() => selectedStatus = v)),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ketController,
                  decoration: InputDecoration(
                    labelText: 'Keterangan (Opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          setModalState(() => isSaving = true);
                          try {
                            await _dio.post(
                              ApiEndpoints.guruSholatDhuhaManualInput,
                              data: {
                                'class_id': _selectedClassId,
                                'date': _selectedDate,
                                'students': [
                                  {
                                    'student_id': student['id'],
                                    'status': selectedStatus,
                                    'is_halangan': selectedStatus == 'haid',
                                    'keterangan': ketController.text.trim(),
                                  }
                                ],
                              },
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            await _loadDashboard();
                          } catch (e) {
                            setModalState(() => isSaving = false);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal menyimpan: $e'),
                                  backgroundColor: const Color(0xFFDC2626),
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _amberPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isSaving ? 'Menyimpan...' : 'Simpan Presensi Dhuha',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    ketController.dispose();
  }

  Future<void> _openBulkInputModal() async {
    if (_selectedClassId == null) return;
    final rows = _students
        .where((s) => s['is_non_muslim'] != true)
        .map((s) {
          String st = s['today_status']?.toString() ?? 'belum';
          final ket = s['keterangan']?.toString() ?? '';
          if (ket.contains('Halangan') || ket.contains('Haid')) st = 'haid';
          return {
            'id': s['id'],
            'name': s['name'],
            'nisn': s['nisn'],
            'status': st == 'belum' ? '' : st,
            'keterangan': ket,
          };
        })
        .toList();

    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.88,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Input Massal Sholat Dhuha',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Tanggal: $_selectedDate • ${rows.length} siswa muslim',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setModalState(() {
                          for (final r in rows) {
                            if ((r['status'] as String).isEmpty) {
                              r['status'] = 'hadir';
                            }
                          }
                        });
                      },
                      icon: const Icon(Icons.done_all_rounded, size: 16),
                      label: const Text('Semua Hadir'),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final r = rows[idx];
                    final st = r['status'] as String;
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r['name']?.toString() ?? '-',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                                Text(
                                  r['nisn']?.toString() ?? '-',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _miniPill('H', 'hadir', const Color(0xFF059669), st,
                              (v) => setModalState(() => r['status'] = v)),
                          const SizedBox(width: 4),
                          _miniPill('I', 'ijin', const Color(0xFF2563EB), st,
                              (v) => setModalState(() => r['status'] = v)),
                          const SizedBox(width: 4),
                          _miniPill('Hl', 'haid', const Color(0xFF9333EA), st,
                              (v) => setModalState(() => r['status'] = v)),
                          const SizedBox(width: 4),
                          _miniPill('A', 'tidak_hadir', const Color(0xFFDC2626), st,
                              (v) => setModalState(() => r['status'] = v)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final filled = rows
                                  .where((r) => (r['status'] as String).isNotEmpty)
                                  .map((r) => {
                                        'student_id': r['id'],
                                        'status': r['status'],
                                        'is_halangan': r['status'] == 'haid',
                                        'keterangan': r['keterangan'] ?? '',
                                      })
                                  .toList();
                              if (filled.isEmpty) return;
                              setModalState(() => isSaving = true);
                              try {
                                final res = await _dio.post(
                                  ApiEndpoints.guruSholatDhuhaManualInput,
                                  data: {
                                    'class_id': _selectedClassId,
                                    'date': _selectedDate,
                                    'students': filled,
                                  },
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        res.data['message']?.toString() ??
                                            'Presensi Sholat Dhuha tersimpan.',
                                      ),
                                      backgroundColor: const Color(0xFF059669),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                                await _loadDashboard();
                              } catch (e) {
                                setModalState(() => isSaving = false);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Gagal menyimpan: $e'),
                                      backgroundColor: const Color(0xFFDC2626),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: const Icon(Icons.save_rounded, size: 18),
                      label: Text(
                        isSaving ? 'Menyimpan...' : 'Simpan Semua Presensi Dhuha',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _amberPrimary,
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
        ),
      ),
    );
  }

  Widget _miniPill(
    String label,
    String value,
    Color color,
    String current,
    ValueChanged<String> onTap,
  ) {
    final active = current == value;
    return InkWell(
      onTap: () => onTap(value),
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

  Widget _statusChoice(
    String value,
    String label,
    Color color,
    String current,
    ValueChanged<String> onSelect,
  ) {
    final selected = current == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : const Color(0xFF334155),
        ),
      ),
      selected: selected,
      selectedColor: color,
      backgroundColor: const Color(0xFFF1F5F9),
      showCheckmark: false,
      onSelected: (_) => onSelect(value),
    );
  }

  List<Map<String, dynamic>> get _filteredStudents {
    return _students.where((s) {
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final name = (s['name']?.toString() ?? '').toLowerCase();
        final nisn = (s['nisn']?.toString() ?? '').toLowerCase();
        if (!name.contains(q) && !nisn.contains(q)) return false;
      }
      if (_statusFilter == 'all') return true;
      if (_statusFilter == 'non_muslim') return s['is_non_muslim'] == true;
      if (s['is_non_muslim'] == true) return false;
      return (s['today_status']?.toString() ?? 'belum') == _statusFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredStudents;
    final hadirCount = (_todayStats['hadir'] as num?)?.toInt() ?? 0;
    final ijinCount = (_todayStats['ijin'] as num?)?.toInt() ?? 0;
    final alpaCount = (_todayStats['tidak_hadir'] as num?)?.toInt() ?? 0;
    final belumCount = (_todayStats['belum'] as num?)?.toInt() ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _amberPrimary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Presensi Sholat Dhuha',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.schoolName.isNotEmpty ? widget.schoolName : _academicYearName,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showExportOptions,
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Unduh Rekap PDF',
          ),
          IconButton(
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wb_sunny_outlined,
                            size: 52, color: _amberPrimary),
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
              : RefreshIndicator(
                  onRefresh: _loadDashboard,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Info jadwal Dhuha
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.wb_sunny_rounded,
                                color: _amberPrimary, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isHariSholatDhuha
                                        ? 'Jadwal Sholat Dhuha Aktif'
                                        : 'Di Luar Jadwal Rutin Dhuha',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: _amberDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _scheduledDayLabels.isNotEmpty
                                        ? 'Hari rutin: ${_scheduledDayLabels.join(', ')}'
                                        : 'Tahun Ajaran: $_academicYearName',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Filter Kelas & Tanggal
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedClassId,
                              decoration: InputDecoration(
                                labelText: 'Kelas',
                                filled: true,
                                fillColor: Colors.white,
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: _classes
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c['id']?.toString(),
                                      child: Text(c['name']?.toString() ?? '-'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedClassId = val);
                                  _loadDashboard();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: InkWell(
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(12),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Tanggal',
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _selectedDate,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Icon(Icons.calendar_today_rounded,
                                        size: 15, color: _amberPrimary),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Action buttons: Input Massal & Sinkron Pagi
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _openBulkInputModal,
                              icon: const Icon(Icons.fact_check_rounded, size: 18),
                              label: const Text('Input Massal'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _amberPrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isSyncing ? null : _syncMorning,
                              icon: _isSyncing
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Icon(Icons.sync_rounded, size: 18),
                              label: const Text('Sinkron Pagi'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _amberDark,
                                side: const BorderSide(color: Color(0xFFFCD34D)),
                                backgroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Ringkasan 4 Metrik
                      Row(
                        children: [
                          _metricBox('Hadir', hadirCount, const Color(0xFF059669)),
                          const SizedBox(width: 8),
                          _metricBox('Ijin', ijinCount, const Color(0xFF2563EB)),
                          const SizedBox(width: 8),
                          _metricBox('Alpa', alpaCount, const Color(0xFFDC2626)),
                          const SizedBox(width: 8),
                          _metricBox('Belum', belumCount, const Color(0xFF64748B)),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Search + Filter Chips
                      TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: 'Cari nama siswa atau NISN...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          filled: true,
                          fillColor: Colors.white,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip('all', 'Semua (${_students.length})'),
                            _filterChip('belum', 'Belum ($belumCount)'),
                            _filterChip('hadir', 'Hadir ($hadirCount)'),
                            _filterChip('ijin', 'Ijin ($ijinCount)'),
                            _filterChip('tidak_hadir', 'Tidak Hadir ($alpaCount)'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // List Siswa
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              'Tidak ada data siswa pada filter ini.',
                              style: TextStyle(color: Color(0xFF64748B)),
                            ),
                          ),
                        )
                      else
                        ...filtered.map(_buildStudentTile),
                    ],
                  ),
                ),
    );
  }

  Widget _metricBox(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String key, String label) {
    final active = _statusFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : const Color(0xFF475569),
          ),
        ),
        selected: active,
        selectedColor: _amberPrimary,
        backgroundColor: Colors.white,
        showCheckmark: false,
        onSelected: (_) => setState(() => _statusFilter = key),
      ),
    );
  }

  Widget _buildStudentTile(Map<String, dynamic> st) {
    final isNonMuslim = st['is_non_muslim'] == true;
    final status = isNonMuslim
        ? 'non_muslim'
        : (st['today_status']?.toString() ?? 'belum');
    final ket = st['keterangan']?.toString();

    Color badgeColor;
    Color badgeBg;
    String badgeLabel;
    switch (status) {
      case 'hadir':
        badgeColor = const Color(0xFF059669);
        badgeBg = const Color(0xFFECFDF5);
        badgeLabel = 'Hadir';
        break;
      case 'ijin':
        badgeColor = const Color(0xFF2563EB);
        badgeBg = const Color(0xFFEFF6FF);
        badgeLabel =
            (ket != null && (ket.contains('Halangan') || ket.contains('Haid')))
                ? 'Halangan'
                : 'Ijin';
        break;
      case 'tidak_hadir':
        badgeColor = const Color(0xFFDC2626);
        badgeBg = const Color(0xFFFEF2F2);
        badgeLabel = 'Tidak Hadir';
        break;
      case 'non_muslim':
        badgeColor = const Color(0xFF64748B);
        badgeBg = const Color(0xFFF1F5F9);
        badgeLabel = 'Non-Muslim';
        break;
      default:
        badgeColor = const Color(0xFFD97706);
        badgeBg = const Color(0xFFFFFBEB);
        badgeLabel = 'Belum Diisi';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: isNonMuslim ? null : () => _openSingleStudentModal(st),
        dense: true,
        title: Text(
          st['name']?.toString() ?? '-',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
        subtitle: Text(
          'NISN: ${st['nisn'] ?? '-'}${ket != null && ket.isNotEmpty ? ' • $ket' : ''}',
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            badgeLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: badgeColor,
            ),
          ),
        ),
      ),
    );
  }
}
