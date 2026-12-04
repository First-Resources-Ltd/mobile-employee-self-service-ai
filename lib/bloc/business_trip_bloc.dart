// ignore_for_file: unused_import

import 'dart:isolate';

import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/cities_model.dart';
import 'package:mobile_employee_self_service/model/country_model.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:mobile_employee_self_service/model/location_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:rxdart/rxdart.dart';

class BusinessTripBloc {
  final Repository _repository = Repository();
  List<BusinessTripModel> lsBusinessTrip = [];

  List<BusinessTripModel> lsNeedApproval = [];
  List<BusinessTripHotelModel> lsHotelNeedApprove = [];
  List<BusinessTripModel> lsUnclosed = [];
  List<BusinessTripReport> lsBusinessTripReport = [];
  List<TopVisitedCity> lsTopVisitedCity = [];

  final lsBusinessTripReportFetcher =
      BehaviorSubject<List<BusinessTripReport>>();
  final lsBusinessTripFetcher = BehaviorSubject<List<BusinessTripModel>>();

  final lsTripRequestedFetcher = BehaviorSubject<List<BusinessTripModel>>();
  final lsTripRequestedRescheduleFetcher =
      BehaviorSubject<List<BusinessTripModel>>();
  final lsTripRouteHotelFetcher = BehaviorSubject<List<BusinessTripRoute>>();
  final lsTripApprovedFetcher = BehaviorSubject<List<BusinessTripModel>>();
  final lsTripCancelRejectFetcher = BehaviorSubject<List<BusinessTripModel>>();
  final lsTripBookedFetcher = BehaviorSubject<List<BusinessTripModel>>();
  final lsTripIssuedFetcher = BehaviorSubject<List<BusinessTripModel>>();

  final lsNeedApprovalFetcher = BehaviorSubject<List<BusinessTripModel>>();
  final lsHotelNeedApprovalFetcher =
      BehaviorSubject<List<BusinessTripHotelModel>>();
  final lsUnclosedFetcher = BehaviorSubject<List<BusinessTripModel>>();
  final lsApproveRejectHistoryFetcher =
      BehaviorSubject<List<BusinessTripModel>>();
  final lsTopVisitedCityFetcher = BehaviorSubject<List<TopVisitedCity>>();
  final selectedCityFetcher = BehaviorSubject<String>();
  final viewCityFetcher = BehaviorSubject<bool>();
  final selectedCityCodeFetcher = BehaviorSubject<String>();

  Stream<List<BusinessTripReport>> get lsBusinessTripReportStream =>
      lsBusinessTripReportFetcher.stream;
  Stream<List<BusinessTripModel>> get lsBusinessTripStream =>
      lsBusinessTripFetcher.stream;

  Stream<List<BusinessTripRoute>> get lsTripRouteHotelStream =>
      lsTripRouteHotelFetcher.stream;
  Stream<List<BusinessTripModel>> get lsTripRequestedStream =>
      lsTripRequestedFetcher.stream;
  Stream<List<BusinessTripModel>> get lsTripRequestedRescheduleStream =>
      lsTripRequestedRescheduleFetcher.stream;
  Stream<List<BusinessTripModel>> get lsTripApprovedStream =>
      lsTripApprovedFetcher.stream;
  Stream<List<BusinessTripModel>> get lsTripCancelRejectStream =>
      lsTripCancelRejectFetcher.stream;
  Stream<List<BusinessTripModel>> get lsTripBookedStream =>
      lsTripBookedFetcher.stream;
  Stream<List<BusinessTripModel>> get lsTripIssuedStream =>
      lsTripIssuedFetcher.stream;

