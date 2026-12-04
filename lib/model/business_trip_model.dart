// ignore_for_file: prefer_null_aware_operators

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';

enum ModulType { dinas, misi }
enum Destination { lokasiOperasional, luarKota, luarNegeri }
enum TripType { oneTrip, roundTrip, multiTrip }
enum Transportation { pesawat, kapal, other }
enum Acomodation { hotel }

extension ModulTypeExtension on ModulType {
  CanvasModel get type {
    switch (this) {
      case ModulType.misi:
        return CanvasModel(
            code: 'MISI',
            name: 'Misi',
            imgUrl: 'assets/icon/business_trip/pilot.png',
            width: 100);
      case ModulType.dinas:
        return CanvasModel(
            code: 'BTRIP',
            name: 'Dinas',
            imgUrl: 'assets/icon/manager_management/trip_approval.png',
            width: 100);
      default:
        return null;
    }
  }
}

extension DestinationExtension on Destination {
  CanvasModel get destination {
    switch (this) {
      case Destination.lokasiOperasional:
        return CanvasModel(
            code: 'DP',
            name: 'Lokasi Operasional',
            imgUrl: 'assets/icon/business_trip/dalam_provinsi.png',
            width: 100);
      case Destination.luarKota:
        return CanvasModel(
            code: 'LP',
            name: 'Luar Kota',
            imgUrl: 'assets/icon/business_trip/luar_provinsi.png',
            width: 100);
      case Destination.luarNegeri:
        return CanvasModel(
            code: 'LN',
            name: 'Luar Negeri',
            imgUrl: 'assets/icon/business_trip/luar_negeri.png',
            width: 100);
      default:
        return null;
    }
  }
}

extension TripTypeExtension on TripType {
  CanvasModel get type {
    switch (this) {
      case TripType.oneTrip:
        return CanvasModel(
            name: 'Sekali Perjalanan',
            imgUrl: 'assets/icon/business_trip/single_trip.png',
            width: 100);
      case TripType.roundTrip:
        return CanvasModel(
            name: 'Pergi / Pulang',
            imgUrl: 'assets/icon/business_trip/round_trip.png',
            width: 100);
      case TripType.multiTrip:
        return CanvasModel(
            name: 'Beberapa Perjalanan',
            imgUrl: 'assets/icon/business_trip/multiple_trip.png',
            width: 100);
      default:
        return null;
    }
  }
}

extension HotelExtension on Acomodation {
  CanvasModel get type {
    switch (this) {
      case Acomodation.hotel:
        return CanvasModel(
            name: 'Hotel',
            imgUrl: 'assets/icon/business_trip/hotel.png',
            width: 80);
      default:
        return null;
    }
  }
}

extension TransportationExtension on Transportation {
  CanvasModel get transport {
    switch (this) {
      case Transportation.pesawat:
        return CanvasModel(
            name: 'Pesawat',
            imgUrl: 'assets/icon/business_trip/airplane.png',
            child: [],
            width: 100);
      case Transportation.kapal:
        return CanvasModel(
            name: 'Kapal',
            imgUrl: 'assets/icon/business_trip/boat.png',
            child: [],
            width: 80);
      case Transportation.other:
        return CanvasModel(
            name: 'Lainnya',
            imgUrl: 'assets/icon/business_trip/other_transport.png',
            child: [
              'Mobil Pool/Dinas',
              'Travel Bus',
              'Taxi',
              'Kereta',
              'Helikopter'
            ],
            width: 100);
      default:
        return null;
    }
  }
}

class BusinessTripModel {
  String id;
  String requesterNIK;
  String requesterName;
  String requesterJobTitle;
  String description;
  String latitude;
  String longitude;
  String ip;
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
  List<BusinessTripRoute> routes;
  String modulType;

  BusinessTripModel(
      {this.id,
      this.requesterNIK,
      this.requesterName,
      this.requesterJobTitle,
      this.description,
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
      this.createdAt,
      this.canceledAt,
      this.canceledBy,
      this.routes,
      this.modulType});

