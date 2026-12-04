import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

class MedicalClaimModel {
  String id;
  String requesterNIK;
  String requesterName;
  String requesterJobTitle;
  String requesterJobLevel;
  String medicalTypeCode;
  String medicalTypeName;
  String latitude;
  String longitude;
  DateTime requestedAt;
  String approverNIK;
  String approverName;
  String approverJobTitle;
  DateTime approvedAt;
  String rejecterNik;
  String rejecterName;
  String rejecterJobTitle;
  String rejectNotes;
  DateTime rejectedAt;
  DateTime createdAt;
  String canceledBy;
  DateTime canceledAt;
  String canceledReason;
  String verifiedBy;
  String verifiedName;
  DateTime verifiedAt;
  String deniedBy;
  String denierName;
  DateTime deniedAt;
  String deniedReason;
  List<MedicalClaimDetail> medicalDetail;

  MedicalClaimModel(
      {this.id,
      this.requesterNIK,
      this.requesterName,
      this.requesterJobTitle,
      this.requesterJobLevel,
      this.medicalTypeCode,
      this.medicalTypeName,
      this.latitude,
      this.longitude,
      this.requestedAt,
      this.approverNIK,
      this.approverName,
      this.approverJobTitle,
      this.approvedAt,
      this.rejecterNik,
      this.rejecterName,
      this.rejecterJobTitle,
      this.rejectNotes,
      this.rejectedAt,
      this.createdAt,
      this.medicalDetail,
      this.canceledAt,
      this.canceledBy,
      this.canceledReason,
      this.verifiedBy,
      this.verifiedName,
      this.verifiedAt,
      this.deniedBy,
      this.denierName,
      this.deniedAt,
      this.deniedReason});

  factory MedicalClaimModel.fromJson(Map<String, dynamic> json) {
    List detail = json['medical_detail'] ?? [];
    return MedicalClaimModel(
        id: json['id'],
        requesterNIK: json['requester_nik'],
        requesterName: json['requester_name'],
        requesterJobTitle: json['requester_job_title'],
        requesterJobLevel: json['requester_job_level'],
        medicalTypeCode: json['medical_type_code'],
        medicalTypeName: json['medical_type_name'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        requestedAt: DateTime.parse(json['requested_at']),
        approverNIK: json['approver_nik'],
        approverName: json['approver_name'],
        approverJobTitle: json['approver_job_title'],
        approvedAt: json['approved_at'] == null
            ? null
            : DateTime.parse(json['approved_at']),
        rejecterNik: json['rejecter_nik'],
        rejecterName: json['rejecter_name'],
        rejecterJobTitle: json['rejecter_job_title'],
        rejectNotes: json['reject_notes'],
        rejectedAt: json['rejected_at'] == null
            ? null
            : DateTime.parse(json['rejected_at']),
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at']),
        canceledBy: json['canceled_by'],
        canceledAt: json['canceled_at'] == null
            ? null
            : DateTime.parse(json['canceled_at']),
        canceledReason: json['canceled_reason'],
        verifiedBy: json['verified_by'],
        verifiedName: json['verifer_name'],
        verifiedAt: json['verified_at'] == null
            ? null
            : DateTime.parse(json['verified_at']),
        deniedBy: json['denied_by'],
        denierName: json['denier_name'],
        deniedAt: json['denied_at'] == null
            ? null
            : DateTime.parse(json['denied_at']),
        deniedReason: json['denied_reason'],
        medicalDetail: detail.isNotEmpty
            ? (detail.map((x) => MedicalClaimDetail.fromJson(x))).toList()
            : []);
  }

  Map<String, dynamic> toJson() => {
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'requester_job_level': requesterJobLevel,
        'medical_type_code': medicalTypeCode,
        'medical_type_name': medicalTypeName,
        'latitude': latitude,
        'longitude': longitude,
        'requested_at':
            DateFormat('yyyy-MM-dd hh:mm:ss').format(DateTime.now()),
        'medical_detail': medicalDetail.map((x) => x.toJson()).toList()
      };

  Map<String, dynamic> toJsonEdit() => {
        'id': id,
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'requester_job_level': requesterJobLevel,
        'medical_type_code': medicalTypeCode,
        'medical_type_name': medicalTypeName,
        'latitude': latitude,
        'longitude': longitude,
        'requested_at':
            DateFormat('yyyy-MM-dd hh:mm:ss').format(DateTime.now()),
        'medical_detail': medicalDetail.map((x) => x.toJsonEdit()).toList()
      };

  Map<String, dynamic> toJsonApprove() => {
        'id': id,
        'approver_nik': approverNIK,
        'approver_name': approverName,
        'approver_job_title': approverJobTitle,
        'approved_at': approvedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(approvedAt),
      };

  Map<String, dynamic> toJsonReject() => {
        'id': id,
        'rejecter_nik': rejecterNik,
        'rejecter_name': rejecterName,
        'rejecter_job_title': rejecterJobTitle,
        'reject_notes': rejectNotes,
        'rejected_at': rejectedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(rejectedAt),
        'requester_nik': requesterNIK,
        'medical_type_code': medicalTypeCode
      };

  Map<String, dynamic> toJsonCancel() => {
        'id': id,
        'canceled_by': requesterNIK,
        'canceled_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'canceler_name': requesterName,
        'canceled_reason': canceledReason,
        'requester_nik': requesterNIK,
        'medical_type_code': medicalTypeCode
      };

  int get status {
    if (approverNIK == null && rejecterNik == null) {
      return 0;
    } else if (approvedAt != null) {
      return 1;
    } else {
      return 2;
    }
  }
}

class MedicalClaimDetail {
  String id;
  String idMedicalClaim;
  DateTime medicalDate;
  bool claimForFamily;
  String kodeHubunganKeluarga;
  String namaKeluarga;
  String klasifikasiPenyakit;
  String reason;
  int costPerNight;
  int totalClaim;
  int totalPaidByCompany;
  int totalPaidByEmployee;
  List<MedicalClaimDocument> documents;

