// ignore_for_file: avoid_print, unused_import

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_hotel.dart';

class BusinessTripController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<bool> isAllowMisi() async {
    try {
      final responseApi =
          await api.get('/check_allow_misi/${appData.user.nik}');
      final result = json.decode(responseApi.data);

      return result['data'];
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> checkRouteTrip(BusinessTripModel businessTripModel) async {
    try {
      var dataEncode = json.encode(businessTripModel);
      print(dataEncode);
      final responseApi = await api.post('/check_route_trip',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        return true;
      } else {
        appData.message = result['message'];
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<BusinessTripModel> saveBusinessTrip(
      BusinessTripModel businessTripModel) async {
    try {
      var dataEncode = json.encode(businessTripModel);
      print(dataEncode);
      final responseApi = await api.post('/save_business_trip',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final BusinessTripModel leave =
            BusinessTripModel.fromJson(result['data']);
        return leave;
      } else {
        appData.message = result['message'];
        return null;
      }
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<BusinessTripHotelModel> saveNewHotel(
      BusinessTripHotelModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonRequestHotel());
      print(dataEncode);
      final responseApi = await api.post('/request_hotel_by_route',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripHotelModel hotel =
          BusinessTripHotelModel.fromJson(result['data']);
      return hotel;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<BusinessTripHotelModel> editHotel(BusinessTripHotelModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonEditHotel());
      print(dataEncode);
      final responseApi = await api.post('/edit_hotel_by_route',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripHotelModel hotel =
          BusinessTripHotelModel.fromJson(result['data']);
      return hotel;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<BusinessTripHotelModel> cancelHotel(
      BusinessTripHotelModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonCancel());
      print(dataEncode);
      final responseApi = await api.post('/cancel_hotel_by_route',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripHotelModel hotel =
          BusinessTripHotelModel.fromJson(result['data']);
      return hotel;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<BusinessTripRoute> cancelRoute(BusinessTripRoute data) async {
    try {
      var dataEncode = json.encode(data.toJsonCancel());
      final responseApi = await api.post('/cancel_route_trip',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripRoute bTripRoute =
          BusinessTripRoute.fromJson(result['data']);
      return bTripRoute;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<BusinessTripRoute> rescheduleRoute(BusinessTripRoute route) async {
    try {
      var dataEncode = json.encode(route.tojsonReschedule());
      print(dataEncode);
      final responseApi = await api.post('/reschedule_route_trip',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripRoute bTripRoute =
          BusinessTripRoute.fromJson(result['data']);
      return bTripRoute;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<BusinessTripIssued> issuedTicket(BusinessTripIssued data) async {
    try {
      var dataEncode = json.encode(data);
      final responseApi = await api.post('/issued_ticket',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripIssued ticket =
          BusinessTripIssued.fromJson(result['data']);
      return ticket;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<bool> rejectIssuedTicket(
      BusinessTripRoute data, String rejectNote) async {
    try {
      var dataEncode = json.encode(data.toJsonRejectIssued(rejectNote));
      final responseApi = await api.post('/reject_issued_ticket',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        return true;
      } else {
        appData.message = result['message'];
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<BusinessTripModel> editBusinessTrip(
      BusinessTripModel businessTripModel) async {
    try {
      var dataEncode = json.encode(businessTripModel.toJsonEdit());
      final responseApi = await api.post('/business_trip/edit',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripModel bTrip =
          BusinessTripModel.fromJson(result['data']);
      return bTrip;
    } catch (e) {
      print(e);
      return throw Exception("Failed");
    }
  }

  Future<BusinessTripModel> cancelBusinessTrip(BusinessTripModel model) async {
    try {
      var dataEncode = json.encode(model.toJsonCancel());
      final responseApi = await api.post('/cancel_business_trip',
          data: dataEncode,
          options: Options(
            contentType: "application/json",
          ));
      final result = json.decode(responseApi.data);
      final BusinessTripModel bTrip =
          BusinessTripModel.fromJson(result['data']);
      return bTrip;
    } catch (e) {
      print(e);
      return throw Exception("Failed");
    }
  }

  Future<List<BusinessTripModel>> getBusinessTrip() async {
    try {
      final responseApi = await api.get('/business_trip/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<BusinessTripModel>> getBusinessTripUnclose() async {
    try {
      final responseApi =
          await api.get('/business_trip_unclose/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<BusinessTripModel>> getBTripNeedApprove(String nik) async {
    try {
      final responseApi = await api.get('/get_business_trip_approval_new/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<BusinessTripHotelModel>> getHotelNeedApprove(String nik) async {
    try {
      final responseApi = await api.get('/get_hotel_approval/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripHotelModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<BusinessTripModel>> getApproveRejectTripHistory(
      String nik) async {
    try {
      final responseApi = await api.get('/approve_reject_trip_history/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<BusinessTripReport>> getBusinessTripAllCityReport() async {
    try {
      final responseApi = await api.get(
          '/business_trip_summary_month/${appData.user.nik}',
          options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripReport.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<BusinessTripReport>> getBusinessTripByCityReport(
      String selectedCity) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        "requester_nik": appData.user.nik,
        "current_job_city": appData.user.currentJob == null
            ? "-"
            : appData.user.currentJob.cityCode,
        "city_to": selectedCity
      };
      var dataEncode = json.encode(jsonData);
      final responseApi = await api.post('/business_trip_summary_city_month',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripReport.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<TopVisitedCity>> getTopVisitedCity() async {
    try {
      final responseApi = await api.get(
          '/business_trip_top_visited_city/${appData.user.nik}',
          options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => TopVisitedCity.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<BusinessTripModel> approveBTripRequest(
      BusinessTripModel businessTripModel) async {
    try {
      var dataEncode = json.encode(businessTripModel.toJsonApprove());
      final responseApi = await api.post('/approve_business_trip',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final BusinessTripModel bTrip =
            BusinessTripModel.fromJson(result['data']);
        return bTrip;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<BusinessTripHotelModel> approveHotel(
      BusinessTripHotelModel businessTripModel) async {
    try {
      var dataEncode = json.encode(businessTripModel.toJsonApprove());
      final responseApi = await api.post('/approve_hotel',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final BusinessTripHotelModel hotel =
            BusinessTripHotelModel.fromJson(result['data']);
        return hotel;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<BusinessTripModel> rejectBTripRequest(
      BusinessTripModel businessTripModel) async {
    try {
      var dataEncode = json.encode(businessTripModel.toJsonReject());
      final responseApi = await api.post('/reject_business_trip',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final BusinessTripModel bTrip =
            BusinessTripModel.fromJson(result['data']);
        return bTrip;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<BusinessTripHotelModel> rejectHotel(
      BusinessTripHotelModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonReject());
      final responseApi = await api.post('/reject_hotel',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final BusinessTripHotelModel hotel =
            BusinessTripHotelModel.fromJson(result['data']);
        return hotel;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<BusinessTripModel>> getBusinessTripForClaim() async {
    try {
      final responseApi =
          await api.get('/bussiness_trip_for_claim/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }
}