  factory BusinessTripModel.fromJson(Map<String, dynamic> json) {
    List l = json['routes'] ?? [];
    return BusinessTripModel(
      id: json['id'],
      requesterNIK: json['requester_nik'],
      requesterName: json['requester_name'],
      requesterJobTitle: json['requester_job_title'],
      description: json['description'],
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
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at']),
      canceledAt: json['canceled_at'] == null
          ? null
          : DateTime.parse(json['canceled_at']),
      canceledBy: json['canceled_by'],
      routes: l.isNotEmpty
          ? (l.map((x) => BusinessTripRoute.fromJson(x))).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'ip': ip,
        'requested_at': requestedAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(requestedAt),
        'routes': routes.map((x) => x.toJson()).toList(),
        'modul_type': modulType
      };

  Map<String, dynamic> toJsonEdit() => {
        'id': id,
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'requester_job_title': requesterJobTitle,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'ip': ip,
        'requested_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(requestedAt),
        'routes': routes.map((x) => x.toJsonEdit()).toList(),
      };

  Map<String, dynamic> toJsonCancel() => {
        'id': id,
        'canceled_by': requesterNIK,
        'canceled_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
      };

  Map<String, dynamic> toJsonCancelRoute() => {
        'id': id,
        'requester_nik': requesterNIK,
        'requester_name': requesterName,
        'routes': routes.map((x) => x.toJsonCancel()).toList(),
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
        'rejected_at ': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
      };

  int get status {
    if (approvedAt == null && rejectedAt == null) {
      return 0;
    } else if (approvedAt != null) {
      return 1;
    } else {
      return 2;
    }
  }

  DateTime get startDate {
    return routes.first.dateStart;
  }

  DateTime get endDate {
    return routes.last.dateEnd ?? routes.last.dateStart;
  }

  String get dateString {
    if (routes.isEmpty) return '';
    if (routes.length == 1) {
      return DateFormat('dd MMM').format(routes.first.dateStart);
    } else {
      return '${DateFormat('dd MMM').format(routes.first.dateStart)} - ${DateFormat('dd MMM').format(routes.last.dateStart)}';
    }
  }

  bool get allRoutedIssued {
    int totalRoute = routes.length;
    int totalIssued = 0;
    for (var x in routes) {
      totalIssued += x.issuedRoute.length;
    }
    if (totalRoute == totalIssued) {
      return true;
    }
    return false;
  }
}

class BusinessTripRoute {
  String id;
  String businessTripId;
  String rescheduleId; // id b trip 02 yang di reschedule
  bool active;
  bool isMisi;
  DateTime requestedRouteAt;
  String locationFromCode;
  String locationFromName;
  String locationToCode;
  String locationToName;
  String cityFromCode;
  String cityFrom;
  String cityToCode;
  String cityTo;
  DateTime dateStart;
  DateTime dateEnd;
  DateTime estimationDateEnd;
  String boardingTime01;
  String boardingTime02;
  bool roundTrip;
  bool processByOM;
  String transportation;
  String airlinesCode;
  String airlinesName;
  String purpose;
  bool enableFrom;
  bool enableTo;
  String issuedCode;
  String bookedCode;
  List<BusinessTripHotelModel> hotels;
  List<BookingTransportModel> bookingTransport;
  List<BookingHotelModel> bookingHotel;
  List<BusinessTripIssued> issuedRoute;
  bool expanded;
  DateTime approvedRouteAt;
  String approvedRouteBy;
  String approvedRouteName;
  DateTime rejectedRouteAt;
  String rejectedRouteBy;
  String rejectedRouteName;
  DateTime canceledRouteAt;
  String canceledRouteBy;
  String canceledRoutename;
  CanvasModel destination;
  bool allowAddHotel;
  BusinessTripRoute rescheduledFrom;
  bool rescheduled;
  bool newRouteReschedule;

