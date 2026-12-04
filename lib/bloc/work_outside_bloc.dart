// ignore_for_file: unused_import

import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/work_outside_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:rxdart/rxdart.dart';

class WorkOutsideBloc {
  final Repository _repository = Repository();
  List<WorkOutsideModel> lsWorkOutside = [];
  List<WorkOutsideModel> lsNeedApproval = [];

  final lsWorkOutsideFetcher = BehaviorSubject<List<WorkOutsideModel>>();
  final lsNeedApprovalFetcher = BehaviorSubject<List<WorkOutsideModel>>();
  final lsApproveRejectHistoryFetcher =
      BehaviorSubject<List<WorkOutsideModel>>();

  Stream<List<WorkOutsideModel>> get lsWorkOutsideStream =>
      lsWorkOutsideFetcher.stream;
  Stream<List<WorkOutsideModel>> get lsNeedApprovalStream =>
      lsNeedApprovalFetcher.stream;
  Stream<List<WorkOutsideModel>> get lsApproveRejectHistoryStream =>
      lsApproveRejectHistoryFetcher.stream;

  Future getWorkOutside() async {
    try {
      lsWorkOutside = await _repository.getWorkOutside();
      lsWorkOutsideFetcher.sink.add(lsWorkOutside);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data kerja luar kantor');
      return null;
    }
  }

  Future getNeedApproval() async {
    try {
      lsNeedApproval =
          await _repository.getWorkOutsideNeedApproval(appData.user.nik);
      lsNeedApprovalFetcher.sink.add(lsNeedApproval);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data kerja luar kantor');
      return null;
    }
  }

  Future getApproveRejectLeaveHistory() async {
    try {
      List<WorkOutsideModel> lsApproveRejectHistory = await _repository
          .getApproveRejectWorkOutsideHistory(appData.user.nik);
      lsApproveRejectHistoryFetcher.sink.add(lsApproveRejectHistory);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data kerja luar kantor');
      return null;
    }
  }

  Future<bool> saveWorkOutside(WorkOutsideModel data) async {
    try {
      WorkOutsideModel workOutsideModel =
          await _repository.saveWorkOutside(data);
      if (workOutsideModel != null) {
        return true;
      }
      return false;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal simpan pengajuan kerja luar kantor');
      return false;
    }
  }

  Future<bool> cancelWorkOutside(WorkOutsideModel data) async {
    try {
      WorkOutsideModel workOutsideModel =
          await _repository.cancelWorkOutside(data);
      if (workOutsideModel != null) {
        lsWorkOutside.removeWhere((e) => e.id == workOutsideModel.id);
        lsWorkOutsideFetcher.sink.add(lsWorkOutside);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Gagal membatalkan pengajuan kerja luar kantor');
      return false;
    }
  }

  Future<bool> approveWorkOutside(WorkOutsideModel data) async {
    try {
      WorkOutsideModel workOutsideModel =
          await _repository.approveWorkOutsideRequest(data);
      if (workOutsideModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.workOutside != null) {
          if (appData.totalApproval.workOutside > 0) {
            appData.totalApproval.workOutside -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal approve pengajuan luar kantor');
      return false;
    }
  }

  Future<bool> rejectWorkOutside(WorkOutsideModel data) async {
    try {
      WorkOutsideModel workOutsideModel =
          await _repository.rejectWorkOutsideRequest(data);
      if (workOutsideModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.workOutside != null) {
          if (appData.totalApproval.workOutside > 0) {
            appData.totalApproval.workOutside -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject pengajuan luar kantor');
      return false;
    }
  }

  dispose() {
    if (lsWorkOutsideFetcher.isClosed != false) {
      lsWorkOutsideFetcher.close();
    }
    if (lsNeedApprovalFetcher.isClosed != false) lsNeedApprovalFetcher.close();
  }
}
