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
import 'package:mobile_employee_self_service/model/check_for_update_model.dart';
import 'package:mobile_employee_self_service/model/cities_model.dart';

class CheckForUpdateController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<List<CheckForUpdateModel>> getLastVersion() async {
    final responseApi =
        await api.get('/check_for_update_apk/${appData.user.nik}');
    final result = json.decode(responseApi.data);
    if (result['success']) {
      List l = result['data'];
      return l.map((x) => CheckForUpdateModel.fromJson(x)).toList();
    } else {
      return [];
    }
  }
}