  BusinessTripRoute(
      {this.id,
      this.businessTripId,
      this.rescheduleId,
      this.active,
      this.isMisi = false,
      this.requestedRouteAt,
      this.locationFromCode,
      this.locationFromName,
      this.locationToCode,
      this.locationToName,
      this.cityFromCode,
      this.cityFrom,
      this.cityToCode,
      this.cityTo,
      this.dateStart,
      this.dateEnd,
      this.estimationDateEnd,
      this.boardingTime01,
      this.boardingTime02,
      this.roundTrip,
      this.processByOM,
      this.transportation,
      this.airlinesCode,
      this.airlinesName,
      this.purpose,
      this.issuedCode,
      this.bookedCode,
      this.enableFrom = true,
      this.enableTo,
      this.hotels,
      this.bookingTransport,
      this.bookingHotel,
      this.issuedRoute,
      this.expanded = false,
      this.approvedRouteAt,
      this.approvedRouteBy,
      this.approvedRouteName,
      this.rejectedRouteAt,
      this.rejectedRouteBy,
      this.rejectedRouteName,
      this.canceledRouteAt,
      this.canceledRouteBy,
      this.canceledRoutename,
      this.destination,
      this.allowAddHotel = false,
      this.rescheduledFrom,
      this.rescheduled = false,
      this.newRouteReschedule = false});

  factory BusinessTripRoute.fromJson(Map<String, dynamic> json) {
    List btrans = json['booking_transport'] ?? [];
    List bhotel = json['booking_hotel'] ?? [];
    List issued = json['issued'] ?? [];
    List hotel = json['hotels'] ?? [];
    return BusinessTripRoute(
        id: json['id'],
        businessTripId: json['business_trip_id_01'],
        rescheduleId: json['reschedule_id_02'],
        requestedRouteAt: json['requested_route_at'] == null
            ? null
            : DateTime.parse(json['requested_route_at']),
        active: json['active'] == 1 ? true : false,
        isMisi: json['is_misi'] == 1 ? true : false,
        locationFromCode: json['location_from_code'],
        locationFromName: json['location_from_name'],
        locationToCode: json['location_to_code'],
        locationToName: json['location_to_name'],
        cityFromCode: json['city_from_code'],
        cityFrom: json['city_from'],
        cityToCode: json['city_to_code'],
        cityTo: json['city_to'],
        dateStart: DateTime.parse(json['date_start']),
        dateEnd:
            json['date_end'] == null ? null : DateTime.parse(json['date_end']),
        estimationDateEnd: json['estimation_date_end'] == null
            ? null
            : DateTime.parse(json['estimation_date_end']),
        boardingTime01: json['boarding_time_01'],
        boardingTime02: json['boarding_time_02'],
        roundTrip: json['round_trip'] == 1 ? true : false,
        processByOM: json['process_by_om'] == 1 ? true : false,
        transportation: json['transportation'],
        airlinesCode: json['airlines_code'],
        airlinesName: json['airlines_name'],
        purpose: json['purpose'],
        issuedCode: json['issued_code'],
        bookedCode: json['booked_code'],
        hotels: hotel.isNotEmpty
            ? (hotel.map((x) => BusinessTripHotelModel.fromJson(x))).toList()
            : [],
        bookingTransport: btrans.isNotEmpty
            ? (btrans.map((x) => BookingTransportModel.fromJson(x))).toList()
            : [],
        bookingHotel: bhotel.isNotEmpty
            ? (bhotel.map((x) => BookingHotelModel.fromJson(x))).toList()
            : [],
        issuedRoute: issued.isNotEmpty
            ? (issued.map((x) => BusinessTripIssued.fromJson(x))).toList()
            : [],
        approvedRouteAt: json['approved_route_at'] == null
            ? null
            : DateTime.parse(json['approved_route_at']),
        approvedRouteBy: json['approved_route_by'],
        approvedRouteName: json['approved_route_name'],
        rejectedRouteAt: json['rejected_route_at'] == null
            ? null
            : DateTime.parse(json['rejected_route_at']),
        rejectedRouteBy: json['rejected_route_by'],
        rejectedRouteName: json['rejected_route_name'],
        canceledRouteAt: json['canceled_route_at'] == null
            ? null
            : DateTime.parse(json['canceled_route_at']),
        canceledRouteBy: json['canceled_route_by'],
        canceledRoutename: json['canceled_route_name'],
        rescheduledFrom: json['rescheduled_form'] == null
            ? null
            : BusinessTripRoute.fromJson(json['rescheduled_form']));
  }

