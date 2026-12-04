// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';

class LeaveTypeController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;
  Future<List<LeaveTypeModel>> getLeaveType() async {
    final responseApi = await api.get('/mst_leave');
    final result = json.decode(responseApi.data);
    List l = result['data'];
    return l.map((x) => LeaveTypeModel.fromJson(x)).toList();
  }
}