  Stream<List<BusinessTripModel>> get lsNeedApprovalStream =>
      lsNeedApprovalFetcher.stream;
  Stream<List<BusinessTripHotelModel>> get lsHotelNeedApprovalStream =>
      lsHotelNeedApprovalFetcher.stream;
  Stream<List<BusinessTripModel>> get lsUnclosedStream =>
      lsUnclosedFetcher.stream;
  Stream<List<BusinessTripModel>> get lsApproveRejectHistoryStream =>
      lsApproveRejectHistoryFetcher.stream;
  Stream<List<TopVisitedCity>> get lsTopVisitedCityStream =>
      lsTopVisitedCityFetcher.stream;
  Stream<String> get selectedCityStream => selectedCityFetcher.stream;
  Stream<bool> get viewCityStream => viewCityFetcher.stream;
  Stream<String> get selectedCityCodeStream => selectedCityCodeFetcher.stream;

  Future<bool> isAllowMisi() async {
    try {
      bool allowMisi = await _repository.isAllowMisi();
      return allowMisi;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Terjadi kesalahan');
      return null;
    }
  }

  Future<List<CitiesModel>> getCities() async {
    try {
      List<CitiesModel> cities = await _repository.getCities();
      return cities;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data kota');
      return null;
    }
  }

  Future<List<HotelModel>> getHotels(
      String nik, List<String> city, bool isMisi) async {
    try {
      List<HotelModel> hotels = [];
      for (var x in city) {
        List<HotelModel> tmpHotel =
            await _repository.getHotelByCity(nik, x, isMisi);
        hotels.addAll(tmpHotel);
      }

      return hotels;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data hotel');
      return null;
    }
  }

  Future<List<LocationModel>> getLocation() async {
    try {
      List<LocationModel> location = await _repository.getLocation();
      return location;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data lokasi');
      return null;
    }
  }

  Future<List<CountryModel>> getCountry() async {
    try {
      List<CountryModel> country = await _repository.getCountry();
      return country;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data Negara');
      return null;
    }
  }

  bool enableHotel(BusinessTripRoute route) {
    if (route.cityToCode != null) {
      if (route.cityToCode == appData.user.currentJob.cityCode) {
        return false;
      }
    }
    if (route.locationToCode != null) {
      if (route.locationToCode == appData.user.currentJob.kodeLokasi) {
        return false;
      }
    }
    return true;
  }