  Map<String, dynamic> toJson() => {
        'requested_route_at': DateTime.now().toString(),
        'is_misi': isMisi ? 1 : 0,
        'location_from_code': locationFromCode,
        'location_from_name': locationFromName,
        'location_to_code': locationToCode,
        'location_to_name': locationToName,
        'city_from_code': cityFromCode,
        'city_from': cityFrom,
        'city_to_code': cityToCode,
        'city_to': cityTo,
        'date_start': DateFormat('yyyy-MM-dd').format(dateStart),
        'estimation_date_end': estimationDateEnd == null
            ? null
            : DateFormat('yyyy-MM-dd').format(estimationDateEnd),
        'boarding_time_01': boardingTime01,
        'process_by_om': processByOM == null
            ? 0
            : processByOM
                ? 1
                : 0,
        'transportation': transportation,
        'purpose': purpose,
        'canceled_route_at': canceledRouteAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(canceledRouteAt),
        'canceled_route_by': canceledRouteBy,
        'canceled_route_name': canceledRoutename,
        'hotel': hotels == null ? null : hotels.map((x) => x.toJson()).toList(),
      };

  Map<String, dynamic> toJsonEdit() => {
        'id': id,
        'requested_route_at': requestedRouteAt == null
            ? DateTime.now().toString()
            : requestedRouteAt.toString(),
        'is_misi': isMisi ? 1 : 0,
        'location_from_code': locationFromCode,
        'location_from_name': locationFromName,
        'location_to_code': locationToCode,
        'location_to_name': locationToName,
        'city_from_code': cityFromCode,
        'city_from': cityFrom,
        'city_to_code': cityToCode,
        'city_to': cityTo,
        'date_start': DateFormat('yyyy-MM-dd').format(dateStart),
        'date_end':
            dateEnd == null ? null : DateFormat('yyyy-MM-dd').format(dateEnd),
        'estimation_date_end': estimationDateEnd == null
            ? null
            : DateFormat('yyyy-MM-dd').format(estimationDateEnd),
        'boarding_time_01': boardingTime01,
        'boarding_time_02': boardingTime02,
        'round_trip': roundTrip == null
            ? 0
            : roundTrip
                ? 1
                : 0,
        'process_by_om': processByOM == null
            ? 0
            : processByOM
                ? 1
                : 0,
        'transportation': transportation,
        'purpose': purpose,
        'hotel': hotels == null ? null : hotels.map((x) => x.toJson()).toList(),
      };

  Map<String, dynamic> toJsonCancel() => {
        'id': id,
        'business_trip_id_01': businessTripId,
        'canceled_route_at':
            DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'canceled_route_by': appData.user.nik,
        'canceled_route_name': appData.user.nama,
        'kode_wilayah': appData.user.currentJob.kodeWilayah
      };

  Map<String, dynamic> toJsonRejectIssued(String rejectNote) => {
        'business_trip_id_01': businessTripId,
        'business_trip_id_02': id,
        'booked_code': bookedCode,
        'rejected_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'rejected_by': appData.user.nik,
        'rejected_note': rejectNote
      };

