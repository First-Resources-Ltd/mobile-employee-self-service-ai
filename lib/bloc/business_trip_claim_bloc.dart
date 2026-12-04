import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:rxdart/rxdart.dart';

class BusinessTripClaimBloc {
  TypeClaim typeClaim = TypeClaim();
  final Repository _repository = Repository();
  List<BusinessTripClaimModel> lsNeedApproval = [];
  List<BusinessTripClaimModel> lsBusinessTripClaim = [];
  List<TunjanganPerjalananDinas> lsTunjanganDinas = [];
  List<BusinessTripClaimDetail> lsBtripClaimDetail = [];

  final lsBusinessTripClaimFetcher =
      BehaviorSubject<List<BusinessTripClaimModel>>();
  final lsNeedApprovalFetcher = BehaviorSubject<List<BusinessTripClaimModel>>();
  final lsApproveRejectHistoryFetcher =
      BehaviorSubject<List<BusinessTripClaimModel>>();
  final lsDetailClaimFetcher = BehaviorSubject<List<BusinessTripClaimDetail>>();

  Stream<List<BusinessTripClaimModel>> get lsBusinessTripClaimStream =>
      lsBusinessTripClaimFetcher.stream;
  Stream<List<BusinessTripClaimModel>> get lsNeedApprovalStream =>
      lsNeedApprovalFetcher.stream;
  Stream<List<BusinessTripClaimModel>> get lsApproveRejectHistoryStream =>
      lsApproveRejectHistoryFetcher.stream;
  Stream<List<BusinessTripClaimDetail>> get lsDetailClaimStream =>
      lsDetailClaimFetcher.stream;

  Future<List<BusinessTripModel>> getBusinessTripForClaim() async {
    List<BusinessTripModel> lsBusinessTrip =
        await _repository.getBusinessTripForClaim();
    return lsBusinessTrip;
  }

  Future<List<TunjanganPerjalananDinas>> getTunjanganPerjalananDinas(
      String businessTripId) async {
    try {
      lsTunjanganDinas = await _repository
          .getTunjanganPerjalananDinasDalamNegeri(businessTripId);
      return lsTunjanganDinas;
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Gagal mengambil data tunjangan perjalanan dinas');
      return [];
    }
  }

  Future<List<BusinessTripClaimDetail>> getClaimLainLain() async {
    return lsBtripClaimDetail.where((e) => e.type == 'other').toList();
  }

  Future<bool> selectAllClaimMakan(
      TunjanganPerjalananDinas tunjanganDinas) async {
    for (var claimDetail in tunjanganDinas.claimDetail) {
      DateTime date = claimDetail.date;
      List<DetailTunjangan> filterClaimMakan = claimDetail.detail
          .where((e) =>
              e.kodeTunjanganDinas == typeClaim.tunjanganMakanPagi ||
              e.kodeTunjanganDinas == typeClaim.tunjanganMakanSiang ||
              e.kodeTunjanganDinas == typeClaim.tunjanganMakanMalam)
          .toList();
      if (filterClaimMakan.isEmpty) {
        return false;
      }
      for (var detailTunjangan in filterClaimMakan) {
        lsBtripClaimDetail.add(BusinessTripClaimDetail(
            claimDate: date,
            kodeTypeTunjangan: detailTunjangan.kodeTunjanganDinas,
            description: detailTunjangan.namaTunjangan,
            routeId: tunjanganDinas.routeId,
            nominal: detailTunjangan.nominal,
            type: 'uang_makan'));
      }
    }
    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
    return true;
  }

  Future<bool> unSelectAllClaimMakan(
      TunjanganPerjalananDinas tunjanganDinas) async {
    lsBtripClaimDetail.removeWhere((e) => e.routeId == tunjanganDinas.routeId);
    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
    return false;
  }

  void insertClaimDetail(BusinessTripClaimDetail detail) {
    lsBtripClaimDetail.add(detail);
    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
  }

  void insertBulkClaimDetail(List<BusinessTripClaimDetail> details) {
    lsBtripClaimDetail.removeWhere((e) => e.type == 'other');
    lsBtripClaimDetail.addAll(details);
    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
  }

  void removeMakanPagi(BusinessTripClaimDetail detail) {
    lsBtripClaimDetail.removeWhere((e) =>
        e.claimDate == detail.claimDate &&
        e.routeId == detail.routeId &&
        e.kodeTypeTunjangan == typeClaim.tunjanganMakanPagi);
    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
  }

  void removeMakanSiang(BusinessTripClaimDetail detail) {
    lsBtripClaimDetail.removeWhere((e) =>
        e.claimDate == detail.claimDate &&
        e.routeId == detail.routeId &&
        e.kodeTypeTunjangan == typeClaim.tunjanganMakanSiang);
    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
  }

  void removeMakanMalam(BusinessTripClaimDetail detail) {
    lsBtripClaimDetail.removeWhere((e) =>
        e.claimDate == detail.claimDate &&
        e.routeId == detail.routeId &&
        e.kodeTypeTunjangan == typeClaim.tunjanganMakanMalam);
    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
  }

