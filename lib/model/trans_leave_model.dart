import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

class TransLeaveModel {
  int id;
  String requesterNIK;
  String requesterName;
  String requesterJobTitle;
  String requesterKodeWilayah;
  String leavesCode;
  String leavesName;
  String leavesNotes;
  int leavesDeduction;
  int salaryDeduction;
  String family;
  String relation;
  String familyName;
  String latitude;
  String longitude;
  String ip;
  String timeStart;
  String timeEnd;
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
  List<DateTime> leaveDate;
  String attachmentName;
  String attachment;
  String canceledBy;
  DateTime canceledAt;
  String canceledReason;
  String verifiedBy;
  String veriferName;
  DateTime verifiedAt;
  String deniedBy;
  String denierName;
  DateTime deniedAt;
  String deniedReason;
  bool isPinjamCuti;
  //return from json
  String lokasiKerja;
  String golongan;
  String masaKerja;
  String jabatan;

  TransLeaveModel(
      {this.id,
      this.requesterNIK,
      this.requesterName,
      this.requesterJobTitle,
      this.requesterKodeWilayah,
      this.leavesCode,
      this.leavesName,
      this.leavesNotes,
      this.leavesDeduction,
      this.salaryDeduction,
      this.family,
      this.relation,
      this.familyName,
      this.latitude,
      this.longitude,
      this.ip,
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
      this.leaveDate,
      this.timeStart,
      this.timeEnd,
      this.attachmentName,
      this.attachment,
      this.canceledAt,
      this.canceledBy,
      this.canceledReason,
      this.verifiedBy,
      this.veriferName,
      this.verifiedAt,
      this.deniedBy,
      this.denierName,
      this.deniedAt,
      this.deniedReason,
      this.isPinjamCuti,
      this.lokasiKerja,
      this.golongan,
      this.jabatan,
      this.masaKerja});