  Future<void> groupingBusinessTrip() async {
    List<BusinessTripModel> lsDataRequested =
        await appData.copyObjectWithoutReference(lsBusinessTrip);
    // GROUPING TRIP REQUESTED
    for (var x in lsDataRequested) {
      x.routes.removeWhere((e) => (e.approvedRouteAt != null ||
          e.rejectedRouteBy != null ||
          e.canceledRouteBy != null ||
          e.newRouteReschedule));
    }
    lsDataRequested.removeWhere((e) => e.routes.isEmpty);
    lsTripRequestedFetcher.sink.add(lsDataRequested);

    //GROUPING TRIP REQUEST RESCHEDULE
    List<BusinessTripModel> lsDataRequestedReschedule =
        await appData.copyObjectWithoutReference(lsBusinessTrip);
    // GROUPING TRIP REQUESTED
    for (var x in lsDataRequestedReschedule) {
      x.routes.removeWhere((e) => (e.approvedRouteAt != null ||
          e.rejectedRouteBy != null ||
          e.canceledRouteBy != null ||
          !e.newRouteReschedule));
    }
    lsDataRequestedReschedule.removeWhere((e) => e.routes.isEmpty);
    lsTripRequestedRescheduleFetcher.sink.add(lsDataRequestedReschedule);

    // GROUPING TRIP CANCELED
    List<BusinessTripModel> lsDataCancelReject = [];
    List<BusinessTripModel> lsDataCanceled =
        await appData.copyObjectWithoutReference(lsBusinessTrip);
    for (var x in lsDataCanceled) {
      x.routes.removeWhere((e) => e.canceledRouteBy == null);
    }
    lsDataCanceled.removeWhere((e) => e.routes.isEmpty);
    List<BusinessTripModel> lsDataRejected =
        await appData.copyObjectWithoutReference(lsBusinessTrip);
    for (var x in lsDataRejected) {
      x.routes.removeWhere((e) => e.rejectedRouteBy == null);
    }
    lsDataRejected.removeWhere((e) => e.routes.isEmpty);

    if (lsDataCanceled.isNotEmpty) {
      lsDataCancelReject.addAll(lsDataCanceled);
    }
    if (lsDataRejected.isNotEmpty) {
      lsDataCancelReject.addAll(lsDataRejected);
    }

    lsTripCancelRejectFetcher.sink.add(lsDataCancelReject);

    // GROUPING TRIP APPROVED
    List<BusinessTripModel> lsDataApproved =
        await appData.copyObjectWithoutReference(lsBusinessTrip);
    for (var x in lsDataApproved) {
      List<BusinessTripRoute> lsCopyRoute =
          await appData.copyObjectWithoutReference(x.routes);

      List<BusinessTripRoute> filterRoute = [];
      List<BusinessTripRoute> routeActiveAndApprove =
          x.routes.where((e) => e.active && e.approvedRouteBy != null).toList();
      filterRoute =
          await appData.copyObjectWithoutReference(routeActiveAndApprove);

      for (var data in routeActiveAndApprove) {
        List<BusinessTripRoute> tripNewReschedule = lsCopyRoute
            .where((e) =>
                e.rescheduleId == data.id &&
                e.approvedRouteBy == null &&
                e.rejectedRouteBy == null &&
                e.canceledRouteBy == null)
            .toList();
        if (tripNewReschedule.isNotEmpty) {
          for (var newReschedule in tripNewReschedule) {
            filterRoute.removeWhere((e) => e.id == newReschedule.rescheduleId);
          }
        }
      }

      // List<BusinessTripRoute> rescheduleApprove = x.routes
      //     .where((e) => e.newRouteReschedule && e.approvedRouteBy != null)
      //     .toList();
      // List<BusinessTripRoute> rescheduleCancelReject = x.routes
      //     .where((e) =>
      //         e.newRouteReschedule &&
      //         (e.rejectedRouteBy != null || e.canceledRouteBy != null))
      //     .toList();

      // List<BusinessTripRoute> unReschedule = x.routes
      //     .where((e) => !e.rescheduled && !e.newRouteReschedule)
      //     .toList();

      // if (rescheduleApprove.isNotEmpty) {
      //   filterRoute.addAll(rescheduleApprove);
      // }
      // if (rescheduleCancelReject.isNotEmpty) {
      //   for (var data in rescheduleCancelReject) {
      //     BusinessTripRoute originalRoute = lsCopyRoute
      //         .firstWhere((e) => e.id == data.rescheduleId, orElse: () => null);
      //     if (originalRoute != null) {
      //       filterRoute.add(originalRoute);
      //     }
      //   }
      // }

      // filterRoute.addAll(routeActiveAndApproved);
      filterRoute.sort((a, b) => a.dateStart.compareTo(b.dateStart));
      x.routes = filterRoute;
      // x.routes.removeWhere((e) => e.approvedRouteAt == null);
      // x.routes.removeWhere((e) => e.rescheduled);
    }
    lsDataApproved.removeWhere((e) => e.routes.isEmpty);
    List<BusinessTripModel> lsApprove =
        await appData.copyObjectWithoutReference(lsDataApproved);
    for (var x in lsApprove) {
      for (var y in x.routes) {
        if (y.hotels.isNotEmpty) {
          y.hotels.removeWhere(
              (el) => el.canceledBy != null || el.rejectedBy != null);
        }
      }
    }
    lsTripApprovedFetcher.sink.add(lsApprove);

    // GROUPING TRIP BOOKED
    List<BusinessTripModel> lsDataBooked =
        await appData.copyObjectWithoutReference(lsBusinessTrip);
    for (var x in lsDataBooked) {
      x.routes.removeWhere(
          (e) => e.bookingTransport.isEmpty || e.issuedRoute.isNotEmpty);
    }
    lsDataBooked.removeWhere((e) => e.routes.isEmpty);
    lsTripBookedFetcher.sink.add(lsDataBooked);

    // GROUPING TRIP ISSUED
    List<BusinessTripModel> lsDataIssued =
        await appData.copyObjectWithoutReference(lsDataApproved);
    for (var x in lsDataIssued) {
      x.routes.removeWhere((e) => e.issuedRoute.isEmpty);
    }
    lsDataIssued.removeWhere((e) => e.routes.isEmpty);
    List<BusinessTripModel> lsIssued =
        await appData.copyObjectWithoutReference(lsDataIssued);
    for (var x in lsIssued) {
      for (var y in x.routes) {
        if (y.hotels.isNotEmpty) {
          y.hotels.removeWhere(
              (el) => el.canceledBy != null || el.rejectedBy != null);
        }
      }
    }
    lsTripIssuedFetcher.sink.add(lsIssued);

    // GROUPING TRIP OPEN HOTEL
    List<BusinessTripModel> lsDataOpen =
        await appData.copyObjectWithoutReference(lsDataApproved);
    for (var x in lsDataOpen) {
      // check tanggal yang bukan rute terakhir
      for (var i = 0; i < x.routes.length; i++) {
        int max = x.routes.length;
        if (i + 1 == max) {
          x.routes[i].allowAddHotel = true;
        } else {
          if (i + 1 < max) {
            // date start > now()
            if (x.routes[i + 1].dateStart.compareTo(DateTime.now()) > 0) {
              x.routes[i].allowAddHotel = true;
              x.routes[i].dateEnd = x.routes[i + 1].dateStart;
            } else {
              x.routes[i].allowAddHotel = false;
            }
          }
        }
      }
      // check tanggal  rute terakhir
      if (x.routes.isNotEmpty && x.routes.length > 1) {
        //check dinas terakhir adalah perjalanan pulang atau tidak
        if (!enableHotel(x.routes.last)) {
          x.routes.last.allowAddHotel = false;
        } else {
          x.routes.last.allowAddHotel = true;
          // if (x.routes.last.dateStart
          //         .add(const Duration(hours: 23))
          //         .compareTo(DateTime.now()) >=
          //     0) {
          //   // tanggal request lebih kecil dari now()
          //   x.routes.last.allowAddHotel = true;
          // } else {
          //   // tanggal request lebih besar dari now()
          //   x.routes.last.allowAddHotel = false;
          // }
        }
      }
      x.routes.removeWhere((e) =>
          e.allowAddHotel == false ||
          e.canceledRouteBy != null ||
          e.rejectedRouteBy != null);
    }
    lsDataOpen.removeWhere((e) => e.routes.isEmpty);
    List<BusinessTripRoute> routeHotel = [];
    for (var trip in lsDataOpen) {
      for (var route in trip.routes) {
        routeHotel.add(route);
      }
    }
    lsTripRouteHotelFetcher.sink.add(routeHotel);
  }

