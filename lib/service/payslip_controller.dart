// ignore_for_file: unused_import, avoid_print, duplicate_ignore

import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';

class PaySlipController {
  final ioc = HttpClient();
  Future<List<int>> getPaySlip(String tahun, String bulan, int type) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        'tahun': tahun,
        'bulan': bulan,
        'type': type
      };

      String apiToken =
          await const FlutterSecureStorage().read(key: 'api_token') ?? '';
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var url = Uri.parse('$baseUrl/get_payslip?api_token=$apiToken');
      final response = await http.post(url,
          headers: {"Content-type": "application/json"},
          body: jsonEncode(jsonData));
      List<int> byte = [];

      String val = response.headers['content-type'];
      print(val);
      if (val.contains("pdf")) {
        byte = response.bodyBytes;
      } else {
        var dataDecode = json.decode(response.body);
        appData.message = dataDecode['message'];
      }

      //
      return byte;
    } catch (e) {
      print(e);
      return null;
    }
  }
}
