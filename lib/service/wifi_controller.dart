// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/client_db.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/user_model.dart';
import 'package:mobile_employee_self_service/model/wifi_model.dart';

class WifiController {
  // String token = appData.token;
  final _db = ClientDb();
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<bool> getMstWifi() async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        "wifi_company_group": "FR",
        "wifi_company_region": appData.user.currentJob.kodeWilayah,
        "wifi_location_code": appData.user.currentJob.kodeLokasi
      };

      var dataEncode = json.encode(jsonData);

      final responseApi = await api.post('/wifi_by_region',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        await _db.queryRaw('Delete From Wifi');
        List l = result['data'];
        List<WifiModel> lsWifi = l.map((x) => WifiModel.fromJson(x)).toList();
        for (var x in lsWifi) {
          await _db.insert('Wifi', x.toDb());
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<WifiModel>> getMstWifiLocal() async {
    try {
      final data = await _db.queryRaw("Select * From Wifi WHERE is_active = 1");
      List<WifiModel> lsWifi = data.map((x) => WifiModel.fromDb(x)).toList();
      return lsWifi;
    } catch (e) {
      return throw (e.toString());
    }
  }
}