  Future getBusinessTrip() async {
    try {
      lsBusinessTrip = await _repository.getBusinessTrip();
      for (var trip in lsBusinessTrip) {
        for (var route in trip.routes) {
          if (route.rescheduleId != null) {
            route.newRouteReschedule = true;
          }
          int findOldRoute =
              trip.routes.indexWhere((e) => e.id == route.rescheduleId);
          if (findOldRoute >= 0) {
            trip.routes[findOldRoute].rescheduled = true;
            route.rescheduledFrom = trip.routes[findOldRoute];
          }
        }
      }
      lsBusinessTripFetcher.sink.add(lsBusinessTrip);

      groupingBusinessTrip();
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data perjalanan dinas');
      return null;
    }
  }

  Future<List<BusinessTripModel>> getUnClosedTrip() async {
    List<BusinessTripModel> businessTripUnclose =
        await _repository.getBusinessTripUnclose();
    lsUnclosedFetcher.sink.add(businessTripUnclose);
    return businessTripUnclose;
  }

  Future getBusinessTripAllCityReport() async {
    try {
      lsBusinessTripReport = await _repository.getBusinessTripAllCityReport();
      lsBusinessTripReportFetcher.sink.add(lsBusinessTripReport);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data perjalanan dinas');
      return null;
    }
  }