  MedicalClaimDetail(
      {this.id,
      this.idMedicalClaim,
      this.medicalDate,
      this.claimForFamily = false,
      this.kodeHubunganKeluarga,
      this.namaKeluarga,
      this.klasifikasiPenyakit,
      this.reason,
      this.costPerNight,
      this.totalClaim,
      this.totalPaidByCompany,
      this.totalPaidByEmployee = 0,
      this.documents});

  factory MedicalClaimDetail.fromJson(Map<String, dynamic> json) {
    List document = json['document'] ?? [];
    return MedicalClaimDetail(
        id: json['id'],
        idMedicalClaim: json['id_medical_claim_01'],
        medicalDate: DateTime.parse(json['medical_date']),
        claimForFamily: json['claim_for_family'] == 1 ? true : false,
        kodeHubunganKeluarga: json['kode_hubungan_keluarga'],
        namaKeluarga: json['nama_keluarga'],
        klasifikasiPenyakit: json['klasifikasi_penyakit'],
        reason: json['reason'],
        costPerNight: json['cost_per_night'],
        totalClaim: json['total_claim'],
        totalPaidByCompany: json['total_paid_by_company'],
        totalPaidByEmployee: json['total_paid_by_employee'],
        documents: document.isNotEmpty
            ? (document.map((x) => MedicalClaimDocument.fromJson(x))).toList()
            : []);
  }

  Map<String, dynamic> toJson() => {
        'medical_date': DateFormat('yyyy-MM-dd').format(medicalDate),
        'claim_for_family': claimForFamily ?? 0 ? 1 : 0,
        'kode_hubungan_keluarga': kodeHubunganKeluarga,
        'nama_keluarga': namaKeluarga,
        'klasifikasi_penyakit': klasifikasiPenyakit,
        'reason': reason,
        'cost_per_night': costPerNight,
        'total_claim': totalClaim,
        'total_paid_by_company': totalPaidByCompany,
        'total_paid_by_employee': totalPaidByEmployee,
        'document': documents.map((x) => x.toJson()).toList()
      };

  Map<String, dynamic> toJsonEdit() => {
        'id': id,
        'medical_date': DateFormat('yyyy-MM-dd').format(medicalDate),
        'claim_for_family': claimForFamily ?? 0 ? 1 : 0,
        'kode_hubungan_keluarga': kodeHubunganKeluarga,
        'nama_keluarga': namaKeluarga,
        'klasifikasi_penyakit': klasifikasiPenyakit,
        'reason': reason,
        'cost_per_night': costPerNight,
        'total_claim': totalClaim,
        'total_paid_by_company': totalPaidByCompany,
        'total_paid_by_employee': totalPaidByEmployee,
        'document': documents.map((x) => x.toJsonEdit()).toList()
      };
}

class MedicalClaimDocument {
  String id;
  String refId;
  String refInduk;
  String documentCode;
  String documentName;
  String document;
  String base64Document;
  String fileName;
  bool required;
  bool remove;

  MedicalClaimDocument(
      {this.id,
      this.refId,
      this.refInduk,
      this.documentCode,
      this.documentName,
      this.document,
      this.base64Document,
      this.fileName,
      this.required,
      this.remove = false});

  factory MedicalClaimDocument.fromJson(Map<String, dynamic> json) {
    return MedicalClaimDocument(
      id: json['id'],
      refId: json['ref_id'],
      refInduk: json['ref_induk'],
      documentCode: json['document_code'],
      documentName: json['document_name'],
      document: json['photo'],
      fileName: json['file_name'],
    );
  }

