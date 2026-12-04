// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:io';

import 'package:datetime_setting/datetime_setting.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/client_db.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/helper/notification_api.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';

class AttendanceController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;
  final _db = ClientDb();

  Future<List<TransAttendanceModel>> getTransAttendance() async {
    String apiToken =
        await const FlutterSecureStorage().read(key: 'api_token') ?? '';
    ioc.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    final http = IOClient(ioc);
    var url = Uri.parse(
        '$baseUrl/attendance/${appData.user.nik}?api_token=$apiToken');
    final response = await http.get(url);
    var attendanceDecode = json.decode(response.body);
    List l = attendanceDecode['data'];
    return l.map((x) => TransAttendanceModel.fromJson(x)).toList();
  }

  List<String> calculateDates(DateTime startDate, DateTime endDate) {
    List<DateTime> days = [];
    for (int i = 0; i <= endDate.difference(startDate).inDays; i++) {
      days.add(startDate.add(Duration(days: i)));
    }
    return days.map((e) => DateFormat('yyyy-MM-dd').format(e)).toList();
  }

  Future<List<DailyAttendance>> checkDailyAttendance() async {
    Map<String, dynamic> jsonData;
    jsonData = <String, dynamic>{
      "nik": appData.user.nik,
      "date": calculateDates(appData.getFirstWeek(DateTime.now()),
          appData.getLastWeek(DateTime.now())),
      "current_job_city": appData.user.currentJob == null
          ? "-"
          : appData.user.currentJob.cityCode
    };

    final responseApi = await api.post('/user_daily_attendance',
        data: json.encode(jsonData),
        options: Options(contentType: "application/json"));
    final result = json.decode(responseApi.data);
    List l = result['data'];

    return l.map((x) => DailyAttendance.fromJson(x)).toList();
  }

  Future<List<MonthlyAttendance>> getMonthlyAttendance() async {
    final responseApi =
        await api.get('/attendance_by_month/${appData.user.nik}');
    var attendanceDecode = json.decode(responseApi.data);
    List l = attendanceDecode['data'];
    return l.map((x) => MonthlyAttendance.fromJson(x)).toList();
  }

  Future saveAbsentInToLocal(TransAttendanceModel transAttendanceModel) async {
    List<TransAttendanceModel> attendance;
    final data = await _db.queryRaw("Select * From AttendanceIn");
    attendance =
        data.map((x) => TransAttendanceModel.absenInFromDb(x)).toList();
    if (attendance.isEmpty) {
      await _db.insert('AttendanceIn', transAttendanceModel.absentInToDb());
    }
  }

  Future saveAbsentOutToLocal(TransAttendanceModel transAttendanceModel) async {
    List<TransAttendanceModel> attendance;
    final data = await _db.queryRaw(
        "Select * From AttendanceOut where attendance_date = '${DateFormat('yyyy-MM-dd').format(transAttendanceModel.attendanceDate)}'");
    attendance =
        data.map((x) => TransAttendanceModel.absenOutFromDb(x)).toList();
    if (attendance.isEmpty) {
      await _db.insert('AttendanceOut', transAttendanceModel.absentOutToDb());
    }
  }

  Future<ReturnCheckInOut> absentIn(TransAttendanceModel data) async {
    try {
      var dataEncode = json.encode(data.absentInToJson());
      bool timeAuto = await DatetimeSetting.timeIsAuto();
      bool timezoneAuto = await DatetimeSetting.timeZoneIsAuto();
      if (!timeAuto || !timezoneAuto) {
        return null;
      }

      String apiToken =
          await const FlutterSecureStorage().read(key: 'api_token') ?? '';
      if (apiToken == '') {
        return null;
      }

      final responseApi = await api.post('/attendance/checkin_new',
          data: dataEncode, options: Options(contentType: "application/json"));

      final result = json.decode(responseApi.data);

      final ReturnCheckInOut returnChekInOut =
          ReturnCheckInOut.fromJson(result);

      // jika sukses, hapus absen in/out dari local jika ada
      await _db.queryRaw('Delete From AttendanceIn');

      List<TransAttendanceModel> attendance;
      final queryData = await _db.queryRaw(
          "Select * From AttendanceOut where attendance_date = '${DateFormat('yyyy-MM-dd').format(data.attendanceDate)}'");
      attendance =
          queryData.map((x) => TransAttendanceModel.absenOutFromDb(x)).toList();
      if (attendance.isNotEmpty) {
        await _db.queryRaw(
            "Delete From AttendanceOut where attendance_date = '${DateFormat('yyyy-MM-dd').format(data.attendanceDate)}'");
      }

      return returnChekInOut;
    } catch (e) {
      await saveAbsentInToLocal(data);
      return null;
    }
  }

  Future<ReturnCheckInOut> absentOut(TransAttendanceModel data) async {
    try {
      var dataEncode = json.encode(data.absentOutToJson());
      bool timeAuto = await DatetimeSetting.timeIsAuto();
      bool timezoneAuto = await DatetimeSetting.timeZoneIsAuto();
      if (!timeAuto || !timezoneAuto) {
        return null;
      }
      String apiToken =
          await const FlutterSecureStorage().read(key: 'api_token') ?? '';
      if (apiToken == '') {
        return null;
      }
      final responseApi = await api.post('/attendance/checkout_new',
          data: dataEncode, options: Options(contentType: "application/json"));

      final result = json.decode(responseApi.data);

      final ReturnCheckInOut returnChekInOut =
          ReturnCheckInOut.fromJson(result);
      // jika sukses, hapus absen out dari local jika ada
      await _db.queryRaw('Delete From AttendanceIn');

      List<TransAttendanceModel> attendance;
      final queryData = await _db.queryRaw(
          "Select * From AttendanceOut where attendance_date = '${DateFormat('yyyy-MM-dd').format(data.attendanceDate)}'");
      attendance =
          queryData.map((x) => TransAttendanceModel.absenOutFromDb(x)).toList();
      if (attendance.isNotEmpty) {
        await _db.queryRaw(
            "Delete From AttendanceOut where attendance_date = '${DateFormat('yyyy-MM-dd').format(data.attendanceDate)}'");
      }

      return returnChekInOut;
    } catch (e) {
      await saveAbsentOutToLocal(data);
      return null;
    }
  }

  Future<DailyAttendanceEmployee> dailyAttendanceEmployee() async {
    Map<String, dynamic> jsonData;
    jsonData = <String, dynamic>{
      "superior_nik": appData.user.nik,
      "date": DateFormat('yyyy-MM-dd').format(DateTime.now()),
    };

    final responseApi = await api.post('/employee_attendance_date',
        data: json.encode(jsonData),
        options: Options(contentType: "application/json"));
    final result = json.decode(responseApi.data);

    final DailyAttendanceEmployee attendance =
        DailyAttendanceEmployee.fromJson(result['data']);

    return attendance;
  }

  Future<MonthlyAttendanceEmployee> monthlyAttendanceEmployee() async {
    String apiToken =
        await const FlutterSecureStorage().read(key: 'api_token') ?? '';
    ioc.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    final http = IOClient(ioc);
    var url = Uri.parse(
        '$baseUrl/total_employee_attendance_by_month/${appData.user.nik}?api_token=$apiToken');
    final response = await http.get(url);
    var attendanceDecode = json.decode(response.body);
    final MonthlyAttendanceEmployee attendance =
        MonthlyAttendanceEmployee.fromJson(attendanceDecode['data']);

    return attendance;
  }
}