  Future getBusinessTripByCityReport(String cityCode) async {
    try {
      lsBusinessTripReport =
          await _repository.getBusinessTripByCityReport(cityCode);
      lsBusinessTripReportFetcher.sink.add(lsBusinessTripReport);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data perjalanan dinas');
      return null;
    }
  }

  void selectCity(String cityName, String cityCode) {
    selectedCityFetcher.sink.add(cityName);
    selectedCityCodeFetcher.sink.add(cityCode);
    if (cityName == 'Semua Kota') {
      viewCityFetcher.sink.add(false);
    } else {
      viewCityFetcher.sink.add(true);
    }
  }

  Future getTopVisitedCity() async {
    try {
      lsTopVisitedCity = await _repository.getTopVisitedCity();
      lsTopVisitedCityFetcher.sink.add(lsTopVisitedCity);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data kota');
      return null;
    }
  }

  Future getNeedApproval() async {
    try {
      lsNeedApproval = await _repository.getBTripNeedApprove(appData.user.nik);
      lsNeedApproval.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      lsNeedApprovalFetcher.sink.add(lsNeedApproval);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data perjalanan dinas');
      return null;
    }
  }

  Future getHotelNeedApproval() async {
    try {
      lsHotelNeedApprove =
          await _repository.getHotelNeedApprove(appData.user.nik);
      lsHotelNeedApprovalFetcher.sink.add(lsHotelNeedApprove);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data perjalanan dinas');
      return null;
    }
  }

  Future getApproveRejectTripHistory() async {
    try {
      List<BusinessTripModel> lsHistory =
          await _repository.getApproveRejectTripHistory(appData.user.nik);
      lsApproveRejectHistoryFetcher.sink.add(lsHistory);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mendapatkan data perjalanan dinas');
      return null;
    }
  }

  Future<bool> checkRouteTrip(BusinessTripModel data) async {
    try {
      bool res = await _repository.checkRouteTrip(data);
      return res;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal check rute trip');
      return false;
    }
  }

  Future<bool> saveBusinessTrip(BusinessTripModel data) async {
    try {
      BusinessTripModel businessTripModel =
          await _repository.saveBusinessTrip(data);
      if (businessTripModel != null) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal simpan perjalanan dinas');
      return false;
    }
  }

  Future<bool> saveNewHotel(BusinessTripHotelModel data) async {
    try {
      BusinessTripHotelModel hotel = await _repository.saveNewHotel(data);
      if (hotel != null) {
        await getBusinessTrip();
      }
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal simpan hotel');
      return false;
    }
  }

  Future<bool> editHotel(BusinessTripHotelModel data) async {
    try {
      BusinessTripHotelModel hotel = await _repository.editHotel(data);
      if (hotel != null) {
        await getBusinessTrip();
      }
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal edit hotel');
      return false;
    }
  }

  Future<bool> cancelHotel(BusinessTripHotelModel data) async {
    try {
      BusinessTripHotelModel hotel = await _repository.cancelHotel(data);
      if (hotel != null) {
        await getBusinessTrip();
      }
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal edit hotel');
      return false;
    }
  }

