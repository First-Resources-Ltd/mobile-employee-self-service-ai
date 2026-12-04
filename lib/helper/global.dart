import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/model/user_model.dart';

class MyGlobal {
  static final MyGlobal _instance = MyGlobal._internal();
  factory MyGlobal() => _instance;

  String token;
  bool isOffline;
  UserModel user;
  String currentAddress;
  double latitude;
  double longitude;
  String wifiIP;
  String wifiMacAdress;
  String wifiName;
  String appVersion;
  String message;
  TotalApproval totalApproval;
  String mobileRoute;
  String conditionDevice;
  String appGroupCompany;
  double fontPercentage;

  MyGlobal._internal() {
    token = '';
    isOffline = false;
    currentAddress = '';
    message = '';
    appGroupCompany = 'FR';
    fontPercentage = 100;
  }

  DateTime getFirstWeek(DateTime dateTime) {
    return dateTime.subtract(Duration(days: dateTime.weekday - 1));
  }

  DateTime getLastWeek(DateTime dateTime) {
    return dateTime
        .add(Duration(days: DateTime.daysPerWeek - dateTime.weekday));
  }

  TimeOfDay stringToTimeOfDay(String time) {
    return TimeOfDay(
        hour: int.parse(time.split(":")[0]),
        minute: int.parse(time.split(":")[1]));
  }

  int diferentTime(TimeOfDay time1, TimeOfDay time2) {
    int t1 = (time1.hour * 60 + time1.minute);
    int t2 = (time2.hour * 60 + time2.minute);
    int dif = t2 - t1;
    return dif;
  }

  String format24Hour(TimeOfDay time) {
    String hour;
    String minute;
    if (time.hour < 10) {
      hour = '0${time.hour}';
    } else {
      hour = time.hour.toString();
    }
    if (time.minute < 10) {
      minute = '0${time.minute}';
    } else {
      minute = time.minute.toString();
    }
    return hour + ":" + minute;
  }

  int timeInMinute(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  List<DateTime> calculateDates(DateTime startDate, DateTime endDate) {
    List<DateTime> days = [];
    for (int i = 0; i <= endDate.difference(startDate).inDays; i++) {
      days.add(startDate.add(Duration(days: i)));
    }
    return days;
  }

  Future<T> copyObjectWithoutReference<T>(T object) async =>
      await (ReceivePort()..sendPort.send(object)).first as T;

  double fontValue() {
    return fontPercentage / 100;
  }
}

final appData = MyGlobal();
