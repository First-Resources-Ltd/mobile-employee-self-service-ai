// ignore_for_file: unused_import

import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/leave_balance_model.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:rxdart/rxdart.dart';

class LeaveBloc {
  final Repository _repository = Repository();
  List<TransLeaveModel> lsOffManagement = [];
  List<TransLeaveModel> lsNeedApproval = [];
  List<TransLeaveModel> lsNeedVerified = [];
  List<LeaveReport> lsLeaveReport = [];
  List<LeaveBalanceYearModel> lsLeaveBalanceYear = [];
  LeaveBalanceModel leaveBalance;
  bool needConfirmation = false;
  bool confirmed = false;

  final lsLeaveReportFetcher = BehaviorSubject<List<LeaveReport>>();
  final lsOffManagementFetcher = BehaviorSubject<List<TransLeaveModel>>();
  final lsNeedApprovalFetcher = BehaviorSubject<List<TransLeaveModel>>();
  final lsNeedVerifiedFetcher = BehaviorSubject<List<TransLeaveModel>>();
  final lsApproveRejectHistoryFetcher =
      BehaviorSubject<List<TransLeaveModel>>();
  final lsVerifiedDeniedHistoryFetcher =
      BehaviorSubject<List<TransLeaveModel>>();
  final leaveBalanceFetcher = BehaviorSubject<LeaveBalanceModel>();
  final lsLeaveBalanceYearFetcher =
      BehaviorSubject<List<LeaveBalanceYearModel>>();
  final needConfirmationFetcher = BehaviorSubject<bool>();
  final confirmedFetcher = BehaviorSubject<bool>();

  Stream<List<LeaveReport>> get lsLeaveReportStream =>
      lsLeaveReportFetcher.stream;
  Stream<List<TransLeaveModel>> get lsOffManagementStream =>
      lsOffManagementFetcher.stream;
  Stream<List<TransLeaveModel>> get lsNeedApprovalStream =>
      lsNeedApprovalFetcher.stream;
  Stream<List<TransLeaveModel>> get lsNeedVerifiedStream =>
      lsNeedVerifiedFetcher.stream;
  Stream<List<TransLeaveModel>> get lsApproveRejectHistoryStream =>
      lsApproveRejectHistoryFetcher.stream;
  Stream<List<TransLeaveModel>> get lsVerifiedDeniedHistoryStream =>
      lsVerifiedDeniedHistoryFetcher.stream;
  Stream<LeaveBalanceModel> get leaveBalanceStream =>
      leaveBalanceFetcher.stream;
  Stream<List<LeaveBalanceYearModel>> get lsLeaveBalanceYearStream =>
      lsLeaveBalanceYearFetcher.stream;
  Stream<bool> get needConfirmationStream => needConfirmationFetcher.stream;
  Stream<bool> get confirmedStream => confirmedFetcher.stream;

  void changeNeedConfirmation(bool val) {
    needConfirmation = val;
    needConfirmationFetcher.sink.add(needConfirmation);
  }

  void changeConfirmed(bool val) {
    confirmed = val;
    confirmedFetcher.sink.add(val);
  }

  Future<List<LeaveTypeModel>> getLeaveType() async {
    try {
      List<LeaveTypeModel> lsLeaveType = await _repository.getLeaveType();
      // ignore: avoid_print
      return lsLeaveType;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data tipe cuti');
      return null;
    }
  }

  Future<LeaveBalanceModel> getLeaveBalance() async {
    try {
      leaveBalance = await _repository.getLeaveBalance();
      if (leaveBalance != null) {
        leaveBalanceFetcher.sink.add(leaveBalance);
      }
      return leaveBalance;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data sisa cuti');
      return null;
    }
  }

