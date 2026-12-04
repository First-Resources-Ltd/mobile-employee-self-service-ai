import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/client_db.dart';
import 'package:mobile_employee_self_service/helper/notification_api.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';
import 'package:mobile_employee_self_service/model/user_model.dart';
import 'package:mobile_employee_self_service/model/wifi_model.dart';
import 'package:mobile_employee_self_service/service/lifecycle_manager.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/business_trip_claim.dart';
import 'package:mobile_employee_self_service/ui/page/leave/off_management.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/medical_claim.dart';
import 'package:mobile_employee_self_service/ui/page/mms/attendance_report.dart';
import 'package:mobile_employee_self_service/ui/page/mms/business_trip_approval.dart';
import 'package:mobile_employee_self_service/ui/page/mms/business_trip_claim_approval.dart';
import 'package:mobile_employee_self_service/ui/page/mms/medical_approval.dart';
import 'package:mobile_employee_self_service/ui/page/mms/off_approval.dart';
import 'package:mobile_employee_self_service/ui/page/news/news.dart';
import 'package:mobile_employee_self_service/ui/page/work_outside/work_outside.dart';
import 'package:mobile_employee_self_service/ui/profile/profile.dart';
import 'package:mobile_employee_self_service/ui/splash_screen.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:get/get.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:wakelock/wakelock.dart';
import 'package:workmanager/workmanager.dart';

class PostHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await doAutomaticAbsent();
    return Future.value(true);
  });
}

void main() async {
  HttpOverrides.global = PostHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  Wakelock.enable();
  Workmanager().initialize(callbackDispatcher);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeService();
  NotificationApI.init();

  OneSignal.shared.setAppId("b04860d3-b1e9-43b9-94e7-19e9880897f0");

  // The promptForPushNotificationsWithUserResponse function will show the iOS push notification prompt. We recommend removing the following code and instead using an In-App Message to prompt for notification permission
  OneSignal.shared.promptUserForPushNotificationPermission().then((accepted) {
    // print("Accepted permission: $accepted");
  });

  runApp(Phoenix(child: const ESSApp()));
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      // this will executed when app is in foreground or background in separated isolate
      onStart: onStart,
      // auto start service
      autoStart: true,
      isForegroundMode: true,
    ),
    iosConfiguration: IosConfiguration(
      // auto start service
      autoStart: true,
      // this will executed when app is in foreground in separated isolate
      onForeground: onStart,
      // you have to enable background fetch capability on xcode project
      onBackground: onIosBackground,
    ),
  );
  service.startService();
}

bool onIosBackground(ServiceInstance service) {
  WidgetsFlutterBinding.ensureInitialized();

  return true;
}

final Connectivity _connectivity = Connectivity();
StreamSubscription<ConnectivityResult> connectivitySubscription;

void onStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: "Employee Self Service",
      content: "Employee Self Service background sedang aktif",
    );
    connectivitySubscription = _connectivity.onConnectivityChanged
        .listen((ConnectivityResult result) async {
      String string;
      switch (result) {
        case ConnectivityResult.none:
          string = "offline";
          break;
        case ConnectivityResult.mobile:
          string = "mobile";
          break;
        case ConnectivityResult.wifi:
          string = "wifi";
          break;
        default:
          string = "other";
      }
      if (string != "other") {
        await doAutomaticAbsent();
      }
    });
  }
}

Future doAutomaticAbsent() async {
  print('run service');
  // ignore: avoid_print
  await ClientDb().initDatabase(1);
  final NetworkInfo _wifiInfo = NetworkInfo();
  Position position;
  try {
    position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  } catch (e) {
    position = Position(
        longitude: 0,
        latitude: 0,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0);
  }

  UserModel user = await Repository().getUserLocal();
  String connectedWifiName = "";
  String wifiName = await _wifiInfo.getWifiName() ?? "";
  if (wifiName != "") {
    connectedWifiName = wifiName.replaceAll('"', '');
  }

  if (user != null) {
    // checking for absent
    List<WifiModel> lsWifi = await Repository().getMstWifiLocal();
    List<WifiModel> wifiModel = lsWifi
        .where(
            (x) => x.wifiName.toUpperCase() == connectedWifiName.toUpperCase())
        .toList(); //check connected wifi in wifi master
    if (wifiModel.isNotEmpty) {
      await absentIn(user: user, position: position, wifiInfo: _wifiInfo);
    } else {
      await absentOut(
          user: user, wifiInfo: _wifiInfo); //if exist, do absent out

    }
  }
}

