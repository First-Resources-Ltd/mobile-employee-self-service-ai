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
import 'package:mobile_employee_self_service/model/work_outside_model.dart';

class WorkOutsideController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<WorkOutsideModel> saveWorkOutside(WorkOutsideModel data) async {
    try {
      var dataEncode = json.encode(data);
      final responseApi = await api.post('/save_work_outside',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      if (result['success']) {
        final WorkOutsideModel leave =
            WorkOutsideModel.fromJson(result['data']);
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

  Future<WorkOutsideModel> cancelWorkOutside(WorkOutsideModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonCancel());

      final responseApi = await api.post('/cancel_work_outside',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      final WorkOutsideModel leave = WorkOutsideModel.fromJson(result['data']);
      return leave;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<WorkOutsideModel>> getWorkOutside() async {
    try {
      final responseApi =
          await api.get('/employee_work_outside_nik/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => WorkOutsideModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<WorkOutsideModel>> getWorkOutsideNeedApproval(String nik) async {
    try {
      final responseApi = await api.get('/get_data_approval_work_outside/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => WorkOutsideModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<WorkOutsideModel>> getApproveRejectWorkOutsideHistory(
      String nik) async {
    try {
      final responseApi =
          await api.get('/approve_reject_work_outside_history/$nik');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => WorkOutsideModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<WorkOutsideModel> approveWorkOutsideRequest(
      WorkOutsideModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonApprove());
      final responseApi = await api.post('/approve_work_outside',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final WorkOutsideModel leave =
            WorkOutsideModel.fromJson(result['data']);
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

  Future<WorkOutsideModel> rejectWorkOutsideRequest(
      WorkOutsideModel transLeaveModel) async {
    try {
      var dataEncode = json.encode(transLeaveModel.toJsonReject());
      final responseApi = await api.post('/reject_work_outside',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final WorkOutsideModel leave =
            WorkOutsideModel.fromJson(result['data']);
        return leave;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }
}
