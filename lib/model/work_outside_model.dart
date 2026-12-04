import 'package:intl/intl.dart';

class WorkOutsideModel {
  int id;
  String requesterNIK;
  String requesterName;
  String requesterJobTitle;
  String reason;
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
  String canceledBy;
  DateTime canceledAt;
  String canceledReason;

  WorkOutsideModel(
      {this.id,
      this.requesterNIK,
      this.requesterName,
      this.requesterJobTitle,
      this.reason,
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
      this.timeStart,
      this.timeEnd,
      this.canceledAt,
      this.canceledBy,
      this.canceledReason});

  factory WorkOutsideModel.fromJson(Map<String, dynamic> json) {
    return WorkOutsideModel(
        id: json['id'],
        requesterNIK: json['requester_nik'],
        requesterName: json['requester_name'],
        requesterJobTitle: json['requester_job_title'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        ip: json['ip'],
        reason: json['reason'],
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
        timeStart: json['time_start'],
        timeEnd: json['time_end'],
        canceledBy: json['canceled_by'],
        canceledAt: json['canceled_at'] == null
            ? null
            : DateTime.parse(json['canceled_at']),
        canceledReason: json['canceled_reason']);
  }

  Map<String, dynamic> toJson() => {
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'latitude': latitude,
        'longitude': longitude,
        'ip': ip,
        'requested_at':
            DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'time_start': timeStart,
        'time_end': timeEnd,
        'approver_nik': approverNIK,
        'approver_name': approverName,
        'approver_job_title': approverJobTitle,
        'reason': reason,
        'approved_at': approvedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(approvedAt),
      };

  Map<String, dynamic> toJsonEdit() => {
        'id': id,
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'latitude': latitude,
        'longitude': longitude,
        'ip': ip,
        'requested_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(requestedAt),
        'time_start': timeStart,
        'time_end': timeEnd,
        'approver_nik': approverNIK,
        'approver_name': approverName,
        'approver_job_title': approverJobTitle,
        'approved_at': approvedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(approvedAt),
      };

  Map<String, dynamic> toJsonApprove() => {
        'id': id,
        'requester_nik': requesterNIK,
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
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(rejectedAt)
      };

  Map<String, dynamic> toJsonCancel() => {
        'id': id,
        'canceled_by': requesterNIK,
        'canceled_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'canceled_reason': canceledReason
      };

  String get timeRange {
    if (timeStart == null && timeEnd == null) {
      return '-';
    }

    return '${timeStart.substring(0, 5)} - ${timeEnd.substring(0, 5)}';
  }

  int get status {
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
}
