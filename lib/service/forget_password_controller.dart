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
import 'package:mobile_employee_self_service/model/country_model.dart';
import 'package:mobile_employee_self_service/model/forget_password_model.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class ForgetPasswordController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<ForgetPasswordModel> forgetPassword(
      String email, String username) async {
    try {
      var deviceState = await OneSignal.shared.getDeviceState();
      String playerId;
      playerId = (deviceState.userId != null) ? deviceState.userId : '';
      OneSignal.shared.setExternalUserId(playerId);
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        'username': username,
        'email': email,
        'latitude': appData.latitude.toString() ?? '',
        'longitude': appData.longitude.toString() ?? '',
        'apk_version': appData.appVersion,
        'device_id_notif': playerId
      };

      var dataEncode = json.encode(jsonData);
      final responseApi = await api.post('/reset_password',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final ForgetPasswordModel res = ForgetPasswordModel.fromJson(result);
      return res;
    } catch (e) {
      return null;
    }
  }
}