Future checkOutNotToday() async {
  final _db = ClientDb();
  List<TransAttendanceModel> attendanceOut;
  String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final data = await _db.queryRaw(
      "Select * From AttendanceOut WHERE attendance_date <> '$today' ORDER BY attendance_date ASC");
  attendanceOut =
      data.map((x) => TransAttendanceModel.absenOutFromDb(x)).toList();
  if (attendanceOut.isNotEmpty) {
    for (var x in attendanceOut) {
      await Repository().absentOut(x);
    }
  }
}

Future absentIn(
    {UserModel user, NetworkInfo wifiInfo, Position position}) async {
  final _db = ClientDb();
  TransAttendanceModel model = TransAttendanceModel();
  String wifiName = "";
  String wifiIp = await wifiInfo.getWifiIP() ?? "";
  String wifi = await wifiInfo.getWifiName() ?? "";
  ReturnCheckInOut responseApi;
  if (wifi != "") {
    wifiName = wifi.replaceAll('"', '');
  }

  //JIKA ADA ATTENDANCE LOCAL HARI INI, ITULAH YANG AKAN DI SYNC
  List<TransAttendanceModel> attendanceIn;
  final data = await _db.queryRaw("Select * From AttendanceIn");
  attendanceIn =
      data.map((x) => TransAttendanceModel.absenInFromDb(x)).toList();
  TransAttendanceModel todayAttLocalIn = attendanceIn.firstWhere(
      (e) =>
          DateFormat('yyyy-MM-dd').format(e.attendanceDate) ==
          DateFormat('yyyy-MM-dd').format(DateTime.now()),
      orElse: () => null);

  if (todayAttLocalIn != null) {
    NotificationApI.showNotification(
        title: 'Syncronize',
        body: 'Syncronize Employee Self Service',
        payload: 'Test Payload');
    responseApi = await Repository().absentIn(todayAttLocalIn);
  } else {
    model.nik = user.nik;
    model.name = user.nama;
    model.jobTitle = user.currentJob.namaJabatan;
    model.userLocalIp = wifiIp;
    model.userPublicIp = wifiIp;
    model.userLatitude = position.latitude.toString();
    model.userLongitude = position.longitude.toString();
    model.attendanceDate = DateTime.now();
    model.userIn = DateFormat('HH:mm:ss').format(DateTime.now());
    model.timezoneOffset = DateTime.now().timeZoneOffset.inHours.toString();
    model.wifiIp = wifiIp;
    model.wifiName = wifiName;
    model.isRealTime = true;
    NotificationApI.showNotification(
        title: 'Syncronize',
        body: 'Syncronize Employee Self Service',
        payload: 'Test Payload');
    responseApi = await Repository().absentIn(model);
  }
  NotificationApI.cancelNotification();
  if (responseApi == null) {
    NotificationApI.showNotification(
        title: 'Informasi',
        body:
            'Terjadi kesalahan saat sync absent in, harap periksa dan pastikan koneksi anda memiliki akses internet baik wifi maupun paket data.',
        payload: 'Test Payload');
    Workmanager().registerOneOffTask(
        DateTime.now().millisecondsSinceEpoch.toString(), 'sync_absent_in',
        initialDelay: const Duration(seconds: 30),
        constraints: Constraints(networkType: NetworkType.connected));
  } else {
    if (responseApi.retry ?? false) {
      Workmanager().registerOneOffTask(
          DateTime.now().millisecondsSinceEpoch.toString(), 'sync_absent_in',
          initialDelay: const Duration(seconds: 30),
          constraints: Constraints(networkType: NetworkType.connected));
    } else {
      await const FlutterSecureStorage()
          .write(key: 'allow_notif_checkout', value: '1');
    }
  }
  await checkOutNotToday();
}

