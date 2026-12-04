// ignore_for_file: unused_import

import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';
import 'package:mobile_employee_self_service/model/leave_balance_model.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:rxdart/rxdart.dart';

class MedicalClaimBloc {
  final Repository _repository = Repository();
  List<MedicalClaimModel> lsMedicalClaim = [];
  List<MedicalClaimModel> lsNeedApproval = [];

  final lsMedicalClaimFetcher = BehaviorSubject<List<MedicalClaimModel>>();
  final lsNeedApprovalFetcher = BehaviorSubject<List<MedicalClaimModel>>();
  final lsApproveRejectHistoryFetcher =
      BehaviorSubject<List<MedicalClaimModel>>();
  final chartdataFetcher = BehaviorSubject<List<ChartData>>();
  final chartdata2Fetcher = BehaviorSubject<List<ChartData>>();
  final dataPlafondFetcher = BehaviorSubject<List<CustomModelChartMedical>>();
  final availableMedicalFetcher = BehaviorSubject<AvailableMedical>();

  Stream<List<MedicalClaimModel>> get lsMedicalClaimStream =>
      lsMedicalClaimFetcher.stream;
  Stream<List<MedicalClaimModel>> get lsNeedApprovalStream =>
      lsNeedApprovalFetcher.stream;
  Stream<List<MedicalClaimModel>> get lsApproveRejectHistoryStream =>
      lsApproveRejectHistoryFetcher.stream;
  Stream<List<ChartData>> get chartDataStream => chartdataFetcher.stream;
  Stream<List<ChartData>> get chartData2Stream => chartdata2Fetcher.stream;
  Stream<List<CustomModelChartMedical>> get dataPlafondStream =>
      dataPlafondFetcher.stream;
  Stream<AvailableMedical> get availableMedicalStrean =>
      availableMedicalFetcher.stream;

  Future getMedicalClaim() async {
    try {
      lsMedicalClaim = await _repository.getMedicalClaim();
      lsMedicalClaimFetcher.sink.add(lsMedicalClaim);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data klaim kesehatan');
      return null;
    }
  }

  Future getNeedApproval() async {
    try {
      lsNeedApproval =
          await _repository.getMedicalNeedApprove(appData.user.nik);
      lsNeedApprovalFetcher.sink.add(lsNeedApproval);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data klaim kesehatan');
      return null;
    }
  }

  Future getApproveRejectMedicalHistory() async {
    try {
      List<MedicalClaimModel> lsHistory =
          await _repository.getApproveRejectMedicalHistory(appData.user.nik);
      lsApproveRejectHistoryFetcher.sink.add(lsHistory);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data klaim kesehatan');
      return null;
    }
  }

  Future<List<FamilyModel>> getFamily() async {
    try {
      List<FamilyModel> family = await _repository.getFamily();
      return family;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil data keluarga');
      return null;
    }
  }

  Future<List<HubunganKeluarga>> getHubunganKeluarga() async {
    try {
      List<HubunganKeluarga> family = await _repository.getHubunganKeluarga();
      return family;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil master keluarga');
      return null;
    }
  }

  Future<List<DocumentModel>> getDocumentByCode(String medicalCode) async {
    try {
      List<DocumentModel> documents =
          await _repository.getDocumentByCode(medicalCode);
      return documents;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil dokumen');
      return null;
    }
  }

  Future<bool> saveMedicalClaim(MedicalClaimModel data) async {
    try {
      MedicalClaimModel medicalClaim = await _repository.saveMedicalClaim(data);
      if (medicalClaim != null) {
        lsMedicalClaim.insert(0, medicalClaim);
        lsMedicalClaimFetcher.sink.add(lsMedicalClaim);
        return true;
      }
      return false;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal simpan klaim kesehatan');
      return false;
    }
  }

  Future<bool> addAttachment(MedicalClaimModel data) async {
    try {
      MedicalClaimModel medicalClaim =
          await _repository.addAttachmentMedical(data);
      if (medicalClaim != null) {
        await getMedicalClaim();
        return true;
      }
      return false;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal menambahkan dokumen klaim kesehatan');
      return false;
    }
  }