  Map<String, dynamic> tojsonReschedule() => {
        'id': id,
        'business_trip_id_01': businessTripId,
        'requested_route_at': requestedRouteAt.toString(),
        'date_start': DateFormat('yyyy-MM-dd').format(dateStart),
        'date_end':
            dateEnd == null ? null : DateFormat('yyyy-MM-dd').format(dateEnd),
        'boarding_time_01': boardingTime01,
        'boarding_time_02': boardingTime02,
        'kode_wilayah': appData.user.currentJob.kodeWilayah
      };

  String get dateRange {
    if (dateEnd == null) {
      if (dateStart == null) {
        return '';
      }
      return DateFormat('dd MMM').format(dateStart);
    }
    return '${DateFormat('dd MMM').format(dateStart)} - ${DateFormat('dd MMM').format(dateEnd)}';
  }

  String get estimationStringDate {
    if (estimationDateEnd == null) {
      return '';
    }
    return DateFormat('dd MMM').format(estimationDateEnd);
  }

  String get tujuan {
    String from = '';
    String to = '';
    if (locationFromName != null) from = locationFromName;
    if (cityFrom != null) from = cityFrom;
    if (locationToName != null) to = locationToName;
    if (cityTo != null) to = cityTo;

    return '$from - $to';
  }

  // String get routeCity {
  //   if (roundTrip ?? false) {
  //     return '$cityFrom - $cityTo - $cityFrom';
  //   } else {
  //     return '$cityFrom - $cityTo';
  //   }
  // }

  // String get routeLocation {
  //   if (roundTrip ?? false) {
  //     return '$locationFromName - $locationToName - $locationFromName';
  //   } else {
  //     return '$locationFromName - $locationToName';
  //   }
  // }
}

class BusinessTripHotelModel {
  String id;
  String businessTripId;
  String routeId;
  String requesterName;
  String tripNo;
  String routeCityFrom;
  String routeCityTo;
  String routeLocationFrom;
  String routeLocationTo;
  String hotelCode;
  String hotelName;
  DateTime checkIn;
  DateTime checkOut;
  String bookedHotelCode;
  String bookedAttachment;
  String canceledBy;
  DateTime canceledAt;
  String canceledReason;
  String approvedby;
  String rejectedBy;

  BusinessTripHotelModel(
      {this.id,
      this.businessTripId,
      this.routeId,
      this.requesterName,
      this.tripNo,
      this.routeCityFrom,
      this.routeCityTo,
      this.routeLocationFrom,
      this.routeLocationTo,
      this.hotelCode,
      this.hotelName,
      this.checkIn,
      this.checkOut,
      this.bookedHotelCode,
      this.bookedAttachment,
      this.canceledAt,
      this.canceledBy,
      this.canceledReason,
      this.approvedby,
      this.rejectedBy});

  factory BusinessTripHotelModel.fromJson(Map<String, dynamic> json) {
    return BusinessTripHotelModel(
        id: json['id'],
        businessTripId: json['business_trip_id_01'],
        routeId: json['business_trip_id_02'],
        requesterName: json['requester_name'],
        tripNo: json['trip_no'],
        routeCityFrom: json['route_city_from'],
        routeCityTo: json['route_city_to'],
        routeLocationFrom: json['route_location_from'],
        routeLocationTo: json['route_location_to'],
        hotelCode: json['hotel_code'],
        hotelName: json['hotel_name'],
        checkIn: json['tgl_check_in'] == null
            ? null
            : DateTime.parse(json['tgl_check_in']),
        checkOut: json['tgl_check_out'] == null
            ? null
            : DateTime.parse(json['tgl_check_out']),
        bookedHotelCode: json['booked_hotel_code'],
        bookedAttachment: json['booked_attachment'],
        canceledBy: json['canceled_by'],
        canceledAt: json['canceled_at'] == null
            ? null
            : DateTime.parse(json['canceled_at']),
        canceledReason: json['canceled_reason'],
        approvedby: json['approved_hotel_by'],
        rejectedBy: json['rejected_hotel_by']);
  }

