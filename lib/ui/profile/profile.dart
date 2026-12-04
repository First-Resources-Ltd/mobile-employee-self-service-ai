import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/bloc/attendance_bloc.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/ui/profile/chart/attendance_chart.dart';
import 'package:mobile_employee_self_service/ui/profile/chart/business_trip_chart.dart';
import 'package:mobile_employee_self_service/ui/profile/chart/medical_claim_chart.dart';
import 'package:mobile_employee_self_service/ui/profile/chart/off_management_chart.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/btm_navigation_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/login_screen.dart';
import 'package:mobile_employee_self_service/ui/profile/payslip.dart';
import 'package:mobile_employee_self_service/ui/profile/change_password.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:rxdart/rxdart.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class Profile extends StatefulWidget {
  const Profile({Key key}) : super(key: key);

  @override
  _ProfileState createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final AttendanceBloc _attendanceBloc = AttendanceBloc();
  final BusinessTripBloc _businessTripBloc = BusinessTripBloc();
  final LeaveBloc _leaveBloc = LeaveBloc();
  final MedicalClaimBloc _medicalClaimBloc = MedicalClaimBloc();
  final idxFetcher = BehaviorSubject<BtmNavigationModel>();
  final btmNavFetcher = BehaviorSubject<List<BtmNavigationModel>>();
  Stream<BtmNavigationModel> get idxStream => idxFetcher.stream;
  Stream<List<BtmNavigationModel>> get btmNavStream => btmNavFetcher.stream;
  List<BtmNavigationModel> navigationModel = [];
  final NetworkInfo _wifiInfo = NetworkInfo();
  String wifiIp = '-';
  String wifiName = '';
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  @override
  void initState() {
    super.initState();
    getWifiInfo();
    initData();
    navigationModel.add(BtmNavigationModel(
        label: 'Off', url: 'assets/icon/off_management.png'));
    navigationModel.add(BtmNavigationModel(
        label: 'Perjalanan Dinas', url: 'assets/icon/business_trip.png'));
    navigationModel.add(BtmNavigationModel(
        label: 'Kehadiran', url: 'assets/icon/attendance.png'));
    navigationModel.add(
        BtmNavigationModel(label: 'Slip Gaji', url: 'assets/icon/payslip.png'));
    navigationModel.add(BtmNavigationModel(
        label: 'Klaim Kesehatan', url: 'assets/icon/medical.png'));
    btmNavFetcher.add(navigationModel);
  }

  Future initData() async {
    await _attendanceBloc.dailyAttendance();
    await _attendanceBloc.monthlyAttendance();
    await _leaveBloc.getLeaveBalanceYear();
    await _leaveBloc.getLeaveReport();
    await _businessTripBloc.getBusinessTripAllCityReport();
    _businessTripBloc.selectCity('All City', '');
    await _businessTripBloc.getTopVisitedCity();
    await _medicalClaimBloc.getMedicalPlafond();
    await _medicalClaimBloc.getRemainPlafonByMonth('MT01');
    await _medicalClaimBloc.getAvailableMedical();
  }

  void handleClickNav(int idx) {
    if (idx != 2) {
      idxFetcher.add(navigationModel[idx]);
      BtmNavigationModel temp1 = navigationModel[idx];
      BtmNavigationModel temp2 = navigationModel[2];
      navigationModel[idx] = temp2;
      navigationModel[2] = temp1;
      btmNavFetcher.add(navigationModel);
    }
  }

  void _onRefresh() async {
    // monitor network fetch
    await Future.delayed(const Duration(milliseconds: 1000));
    await initData();
    // if failed,use refreshFailed()
    _refreshController.refreshCompleted();
  }

  getWifiInfo() async {
    wifiName = await _wifiInfo.getWifiName() ?? "";
    wifiIp = await _wifiInfo.getWifiIP() ?? "00:00:00:00:00:00";
    setState(() {});
  }

  Widget header() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.keyboard_arrow_left_outlined,
                      color: Colors.white)),
              const SizedBox(
                width: 15,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Profil Saya',
                  style: TextStyle(
                      fontSize: 22 * appData.fontValue(),
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
            ],
          ),
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.all(3),
              margin: const EdgeInsets.all(8),
              child: const Icon(
                Icons.close,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );

  Widget menu(
          {String text = '',
          Image image,
          Function callback,
          Icon icon,
          double height = 40,
          double width = 40,
          Color backgroundColor}) =>
      InkWell(
        onTap: callback,
        child: Container(
          height: 80,
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                alignment: Alignment.center,
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.grey,
                        offset: Offset(2.0, 2.0),
                        blurRadius: 2),
                  ],
                ),
                child: image ?? icon,
              ),
              const SizedBox(
                height: 3,
              ),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 12 * appData.fontValue()),
                maxLines: 2,
              )
            ],
          ),
        ),
      );

  Widget cartInfo() => AnimationConfiguration.staggeredList(
      position: 0,
      duration: const Duration(milliseconds: 500),
      child: SlideAnimation(
          verticalOffset: 44.0,
          child: ScaleAnimation(
              child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(colors: [
                Color(0xFF28313b),
                Color(0xFF485461),
              ]),
              boxShadow: const [
                BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              ],
              color: const Color(0xFF2c3668),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('NIK : ${appData.user.nik}',
                          style: TextStyle(
                              fontSize: 14 * appData.fontValue(),
                              fontWeight: FontWeight.w400,
                              color: Colors.white)),
                      Text('Nama : ${appData.user.nama}',
                          style: TextStyle(
                              fontSize: 14 * appData.fontValue(),
                              fontWeight: FontWeight.w400,
                              color: Colors.white)),
                      Text(
                          'Perusahaan : ${appData.user.currentJob == null ? "-" : appData.user.currentJob.namaPerusahaan}',
                          style: TextStyle(
                              fontSize: 14 * appData.fontValue(),
                              fontWeight: FontWeight.w400,
                              color: Colors.white)),
                      Text(
                          'Lokasi : ${appData.user.currentJob == null ? "-" : appData.user.currentJob.namaLokasi}',
                          style: TextStyle(
                              fontSize: 14 * appData.fontValue(),
                              fontWeight: FontWeight.w400,
                              color: Colors.white)),
                      Text(
                          'Posisi : ${appData.user.currentJob == null ? "-" : appData.user.currentJob.namaJabatan}',
                          style: TextStyle(
                              fontSize: 14 * appData.fontValue(),
                              fontWeight: FontWeight.w400,
                              color: Colors.white)),
                      Text(
                          'Atasan : ${appData.user.superior01 ?? "Belum di set"}',
                          style: TextStyle(
                              fontSize: 14 * appData.fontValue(),
                              fontWeight: FontWeight.w400,
                              color: Colors.white)),
                    ],
                  ),
                ),
                Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 125,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(10)),
                              image: DecorationImage(
                                  image: NetworkImage(appData.user.photoUrl),
                                  fit: BoxFit.fill)),
                        ),
                      ],
                    ))
              ],
            ),
          ))));

  _getPage(BtmNavigationModel page) {
    if (page.label.toLowerCase().contains('kehadiran')) {
      return AnimationConfiguration.staggeredList(
          position: 0,
          duration: const Duration(milliseconds: 500),
          child: SlideAnimation(
              verticalOffset: 44.0,
              child: ScaleAnimation(
                  child: AttendanceChart(bloc: _attendanceBloc))));
    } else if (page.label.toLowerCase().contains('dinas')) {
      return AnimationConfiguration.staggeredList(
          position: 0,
          duration: const Duration(milliseconds: 500),
          child: SlideAnimation(
              verticalOffset: 44.0,
              child: ScaleAnimation(
                  child: BusinessTripChart(bloc: _businessTripBloc))));
    } else if (page.label.toLowerCase().contains('off')) {
      return AnimationConfiguration.staggeredList(
          position: 0,
          duration: const Duration(milliseconds: 500),
          child: SlideAnimation(
              verticalOffset: 44.0,
              child:
                  ScaleAnimation(child: OffManagementChart(bloc: _leaveBloc))));
    } else if (page.label.toLowerCase().contains('gaji')) {
      return const AnimationConfiguration.staggeredList(
          position: 0,
          duration: Duration(milliseconds: 500),
          child: SlideAnimation(
              verticalOffset: 44.0, child: ScaleAnimation(child: Payslip())));
    } else if (page.label.toLowerCase().contains('kesehatan')) {
      return AnimationConfiguration.staggeredList(
          position: 0,
          duration: const Duration(milliseconds: 500),
          child: SlideAnimation(
              verticalOffset: 44.0,
              child: ScaleAnimation(
                  child: MedicalClaimChart(
                bloc: _medicalClaimBloc,
              ))));
    } else {
      return Container();
    }
  }

  Widget paySlipWidget() => Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.4,
        ),
      );

  Widget rowMenus() => SizedBox(
        height: 100,
        child: StreamBuilder<List<BtmNavigationModel>>(
            stream: btmNavStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container();
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: List.generate(snapshot.data.length, (index) {
                  if (index == 2) {
                    return Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          menu(
                              backgroundColor: Colors.white,
                              text: snapshot.data[index].label,
                              height: 55,
                              width: 60,
                              image: Image.asset(
                                snapshot.data[index].url,
                                color: const Color(0xFF03A3C5),
                                width: 40,
                              ),
                              callback: () {
                                handleClickNav(index);
                              }),
                          const SizedBox(
                            height: 10,
                          )
                        ],
                      ),
                    );
                  }
                  return Expanded(
                    flex: 1,
                    child: menu(
                        backgroundColor: const Color(0xFF03A3C5),
                        text: snapshot.data[index].label,
                        image: Image.asset(
                          snapshot.data[index].url,
                          color: Colors.white,
                        ),
                        callback: () {
                          handleClickNav(index);
                        }),
                  );
                }),
              );
            }),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Container(
      decoration: globalDecoration,
      child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            title: Text(
              'Profil Saya',
              style: TextStyle(
                  fontSize: 22 * appData.fontValue(),
                  fontWeight: FontWeight.w600,
                  color: Colors.white),
            ),
            actions: [
              PopupMenuButton(
                  onSelected: (val) async {
                    if (val == 1) {
                      Navigator.push(context,
                          AnimatedPageRoutes(const ChangePasswordPage()));
                    }
                    if (val == 3) {
                      await Repository().logout();
                      Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute<dynamic>(
                            builder: (BuildContext context) =>
                                const LoginScreen(),
                          ),
                          (route) => false);
                    }
                    if (val == 5) {
                      await showModalBottomSheet(
                          isDismissible: false,
                          context: context,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(15.0),
                                topRight: Radius.circular(15.0)),
                          ),
                          builder: (context) {
                            return const ChangeFontSize();
                          });
                    }

                    if (val == 2) {
                      bool success = await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                                Repository().getMstWifi(),
                                message: Text(
                                  'Update WiFi, Silahkan Tunggu ...',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                              ));

                      if (success) {
                        await AwesomeDialog(
                          context: context,
                          dialogType: DialogType.SUCCES,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Sukses Update WiFi',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {},
                        ).show();
                      } else {
                        await AwesomeDialog(
                          context: context,
                          dialogType: DialogType.ERROR,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Gagal Update Wifi',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {},
                        ).show();
                      }
                    }
                  },
                  icon: const Icon(
                    CupertinoIcons.settings,
                  ),
                  itemBuilder: (context) => [
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: Icon(
                                  CupertinoIcons.lock_circle,
                                  color: Color(0xFF03A3C5),
                                ),
                              ),
                              Text(
                                "Ubah Password",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * appData.fontValue()),
                              ),
                            ],
                          ),
                          value: 1,
                        ),
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: Icon(
                                  Icons.download,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                "Perbaharui WiFi",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * appData.fontValue()),
                              ),
                            ],
                          ),
                          value: 2,
                        ),
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: Icon(
                                  Icons.font_download,
                                  color: Colors.cyan,
                                ),
                              ),
                              Text(
                                "Ukuran Font",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * appData.fontValue()),
                              ),
                            ],
                          ),
                          value: 5,
                        ),
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: Icon(
                                  Icons.logout,
                                  color: Colors.red,
                                ),
                              ),
                              Text(
                                "Keluar",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * appData.fontValue()),
                              ),
                            ],
                          ),
                          value: 3,
                        ),
                        PopupMenuItem(
                          child: Text(
                            '$wifiName ($wifiIp)',
                            maxLines: 2,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13 * appData.fontValue()),
                          ),
                          value: 4,
                        )
                      ])
            ],
          ),
          body: Container(
            height: MediaQuery.of(context).size.height,
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: SmartRefresher(
                enablePullDown: true,
                enablePullUp: false,
                header: const WaterDropHeader(),
                footer: CustomFooter(
                  builder: (BuildContext context, LoadStatus mode) {
                    Widget body;
                    if (mode == LoadStatus.idle) {
                      body = Text(
                        "pull up load",
                        style: TextStyle(fontSize: 13 * appData.fontValue()),
                      );
                    } else if (mode == LoadStatus.loading) {
                      body = const CupertinoActivityIndicator();
                    } else if (mode == LoadStatus.failed) {
                      body = Text(
                        "Load Failed!Click retry!",
                        style: TextStyle(fontSize: 13 * appData.fontValue()),
                      );
                    } else if (mode == LoadStatus.canLoading) {
                      body = Text(
                        "release to load more",
                        style: TextStyle(fontSize: 13 * appData.fontValue()),
                      );
                    } else {
                      body = Text(
                        "No more Data",
                        style: TextStyle(fontSize: 13 * appData.fontValue()),
                      );
                    }
                    return SizedBox(
                      height: 55.0,
                      child: Center(child: body),
                    );
                  },
                ),
                controller: _refreshController,
                onRefresh: _onRefresh,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    cartInfo(),
                    const SizedBox(height: 20),
                    StreamBuilder<BtmNavigationModel>(
                        stream: idxStream,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return _getPage(navigationModel[2]);
                          }
                          return _getPage(snapshot.data);
                        }),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: rowMenus()),
    ));
  }
}

