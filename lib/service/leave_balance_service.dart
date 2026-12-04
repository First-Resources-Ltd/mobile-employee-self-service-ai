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
import 'package:mobile_employee_self_service/model/leave_balance_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';

class LeaveBalanceService {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<LeaveBalanceModel> getLeaveBalance() async {
    try {
      final responseApi = await api.get('/leave_balances/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      if (result['success']) {
        final LeaveBalanceModel leaveBalance =
            LeaveBalanceModel.fromJson(result['data']);
        return leaveBalance;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<int> getMaxDayLeave(String code) async {
    try {
      final responseApi = await api.get('/max_day_leave_type/$code');
      final result = json.decode(responseApi.data);
      return result['data'];
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<LeaveBalanceYearModel>> getLeaveBalanceYear() async {
    try {
      final responseApi =
          await api.get('/leave_balances_year/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => LeaveBalanceYearModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }
}