  Map<String, dynamic> toJson() => {
        'hotel_code': hotelCode,
        'hotel_name': hotelName,
        'tgl_check_in': DateFormat('yyyy-MM-dd').format(checkIn),
        'tgl_check_out': DateFormat('yyyy-MM-dd').format(checkOut)
      };

  Map<String, dynamic> toJsonApproveHo() => {
        'hotel_code': hotelCode,
        'hotel_name': hotelName,
        'tgl_check_in': DateFormat('yyyy-MM-dd').format(checkIn),
        'tgl_check_out': DateFormat('yyyy-MM-dd').format(checkOut)
      };
  Map<String, dynamic> toJsonApprove() => {
        'id': id,
        'approved_hotel_by': appData.user.nik,
        'approved_hotel_at':
            DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'approved_hotel_name': appData.user.nama
      };

  Map<String, dynamic> toJsonReject() => {
        'id': id,
        'rejected_hotel_by': appData.user.nik,
        'rejected_hotel_at':
            DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'rejected_hotel_name': appData.user.nama
      };

  Map<String, dynamic> toJsonRequestHotel() => {
        'business_trip_id_01': businessTripId,
        'business_trip_id_02': routeId,
        'hotel_code': hotelCode,
        'hotel_name': hotelName,
        'tgl_check_in': DateFormat('yyyy-MM-dd').format(checkIn),
        'tgl_check_out': DateFormat('yyyy-MM-dd').format(checkOut)
      };

  Map<String, dynamic> toJsonEditHotel() => {
        'id': id,
        'business_trip_id_01': businessTripId,
        'business_trip_id_02': routeId,
        'hotel_code': hotelCode,
        'hotel_name': hotelName,
        'tgl_check_in': DateFormat('yyyy-MM-dd').format(checkIn),
        'tgl_check_out': DateFormat('yyyy-MM-dd').format(checkOut),
        'kode_wilayah': appData.user.currentJob.kodeWilayah
      };

  Map<String, dynamic> toJsonCancel() => {
        'id': id,
        'canceled_by': appData.user.nik,
        'canceled_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
      };

  String get urlAttachment {
    if (bookedAttachment == null) {
      return "";
    }
    return 'https://docs.google.com/viewer?url=$baseUrl/get_file/$bookedAttachment?api_token=${appData.token}';
  }

  String get dateRangeHotel {
    if (hotelCode == null) {
      return '';
    }
    if (checkIn == null && checkOut == null) {
      return '';
    }
    if (checkIn == checkOut) {
      return DateFormat('dd MMM').format(checkIn);
    }
    return '${DateFormat('dd MMM').format(checkIn)} - ${DateFormat('dd MMM').format(checkOut)}';
  }

  String get status {
    String status = 'Pending';
    if (approvedby != null) {
      status = 'Disetujui';
    }
    if (rejectedBy != null) {
      status = 'Ditolak';
    }
    if (canceledBy != null) {
      status = 'Dibatalkan';
    }
    return status;
  }

  Color get colorStatus {
    Color status = Colors.green;
    if (approvedby != null) {
      status = Colors.blue;
    }
    if (rejectedBy != null) {
      status = Colors.red;
    }
    if (canceledBy != null) {
      status = Colors.red;
    }
    return status;
  }
}

class BookingTransportModel {
  String bookedCode;
  String businessTripRouteId;
  String bookedNote;
  String bookedAttachment;
  String ip;
  DateTime rejectedAt;
  String rejectedBy;
  String rejectedNote;

  BookingTransportModel({
    this.bookedCode,
    this.businessTripRouteId,
    this.bookedNote,
    this.bookedAttachment,
    this.ip,
    this.rejectedAt,
    this.rejectedBy,
    this.rejectedNote,
  });

