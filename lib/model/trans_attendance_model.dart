import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

class TransAttendanceModel {
  int id;
  String nik;
  String name;
  String jobTitle;
  String userWifiMacAddr;
  String userLocalIp;
  String userPublicIp;
  String userLatitude;
  String userLongitude;
  DateTime attendanceDate;
  String userIn;
  String userOut;
  String timezoneOffset;
  String wifiIp;
  String wifiName;
  String wifiMacAddr;
  int workHour;
  bool isRealTime;

  TransAttendanceModel(
      {this.id,
      this.nik,
      this.name,
      this.jobTitle,
      this.userWifiMacAddr,
      this.userLocalIp,
      this.userPublicIp,
      this.userLatitude,
      this.userLongitude,
      this.attendanceDate,
      this.userIn,
      this.userOut,
      this.timezoneOffset,
      this.wifiIp,
      this.wifiName,
      this.wifiMacAddr,
      this.workHour,
      this.isRealTime});

  factory TransAttendanceModel.fromJson(Map<String, dynamic> json) {
    return TransAttendanceModel(
        id: json['id'],
        nik: json['nik'],
        name: json['name'],
        jobTitle: json['job_title'],
        userWifiMacAddr: json['user_wifi_mac_addr'],
        userLocalIp: json['user_local_ip'],
        userPublicIp: json['user_public_ip'],
        userLatitude: json['user_latitude'],
        userLongitude: json['user_longitude'],
        attendanceDate: DateTime.parse(json['attendance_date']),
        userIn: json['user_in'],
        userOut: json['user_out'],
        wifiIp: json['wifi_ip'],
        wifiName: json['wifi_name'],
        wifiMacAddr: json['wifi_mac_addr'],
        workHour: json['work_hour']);
  }

  factory TransAttendanceModel.absenInFromDb(Map<String, dynamic> json) {
    return TransAttendanceModel(
      nik: json['nik'],
      name: json['name'],
      jobTitle: json['job_title'],
      userWifiMacAddr: json['user_wifi_mac_addr'],
      userLocalIp: json['user_local_ip'],
      userPublicIp: json['user_public_ip'],
      userLatitude: json['user_latitude'],
      userLongitude: json['user_longitude'],
      attendanceDate: DateTime.parse(json['attendance_date']),
      userIn: json['user_in'],
      wifiIp: json['wifi_ip'],
      wifiName: json['wifi_name'],
      wifiMacAddr: json['wifi_mac_addr'],
      workHour: json['work_hour'],
      timezoneOffset: json['time_zone_offset'],
    );
  }

  Map<String, dynamic> absentInToJson() => {
        'nik': nik,
        'name': name,
        'job_title': jobTitle,
        'user_wifi_mac_addr': userWifiMacAddr,
        'user_local_ip': userLocalIp,
        'user_public_ip': userPublicIp,
        'user_latitude': userLatitude,
        'user_longitude': userLongitude,
        'attendance_date': DateFormat('yyyy-MM-dd').format(attendanceDate),
        'user_in': userIn,
        'wifi_ip': wifiIp,
        'wifi_name': wifiName,
        'wifi_mac_addr': userWifiMacAddr,
        'time_zone_offset': timezoneOffset,
        'is_real_time': isRealTime ?? false
      };

  Map<String, dynamic> absentInToDb() => {
        'nik': nik,
        'name': name,
        'job_title': jobTitle,
        'user_wifi_mac_addr': userWifiMacAddr,
        'user_local_ip': userLocalIp,
        'user_public_ip': userPublicIp,
        'user_latitude': userLatitude,
        'user_longitude': userLongitude,
        'attendance_date':
            DateFormat('yyyy-MM-dd').format(attendanceDate).toString(),
        'user_in': userIn,
        'wifi_ip': wifiIp,
        'wifi_name': wifiName,
        'wifi_mac_addr': userWifiMacAddr,
        'time_zone_offset': timezoneOffset
      };

  factory TransAttendanceModel.absenOutFromDb(Map<String, dynamic> json) {
    return TransAttendanceModel(
        nik: json['nik'],
        attendanceDate: DateTime.parse(json['attendance_date']),
        userOut: json['user_out'],
        timezoneOffset: json['time_zone_offset']);
  }

  Map<String, dynamic> absentOutToJson() => {
        'nik': nik,
        'user_out': userOut,
        'attendance_date': DateFormat('yyyy-MM-dd').format(attendanceDate),
        'time_zone_offset': timezoneOffset,
        'is_real_time': isRealTime ?? false
      };

  Map<String, dynamic> absentOutToDb() => {
        'nik': nik,
        'user_out': userOut,
        'attendance_date':
            DateFormat('yyyy-MM-dd').format(attendanceDate).toString(),
        'time_zone_offset': timezoneOffset
      };