  Future<bool> cancelRuoute(BusinessTripRoute data) async {
    try {
      BusinessTripRoute bTripRoute = await _repository.cancelRoute(data);
      if (bTripRoute != null) {
        await getBusinessTrip();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal simpan perjalanan dinas');
      return false;
    }
  }

  Future<bool> rescheduleRuoute(BusinessTripRoute data) async {
    try {
      BusinessTripRoute bTripRoute = await _repository.rescheduleRoute(data);
      if (bTripRoute != null) {
        await getBusinessTrip();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reschedule perjalanan dinas');
      return false;
    }
  }

  Future<bool> issuedTicket(BusinessTripRoute route) async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      BusinessTripIssued issued = BusinessTripIssued();
      issued.businessTripRouteId = route.id;
      issued.ip = await NetworkInfo().getWifiIP();
      issued.latitude = position.latitude.toString();
      issued.longitude = position.longitude.toString();
      issued.createdBy = appData.user.nik;
      BusinessTripIssued ticket = await _repository.issuedTicket(issued);
      if (ticket != null) {
        await getBusinessTrip();
        return true;
      }
      return false;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal issued tiket');
      return false;
    }
  }

  Future<bool> rejectIssuedTicket(
      BusinessTripRoute route, String rejectNote) async {
    try {
      bool reject = await _repository.rejectIssuedTicket(route, rejectNote);
      if (reject) {
        await getBusinessTrip();
        return true;
      }
      return false;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject issued tiket');
      return false;
    }
  }

  Future<bool> editBusinessTrip(BusinessTripModel data) async {
    try {
      BusinessTripModel businessTripModel =
          await _repository.editBusinessTrip(data);
      if (businessTripModel != null) {
        int findIdx =
            lsBusinessTrip.indexWhere((e) => e.id == businessTripModel.id);
        if (findIdx >= 0) {
          lsBusinessTrip[findIdx] = businessTripModel;
          lsBusinessTripFetcher.sink.add(lsBusinessTrip);
        }
        return true;
      }
      return false;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal simpan perjalanan dinas');
      return false;
    }
  }

  Future<bool> cancelBusinessTrip(BusinessTripModel data) async {
    try {
      BusinessTripModel businessTripModel =
          await _repository.cancelBusinessTrip(data);
      if (businessTripModel != null) {
        await getBusinessTrip();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal membatalkan perjalanan dinas');
      return false;
    }
  }

  Future<bool> approveBTrip(BusinessTripModel data) async {
    try {
      BusinessTripModel businessTripModel =
          await _repository.approveBTripRequest(data);
      if (businessTripModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.businessTrip != null) {
          if (appData.totalApproval.businessTrip > 0) {
            appData.totalApproval.businessTrip -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal approve perjalanan dinas');
      return false;
    }
  }

  Future<bool> approveHotel(BusinessTripHotelModel data) async {
    try {
      BusinessTripHotelModel hotel = await _repository.approveHotel(data);
      if (hotel != null) {
        lsHotelNeedApprove.removeWhere((e) => e.id == data.id);
        lsHotelNeedApprovalFetcher.sink.add(lsHotelNeedApprove);
        if (appData.totalApproval.businessTrip != null) {
          if (appData.totalApproval.businessTrip > 0) {
            appData.totalApproval.businessTrip -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal approve perjalanan dinas');
      return false;
    }
  }

  Future<bool> rejectBTrip(BusinessTripModel data) async {
    try {
      BusinessTripModel businessTripModel =
          await _repository.rejectBTripRequest(data);
      if (businessTripModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.businessTrip != null) {
          if (appData.totalApproval.businessTrip > 0) {
            appData.totalApproval.businessTrip -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject perjalanan dinas');
      return false;
    }
  }

  Future<bool> rejectHotel(BusinessTripHotelModel data) async {
    try {
      BusinessTripHotelModel hotel = await _repository.rejectHotel(data);
      if (hotel != null) {
        lsHotelNeedApprove.removeWhere((e) => e.id == data.id);
        lsHotelNeedApprovalFetcher.sink.add(lsHotelNeedApprove);
        if (appData.totalApproval.businessTrip != null) {
          if (appData.totalApproval.businessTrip > 0) {
            appData.totalApproval.businessTrip -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject perjalanan dinas');
      return false;
    }
  }

  dispose() {
    if (lsBusinessTripFetcher.isClosed != false) lsBusinessTripFetcher.close();
  }
}
