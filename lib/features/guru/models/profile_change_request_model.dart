/// Model pengajuan perubahan Alamat & No. HP Siswa untuk ditinjau Wali Kelas
class StudentProfileChangeRequestItem {
  final String id;
  final String studentId;
  final String studentName;
  final String nisn;
  final String className;
  final String? photoUrl;
  final String? oldAddress;
  final String? newAddress;
  final String? oldNoHp;
  final String? newNoHp;
  final List<String> changedFields;
  final String status; // 'pending' | 'approved' | 'rejected'
  final String? reviewNote;
  final String? reviewerName;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  const StudentProfileChangeRequestItem({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.nisn,
    required this.className,
    this.photoUrl,
    this.oldAddress,
    this.newAddress,
    this.oldNoHp,
    this.newNoHp,
    this.changedFields = const [],
    required this.status,
    this.reviewNote,
    this.reviewerName,
    this.createdAt,
    this.reviewedAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get hasAddressChange => (newAddress ?? '') != (oldAddress ?? '');
  bool get hasNoHpChange => (newNoHp ?? '') != (oldNoHp ?? '');

  factory StudentProfileChangeRequestItem.fromJson(Map<String, dynamic> json) {
    return StudentProfileChangeRequestItem(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? 'Siswa',
      nisn: json['nisn']?.toString() ?? '-',
      className: json['class_name']?.toString() ?? '-',
      photoUrl: json['photo_url']?.toString(),
      oldAddress: json['old_address']?.toString(),
      newAddress: json['new_address']?.toString(),
      oldNoHp: json['old_no_hp']?.toString(),
      newNoHp: json['new_no_hp']?.toString(),
      changedFields: (json['changed_fields'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      status: json['status']?.toString() ?? 'pending',
      reviewNote: json['review_note']?.toString(),
      reviewerName: json['reviewer_name']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
          : null,
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.tryParse(json['reviewed_at'].toString())?.toLocal()
          : null,
    );
  }
}

class ProfileChangeRequestListResponse {
  final int pendingCount;
  final List<StudentProfileChangeRequestItem> items;

  const ProfileChangeRequestListResponse({
    required this.pendingCount,
    required this.items,
  });
}