  factory BookingTransportModel.fromJson(Map<String, dynamic> json) {
    return BookingTransportModel(
        bookedCode: json['booked_code'],
        businessTripRouteId: json['btrip_id_02'],
        bookedNote: json['booked_note'],
        bookedAttachment: json['booked_attachment'],
        ip: json['ip'],
        rejectedAt: json['rejected_at'] == null
            ? null
            : DateTime.parse(json['rejected_at']),
        rejectedBy: json['rejected_by'],
        rejectedNote: json['rejected_note']);
  }

  String get urlAttachment {
    if (bookedAttachment == null) {
      return "";
    }
    return '$baseUrl/get_file/$bookedAttachment?api_token=${appData.token}';
  }
}

class BookingHotelModel {
  String bookedCode;
  String businessTripRouteId;
  String bookedNote;
  String bookedAttachment;
  String ip;
  DateTime rejectedAt;
  String rejectedBy;
  String rejectedNote;

  BookingHotelModel({
    this.bookedCode,
    this.businessTripRouteId,
    this.bookedNote,
    this.bookedAttachment,
    this.ip,
    this.rejectedAt,
    this.rejectedBy,
    this.rejectedNote,
  });

  factory BookingHotelModel.fromJson(Map<String, dynamic> json) {
    return BookingHotelModel(
        bookedCode: json['booked_hotel_code'],
        businessTripRouteId: json['btrip_id_02'],
        bookedNote: json['booked_note'],
        bookedAttachment: json['booked_attachment'],
        ip: json['ip'],
        rejectedAt: json['rejected_at'] == null
            ? null
            : DateTime.parse(json['rejected_at']),
        rejectedBy: json['rejected_by'],
        rejectedNote: json['rejected_note']);
  }

  String get urlAttachment {
    if (bookedAttachment == null) {
      return "";
    }
    return 'https://docs.google.com/viewer?url=$baseUrl/get_file/$bookedAttachment?api_token=${appData.token}';
  }
}

class BusinessTripIssued {
  String issuedCode;
  String businessTripRouteId;
  String issuedNote;
  String ticketNo;
  String ticketAttachment;
  String ip;
  String latitude;
  String longitude;
  String createdBy;

  BusinessTripIssued(
      {this.issuedCode,
      this.businessTripRouteId,
      this.issuedNote,
      this.ticketNo,
      this.ticketAttachment,
      this.ip,
      this.latitude,
      this.longitude,
      this.createdBy});

  factory BusinessTripIssued.fromJson(Map<String, dynamic> json) {
    return BusinessTripIssued(
        issuedCode: json['issued_code'],
        businessTripRouteId: json['btrip_id_02'],
        issuedNote: json['issued_note'],
        ticketNo: json['ticket_no'],
        ticketAttachment: json['ticket_attachment'],
        ip: json['ip'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        createdBy: json['created_by']);
  }

  Map<String, dynamic> toJson() => {
        'btrip_id_02': businessTripRouteId,
        'issued_note': issuedCode,
        'latitude': latitude,
        'longitude': longitude,
        'ip': ip ?? '-',
        'created_by': createdBy,
      };

  String get urlAttachment {
    if (ticketAttachment == null) {
      return "";
    }
    return 'https://docs.google.com/viewer?url=$baseUrl/get_file/$ticketAttachment?api_token=${appData.token}';
  }
}

class BusinessTripReport {
  String month;
  int totalBusinessTrip;

  BusinessTripReport({this.month, this.totalBusinessTrip});

  factory BusinessTripReport.fromJson(Map<String, dynamic> json) {
    return BusinessTripReport(
        month: json['month'], totalBusinessTrip: json['total_business_trip']);
  }
}

class TopVisitedCity {
  String cityCode;
  String cityName;
  int total;

  TopVisitedCity({this.cityCode, this.cityName, this.total});

  factory TopVisitedCity.fromJson(Map<String, dynamic> json) {
    return TopVisitedCity(
        cityName: json['city_name'],
        cityCode: json['city_code'],
        total: json['total']);
  }
}