  Future generateTunjanganDinas(
      List<TunjanganPerjalananDinas> tunjanganPerjalananDinas) async {
    for (var data in tunjanganPerjalananDinas) {
      // INSERT TUNJANGAN HARIAN
      List<DateTime> claimDate =
          appData.calculateDates(data.dateStart, data.dateEnd);
      for (var x in claimDate) {
        List<ClaimDetail> claimDetail =
            data.claimDetail.where((e) => e.date == x).toList();
        for (var cd in claimDetail) {
          List<DetailTunjangan> detailTunjangan = cd.detail
              .where(
                (e) =>
                    e.kodeTunjanganDinas != typeClaim.tunjanganMakan &&
                    e.kodeTunjanganDinas != typeClaim.tunjanganMakanPagi &&
                    e.kodeTunjanganDinas != typeClaim.tunjanganMakanSiang &&
                    e.kodeTunjanganDinas != typeClaim.tunjanganMakanMalam &&
                    e.kodeTunjanganDinas != typeClaim.tunjanganLainLain,
              )
              .toList();
          for (var tunjangan in detailTunjangan) {
            BusinessTripClaimDetail exist = lsBtripClaimDetail.firstWhere(
                (e) =>
                    DateFormat('yyyy-MM-dd').format(e.claimDate) ==
                        DateFormat('yyyy-MM-dd').format(x) &&
                    e.kodeTypeTunjangan == tunjangan.kodeTunjanganDinas,
                orElse: () => null);
            if (exist == null) {
              lsBtripClaimDetail.add(BusinessTripClaimDetail(
                  claimDate: x,
                  kodeTypeTunjangan: tunjangan.kodeTunjanganDinas,
                  description: tunjangan.namaTunjangan,
                  routeId: data.routeId,
                  currency: tunjangan.currency,
                  nominal: tunjangan.nominal,
                  type: 'tunjangan'));
            }
          }
        }
      }

      if (data.detailTunjanganPerRute.isNotEmpty) {
        List<DetailTunjangan> detailTunjangan = data.detailTunjanganPerRute
            .where(
              (e) =>
                  e.kodeTunjanganDinas != typeClaim.tunjanganMakan &&
                  e.kodeTunjanganDinas != typeClaim.tunjanganMakanPagi &&
                  e.kodeTunjanganDinas != typeClaim.tunjanganMakanSiang &&
                  e.kodeTunjanganDinas != typeClaim.tunjanganMakanMalam &&
                  e.kodeTunjanganDinas != typeClaim.tunjanganLainLain,
            )
            .toList();

        for (var tunjangan in detailTunjangan) {
          BusinessTripClaimDetail exist = lsBtripClaimDetail.firstWhere(
              (e) => e.kodeTypeTunjangan == tunjangan.kodeTunjanganDinas,
              orElse: () => null);
          if (exist == null) {
            lsBtripClaimDetail.add(BusinessTripClaimDetail(
                claimDate: tunjanganPerjalananDinas.first.dateStart,
                kodeTypeTunjangan: tunjangan.kodeTunjanganDinas,
                description: tunjangan.namaTunjangan,
                routeId: data.routeId,
                currency: tunjangan.currency,
                nominal: tunjangan.nominal,
                type: 'tunjangan'));
          }
        }
      }
    }

    lsDetailClaimFetcher.sink.add(lsBtripClaimDetail);
  }

  Future getBusinessTripClaim() async {
    try {
      lsBusinessTripClaim = await _repository.getBusinessTripClaim();
      lsBusinessTripClaimFetcher.sink.add(lsBusinessTripClaim);
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Gagal mengambil data klaim perjalanan dinas');
      return null;
    }
  }

  Future<bool> saveBusinessTripClaim(BusinessTripClaimModel data) async {
    BusinessTripClaimModel claim =
        await _repository.saveBusinessTripClaim(data);
    if (claim != null) {
      return true;
    }
    return false;
  }

  Future getNeedApproval() async {
    try {
      lsNeedApproval =
          await _repository.getBTripClaimNeedApprove(appData.user.nik);
      lsNeedApproval.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      lsNeedApprovalFetcher.sink.add(lsNeedApproval);
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Gagal mengambil data klaim perjalanan dinas');
      return null;
    }
  }

  Future<bool> approveBTripClaim(BusinessTripClaimModel data) async {
    try {
      BusinessTripClaimModel businessTripClaimModel =
          await _repository.approveBTripClaimRequest(data);
      if (businessTripClaimModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.businessTripClaim != null) {
          if (appData.totalApproval.businessTripClaim > 0) {
            appData.totalApproval.businessTripClaim -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal approve klaim perjalanan dinas');
      return false;
    }
  }

  Future<bool> rejectBTripClaim(BusinessTripClaimModel data) async {
    try {
      BusinessTripClaimModel businessTripClaimModel =
          await _repository.rejectBTripClaimRequest(data);
      if (businessTripClaimModel != null) {
        lsNeedApproval.removeWhere((e) => e.id == data.id);
        lsNeedApprovalFetcher.sink.add(lsNeedApproval);
        if (appData.totalApproval.businessTripClaim != null) {
          if (appData.totalApproval.businessTripClaim > 0) {
            appData.totalApproval.businessTripClaim -= 1;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal reject klaim perjalanan dinas');
      return false;
    }
  }

  Future getApproveRejectTripClaimHistory() async {
    try {
      List<BusinessTripClaimModel> lsHistory =
          await _repository.getApproveRejectTripClaimHistory(appData.user.nik);
      lsHistory.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      lsApproveRejectHistoryFetcher.sink.add(lsHistory);
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Gagal mengambil data klaim perjalanan dinas');
      return null;
    }
  }

  Future<bool> cancelBusinessTripClaim(BusinessTripClaimModel data) async {
    try {
      BusinessTripClaimModel businessTripClaimModel =
          await _repository.cancelBusinessTripClaim(data);
      if (businessTripClaimModel != null) {
        lsBusinessTripClaim
            .removeWhere((e) => e.id == businessTripClaimModel.id);
        lsBusinessTripClaimFetcher.sink.add(lsBusinessTripClaim);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal pembatalan klaim perjalanan dinas');
      return false;
    }
  }
}
