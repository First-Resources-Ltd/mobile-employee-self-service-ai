import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/check_for_update_model.dart';
import 'package:mobile_employee_self_service/model/cities_model.dart';
import 'package:mobile_employee_self_service/model/country_model.dart';
import 'package:mobile_employee_self_service/model/forget_password_model.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:mobile_employee_self_service/model/leave_balance_model.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/location_model.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/model/news_model.dart';
import 'package:mobile_employee_self_service/model/sop_perusahaan_model.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/model/wifi_model.dart';
import 'package:mobile_employee_self_service/model/work_outside_model.dart';
import 'package:mobile_employee_self_service/service/attendance_controller.dart';
import 'package:mobile_employee_self_service/service/business_trip_claim_controller.dart';
import 'package:mobile_employee_self_service/service/business_trip_controller.dart';
import 'package:mobile_employee_self_service/service/check_for_update_controller.dart';
import 'package:mobile_employee_self_service/service/cities_controller.dart';
import 'package:mobile_employee_self_service/service/country_controller.dart';
import 'package:mobile_employee_self_service/service/forget_password_controller.dart';
import 'package:mobile_employee_self_service/service/hotel_controller.dart';
import 'package:mobile_employee_self_service/service/leave_balance_service.dart';
import 'package:mobile_employee_self_service/service/leave_controller.dart';
import 'package:mobile_employee_self_service/service/leave_type_controller.dart';
import 'package:mobile_employee_self_service/service/location_controller.dart';
import 'package:mobile_employee_self_service/service/login_controller.dart';
import 'package:mobile_employee_self_service/service/medical_claim_controller.dart';
import 'package:mobile_employee_self_service/service/news_controller.dart';
import 'package:mobile_employee_self_service/service/payslip_controller.dart';
import 'package:mobile_employee_self_service/service/sop_perusahaan_controller.dart';
import 'package:mobile_employee_self_service/service/to_do_list_controller.dart';
import 'package:mobile_employee_self_service/service/wifi_controller.dart';
import 'package:mobile_employee_self_service/model/user_model.dart';
import 'package:mobile_employee_self_service/service/work_outside_controller.dart';

class Repository {
  LoginController login = LoginController();
  AttendanceController attendance = AttendanceController();
  LeaveTypeController leaveType = LeaveTypeController();
  LeaveController leave = LeaveController();
  NewsController news = NewsController();
  BusinessTripController businessTrip = BusinessTripController();
  CitiesController cities = CitiesController();
  HotelController hotels = HotelController();
  CountryController country = CountryController();
  LocationController location = LocationController();
  LeaveBalanceService leaveBalance = LeaveBalanceService();
  WifiController wifi = WifiController();
  PaySlipController payslip = PaySlipController();
  MedicalClaimController medicalClaim = MedicalClaimController();
  ToDolistController todolist = ToDolistController();
  CheckForUpdateController checkForUpdate = CheckForUpdateController();
  BusinessTripClaimController claim = BusinessTripClaimController();
  ForgetPasswordController sendMail = ForgetPasswordController();
  WorkOutsideController workOutside = WorkOutsideController();
  SOPPerusahaanController sopPerusahaan = SOPPerusahaanController();

  Future<UserModel> doLogin(
          String username, String password, String playerId) =>
      login.doLogin(username, password, playerId);
  Future<UserModel> userByToken(String playerId) => login.userByToken(playerId);
  Future<bool> changePassword(String parameter) =>
      login.changePassword(parameter);
  Future<bool> checkPassword(String secretHash, String password) =>
      login.checkPassword(secretHash, password);
  Future updateDeviceIdNotif(String nik, String deviceIdNotif) =>
      login.updateDeviceIdNotif(nik, deviceIdNotif);
  Future logout() => login.deleteUser();
  Future<UserModel> getUserLocal() => login.getUserLocal();
  Future<List<LeaveTypeModel>> getLeaveType() => leaveType.getLeaveType();
  Future<List<CitiesModel>> getCities() => cities.getCities();
  // Future<List<HotelModel>> getHotels() => hotels.getHotels();
  Future<List<HotelModel>> getHotelByCity(
          String nik, String city, bool isMisi) =>
      hotels.getHotelByCity(nik, city, isMisi);
  Future<List<CountryModel>> getCountry() => country.getCountry();
  Future<List<LocationModel>> getLocation() => location.getLocation();
  Future<bool> isProtectScreen() => login.isProtectScreen();