  Future<int> getMaxLeaveType(String code) async {
    try {
      int maxDay = await _repository.getMaxDayLeave(code);

      return maxDay;
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data maximum cuti, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future getLeaveBalanceYear() async {
    try {
      lsLeaveBalanceYear = await _repository.getLeaveBalanceYear();
      lsLeaveBalanceYearFetcher.sink.add(lsLeaveBalanceYear);
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data sisa cuti, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future getLeaveReport() async {
    try {
      lsLeaveReport = await _repository.getOffManagementReport();
      lsLeaveReportFetcher.sink.add(lsLeaveReport);
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data report off management, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future getOffManagemnt() async {
    try {
      lsOffManagement = await _repository.getOffManagement();
      lsOffManagementFetcher.sink.add(lsOffManagement);
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data off management, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future getNeedApproval() async {
    try {
      lsNeedApproval = await _repository.getLeaveNeedApprove(appData.user.nik);
      lsNeedApprovalFetcher.sink.add(lsNeedApproval);
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data off management, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future getNeedVerified() async {
    try {
      lsNeedVerified = await _repository.getLeaveNeedVerified(appData.user.nik);
      lsNeedVerifiedFetcher.sink.add(lsNeedVerified);
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data off management, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future getApproveRejectLeaveHistory() async {
    try {
      List<TransLeaveModel> lsApproveRejectHistory =
          await _repository.getApproveRejectLeaveHistory(appData.user.nik);
      lsApproveRejectHistoryFetcher.sink.add(lsApproveRejectHistory);
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data off management, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future getVerifiedDeniedLeaveHistory() async {
    try {
      List<TransLeaveModel> lsVerified =
          await _repository.getVerifiedDeniedLeaveHistory(appData.user.nik);
      lsVerifiedDeniedHistoryFetcher.sink.add(lsVerified);
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal mengambil data off management, periksa kembali koneksi internet anda');
      return null;
    }
  }

  Future<int> checkTotalDaysLeave(TransLeaveModel data) async {
    try {
      int totalLeaveDays = await _repository.checkTotalDaysLeave(data);

      return totalLeaveDays;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal cek hari cuti');
      return 0;
    }
  }

  Future<bool> saveTransLeave(TransLeaveModel data) async {
    try {
      TransLeaveModel transLeaveModel =
          await _repository.postTransLeaveRequest(data);
      if (transLeaveModel != null) {
        lsOffManagement.insert(0, transLeaveModel);
        lsOffManagementFetcher.sink.add(lsOffManagement);
        return true;
      }
      return false;
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal simpan pengajuan off management, periksa kembali koneksi internet anda');
      return false;
    }
  }

  Future<bool> editTransLeave(TransLeaveModel data) async {
    try {
      TransLeaveModel transLeaveModel =
          await _repository.editTransLeaveRequest(data);
      if (transLeaveModel != null) {
        int findIdx =
            lsOffManagement.indexWhere((e) => e.id == transLeaveModel.id);
        if (findIdx >= 0) {
          lsOffManagement[findIdx] = transLeaveModel;
          lsOffManagementFetcher.sink.add(lsOffManagement);
        }
      }
      return true;
    } catch (e) {
      Fluttertoast.showToast(
          msg:
              'Gagal simpan pengajuan off management, periksa kembali koneksi internet anda');
      return false;
    }
  }

  Future<bool> canceLeave(TransLeaveModel data) async {
    try {
      TransLeaveModel transLeaveModel = await _repository.cancelLeave(data);
      if (transLeaveModel != null) {
        int idx = lsOffManagement.indexWhere((e) => e.id == transLeaveModel.id);
        if (idx >= 0) {
          lsOffManagement[idx].canceledAt = transLeaveModel.canceledAt;
          lsOffManagement[idx].canceledBy = transLeaveModel.canceledBy;
          lsOffManagementFetcher.sink.add(lsOffManagement);
        }

        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal Pembatalan off management');
      return false;
    }
  }

  Future<bool> approveTransLeave(TransLeaveModel data) async {
    try {
      TransLeaveModel transLeaveModel =
          await _repository.approveTransLeaveRequest(data);
      if (transLeaveModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.leave != null) {
          if (appData.totalApproval.leave > 0) {
            appData.totalApproval.leave -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal approve off management');
      return false;
    }
  }

  Future<bool> verifiedLeave(TransLeaveModel data) async {
    try {
      TransLeaveModel transLeaveModel = await _repository.verifiedLeave(data);
      if (transLeaveModel != null) {
        lsNeedVerified.removeWhere((e) => e.id == data.id);
        lsNeedVerifiedFetcher.sink.add(lsNeedVerified);
        if (appData.totalApproval.pinjamCuti != null) {
          if (appData.totalApproval.pinjamCuti > 0) {
            appData.totalApproval.pinjamCuti -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal menyetujui pinjam cuti');
      return false;
    }
  }

  Future<bool> rejectTransLeave(TransLeaveModel data) async {
    try {
      TransLeaveModel transLeaveModel =
          await _repository.rejectTransLeaveRequest(data);
      if (transLeaveModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.leave != null) {
          if (appData.totalApproval.leave > 0) {
            appData.totalApproval.leave -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject off management');
      return false;
    }
  }

  Future<bool> deniedLeave(TransLeaveModel data) async {
    try {
      TransLeaveModel transLeaveModel = await _repository.deniedLeave(data);
      if (transLeaveModel != null) {
        lsNeedVerified.removeWhere((e) => e.id == data.id);
        lsNeedVerifiedFetcher.sink.add(lsNeedVerified);
        if (appData.totalApproval.pinjamCuti != null) {
          if (appData.totalApproval.pinjamCuti > 0) {
            appData.totalApproval.pinjamCuti -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject off management');
      return false;
    }
  }

  dispose() {
    if (lsOffManagementFetcher.isClosed != false) {
      lsOffManagementFetcher.close();
    }
    if (lsNeedApprovalFetcher.isClosed != false) lsNeedApprovalFetcher.close();
  }
}
