import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';

class TypeClaim {
  String tunjanganMakanPagi = "T0001";
  String tunjanganMakanSiang = "T0002";
  String tunjanganMakanMalam = "T0003";
  String tunjanganUangSaku = "T0004";
  String tunjanganMenginap = "T0005";
  String tunjanganSupirHariLibur = "T0006";
  String tunjanganInsentifSupir = "T0007";
  String tunjanganMakan = 'T0008';
  String tunjanganLainLain = 'T0009';
}

class OtherType {
  String code;
  String name;

  OtherType({this.code, this.name});
}

class BusinessTripClaimModel {
  String id;
  String businessTripId;
  String requesterNIK;
  String requesterName;
  String requesterJobTitle;
  String description;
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
  BusinessTripModel businessTrip;
  List<BusinessTripClaimDetail> details;
  List<BusinessTripClaimAttachment> attachments;

  BusinessTripClaimModel(
      {this.id,
      this.businessTripId,
      this.requesterNIK,
      this.requesterName,
      this.requesterJobTitle,
      this.description,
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
      this.canceledBy,
      this.canceledAt,
      this.canceledReason,
      this.businessTrip,
      this.details,
      this.attachments});

  factory BusinessTripClaimModel.fromJson(Map<String, dynamic> json) {
    List l = json['details'] ?? [];
    List a = json['attachment'] ?? [];
    var bTrip = json['business_trip'];
    return BusinessTripClaimModel(
      id: json['id'],
      businessTripId: json['business_trip_id_01'],
      requesterNIK: json['requester_nik'],
      requesterName: json['requester_name'],
      requesterJobTitle: json['requester_job_title'],
      description: json['description'],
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
      createdAt: DateTime.parse(json['created_at']),
      canceledBy: json['canceled_by'],
      canceledAt: json['canceled_at'] == null
          ? null
          : DateTime.parse(json['canceled_at']),
      canceledReason: json['canceled_reason'],
      businessTrip: bTrip == null ? null : BusinessTripModel.fromJson(bTrip),
      details: l.isNotEmpty
          ? (l.map((x) => BusinessTripClaimDetail.fromJson(x))).toList()
          : [],
      attachments: a.isNotEmpty
          ? (l.map((x) => BusinessTripClaimAttachment.fromJson(x))).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
        'business_trip_id_01': businessTripId,
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'requested_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(requestedAt),
        'details': details.map((x) => x.toJson()).toList(),
        'attachments': attachments.map((x) => x.toJson()).toList(),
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
        'rejected_at ': rejectedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(rejectedAt)
      };

  Map<String, dynamic> toJsonCancel() => {
        'id': id,
        'canceled_by': requesterNIK,
        'canceled_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'canceled_reason': canceledReason
      };

  int get totalTunjanganMakan {
    int total = 0;
    if (appData.user.currentJob.kodeTingkatJabatan.contains('G') ||
        appData.user.currentJob.kodeTingkatJabatan.contains('H')) {
      for (var x in details) {
        if (x.kodeTypeTunjangan == TypeClaim().tunjanganMakan) {
          total += x.nominal;
        }
      }
    } else {
      for (var x in details) {
        if (x.kodeTypeTunjangan == TypeClaim().tunjanganMakanPagi ||
            x.kodeTypeTunjangan == TypeClaim().tunjanganMakanSiang ||
            x.kodeTypeTunjangan == TypeClaim().tunjanganMakanMalam) {
          total += x.nominal ?? 0;
        }
      }
    }

    return total;
  }

  List<String> get groupCurrency {
    List<String> currency = [];
    for (var x in details) {
      currency.add(x.currency);
    }
    return currency.toSet().toList();
  }

  int get totalTunjanganSakuIDR {
    int total = 0;
    if (appData.user.currentJob.kodeTingkatJabatan.contains('G') ||
        appData.user.currentJob.kodeTingkatJabatan.contains('H')) {
      return 0;
    } else {
      for (var x in details) {
        if (x.kodeTypeTunjangan == TypeClaim().tunjanganUangSaku &&
            x.currency == 'IDR') {
          total += x.nominal;
        }
      }
    }

    return total;
  }

  int get totalTunjanganSakuUSD {
    int total = 0;
    if (appData.user.currentJob.kodeTingkatJabatan.contains('G') ||
        appData.user.currentJob.kodeTingkatJabatan.contains('H')) {
      return 0;
    } else {
      for (var x in details) {
        if (x.kodeTypeTunjangan == TypeClaim().tunjanganUangSaku &&
            x.currency == 'USD') {
          total += x.nominal;
        }
      }
    }

    return total;
  }

  int get totalTunjanganMenginap {
    int total = 0;
    if (appData.user.currentJob.kodeTingkatJabatan.contains('G') ||
        appData.user.currentJob.kodeTingkatJabatan.contains('H')) {
      return 0;
    } else {
      for (var x in details) {
        if (x.kodeTypeTunjangan == TypeClaim().tunjanganMenginap) {
          total += x.nominal;
        }
      }
    }

    return total;
  }

  int get totalTunjanganlainLain {
    int total = 0;

    for (var x in details) {
      if (x.kodeTypeTunjangan == TypeClaim().tunjanganLainLain) {
        total += x.nominal;
      }
    }

    return total;
  }

  int get grandTotalIDR {
    return totalTunjanganMakan +
        totalTunjanganSakuIDR +
        totalTunjanganlainLain +
        totalTunjanganMenginap;
  }

  int get grandTotalUSD {
    return totalTunjanganSakuUSD;
  }
}

class BusinessTripClaimDetail {
  String id;
  String businessTripClaimId;
  DateTime claimDate;
  String kodeTypeTunjangan;
  int nominal;
  String currency;
  String description;
  String type;
  String otherType;
  String routeId;
  int totalDays; // hanya untuk tampilan saja