  Future<LeaveBalanceModel> getLeaveBalance() => leaveBalance.getLeaveBalance();
  Future<int> getMaxDayLeave(String code) => leaveBalance.getMaxDayLeave(code);
  Future<List<LeaveBalanceYearModel>> getLeaveBalanceYear() =>
      leaveBalance.getLeaveBalanceYear();

  Future<bool> getMstWifi() => wifi.getMstWifi();
  Future<List<WifiModel>> getMstWifiLocal() => wifi.getMstWifiLocal();

  Future<List<TransAttendanceModel>> getTransAttendance() =>
      attendance.getTransAttendance();
  Future<List<DailyAttendance>> checkDailyAttendance() =>
      attendance.checkDailyAttendance();
  Future<List<MonthlyAttendance>> getMonthlyAttendance() =>
      attendance.getMonthlyAttendance();
  Future<DailyAttendanceEmployee> dailyAttendanceEmployee() =>
      attendance.dailyAttendanceEmployee();
  Future<MonthlyAttendanceEmployee> monthlyAttendanceEmployee() =>
      attendance.monthlyAttendanceEmployee();

  Future<List<LeaveReport>> getOffManagementReport() =>
      leave.getOffManagementReport();
  Future<List<TransLeaveModel>> getOffManagement() => leave.getOffManagement();
  Future<List<TransLeaveModel>> getLeaveNeedApprove(String nik) =>
      leave.getLeaveNeedApprove(nik);
  Future<List<TransLeaveModel>> getLeaveNeedVerified(String nik) =>
      leave.getLeaveNeedVerified(nik);
  Future<List<TransLeaveModel>> getApproveRejectLeaveHistory(String nik) =>
      leave.getApproveRejectLeaveHistory(nik);
  Future<List<TransLeaveModel>> getVerifiedDeniedLeaveHistory(String nik) =>
      leave.getVerifiedDeniedLeaveHistory(nik);
  Future<int> checkTotalDaysLeave(TransLeaveModel data) =>
      leave.checkTotalDaysLeave(data);
  Future<TransLeaveModel> postTransLeaveRequest(TransLeaveModel data) =>
      leave.postTransLeaveRequest(data);
  Future<TransLeaveModel> editTransLeaveRequest(TransLeaveModel data) =>
      leave.editTransLeaveRequest(data);
  Future<TransLeaveModel> cancelLeave(TransLeaveModel data) =>
      leave.cancelLeave(data);
  Future<TransLeaveModel> approveTransLeaveRequest(TransLeaveModel data) =>
      leave.approveTransLeaveRequest(data);
  Future<TransLeaveModel> verifiedLeave(TransLeaveModel data) =>
      leave.verifiedLeave(data);
  Future<TransLeaveModel> rejectTransLeaveRequest(TransLeaveModel data) =>
      leave.rejectTransLeaveRequest(data);
  Future<TransLeaveModel> deniedLeave(TransLeaveModel data) =>
      leave.deniedLeave(data);
  Future<TotalApproval> getTotalApproval() => leave.getTotalApproval();

  Future<ReturnCheckInOut> absentIn(
          TransAttendanceModel transAttendanceModel) =>
      attendance.absentIn(transAttendanceModel);
  Future<ReturnCheckInOut> absentOut(
          TransAttendanceModel transAttendanceModel) =>
      attendance.absentOut(transAttendanceModel);

  Future<List<NewsModel>> getNews() => news.getNews();
  Future<List<NewsModel>> getNewsLocal() => news.getNewsLocalLocal();
  Future<bool> isPostNews() => news.isPostNews();
  Future<NewsModel> saveNews(NewsModel data) => news.saveNews(data);
  Future<bool> deleteNews(NewsModel data) => news.deleteNews(data);