  String get masuk {
    if (userIn == null) {
      return '--:--';
    } else {
      return '${userIn.substring(0, 5)} | ${DateFormat('dd MMM').format(attendanceDate)}';
    }
  }

  String get keluar {
    if (userOut == null) {
      return '--:--';
    } else {
      return '${userOut.substring(0, 5)} | ${DateFormat('dd MMM').format(attendanceDate)}';
    }
  }

  String get dayName {
    return DateFormat('EEE').format(attendanceDate);
  }
}

class DailyAttendance {
  String date;
  List<AttendanceDetails> details;

  DailyAttendance({this.date, this.details});

  factory DailyAttendance.fromJson(Map<String, dynamic> json) {
    List l = json['attendance'] ?? [];

    return DailyAttendance(
        date: json['date'],
        details: l.isNotEmpty
            ? (l.map((x) => AttendanceDetails.fromJson(x, date: json['date'])))
                .toList()
            : []);
  }

  String get dayName {
    return DateFormat('EEE').format(DateTime.parse(date));
  }

  int get totalWorkingHour {
    int total = 0;
    if (details != null) {
      for (var x in details) {
        total += x.totalWorkingHour;
      }
    }

    return total;
  }
}

class AttendanceDetails {
  String dateHeader;
  String startTime;
  String endTime;
  String status;

  AttendanceDetails(
      {this.dateHeader, this.startTime, this.endTime, this.status});

  factory AttendanceDetails.fromJson(Map<String, dynamic> json, {String date}) {
    return AttendanceDetails(
        dateHeader: date,
        startTime: json['start_time'],
        endTime: json['end_time'],
        status: json['status']);
  }

  int diferentTime(TimeOfDay time1, TimeOfDay time2) {
    int t1 = (time1.hour * 60 + time1.minute);
    int t2 = (time2.hour * 60 + time2.minute);
    int dif = t2 - t1;
    return dif;
  }

  Color get color {
    if (status.toLowerCase() == "hadir") {
      return attendColor;
    } else if (status.toLowerCase() == "dinas") {
      return bTripColor;
    } else if (status.toLowerCase() == "off") {
      return offColor;
    } else if (status.toLowerCase() == "libur") {
      return holidayColor;
    } else if (status.toLowerCase() == "tugas luar") {
      return workOutsideColor;
    } else if (status.toLowerCase() == "tidak hadir") {
      return absentColor;
    } else if (status.toLowerCase() == "telat") {
      return lateColor;
    }
    return Colors.white;
  }

  int get totalWorkingHour {
    String now = DateFormat('yyyy-MM-dd').format(DateTime.now());
    double totalHour = 0;

    if (startTime != null &&
        now == dateHeader &&
        endTime == null &&
        status.toLowerCase() == "hadir") {
      DateTime dateTime1 = DateFormat("HH:mm").parse(startTime);
      TimeOfDay checkIn = TimeOfDay.fromDateTime(dateTime1);

      DateTime dateTime2 = DateFormat("HH:mm").parse(endTime ??
          '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}');
      TimeOfDay checkOut = TimeOfDay.fromDateTime(dateTime2);

      totalHour = diferentTime(checkIn, checkOut) / 60;
    }

    if (startTime != null &&
        endTime != null &&
        status.toLowerCase() == "hadir") {
      DateTime dateTime1 = DateFormat("HH:mm").parse(startTime);
      TimeOfDay checkIn = TimeOfDay.fromDateTime(dateTime1);

      DateTime dateTime2 = DateFormat("HH:mm").parse(endTime);
      TimeOfDay checkOut = TimeOfDay.fromDateTime(dateTime2);

      totalHour = diferentTime(checkIn, checkOut) / 60;
    }
    return totalHour.round();
  }

  double get percentageTime {
    String now = DateFormat('yyyy-MM-dd').format(DateTime.now());

    String tempCheckOut;

    if (now != dateHeader && endTime == null) {
      tempCheckOut = "17:00:00";
    }

    if (startTime == null) return 0;

    DateTime dateTime1 = DateFormat("HH:mm").parse(startTime);
    TimeOfDay checkIn = TimeOfDay.fromDateTime(dateTime1);
    TimeOfDay checkOut;

    if (tempCheckOut != null) {
      DateTime dateTime2 = DateFormat("HH:mm").parse(tempCheckOut);
      checkOut = TimeOfDay.fromDateTime(dateTime2);
    } else {
      DateTime dateTime2 = DateFormat("HH:mm").parse(endTime ??
          '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}');
      checkOut = TimeOfDay.fromDateTime(dateTime2);
    }

    double value = diferentTime(checkIn, checkOut) / 60;
    // return value > 9 ? 1 : value / 9;
    return value < 0.5 ? 0.5 : value;
  }
}

class MonthlyAttendance {
  String month;
  int totalDayAttend;
  int totalHourAttend;
  int totalLate;

