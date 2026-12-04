// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';

class HotelController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  // Future<List<HotelModel>> getHotels() async {
  //   final responseApi = await api.get('/hotels');
  //   final result = json.decode(responseApi.data);
  //   List l = result['data'];
  //   return l.map((x) => HotelModel.fromJson(x)).toList();
  // }

  Future<List<HotelModel>> getHotelByCity(
      String nik, String cityCode, bool isMisi) async {
    Map<String, dynamic> jsonData;
    jsonData = <String, dynamic>{
      'nik': nik,
      'city': cityCode,
    };

    var dataEncode = json.encode(jsonData);
    if (!isMisi) {
      final responseApi = await api.post('/hotel_by_city',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => HotelModel.fromJson(x)).toList();
    } else {
      final responseApi = await api.post('/hotel_misi_by_city',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => HotelModel.fromJson(x)).toList();
    }
  }
}