  Future<bool> isAllowMisi() => businessTrip.isAllowMisi();
  Future<List<BusinessTripReport>> getBusinessTripAllCityReport() =>
      businessTrip.getBusinessTripAllCityReport();
  Future<List<BusinessTripReport>> getBusinessTripByCityReport(
          String cityCode) =>
      businessTrip.getBusinessTripByCityReport(cityCode);
  Future<List<TopVisitedCity>> getTopVisitedCity() =>
      businessTrip.getTopVisitedCity();
  Future<List<BusinessTripModel>> getBusinessTrip() =>
      businessTrip.getBusinessTrip();
  Future<List<BusinessTripModel>> getBusinessTripUnclose() =>
      businessTrip.getBusinessTripUnclose();
  Future<bool> checkRouteTrip(BusinessTripModel data) =>
      businessTrip.checkRouteTrip(data);
  Future<BusinessTripModel> saveBusinessTrip(BusinessTripModel data) =>
      businessTrip.saveBusinessTrip(data);
  Future<BusinessTripHotelModel> saveNewHotel(BusinessTripHotelModel data) =>
      businessTrip.saveNewHotel(data);
  Future<BusinessTripHotelModel> editHotel(BusinessTripHotelModel data) =>
      businessTrip.editHotel(data);
  Future<BusinessTripHotelModel> cancelHotel(BusinessTripHotelModel data) =>
      businessTrip.cancelHotel(data);
  Future<BusinessTripRoute> cancelRoute(BusinessTripRoute data) =>
      businessTrip.cancelRoute(data);
  Future<BusinessTripRoute> rescheduleRoute(BusinessTripRoute data) =>
      businessTrip.rescheduleRoute(data);
  Future<BusinessTripIssued> issuedTicket(BusinessTripIssued data) =>
      businessTrip.issuedTicket(data);
  Future<bool> rejectIssuedTicket(BusinessTripRoute data, String rejectNote) =>
      businessTrip.rejectIssuedTicket(data, rejectNote);
  Future<BusinessTripModel> editBusinessTrip(BusinessTripModel data) =>
      businessTrip.editBusinessTrip(data);
  Future<BusinessTripModel> cancelBusinessTrip(BusinessTripModel data) =>
      businessTrip.cancelBusinessTrip(data);
  Future<List<BusinessTripModel>> getBTripNeedApprove(String nik) =>
      businessTrip.getBTripNeedApprove(nik);
  Future<List<BusinessTripHotelModel>> getHotelNeedApprove(String nik) =>
      businessTrip.getHotelNeedApprove(nik);
  Future<List<BusinessTripModel>> getApproveRejectTripHistory(String nik) =>
      businessTrip.getApproveRejectTripHistory(nik);
  Future<List<BusinessTripModel>> getBusinessTripForClaim() =>
      businessTrip.getBusinessTripForClaim();
  Future<BusinessTripModel> approveBTripRequest(BusinessTripModel data) =>
      businessTrip.approveBTripRequest(data);
  Future<BusinessTripHotelModel> approveHotel(BusinessTripHotelModel data) =>
      businessTrip.approveHotel(data);
  Future<BusinessTripHotelModel> rejectHotel(BusinessTripHotelModel data) =>
      businessTrip.rejectHotel(data);
  Future<BusinessTripModel> rejectBTripRequest(BusinessTripModel data) =>
      businessTrip.rejectBTripRequest(data);
  Future<List<int>> getPayslip(String tahun, String bulan, int type) =>
      payslip.getPaySlip(tahun, bulan, type);

  Future<List<MedicalClaimModel>> getMedicalClaim() =>
      medicalClaim.getMedicalClaim();
  Future<AvailableMedical> getAvilableMedicalClaim() =>
      medicalClaim.getAvilableMedicalClaim();

  Future<List<MedicalClaimModel>> getMedicalNeedApprove(String nik) =>
      medicalClaim.getMedicalNeedApprove(nik);
  Future<List<MedicalClaimModel>> getApproveRejectMedicalHistory(String nik) =>
      medicalClaim.getApproveRejectMedicalHistory(nik);
  Future<MedicalClaimModel> saveMedicalClaim(MedicalClaimModel data) =>
      medicalClaim.saveMedicalClaim(data);
  Future<MedicalClaimModel> addAttachmentMedical(MedicalClaimModel data) =>
      medicalClaim.addAttachmentMedical(data);
  Future<MedicalClaimModel> cancelMedicalClaim(MedicalClaimModel medical) =>
      medicalClaim.cancelMedicalClaim(medical);
  Future<PlafonMedical> getRemainingplafonByCode(
          String medicalType, DateTime medicalDate) =>
      medicalClaim.getRemainingplafonByCode(medicalType, medicalDate);
  Future<MedicalClaimModel> approveMedical(MedicalClaimModel data) =>
      medicalClaim.approveMedical(data);
  Future<MedicalClaimModel> rejectMedical(MedicalClaimModel data) =>
      medicalClaim.rejectMedical(data);

  Future<List<MedicalPlafonModel>> getMedicalPlafonByMonth(
          String medicalTypeCode) =>
      medicalClaim.getMedicalPlafonByMonth(medicalTypeCode);
  Future<RemainingPlafonModel> getUsedRemainingPlafon(String medicalTypeCode) =>
      medicalClaim.getUsedRemainingPlafon(medicalTypeCode);
  Future<List<DocumentModel>> getDocumentByCode(String documentCode) =>
      medicalClaim.getDocumentByCode(documentCode);
  Future<List<FamilyModel>> getFamily() => medicalClaim.getFamily();
  Future<List<HubunganKeluarga>> getHubunganKeluarga() =>
      medicalClaim.getHubunganKeluarga();