  Future<bool> approveMedical(MedicalClaimModel data) async {
    try {
      MedicalClaimModel medical = await _repository.approveMedical(data);
      if (medical != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.medical != null) {
          if (appData.totalApproval.medical > 0) {
            appData.totalApproval.medical -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal approve klaim kesehatan');
      return false;
    }
  }

  Future<bool> rejectMedical(MedicalClaimModel data) async {
    try {
      MedicalClaimModel medical = await _repository.rejectMedical(data);
      if (medical != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.medical != null) {
          if (appData.totalApproval.medical > 0) {
            appData.totalApproval.medical -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject klaim kesehatan');
      return false;
    }
  }

  Future<bool> cancelMedicalClaim(MedicalClaimModel medical) async {
    try {
      MedicalClaimModel medicalClaimModel =
          await _repository.cancelMedicalClaim(medical);
      if (medicalClaimModel != null) {
        lsMedicalClaim.removeWhere((e) => e.id == medicalClaimModel.id);
        lsMedicalClaimFetcher.sink.add(lsMedicalClaim);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal membatalkan klaim kesehatan');
      return false;
    }
  }

  Future<PlafonMedical> getRemainingplafonByCode(
      String medicalType, DateTime medicalDate) async {
    PlafonMedical plafon =
        await _repository.getRemainingplafonByCode(medicalType, medicalDate);
    return plafon;
  }

  Future getMedicalPlafond() async {
    try {
      List<CustomModelChartMedical> _chartData = [];
      RemainingPlafonModel rawatJalan =
          await _repository.getUsedRemainingPlafon('MT01');
      RemainingPlafonModel rawatInap =
          await _repository.getUsedRemainingPlafon('MT02');
      if (rawatJalan != null) {
        _chartData.add(CustomModelChartMedical(
            x: 'Rawat Jalan',
            y: rawatJalan.remainPlafon,
            totalUsed: NumberFormat.compactCurrency(
                    locale: 'id', symbol: '', decimalDigits: 0)
                .format(rawatJalan.usedPlafon),
            totalRemain: NumberFormat.compactCurrency(
                    locale: 'id', symbol: '', decimalDigits: 0)
                .format(rawatJalan.remainPlafon),
            customValue: rawatJalan.remainPlafon /
                (rawatJalan.remainPlafon + rawatJalan.usedPlafon)));
      }

      if (rawatInap != null) {
        _chartData.add(CustomModelChartMedical(
            x: 'Rawat Inap',
            y: rawatInap.remainPlafon,
            totalUsed: NumberFormat.compactCurrency(
                    locale: 'id', symbol: '', decimalDigits: 0)
                .format(rawatInap.usedPlafon),
            totalRemain: NumberFormat.compactCurrency(
                    locale: 'id', symbol: '', decimalDigits: 0)
                .format(rawatInap.remainPlafon),
            customValue: rawatInap.remainPlafon /
                (rawatInap.remainPlafon + rawatInap.usedPlafon)));
      }

      dataPlafondFetcher.sink.add(_chartData);
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Gagal mengambil sisa plafon klaim kesehatan');
      return null;
    }
  }

  Future getRemainPlafonByMonth(String medicalTypeCode) async {
    List<ChartData> chartData = [];
    List<ChartData> chartData2 = [];
    List<MedicalPlafonModel> medicalPlafon =
        await _repository.getMedicalPlafonByMonth(medicalTypeCode);
    for (var x in medicalPlafon) {
      chartData.add(ChartData(x.month, x.remainPlafon,
          textLabel: NumberFormat.compactCurrency(
                  locale: 'id', symbol: '', decimalDigits: 0)
              .format(x.remainPlafon),
          customValue: (x.remainPlafon + x.totalClaim).toDouble()));
    }
    chartdataFetcher.sink.add(chartData);
    double totalMinimum =
        (medicalPlafon[0].remainPlafon + medicalPlafon[0].totalClaim) *
            20 /
            100;
    chartData2.add(ChartData('Jan', totalMinimum.toInt(),
        textLabel: NumberFormat.compactCurrency(
                locale: 'id', symbol: '', decimalDigits: 0)
            .format(totalMinimum)));
    chartData2.add(ChartData('Dec', totalMinimum.toInt(),
        textLabel: NumberFormat.compactCurrency(
                locale: 'id', symbol: '', decimalDigits: 0)
            .format(totalMinimum)));
    chartdata2Fetcher.sink.add(chartData2);
  }

  Future getAvailableMedical() async {
    AvailableMedical availableMedical =
        await _repository.getAvilableMedicalClaim();
    availableMedicalFetcher.sink.add(availableMedical);
  }

  dispose() {
    if (lsMedicalClaimFetcher.isClosed != false) {
      lsMedicalClaimFetcher.close();
    }
  }
}
