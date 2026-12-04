import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/client_db.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/user_model.dart';

class LoginController {
  // String token = appData.token;
  final _db = ClientDb();
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<UserModel> doLogin(
      String userName, String password, String playerId) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        'username': userName,
        'password': password,
        'latitude': appData.latitude.toString() ?? '',
        'longitude': appData.longitude.toString() ?? '',
        'apk_version': appData.appVersion,
        'mac_addr_wifi': appData.wifiMacAdress,
        'device_id_notif': playerId,
        'kode_perusahaan': appData.appGroupCompany
      };

      var dataEncode = json.encode(jsonData);

      final responseApi = await api.post('/login',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final UserModel user = UserModel.fromJson(result['data']);
        appData.user = user;
        await _db.insert('User', user.toDb());
        if (user.currentJob != null) {
          await _db.insert('CurrentJob', user.currentJob.toDb());
        }

        await const FlutterSecureStorage()
            .write(key: 'api_token', value: result['api_token']);
        appData.token = result['api_token'];
        return user;
      } else {
        Fluttertoast.showToast(msg: result['message']);
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<UserModel> userByToken(String playerId) async {
    try {
      String token =
          await const FlutterSecureStorage().read(key: 'api_token') ?? '';
      if (token == '') {
        return null;
      }
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{'token': token, 'device_id_notif': playerId};

      var dataEncode = json.encode(jsonData);

      final responseApi = await api.post('/user_by_token',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final UserModel user = UserModel.fromJson(result['data']);
        appData.user = user;
        await _db.queryRaw('Delete From User');
        await _db.queryRaw('Delete From CurrentJob');
        await _db.insert('User', user.toDb());
        if (user.currentJob != null) {
          await _db.insert('CurrentJob', user.currentJob.toDb());
        }

        await const FlutterSecureStorage()
            .write(key: 'api_token', value: result['api_token']);
        appData.token = result['api_token'];
        return user;
      } else {
        Fluttertoast.showToast(msg: result['message']);
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<UserModel> getUserLocal() async {
    try {
      UserModel user;
      final data = await _db.queryRaw("Select * From User");
      if (data.isNotEmpty) {
        user = data.map((x) => UserModel.fromDb(x)).first;
        if (user != null) {
          final currJob = await _db
              .queryRaw("Select * From CurrentJob WHERE NIK=${user.nik}");
          if (currJob.isNotEmpty) {
            CurrentJob currentJob =
                currJob.map((x) => CurrentJob.fromDb(x)).first;
            if (currentJob != null) {
              user.currentJob = currentJob;
            }
          }

          appData.user = user;
        }
      }
      return user;
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<bool> changePassword(String parameter) async {
    try {
      final responseApi = await api.post('/update_pass',
          data: parameter, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      appData.message = result['message'];
      return result['success'];
    } catch (e) {
      appData.message = 'Failed update password';
      return false;
    }
  }

  Future deleteUser() async {
    const FlutterSecureStorage().deleteAll();
    await _db.queryRaw('Delete From User');
    await _db.queryRaw('Delete From CurrentJob');
  }

  Future<bool> checkPassword(String secretHash, String password) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        'secret_hash': secretHash,
        'password': password,
      };
      var dataEncode = json.encode(jsonData);
      final responseApi = await api.post('/check_pass',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        return result['success'];
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future updateDeviceIdNotif(String nik, String deviceId) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        'nik': nik,
        'device_id_notif': deviceId,
      };
      var dataEncode = json.encode(jsonData);
      await api.post('/update_device_id_notif',
          data: dataEncode, options: Options(contentType: "application/json"));
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<bool> isProtectScreen() async {
    try {
      final responseApi =
          await api.get('/check_is_protect_screen/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      return result['data'];
    } catch (e) {
      return false;
    }
  }
}
