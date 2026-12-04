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
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:mobile_employee_self_service/model/sop_perusahaan_model.dart';
import 'package:network_info_plus/network_info_plus.dart';

class SOPPerusahaanController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;
  final NetworkInfo _wifiInfo = NetworkInfo();

  Future<List<SOPDataModel>> getSOPPerusahaan() async {
    String ip = await _wifiInfo.getWifiIP() ?? "8.8.8.8";
    final responseApi = await api.get(
        '/pre_data_sop?group_perusahaan=${appData.appGroupCompany}&ip=$ip');
    final result = json.decode(responseApi.data);
    List l = result['data'];
    return l.map((x) => SOPDataModel.fromJson(x)).toList();
  }

  Future<String> getSOPPerusahaanByCode(String kodeSOP) async {
    String ip = await _wifiInfo.getWifiIP() ?? "8.8.8.8";
    final responseApi =
        await api.get('/get_sop_by_code?kode_sop=$kodeSOP&ip=$ip');
    final result = json.decode(responseApi.data);
    return result['data'];
  }

  Future<List<DetailSOP>> searchSOP(String keyword) async {
    String ip = await _wifiInfo.getWifiIP() ?? "8.8.8.8";
    final responseApi =
        await api.get('/search_sop?group_perusahaan=FR&text=$keyword&ip=$ip');
    final result = json.decode(responseApi.data);
    List l = result['data'];
    return l.map((x) => DetailSOP.fromJson(x)).toList();
  }
}