  factory TransLeaveModel.fromJson(Map<String, dynamic> json) {
    List listDate = json['leaves_date'] ?? [];
    return TransLeaveModel(
        id: json['id'],
        requesterNIK: json['requester_nik'],
        requesterName: json['requester_name'],
        requesterJobTitle: json['requester_job_title'],
        requesterKodeWilayah: json['requester_kode_wilayah'],
        leavesCode: json['leaves_code'],
        leavesName: json['leaves_name'],
        leavesNotes: json['leaves_notes'],
        leavesDeduction: json['leaves_deduction'],
        salaryDeduction: json['salary_deduction'],
        family: json['family'],
        relation: json['relation'],
        familyName: json['family_name'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        ip: json['ip'],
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
        leaveDate: listDate.map((e) => DateTime.parse(e)).toList(),
        timeStart: json['time_start'],
        timeEnd: json['time_end'],
        attachmentName: json['attachment_name'],
        attachment: json['attachment'],
        canceledBy: json['canceled_by'],
        canceledAt: json['canceled_at'] == null
            ? null
            : DateTime.parse(json['canceled_at']),
        canceledReason: json['canceled_reason'],
        verifiedBy: json['verified_by'],
        veriferName: json['verifer_name'],
        verifiedAt: json['verified_at'] == null
            ? null
            : DateTime.parse(json['verified_at']),
        deniedBy: json['denied_by'],
        denierName: json['denier_name'],
        deniedAt: json['denied_at'] == null
            ? null
            : DateTime.parse(json['denied_at']),
        deniedReason: json['denied_reason'],
        isPinjamCuti: json['is_pinjam_cuti'] == null
            ? false
            : json['is_pinjam_cuti'] == 1
                ? true
                : false,
        lokasiKerja: json['lokasi_kerja'],
        golongan: json['golongan'],
        masaKerja: json['masa_kerja'],
        jabatan: json['jabatan']);
  }

  Map<String, dynamic> toJson() => {
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'requester_kode_wilayah': requesterKodeWilayah,
        'leaves_code': leavesCode,
        'leaves_name': leavesName,
        'leaves_notes': leavesNotes,
        'leaves_deduction': leavesDeduction,
        'salary_deduction': salaryDeduction,
        'family': family,
        'relation': relation,
        'family_name': familyName,
        'latitude': latitude,
        'longitude': longitude,
        'ip': ip,
        'requested_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(requestedAt),
        'leaves_date':
            leaveDate.map((e) => DateFormat('yyyy-MM-dd').format(e)).toList(),
        'time_start': timeStart,
        'time_end': timeEnd,
        'attachment_name': attachmentName,
        'attachment': attachment,
        'approver_nik': approverNIK,
        'approver_name': approverName,
        'approver_job_title': approverJobTitle,
        'approved_at': approvedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(approvedAt),
        'is_pinjam_cuti': isPinjamCuti == null
            ? 0
            : isPinjamCuti
                ? 1
                : false
      };

  Map<String, dynamic> toJsonEdit() => {
        'id': id,
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'requesterKodeWilayah': requesterKodeWilayah,
        'leaves_code': leavesCode,
        'leaves_name': leavesName,
        'leaves_notes': leavesNotes,
        'family': family,
        'relation': relation,
        'family_name': familyName,
        'latitude': latitude,
        'longitude': longitude,
        'ip': ip,
        'requested_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(requestedAt),
        'leaves_date':
            leaveDate.map((e) => DateFormat('yyyy-MM-dd').format(e)).toList(),
        'time_start': timeStart,
        'time_end': timeEnd,
        'attachment_name': attachmentName,
        'attachment': attachment,
        'approver_nik': approverNIK,
        'approver_name': approverName,
        'approver_job_title': approverJobTitle,
        'approved_at': approvedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(approvedAt),
        'is_pinjam_cuti': isPinjamCuti ? 1 : false
      };

  Map<String, dynamic> toJsonApprove() => {
        'id': id,
        'requester_nik': requesterNIK,
        'leave_day': leaveDate.length,
        'leaves_code': leavesCode,
        'approver_nik': approverNIK,
        'approver_name': approverName,
        'approver_job_title': approverJobTitle,
        'approved_at': approvedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(approvedAt),
        'is_pinjam_cuti': isPinjamCuti ? 1 : false
      };

  Map<String, dynamic> toJsonVerified() => {
        'id': id,
        'requester_nik': requesterNIK,
        'leave_day': leaveDate.length,
        'leaves_code': leavesCode,
        'verified_by': verifiedBy,
        'verifer_name': veriferName,
        'verified_at': verifiedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(verifiedAt),
      };

  Map<String, dynamic> toJsonReject() => {
        'id': id,
        'rejecter_nik': rejecterNik,
        'rejecter_name': rejecterName,
        'rejecter_job_title': rejecterJobTitle,
        'reject_notes': rejectNotes,
        'rejected_at': rejectedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(rejectedAt)
      };

  Map<String, dynamic> toJsonCancel() => {
        'id': id,
        'canceled_by': requesterNIK,
        'canceled_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'canceled_reason': canceledReason
      };

  Map<String, dynamic> toJsonDenied() => {
        'id': id,
        'denied_by': deniedBy,
        'denier_name': denierName,
        'denied_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'denied_reason': deniedReason
      };

  String get urlDocument {
    if (attachmentName == null || attachment == null) {
      return "";
    }
    if (attachmentName.toLowerCase().contains('.pdf')) {
      return 'https://docs.google.com/viewer?url=$baseUrl/get_file/$attachment?api_token=${appData.token}';
    } else {
      return '$baseUrl/get_file/$attachment?api_token=${appData.token}';
    }
  }

  String get dateRange {
    if (leaveDate.length == 1) {
      return DateFormat('dd MMM yyyy').format(leaveDate.first);
    }
    return '${DateFormat('dd MMM').format(leaveDate.first)} - ${DateFormat('dd MMM').format(leaveDate.last)}';
  }

  String get differenceDay {
    int differenceInDays = leaveDate.length;
    if (differenceInDays == 1) {
      return '${differenceInDays.toString()} day';
    }
    return '${differenceInDays.toString()} days';
  }

  String get timeRange {
    if (timeStart == null && timeEnd == null) {
      return '-';
    }

    return '${timeStart.substring(0, 5)} - ${timeEnd.substring(0, 5)}';
  }

  int get status {
    if (deniedBy != null) {
      return 4;
    }
    if (approverNIK == null && rejecterNik == null && canceledAt == null) {
      return 0;
    } else if (approvedAt != null) {
      return 1;
    } else if (rejectedAt != null) {
      return 2;
    } else {
      return 3;
    }
  }

  Color get colorStatus {
    if (deniedBy != null) {
      return Colors.red;
    }
    if (approverNIK == null && rejecterNik == null && canceledAt == null) {
      return Colors.blue;
    } else if (approvedAt != null) {
      if (isPinjamCuti) {
        if (verifiedAt != null) {
          return Colors.green;
        } else {
          return Colors.blue;
        }
      } else {
        return Colors.green;
      }
    } else if (rejectedAt != null) {
      return Colors.red;
    } else {
      return Colors.red;
    }
  }

  String get statusString {
    if (deniedBy != null) {
      return 'Ditolak HR';
    }
    if (approverNIK == null && rejecterNik == null && canceledAt == null) {
      return 'Permintaan';
    } else if (approvedAt != null) {
      if (isPinjamCuti) {
        if (verifiedAt != null) {
          return 'Disetujui';
        } else {
          return 'Membutuhkan Persetujuan HR';
        }
      } else {
        return 'Disetujui';
      }
    } else if (rejectedAt != null) {
      return 'Ditolak';
    } else {
      return 'Dibatalkan';
    }
  }
}

class LeaveReport {
  String month;
  int totalLeave;
  int totalPermission;
  int totalSick;

  LeaveReport(
      {this.month, this.totalLeave, this.totalPermission, this.totalSick});

  factory LeaveReport.fromJson(Map<String, dynamic> json) {
    return LeaveReport(
        month: json['month'],
        totalLeave: json['total_leave'],
        totalPermission: json['total_permission'],
        totalSick: json['total_sick']);
  }
}

class TotalApproval {
  int leave;
  int businessTrip;
  int medical;
  int businessTripClaim;
  int workOutside;
  int pinjamCuti;

  TotalApproval(
      {this.leave,
      this.businessTrip,
      this.medical,
      this.businessTripClaim,
      this.workOutside,
      this.pinjamCuti});

  factory TotalApproval.fromJson(Map<String, dynamic> json) {
    return TotalApproval(
        leave: json['leave'],
        businessTrip: json['business_trip'],
        medical: json['medical'],
        businessTripClaim: json['business_trip_claim'],
        workOutside: json['work_outside'],
        pinjamCuti: json['pinjam_cuti']);
  }

  int get totalNotif {
    int totalNotif = leave +
        businessTrip +
        medical +
        businessTripClaim +
        workOutside +
        pinjamCuti;
    return totalNotif;
  }
}
