/// Model Status Ajuan Perubahan Alamat / No. HP Siswa
class SiswaProfileChangeRequestInfo {
  final String id;
  final String status; // 'pending' | 'approved' | 'rejected'
  final String oldAddress;
  final String newAddress;
  final String oldNoHp;
  final String newNoHp;
  final String? rejectionReason;
  final String? reviewedByName;
  final String? reviewedAt;
  final String? createdAt;
  final String? updatedAt;

  const SiswaProfileChangeRequestInfo({
    required this.id,
    required this.status,
    this.oldAddress = '',
    this.newAddress = '',
    this.oldNoHp = '',
    this.newNoHp = '',
    this.rejectionReason,
    this.reviewedByName,
    this.reviewedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory SiswaProfileChangeRequestInfo.fromJson(Map<String, dynamic> json) {
    return SiswaProfileChangeRequestInfo(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      oldAddress: json['old_address']?.toString() ?? '',
      newAddress: json['new_address']?.toString() ?? '',
      oldNoHp: json['old_no_hp']?.toString() ?? '',
      newNoHp: json['new_no_hp']?.toString() ?? '',
      rejectionReason: json['rejection_reason']?.toString(),
      reviewedByName: json['reviewed_by_name']?.toString(),
      reviewedAt: json['reviewed_at']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class SiswaProfilDetail {
  final String studentId;
  final String? userId;
  final String name;
  final String nisn;
  final String nis;
  final String email;
  final String className;
  final String academicYear;
  final String status;
  final String gender;
  final String genderLabel;
  final String religion;
  final String birthPlace;
  final String? birthDate;
  final String birthInfo;
  final String address;
  final String noHp;
  final String? photoUrl;
  final bool allowPhotoUpload;
  final String namaAyah;
  final String pekerjaanAyah;
  final String namaIbu;
  final String pekerjaanIbu;
  final String namaWali;
  final String pekerjaanWali;
  final String noHpOrangTua;
  final String barcodeCode;
  final SiswaProfileChangeRequestInfo? pendingChangeRequest;
  final SiswaProfileChangeRequestInfo? lastReviewedRequest;

  const SiswaProfilDetail({
    required this.studentId,
    this.userId,
    required this.name,
    required this.nisn,
    required this.nis,
    required this.email,
    required this.className,
    required this.academicYear,
    required this.status,
    required this.gender,
    required this.genderLabel,
    required this.religion,
    required this.birthPlace,
    this.birthDate,
    required this.birthInfo,
    required this.address,
    required this.noHp,
    this.photoUrl,
    required this.allowPhotoUpload,
    required this.namaAyah,
    required this.pekerjaanAyah,
    required this.namaIbu,
    required this.pekerjaanIbu,
    required this.namaWali,
    required this.pekerjaanWali,
    required this.noHpOrangTua,
    required this.barcodeCode,
    this.pendingChangeRequest,
    this.lastReviewedRequest,
  });

  factory SiswaProfilDetail.fromJson(Map<String, dynamic> json) {
    final pendingJson = json['pending_change_request'];
    final reviewedJson = json['last_reviewed_request'];

    return SiswaProfilDetail(
      studentId: json['student_id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      name: json['name']?.toString() ?? '',
      nisn: json['nisn']?.toString() ?? '-',
      nis: json['nis']?.toString() ?? '-',
      email: json['email']?.toString() ?? '-',
      className: json['class_name']?.toString() ?? '-',
      academicYear: json['academic_year']?.toString() ?? '-',
      status: json['status']?.toString() ?? 'aktif',
      gender: json['gender']?.toString() ?? 'L',
      genderLabel: json['gender_label']?.toString() ?? 'Laki-laki',
      religion: json['religion']?.toString() ?? '-',
      birthPlace: json['birth_place']?.toString() ?? '-',
      birthDate: json['birth_date']?.toString(),
      birthInfo: json['birth_info']?.toString() ?? '-',
      address: json['address']?.toString() ?? '',
      noHp: json['no_hp']?.toString() ?? '',
      photoUrl: json['photo_url']?.toString(),
      allowPhotoUpload: json['allow_photo_upload'] == true,
      namaAyah: json['nama_ayah']?.toString() ?? '-',
      pekerjaanAyah: json['pekerjaan_ayah']?.toString() ?? '-',
      namaIbu: json['nama_ibu']?.toString() ?? '-',
      pekerjaanIbu: json['pekerjaan_ibu']?.toString() ?? '-',
      namaWali: json['nama_wali']?.toString() ?? '-',
      pekerjaanWali: json['pekerjaan_wali']?.toString() ?? '-',
      noHpOrangTua: json['no_hp_orang_tua']?.toString() ?? '-',
      barcodeCode: json['barcode_code']?.toString() ?? '',
      pendingChangeRequest: pendingJson is Map<String, dynamic>
          ? SiswaProfileChangeRequestInfo.fromJson(pendingJson)
          : null,
      lastReviewedRequest: reviewedJson is Map<String, dynamic>
          ? SiswaProfileChangeRequestInfo.fromJson(reviewedJson)
          : null,
    );
  }

  SiswaProfilDetail copyWith({
    String? address,
    String? noHp,
    String? noHpOrangTua,
    String? photoUrl,
    SiswaProfileChangeRequestInfo? pendingChangeRequest,
    SiswaProfileChangeRequestInfo? lastReviewedRequest,
  }) {
    return SiswaProfilDetail(
      studentId: studentId,
      userId: userId,
      name: name,
      nisn: nisn,
      nis: nis,
      email: email,
      className: className,
      academicYear: academicYear,
      status: status,
      gender: gender,
      genderLabel: genderLabel,
      religion: religion,
      birthPlace: birthPlace,
      birthDate: birthDate,
      birthInfo: birthInfo,
      address: address ?? this.address,
      noHp: noHp ?? this.noHp,
      photoUrl: photoUrl ?? this.photoUrl,
      allowPhotoUpload: allowPhotoUpload,
      namaAyah: namaAyah,
      pekerjaanAyah: pekerjaanAyah,
      namaIbu: namaIbu,
      pekerjaanIbu: pekerjaanIbu,
      namaWali: namaWali,
      pekerjaanWali: pekerjaanWali,
      noHpOrangTua: noHpOrangTua ?? this.noHpOrangTua,
      barcodeCode: barcodeCode,
      pendingChangeRequest: pendingChangeRequest ?? this.pendingChangeRequest,
      lastReviewedRequest: lastReviewedRequest ?? this.lastReviewedRequest,
    );
  }
}

class SiswaProfilResponse {
  final bool success;
  final String message;
  final SiswaProfilDetail? data;

  const SiswaProfilResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SiswaProfilResponse.fromJson(Map<String, dynamic> json) {
    return SiswaProfilResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? SiswaProfilDetail.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}