  BusinessTripClaimDetail(
      {this.id,
      this.businessTripClaimId,
      this.claimDate,
      this.description,
      this.kodeTypeTunjangan,
      this.nominal,
      this.currency,
      this.type,
      this.otherType,
      this.routeId,
      this.totalDays = 0});

  factory BusinessTripClaimDetail.fromJson(Map<String, dynamic> json) {
    return BusinessTripClaimDetail(
        id: json['id'],
        businessTripClaimId: json['business_trip_claim_id_01'],
        claimDate: DateTime.parse(json['claim_date']),
        description: json['description'],
        nominal: json['nominal'],
        currency: json['currency'],
        kodeTypeTunjangan: json['kode_type_tunjangan']);
  }

  Map<String, dynamic> toJson() => {
        'claim_date': DateFormat('yyyy-MM-dd HH:mm:ss').format(claimDate),
        'description': description,
        'nominal': nominal,
        'currency': currency ?? 'IDR',
        'kode_type_tunjangan': kodeTypeTunjangan,
      };
}

class BusinessTripClaimAttachment {
  String id;
  String businessTripClaimId;
  String attachmentName;
  String attachment;

  BusinessTripClaimAttachment(
      {this.id,
      this.businessTripClaimId,
      this.attachment,
      this.attachmentName});

  factory BusinessTripClaimAttachment.fromJson(Map<String, dynamic> json) {
    return BusinessTripClaimAttachment(
      id: json['id'],
      businessTripClaimId: json['business_trip_claim_id_01'],
      attachment: json['attachment'],
      attachmentName: json['attachment_name'],
    );
  }

  Map<String, dynamic> toJson() => {
        'attachment': attachment,
        'attachment_name': attachmentName,
      };
}

class TunjanganPerjalananDinas {
  String routeId;
  DateTime dateStart;
  DateTime dateEnd;
  String timeStart;
  String timeEnd;
  String locationFromCode;
  String locationFrom;
  String locationToCode;
  String locationTo;
  String cityFromCode;
  String cityFrom;
  String cityToCode;
  String cityTo;
  List<DetailTunjangan> detailTunjanganPerRute;
  List<ClaimDetail> claimDetail;
  bool selectAll; // hanya untuk tampilan saja

  TunjanganPerjalananDinas(
      {this.routeId,
      this.dateStart,
      this.dateEnd,
      this.timeStart,
      this.timeEnd,
      this.locationFromCode,
      this.locationFrom,
      this.locationToCode,
      this.locationTo,
      this.cityFromCode,
      this.cityFrom,
      this.cityToCode,
      this.cityTo,
      this.detailTunjanganPerRute,
      this.claimDetail,
      this.selectAll = false});

  TunjanganPerjalananDinas.fromJson(Map<String, dynamic> json) {
    routeId = json['route_id'];
    dateStart =
        json['date_start'] == null ? null : DateTime.parse(json['date_start']);
    dateEnd =
        json['date_end'] == null ? null : DateTime.parse(json['date_end']);
    timeStart = json['time_start'];
    timeEnd = json['time_end'];
    locationFromCode = json['location_from_code'] ?? '';
    locationFrom = json['location_from'];
    locationToCode = json['location_to_code'] ?? '';
    locationTo = json['location_to'];
    cityFromCode = json['city_from_code'] ?? '';
    cityFrom = json['city_from'];
    cityToCode = json['city_to_code'];
    cityTo = json['city_to'];
    if (json['claim_by_trip'] != null) {
      detailTunjanganPerRute = <DetailTunjangan>[];
      json['claim_by_trip'].forEach((v) {
        detailTunjanganPerRute.add(DetailTunjangan.fromJson(v));
      });
    }
    if (json['claim_by_day'] != null) {
      claimDetail = <ClaimDetail>[];
      json['claim_by_day'].forEach((v) {
        claimDetail.add(ClaimDetail.fromJson(v));
      });
    }
  }
}

class ClaimDetail {
  DateTime date;
  List<DetailTunjangan> detail;

  ClaimDetail({this.date, this.detail});

  ClaimDetail.fromJson(Map<String, dynamic> json) {
    date = json['date'] == null ? null : DateTime.parse(json['date']);
    if (json['detail'] != null) {
      detail = <DetailTunjangan>[];
      json['detail'].forEach((v) {
        detail.add(DetailTunjangan.fromJson(v));
      });
    }
  }
}

class DetailTunjangan {
  String kodeTunjanganDinas;
  String namaTunjangan;
  int nominal;
  String satuan;
  String currency;

  DetailTunjangan(
      {this.kodeTunjanganDinas, this.nominal, this.satuan, this.currency});

  DetailTunjangan.fromJson(Map<String, dynamic> json) {
    kodeTunjanganDinas = json['kode_tunjangan_dinas'];
    namaTunjangan = json['nama_type_tunjangan'];
    nominal = json['nominal'];
    satuan = json['satuan'];
    currency = json['currency'];
  }
}
