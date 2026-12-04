import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:rxdart/rxdart.dart';

class AttendanceBloc {
  final Repository _repository = Repository();
  List<DailyAttendance> lsAttendance = [];
  List<MonthlyAttendance> lsMonthlyAttendance = [];

  final dailyAttendanceFetcher = BehaviorSubject<List<DailyAttendance>>();
  final monthlyAttendanceFetcher = BehaviorSubject<List<MonthlyAttendance>>();
  final dailyAttendanceEmployeeFetcher =
      BehaviorSubject<DailyAttendanceEmployee>();
  final monthlyAttendanceEmployeeFetcher =
      BehaviorSubject<MonthlyAttendanceEmployee>();

  Stream<List<DailyAttendance>> get dailyAttendanceStream =>
      dailyAttendanceFetcher.stream;
  Stream<List<MonthlyAttendance>> get monthlyAttendanceStream =>
      monthlyAttendanceFetcher.stream;
  Stream<DailyAttendanceEmployee> get dailyAttendanceEmployeeStream =>
      dailyAttendanceEmployeeFetcher.stream;
  Stream<MonthlyAttendanceEmployee> get monthlyAttendanceEmployeeStream =>
      monthlyAttendanceEmployeeFetcher.stream;

  List<DateTime> getDaysInBetween(DateTime startDate, DateTime endDate) {
    List<DateTime> days = [];
    for (int i = 0; i <= endDate.difference(startDate).inDays; i++) {
      days.add(startDate.add(Duration(days: i)));
    }
    return days;
  }

  Future<List<DailyAttendance>> dailyAttendance() async {
    try {
      lsAttendance = await _repository.checkDailyAttendance();

      dailyAttendanceFetcher.sink.add(lsAttendance);
      return lsAttendance;
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal menampilkan chart kehadiran, Periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future<List<MonthlyAttendance>> monthlyAttendance() async {
    try {
      lsMonthlyAttendance = await _repository.getMonthlyAttendance();

      monthlyAttendanceFetcher.sink.add(lsMonthlyAttendance);
      return lsMonthlyAttendance;
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal menampilkan chart kehadiran, Periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future dailyAttendanceEmployee() async {
    DailyAttendanceEmployee attendance =
        await _repository.dailyAttendanceEmployee();
    dailyAttendanceEmployeeFetcher.sink.add(attendance);
  }

  Future monthlyAttendanceEmployee() async {
    MonthlyAttendanceEmployee attendance =
        await _repository.monthlyAttendanceEmployee();
    monthlyAttendanceEmployeeFetcher.sink.add(attendance);
  }

  dispose() {
    if (dailyAttendanceFetcher.isClosed != false) {
      dailyAttendanceFetcher.close();
    }
    if (monthlyAttendanceFetcher.isClosed != false) {
      monthlyAttendanceFetcher.close();
    }
  }
}