  Map<String, dynamic> toJson() => {
        'document_code': documentCode,
        'document_name': documentName,
        'photo': base64Document,
        'file_name': fileName,
      };

  Map<String, dynamic> toJsonEdit() => {
        'id': id,
        'document_code': documentCode,
        'document_name': documentName,
        'photo': base64Document,
        'file_name': fileName,
        'remove': remove ? 1 : 0
      };

  String get urlDocument {
    if (document != null) {
      if (fileName == null) {
        return '$baseUrl/get_file/$document?api_token=${appData.token}';
      }
      if (fileName.toLowerCase().contains('.pdf')) {
        return 'https://docs.google.com/viewer?url=$baseUrl/get_file/$document?api_token=${appData.token}';
      } else {
        return '$baseUrl/get_file/$document?api_token=${appData.token}';
      }
    }
    return null;
  }
}

class DocumentModel {
  String documentCode;
  String documentName;
  bool required;

  DocumentModel({this.documentCode, this.documentName, this.required});

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
        documentCode: json['document_code'],
        documentName: json['document_name'],
        required: json['required'] == 1 ? true : false);
  }
}

class PlafonMedical {
  String nik;
  String medicalType;
  int plafon;
  int maxPlafonHarian;
  int usedPlafon;

  PlafonMedical(
      {this.nik,
      this.medicalType,
      this.plafon,
      this.maxPlafonHarian,
      this.usedPlafon});

  factory PlafonMedical.fromJson(Map<String, dynamic> json) {
    return PlafonMedical(
        nik: json['nik'],
        medicalType: json['medical_type'],
        plafon: json['plafon'],
        maxPlafonHarian: json['max_plafon_harian'],
        usedPlafon: json['used_plafon']);
  }

  int get plafonRemaining {
    if (plafon != null && usedPlafon != null) {
      return plafon - usedPlafon;
    } else {
      return 0;
    }
  }
}

class FamilyModel {
  String kodeHubunganKeluarga;
  String statusHubunganKeluarga;
  String kodeStatusPernikahan;
  String nama;
  DateTime tglLahir;
  String flagStatus;
  int usia;

  FamilyModel(
      {this.kodeHubunganKeluarga,
      this.statusHubunganKeluarga,
      this.kodeStatusPernikahan,
      this.nama,
      this.tglLahir,
      this.flagStatus,
      this.usia});

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
        kodeHubunganKeluarga: json['kode_hubungan_keluarga'],
        statusHubunganKeluarga: json['status_hubungan_keluarga'],
        kodeStatusPernikahan: json['kode_status_pernikahan'],
        nama: json['nama'],
        tglLahir: DateTime.parse(json['tgl_lahir']),
        flagStatus: json['flag_status'],
        usia: json['usia']);
  }
}

class HubunganKeluarga {
  String kodeHubunganKeluarga;
  String statusHubunganKeluarga;

  HubunganKeluarga({this.kodeHubunganKeluarga, this.statusHubunganKeluarga});

  factory HubunganKeluarga.fromJson(Map<String, dynamic> json) {
    return HubunganKeluarga(
        kodeHubunganKeluarga: json['kode_hubungan_keluarga'],
        statusHubunganKeluarga: json['status_hubungan_keluarga']);
  }
}

class MedicalPlafonModel {
  String month;
  int totalClaim;
  int remainPlafon;

  MedicalPlafonModel({
    this.month,
    this.totalClaim,
    this.remainPlafon,
  });

  factory MedicalPlafonModel.fromJson(Map<String, dynamic> json) {
    return MedicalPlafonModel(
      month: json['month'],
      totalClaim: json['total_claim'],
      remainPlafon: json['remain_plafon'],
    );
  }
}

class RemainingPlafonModel {
  int usedPlafon;
  int remainPlafon;

  RemainingPlafonModel({
    this.usedPlafon,
    this.remainPlafon,
  });

  factory RemainingPlafonModel.fromJson(Map<String, dynamic> json) {
    return RemainingPlafonModel(
      usedPlafon: json['used_plafon'],
      remainPlafon: json['remain_plafon'],
    );
  }
}

class AvailableMedical {
  bool frameLens;
  bool lens;
  bool persalinanNormal;
  bool persalinanCaecar;

  AvailableMedical(
      {this.frameLens,
      this.lens,
      this.persalinanNormal,
      this.persalinanCaecar});

  factory AvailableMedical.fromJson(Map<String, dynamic> json) {
    return AvailableMedical(
        frameLens: json['frame_lens'],
        lens: json['lens'],
        persalinanNormal: json['persalinan_normal'],
        persalinanCaecar: json['persalinan_caecar']);
  }
}
