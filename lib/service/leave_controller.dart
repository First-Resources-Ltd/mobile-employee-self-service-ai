// ignore_for_file: unused_import, avoid_print, duplicate_ignore

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';

class LeaveController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<int> checkTotalDaysLeave(TransLeaveModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel);
      final responseApi = await api.post('/check_total_days_leave',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      return result['data'];
    } catch (e) {
      print(e);
      return 0;
    }
  }

  Future<TransLeaveModel> postTransLeaveRequest(
      TransLeaveModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel);
      final responseApi = await api.post('/trn_leave',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      if (result['success']) {
        final TransLeaveModel leave = TransLeaveModel.fromJson(result['data']);
        return leave;
      } else {
        appData.message = result['message'];
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<TransLeaveModel> editTransLeaveRequest(
      TransLeaveModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel.toJsonEdit());
      final responseApi = await api.post('/trn_leave/edit',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      final TransLeaveModel leave = TransLeaveModel.fromJson(result['data']);
      return leave;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<TransLeaveModel> cancelLeave(TransLeaveModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonCancel());

      final responseApi = await api.post('/cancel_leave',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      final TransLeaveModel leave = TransLeaveModel.fromJson(result['data']);
      return leave;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<TransLeaveModel>> getOffManagement() async {
    try {
      final responseApi =
          await api.get('/trn_leave/off_management/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => TransLeaveModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<LeaveReport>> getOffManagementReport() async {
    try {
      final responseApi =
          await api.get('/leave_summary_month/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => LeaveReport.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<TransLeaveModel>> getLeaveNeedApprove(String nik) async {
    try {
      final responseApi = await api.get('/get_leave_approval/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => TransLeaveModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<TransLeaveModel>> getLeaveNeedVerified(String nik) async {
    try {
      final responseApi = await api.get('/get_leave_verified/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => TransLeaveModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<TransLeaveModel>> getApproveRejectLeaveHistory(String nik) async {
    try {
      final responseApi = await api.get('/approve_reject_leave_history/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => TransLeaveModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<TransLeaveModel>> getVerifiedDeniedLeaveHistory(
      String nik) async {
    try {
      final responseApi = await api.get('/verified_denied_leave_history/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => TransLeaveModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<TransLeaveModel> approveTransLeaveRequest(
      TransLeaveModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel.toJsonApprove());
      final responseApi = await api.post('/approve_leave',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final TransLeaveModel leave = TransLeaveModel.fromJson(result['data']);
        return leave;
      } else {
        appData.message = result['message'];
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<TransLeaveModel> verifiedLeave(TransLeaveModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel.toJsonVerified());
      final responseApi = await api.post('/verified_leave',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final TransLeaveModel leave = TransLeaveModel.fromJson(result['data']);
        return leave;
      } else {
        appData.message = result['message'];
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<TransLeaveModel> rejectTransLeaveRequest(
      TransLeaveModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel.toJsonReject());
      final responseApi = await api.post('/reject_leave',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final TransLeaveModel leave = TransLeaveModel.fromJson(result['data']);
        return leave;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<TransLeaveModel> deniedLeave(TransLeaveModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel.toJsonDenied());
      final responseApi = await api.post('/denied_leave',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final TransLeaveModel leave = TransLeaveModel.fromJson(result['data']);
        return leave;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<TotalApproval> getTotalApproval() async {
    try {
      final responseApi =
          await api.get('/get_total_approval_new/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      if (result['success']) {
        final TotalApproval medical = TotalApproval.fromJson(result['data']);
        return medical;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }
}