  MonthlyAttendance({
    this.month,
    this.totalDayAttend,
    this.totalHourAttend,
    this.totalLate,
  });

  factory MonthlyAttendance.fromJson(Map<String, dynamic> json) {
    return MonthlyAttendance(
        month: json['month'],
        totalDayAttend: json['total_day_attend'],
        totalHourAttend: json['total_hour_attend'],
        totalLate: json['total_minute_late']);
  }
}

class DailyAttendanceEmployee {
  int totalEmployee;
  List<EmpAttendance> employeeAttendance;

  DailyAttendanceEmployee({this.totalEmployee, this.employeeAttendance});

  factory DailyAttendanceEmployee.fromJson(Map<String, dynamic> json) {
    List l = json['employee_attendance'] ?? [];
    return DailyAttendanceEmployee(
        totalEmployee: json['total_employee'],
        employeeAttendance: l.isNotEmpty
            ? (l.map((x) => EmpAttendance.fromJson(x))).toList()
            : []);
  }

  int get totalAbsent {
    int total = 0;
    for (var x in employeeAttendance) {
      if (x.status.toLowerCase() == 'absent') {
        total += 1;
      }
    }
    return total;
  }

  int get totalAttend {
    int total = 0;
    for (var x in employeeAttendance) {
      if (x.status.toLowerCase() == 'present') {
        total += 1;
      }
    }
    return total;
  }

  int get totalWorkOutside {
    int total = 0;
    for (var x in employeeAttendance) {
      if (x.status.toLowerCase() == 'work outside') {
        total += 1;
      }
    }
    return total;
  }

  int get totalBusinessTrip {
    int total = 0;
    for (var x in employeeAttendance) {
      if (x.status.toLowerCase() == 'business trip') {
        total += 1;
      }
    }
    return total;
  }

  int get totalLeave {
    int total = 0;
    for (var x in employeeAttendance) {
      if (x.status.toLowerCase() == 'leave') {
        total += 1;
      }
    }
    return total;
  }

  int get totalLate {
    int total = 0;
    for (var x in employeeAttendance) {
      if (x.late > 0) {
        total += 1;
      }
    }
    return total;
  }

  int get totalOnTime {
    int total = 0;
    for (var x in employeeAttendance) {
      if (x.onTime) {
        total += 1;
      }
    }
    return total;
  }
}

class EmpAttendance {
  String empNik;
  String empName;
  String photo;
  String clockIn;
  String clockOut;
  int late;
  bool onTime;
  String status;
  bool showAttendance;

  EmpAttendance(
      {this.empNik,
      this.empName,
      this.photo,
      this.clockIn,
      this.clockOut,
      this.late,
      this.onTime,
      this.status,
      this.showAttendance});

  factory EmpAttendance.fromJson(Map<String, dynamic> json) {
    return EmpAttendance(
        empNik: json['nik'],
        empName: json['name'],
        clockIn: json['check_in'],
        clockOut: json['check_out'],
        late: json['late'],
        onTime: json['on_time'] == 1 ? true : false,
        status: json['status'],
        showAttendance: json['show_attendance'] == 1 ? true : false);
  }

  String get photoUrl {
    String url = '$baseUrl/get_photo/$empNik?api_token=${appData.token}';
    return url;
  }
}

class MonthlyAttendanceEmployee {
  int totalEmployee;
  List<MonthlyAttendanceDetailEmployee> employeeAttendance;

  MonthlyAttendanceEmployee({this.totalEmployee, this.employeeAttendance});

  factory MonthlyAttendanceEmployee.fromJson(Map<String, dynamic> json) {
    List l = json['employee_attendance'] ?? [];
    return MonthlyAttendanceEmployee(
        totalEmployee: json['total_employee'],
        employeeAttendance: l.isNotEmpty
            ? (l.map((x) => MonthlyAttendanceDetailEmployee.fromJson(x)))
                .toList()
            : []);
  }
}

class MonthlyAttendanceDetailEmployee {
  String month;
  int totalDayAttend;
  int totalHourAttend;

  MonthlyAttendanceDetailEmployee({
    this.month,
    this.totalDayAttend,
    this.totalHourAttend,
  });

  factory MonthlyAttendanceDetailEmployee.fromJson(Map<String, dynamic> json) {
    return MonthlyAttendanceDetailEmployee(
      month: json['month'],
      totalDayAttend: json['total_day_attend'],
      totalHourAttend: json['total_hour_attend'],
    );
  }
}

class ReturnCheckInOut {
  bool success;
  bool retry;
  String message;

  ReturnCheckInOut({
    this.success,
    this.retry = false,
    this.message,
  });

  factory ReturnCheckInOut.fromJson(Map<String, dynamic> json) {
    return ReturnCheckInOut(
      success: json['success'],
      retry: json['retry'],
      message: json['message'],
    );
  }
}
