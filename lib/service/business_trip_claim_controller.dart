// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/country_model.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';

class BusinessTripClaimController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<List<BusinessTripClaimModel>> getBusinessTripClaim() async {
    try {
      final responseApi = await api
          .get('/employee_bussiness_trip_claim_nik/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripClaimModel.fromJson(x)).toList();
    } catch (e) {
      return null;
    }
  }

  Future<List<TunjanganPerjalananDinas>> getTunjanganPerjalananDinasDalamNegeri(
      String businessTripId) async {
    try {
      final responseApi =
          await api.get('/get_tunjangan_dinas_dalam_negeri/$businessTripId');
      final result = json.decode(responseApi.data);
      if (result['success']) {
        List l = result['data'];
        return l.map((x) => TunjanganPerjalananDinas.fromJson(x)).toList();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<BusinessTripClaimModel> saveBusinessTripClaim(
      BusinessTripClaimModel data) async {
    try {
      var dataEncode = json.encode(data);
      final responseApi = await api.post('/save_business_trip_claim',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final BusinessTripClaimModel bTrip =
          BusinessTripClaimModel.fromJson(result['data']);
      return bTrip;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<List<BusinessTripClaimModel>> getBTripClaimNeedApprove(
      String nik) async {
    try {
      final responseApi =
          await api.get('/get_business_trip_claim_approval/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripClaimModel.fromJson(x)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<BusinessTripClaimModel> approveBTripClaimRequest(
      BusinessTripClaimModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonApprove());
      final responseApi = await api.post('/approve_business_trip_claim',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final BusinessTripClaimModel bTripClaim =
            BusinessTripClaimModel.fromJson(result['data']);
        return bTripClaim;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<BusinessTripClaimModel> rejectBTripClaimRequest(
      BusinessTripClaimModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonReject());
      final responseApi = await api.post('/reject_business_trip_claim',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final BusinessTripClaimModel bTripClaim =
            BusinessTripClaimModel.fromJson(result['data']);
        return bTripClaim;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<List<BusinessTripClaimModel>> getApproveRejectTripClaimHistory(
      String nik) async {
    try {
      final responseApi =
          await api.get('/approve_reject_trip_claim_history/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => BusinessTripClaimModel.fromJson(x)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<BusinessTripClaimModel> cancelBusinessTripClaim(
      BusinessTripClaimModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonCancel());

      final responseApi = await api.post('/cancel_business_trip_claim',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      final BusinessTripClaimModel businessTripClaim =
          BusinessTripClaimModel.fromJson(result['data']);
      return businessTripClaim;
    } catch (e) {
      return null;
    }
  }
}