Future absentOut({
  UserModel user,
  NetworkInfo wifiInfo,
}) async {
  // NotificationApI.init();
  final _db = ClientDb();
  TransAttendanceModel model = TransAttendanceModel();
  ReturnCheckInOut responseApi;

  // SYNC ATTENDANCE OUT TODAY LOCAL
  List<TransAttendanceModel> attendance;
  final data = await _db
      .queryRaw("Select * From AttendanceOut ORDER BY attendance_date ASC");
  attendance = data.map((x) => TransAttendanceModel.absenOutFromDb(x)).toList();
  String storage =
      await const FlutterSecureStorage().read(key: 'allow_notif_checkout') ??
          '1';
  bool allowNotifCheckOut = storage == '1' ? true : false;
  // TransAttendanceModel todayAttLocal = attendance.firstWhere(
  //     (e) =>
  //         DateFormat('yyyy-MM-dd').format(e.attendanceDate) ==
  //         DateFormat('yyyy-MM-dd').format(DateTime.now()),
  //     orElse: () => null);
  TransAttendanceModel todayAttLocal;
  if (attendance.isNotEmpty) {
    todayAttLocal = attendance.first;
  }
  if (todayAttLocal != null) {
    if (allowNotifCheckOut) {
      NotificationApI.showNotification(
          title: 'Syncronize',
          body: 'Syncronize Employee Self Service',
          payload: 'Test Payload');
    }
    responseApi = await Repository().absentOut(todayAttLocal);
  } else {
    model.nik = appData.user.nik;
    model.userOut = DateFormat('HH:mm:ss').format(DateTime.now());
    model.timezoneOffset = DateTime.now().timeZoneOffset.inHours.toString();
    model.attendanceDate = DateTime.now();
    model.isRealTime = true;
    if (allowNotifCheckOut) {
      NotificationApI.showNotification(
          title: 'Syncronize',
          body: 'Syncronize Employee Self Service',
          payload: 'Test Payload');
    }
    responseApi = await Repository().absentOut(model);
  }
  NotificationApI.cancelNotification();
  if (responseApi == null) {
    NotificationApI.showNotification(
        title: 'Informasi',
        body:
            'Terjadi kesalahan saat sync absent out, harap periksa dan pastikan koneksi anda memiliki akses internet baik wifi maupun paket data.',
        payload: 'Test Payload');
    Workmanager().registerOneOffTask(
        DateTime.now().millisecondsSinceEpoch.toString(), 'sync_absent_out',
        initialDelay: const Duration(seconds: 30),
        constraints: Constraints(networkType: NetworkType.connected));
  } else {
    if (responseApi.retry ?? false) {
      Workmanager().registerOneOffTask(
          DateTime.now().millisecondsSinceEpoch.toString(), 'sync_absent_out',
          initialDelay: const Duration(seconds: 30),
          constraints: Constraints(networkType: NetworkType.connected));
    } else {
      await const FlutterSecureStorage()
          .write(key: 'allow_notif_checkout', value: '0');
    }
  }
}

class ESSApp extends StatefulWidget {
  const ESSApp({Key key}) : super(key: key);
  @override
  _ESSAppState createState() => _ESSAppState();
}

class _ESSAppState extends State<ESSApp> {
  @override
  void initState() {
    super.initState();
    FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    openDB();

    OneSignal.shared
        .setNotificationOpenedHandler((OSNotificationOpenedResult result) {
      Iterable<MapEntry<String, dynamic>> data =
          result.notification.additionalData.entries;
      for (final mapEntry in data) {
        if (mapEntry.key == "mobile_route") {
          if (mapEntry.value != false) {
            // check aplikasi sedang open atau tidak
            if (appData.conditionDevice != null) {
              Get.toNamed('/${mapEntry.value}');
            } else {
              appData.mobileRoute = '/${mapEntry.value}';
            }
          }
        }
      }
    });
  }

  Future openDB() async {
    await ClientDb().initDatabase(0);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // return const MaterialApp(
    //     debugShowCheckedModeBanner: false,
    //     title: 'Employee Self Service',
    //     home: SplashScreen());
    return LifeCycleManager(
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        popGesture: true,
        theme: ThemeData(textTheme: GoogleFonts.openSansTextTheme()),
        initialRoute: '/splash_screen',
        getPages: [
          GetPage(name: '/splash_screen', page: () => const SplashScreen()),
          GetPage(name: '/profile', page: () => const Profile()),
          GetPage(name: '/leave_approval', page: () => const OffApproval()),
          GetPage(
              name: '/medical_approval', page: () => const MedicalApproval()),
          GetPage(
              name: '/business_trip_approval',
              page: () => const BusinessTripApproval()),
          GetPage(
              name: '/business_trip_claim_approval',
              page: () => const BusinessTripClaimApproval()),
          GetPage(
              name: '/business_trip_history', page: () => const BusinessTrip()),
          GetPage(
              name: '/business_trip_claim_history',
              page: () => const BusinessTripClaim()),
          GetPage(name: '/leave_history', page: () => const OffManagement()),
          GetPage(
              name: '/medical_claim_history', page: () => const MedicalClaim()),
          GetPage(
              name: '/attendance_report', page: () => const AttendanceReport()),
          GetPage(
              name: '/work_outside_history', page: () => const WorkOutside()),
          GetPage(name: '/news', page: () => const News()),
        ],
      ),
    );
  }
}
