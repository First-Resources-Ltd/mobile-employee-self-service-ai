// ignore_for_file: unused_import

import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:datetime_setting/datetime_setting.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:disable_battery_optimization/disable_battery_optimization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/model/user_model.dart';
import 'package:mobile_employee_self_service/service/leave_controller.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/login_screen.dart';
import 'package:mobile_employee_self_service/ui/page/home_page/home.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:package_info/package_info.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with WidgetsBindingObserver {
  Repository repository = Repository();
  final NetworkInfo _wifiInfo = NetworkInfo();
  PermissionStatus permissionStatus = PermissionStatus.denied;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    // checkDeviceInfo();
    getVersion();
    getWifiInfo();
    getFontPercentage();
    Timer(const Duration(milliseconds: 500), _listenForPermission);
    WidgetsBinding.instance.addObserver(this);
  }

  getFontPercentage() async {
    String percentage =
        await const FlutterSecureStorage().read(key: 'font_percentage') ??
            '100';
    appData.fontPercentage = double.parse(percentage);
  }

  checkDeviceInfo() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    var androidInfo = await deviceInfo.androidInfo;
    if (!androidInfo.isPhysicalDevice) {
      SystemNavigator.pop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  getVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    appData.appVersion = packageInfo.version;
    setState(() {});
  }

  Future getTotalApproval() async {
    TotalApproval totalApproval = await LeaveController().getTotalApproval();
    appData.totalApproval = totalApproval;
  }

  Future checkToken() async {
    await batterayOptimization();
    getLocation();
    String apiToken =
        await const FlutterSecureStorage().read(key: 'api_token') ?? '';
    if (apiToken == '') {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => const LoginScreen()));
    } else {
      appData.token = apiToken;
      await repository.getUserLocal();
      bool isProtectScreen = await repository.isProtectScreen();
      if (!isProtectScreen ?? true) {
        await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
      }
      var deviceState = await OneSignal.shared.getDeviceState();
      String playerId;
      playerId = (deviceState.userId != null) ? deviceState.userId : '';
      OneSignal.shared.setExternalUserId(playerId);
      await repository.userByToken(playerId);

      await getTotalApproval();
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const Home()));
    }
  }

  Future<bool> checkTimeLocalSetting() async {
    bool timeAuto = await DatetimeSetting.timeIsAuto();
    bool timezoneAuto = await DatetimeSetting.timeZoneIsAuto();
    if (timeAuto && timezoneAuto) {
      return true;
    } else {
      AwesomeDialog(
          isDense: true,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          context: context,
          dialogType: DialogType.ERROR,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc:
              'Sistem mendeteksi pengaturan jam pada perangkat anda diatur secara manual, silahkan ubah pengaturan jam dan zona waktu menjadi otomatis.',
          btnOkColor: kPrimaryColor,
          btnOkText: 'OK',
          btnOkOnPress: () async {
            SystemChannels.platform.invokeMethod('SystemNavigator.pop');
          }).show();
      return false;
    }
  }

  void _listenForPermission() async {
    bool allowTimezone = await checkTimeLocalSetting();
    if (allowTimezone) {
      final status = await Permission.locationAlways.status;
      setState(() {
        permissionStatus = status;
      });
      switch (status) {
        case PermissionStatus.denied:
          requestForPermission();
          break;
        case PermissionStatus.granted:
          Timer(const Duration(seconds: 2), checkToken);
          break;
        case PermissionStatus.limited:
          setState(() {});
          Navigator.pop(context);
          break;
        case PermissionStatus.permanentlyDenied:
          Navigator.pop(context);
          break;
        default:
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      _listenForPermission();
    }
  }

  Future batterayOptimization() async {
    final battery = await Permission.ignoreBatteryOptimizations.status;
    if (battery == PermissionStatus.denied) {
      Permission.ignoreBatteryOptimizations.request();
    }
  }

  Future<void> requestForPermission() async {
    await AwesomeDialog(
      context: context,
      dialogType: DialogType.INFO,
      animType: AnimType.BOTTOMSLIDE,
      title: 'Permission',
      desc:
          'Allow All the time Employee Self Service to access this device Location.',
      // btnCancelOnPress: () {},
      btnOkColor: kPrimaryColor,
      btnOkOnPress: () async {
        await AppSettings.openAppSettings();
        // final status = await Permission.locationAlways.status;
        // setState(() {
        //   permissionStatus = status;
        // });
      },
    ).show();
  }

  Future getLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    if (position != null) {
      appData.latitude = position.latitude;
      appData.longitude = position.longitude;
    }
  }

  getWifiInfo() async {
    appData.wifiName = await _wifiInfo.getWifiName() ?? "Data Network";
    appData.wifiMacAdress =
        await _wifiInfo.getWifiBSSID() ?? "00:00:00:00:00:00";
    appData.wifiIP = await _wifiInfo.getWifiIP() ?? "8.8.8.8";
  }

  initialization() => Column(
        children: [
          Center(
              child: CircularProgressIndicator(
            color: primarySwatchColor,
          )),
          const SizedBox(height: 20),
          Text(
            'Initialization',
            style: TextStyle(
                fontSize: 15 * appData.fontValue(),
                fontWeight: FontWeight.bold),
          )
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              flex: 4,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Image.asset(
                    "assets/images/ESS_Logo.png",
                    width: 40,
                  ),
                  const SizedBox(width: 10),
                  FittedBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Employee',
                          style: Theme.of(context).textTheme.headline6,
                          textAlign: TextAlign.right,
                        ),
                        Text(
                          'Self',
                          style: Theme.of(context).textTheme.headline6,
                          textAlign: TextAlign.right,
                        ),
                        Text(
                          'Service',
                          style: Theme.of(context).textTheme.headline6,
                          textAlign: TextAlign.right,
                        ),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "by",
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey[500],
                                  fontSize: 10.0,
                                ),
                              ),
                              TextSpan(
                                text: " First Resources",
                                style: TextStyle(
                                  color: primarySwatchColor,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.0,
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Center(
                child: Text(
                  'Version ${appData.appVersion}',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: 15.0 * appData.fontValue(),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            if (isLoading) Expanded(flex: 3, child: initialization())
          ],
        ),
      ),
    );
  }
}