class ChangeFontSize extends StatefulWidget {
  const ChangeFontSize({Key key}) : super(key: key);

  @override
  State<ChangeFontSize> createState() => _ChangeFontSizeState();
}

class _ChangeFontSizeState extends State<ChangeFontSize> {
  double _currentSliderValue = 100;

  @override
  void initState() {
    getCurrentPercentage();
    super.initState();
  }

  Future getCurrentPercentage() async {
    String loadStorage =
        await const FlutterSecureStorage().read(key: 'font_percentage') ??
            '100';
    _currentSliderValue = double.parse(loadStorage);
    setState(() {});
  }

  Widget sliderFont() => SizedBox(
        height: 40,
        child: Slider(
          value: _currentSliderValue,
          max: 150,
          min: 50,
          divisions: 10,
          label: '${_currentSliderValue.round()}%',
          onChanged: (double value) {
            setState(() {
              const FlutterSecureStorage()
                  .write(key: 'font_percentage', value: value.toString());
              appData.fontPercentage = value;
              _currentSliderValue = value;
              Phoenix.rebirth(context);
            });
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            'Pilih Ukuran Font',
            style: TextStyle(
                fontSize: 15 * appData.fontValue(),
                fontWeight: FontWeight.bold),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(15),
          child: sliderFont(),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            '${_currentSliderValue.round()}%',
            style: TextStyle(
                fontSize: 15 * appData.fontValue(),
                fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