  Future<bool> postToDoList(ToDoListHeader data) => todolist.postToDoList(data);
  Future<bool> postCompleteTodoList(TodoListModel data) =>
      todolist.postCompleteToDoList(data);
  Future<bool> postUpdateToDolist(TodoListModel data) =>
      todolist.postUpdateToDolist(data);
  Future<List<TodoListModel>> getToDoListNotCompleteLocal() =>
      todolist.getToDoListNotCompleteLocal();
  Future<List<TodoListModel>> getToDoListCompletedLocal() =>
      todolist.getToDoListCompletedLocal();
  Future<List<TodoListModel>> getToDoListByNik(String nik, String month) =>
      todolist.getToDoListByNik(nik, month);
  Future<List<TodoListModel>> syncToDoList() => todolist.syncToDoList();
  Future saveTodoList(TodoListModel data) => todolist.saveToDoList(data);
  void deleteTodoList(String id) => todolist.deleteTodoList(id);
  Future<TotalToDoListByMonth> totalToDolistByMonth() =>
      todolist.totalToDolistByMonth();
  Future<EmpToDoListByMonth> empToDolistByMonth(String date) =>
      todolist.empToDolistByMonth(date);

  Future<List<CheckForUpdateModel>> getLastVersion() =>
      checkForUpdate.getLastVersion();

  Future<List<TunjanganPerjalananDinas>> getTunjanganPerjalananDinasDalamNegeri(
          String businessTripId) =>
      claim.getTunjanganPerjalananDinasDalamNegeri(businessTripId);
  Future<BusinessTripClaimModel> saveBusinessTripClaim(
          BusinessTripClaimModel data) =>
      claim.saveBusinessTripClaim(data);
  Future<List<BusinessTripClaimModel>> getBusinessTripClaim() =>
      claim.getBusinessTripClaim();
  Future<List<BusinessTripClaimModel>> getBTripClaimNeedApprove(String nik) =>
      claim.getBTripClaimNeedApprove(nik);
  Future<BusinessTripClaimModel> approveBTripClaimRequest(
          BusinessTripClaimModel data) =>
      claim.approveBTripClaimRequest(data);
  Future<BusinessTripClaimModel> rejectBTripClaimRequest(
          BusinessTripClaimModel data) =>
      claim.rejectBTripClaimRequest(data);
  Future<List<BusinessTripClaimModel>> getApproveRejectTripClaimHistory(
          String nik) =>
      claim.getApproveRejectTripClaimHistory(nik);
  Future<BusinessTripClaimModel> cancelBusinessTripClaim(
          BusinessTripClaimModel data) =>
      claim.cancelBusinessTripClaim(data);

  Future<ForgetPasswordModel> forgetPassword(String email, String username) =>
      sendMail.forgetPassword(email, username);

  Future<List<WorkOutsideModel>> getWorkOutside() =>
      workOutside.getWorkOutside();
  Future<List<WorkOutsideModel>> getWorkOutsideNeedApproval(String nik) =>
      workOutside.getWorkOutsideNeedApproval(nik);
  Future<List<WorkOutsideModel>> getApproveRejectWorkOutsideHistory(
          String nik) =>
      workOutside.getApproveRejectWorkOutsideHistory(nik);
  Future<WorkOutsideModel> saveWorkOutside(WorkOutsideModel data) =>
      workOutside.saveWorkOutside(data);
  Future<WorkOutsideModel> cancelWorkOutside(WorkOutsideModel data) =>
      workOutside.cancelWorkOutside(data);
  Future<WorkOutsideModel> approveWorkOutsideRequest(WorkOutsideModel data) =>
      workOutside.approveWorkOutsideRequest(data);
  Future<WorkOutsideModel> rejectWorkOutsideRequest(WorkOutsideModel data) =>
      workOutside.rejectWorkOutsideRequest(data);
  Future<List<SOPDataModel>> getSOPPerusahaan() =>
      sopPerusahaan.getSOPPerusahaan();
  Future<String> getSOPPerusahaanByCode(String code) =>
      sopPerusahaan.getSOPPerusahaanByCode(code);
  Future<List<DetailSOP>> searchSOP(String keyword) =>
      sopPerusahaan.searchSOP(keyword);
}
