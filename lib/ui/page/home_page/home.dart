import 'dart:math';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:datetime_setting/datetime_setting.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mobile_employee_self_service/bloc/news_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/card_data.dart';
import 'package:mobile_employee_self_service/model/check_for_update_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/login_screen.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/business_trip_claim_request.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_request.dart';
import 'package:mobile_employee_self_service/ui/page/company_profile/about_us.dart';
import 'package:mobile_employee_self_service/ui/page/home_page/user_manual.dart';
import 'package:mobile_employee_self_service/ui/page/leave/off_management_request.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/medical_claim_request.dart';
import 'package:mobile_employee_self_service/ui/page/mms/mms_page.dart';
import 'package:mobile_employee_self_service/ui/page/news/news.dart';
import 'package:mobile_employee_self_service/ui/page/to_do_list/to_do_list.dart';
import 'package:mobile_employee_self_service/ui/page/work_outside/work_outside_request.dart';
import 'package:mobile_employee_self_service/ui/profile/profile.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:mobile_employee_self_service/widget/update_aplication.dart';
import 'package:mobile_employee_self_service/widget/view_sak.dart';
import 'package:package_info/package_info.dart';

int numItems = 10;

class Home extends StatefulWidget {
  const Home({Key key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  final Repository repository = Repository();
  NewsBloc newsBloc = NewsBloc();
  String progressString;
  bool downloading = false;
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    appData.conditionDevice = "open";
    super.initState();

    Future.delayed(const Duration(milliseconds: 500)).then((_) async {
      checkTimeLocalSetting();
      getVersionUpdate();
      await newsBloc.compareNewsServerToLocal();
      if (appData.mobileRoute != null) {
        Get.toNamed(appData.mobileRoute);
      }
    });
  }

  Future checkTimeLocalSetting() async {
    bool timeAuto = await DatetimeSetting.timeIsAuto();
    bool timezoneAuto = await DatetimeSetting.timeZoneIsAuto();
    if (timeAuto && timezoneAuto) {
      return;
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
    }
  }

  getVersionUpdate() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    List<CheckForUpdateModel> lastVersion = await repository.getLastVersion();
    if (lastVersion.isNotEmpty) {
      int lastVersionFromServer =
          int.parse(lastVersion[0].appVersion.replaceAll(".", ""));
      int clientVersion = int.parse(packageInfo.version.replaceAll(".", ""));

      if (lastVersionFromServer > clientVersion) {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => UpdatedApplication(
                      content:
                          'Pembaruan tersedia, perbarui aplikasi Anda untuk fitur baru yang lebih baik',
                      msg: lastVersion[0].releaseNote,
                      version: 'v${lastVersion[0].appVersion}',
                      url: lastVersion[0].linkUrl,
                    )));
      }
    }
  }

  Future logout() async {
    const FlutterSecureStorage().deleteAll();
    await repository.logout();
  }

  Future<void> dialogUpdateApplication({
    String content,
    String msg,
    Function callback,
    BuildContext context,
    String version,
    String url,
  }) async {
    return showGeneralDialog(
        barrierColor: Colors.black.withOpacity(0.5),
        transitionBuilder: (context, a1, a2, widget) {
          return Transform.scale(
            scale: a1.value,
            child: Opacity(
                opacity: a1.value,
                child: Dialog(
                    insetPadding: EdgeInsets.zero,
                    child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.95,
                        child: SingleChildScrollView(
                            child: UpdatedApplication(
                          content: content,
                          msg: msg,
                          btnCallBack: callback,
                          version: version,
                          url: url,
                        ))))),
          );
        },
        transitionDuration: const Duration(milliseconds: 200),
        barrierDismissible: false,
        barrierLabel: '',
        context: context,
        pageBuilder: (context, animation1, animation2) {
          return null;
        });
  }

  Widget footer() => SizedBox(
        height: 50,
        width: MediaQuery.of(context).size.width,
        child: Row(
          children: [
            Expanded(
                flex: 1,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ViewSAK()),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(left: 10, right: 5),
                    decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(10)),
                        color: kPrimaryColor),
                    child: Row(
                      children: [
                        Image.asset("assets/images/covid.png"),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Covid -19",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13 * appData.fontValue(),
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                "Self Assessment",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13 * appData.fontValue(),
                                    fontStyle: FontStyle.italic),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                )),
            Expanded(
                flex: 1,
                child: InkWell(
                  onTap: () async {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const UserManualPage()),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(left: 5, right: 10),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      color: kPrimaryColor,
                    ),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 0, 6),
                          child: Image.asset("assets/images/user_manual.png"),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              "Buku Panduan",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15 * appData.fontValue(),
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ))
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    Widget header() => SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                color: Colors.white,
                child: Image.asset(
                  "assets/images/ESS_Logo.png",
                  fit: BoxFit.fill,
                ),
              ),
              const SizedBox(
                width: 5,
              ),
              FittedBox(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Employee',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      textAlign: TextAlign.right,
                    ),
                    const Text(
                      'Self',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      textAlign: TextAlign.right,
                    ),
                    const Text(
                      'Service',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      textAlign: TextAlign.right,
                    ),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: "by",
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.white,
                              fontSize: 8.0,
                            ),
                          ),
                          TextSpan(
                            text: " First Resources",
                            style: TextStyle(
                              color: Colors.green[600],
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.bold,
                              fontSize: 10.0,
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
        );

    return SafeArea(
        child: Scaffold(
      body: Container(
        decoration: lightDecoration,
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: [
            Center(
              child: Container(
                  margin: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.3),
                  child: Image.asset(
                    'assets/images/ess_background.png',
                    fit: BoxFit.cover,
                    width: MediaQuery.of(context).size.width,
                  )),
            ),
            Positioned(top: 5, left: 20, child: header()),
            MyScener(newsBloc: newsBloc),
            Positioned(bottom: 5, child: footer()),
            Positioned(
              top: 5,
              right: 5,
              child: InkWell(
                onTap: () {
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.INFO,
                    animType: AnimType.BOTTOMSLIDE,
                    title: 'Logout',
                    desc: 'Anda yakin ingin keluar dari aplikasi ?',
                    btnCancelOnPress: () {},
                    btnOkColor: kPrimaryColor,
                    btnOkOnPress: () async {
                      await logout();
                      Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute<dynamic>(
                            builder: (BuildContext context) =>
                                const LoginScreen(),
                          ),
                          (route) => false);
                    },
                  ).show();
                },
                child: Image.asset(
                  "assets/images/logout.png",
                  color: Colors.white,
                  width: 50,
                ),
              ),
            ),
            Positioned(
              top: 100,
              right: 20,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Hai, ',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17 * appData.fontValue()),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.8,
                        child: Text(
                          appData.user.nama,
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 17 * appData.fontValue()),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(width: 5),
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        image: DecorationImage(
                            image: NetworkImage(appData.user.photoUrl),
                            fit: BoxFit.fill)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }
}

class MyScener extends StatefulWidget {
  const MyScener({Key key, this.newsBloc}) : super(key: key);
  final NewsBloc newsBloc;

  @override
  _MyScenerState createState() => _MyScenerState();
}

class _MyScenerState extends State<MyScener> with TickerProviderStateMixin {
  AnimationController _scaleController;
  AnimationController _rotationController;
  Animation _rotationTween;
  List<CardData> cardData = [];
  double radio = 150.0;
  double radioStep = 0;
  double _dragX = 0;
  double selectedAngle = 0;

  @override
  void initState() {
    cardData = List.generate(numItems, (index) => CardData(index)).toList();
    radioStep = (pi * 2) / numItems;

    _scaleController = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    _scaleController.addListener(() => setState(() {}));

    _rotationController = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    _rotationController.addListener(() => setState(() {}));

    _rotationTween = Tween(begin: 0.0, end: 0.0).animate(_rotationController);

    super.initState();
  }

  // ignore: prefer_typing_uninitialized_variables
  var initAngleOffset;
  // ignore: prefer_typing_uninitialized_variables
  var newAngle;
  // ignore: prefer_typing_uninitialized_variables

  @override
  Widget build(BuildContext context) {
    initAngleOffset = pi / 2 + (-_dragX * .009);
    //initAngleOffset += selectedAngle;
    initAngleOffset += _rotationTween.value;

    // process positions.
    for (var i = 0; i < cardData.length; ++i) {
      var c = cardData[i];
      double ang = initAngleOffset + c.idx * radioStep;
      c.angle = ang + pi / 2;
      c.x = cos(ang) * radio;
//      c.y = sin(ang) * 10;
      c.z = sin(ang) * radio;
    }

    // sort in Z axis.
    cardData.sort((a, b) => a.z.compareTo(b.z));

    var list = cardData.map((vo) {
      var c = addCard(vo);
      var mt2 = Matrix4.identity();
      mt2.setEntry(3, 2, 0.001);
      mt2.translate(vo.x, vo.y * 2, -vo.z);
      mt2.rotateY(vo.angle + pi);
      c = Transform(
        alignment: Alignment.center,
        origin: Offset(0.0, -100.0 - _scaleController.value * 400.0),
        transform: mt2,
        child: c,
      );
      return c;
    }).toList();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (e) {
        _dragX += e.delta.dx;
        setState(() {});
      },
      onPanEnd: (e) {
        // isMousePressed = false;
        _scaleController.animateTo(0,
            duration: const Duration(seconds: 1),
            curve: Curves.fastLinearToSlowEaseIn);
        setState(() {});
      },
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.25,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.width * 0.3,
            // alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: list,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> callback(int idx) async {
    if (idx == 0) {
      Navigator.push(context, AnimatedPageRoutes(const Profile()));
    } else if (idx == 1) {
      Navigator.push(context, AnimatedPageRoutes(const AboutUs()));
    } else if (idx == 2) {
      Navigator.push(context, AnimatedPageRoutes(News(bloc: widget.newsBloc)));
    } else if (idx == 3) {
      await Navigator.push(context, AnimatedPageRoutes(const MMSPage()));
      setState(() {});
    } else if (idx == 4) {
      Navigator.push(context, AnimatedPageRoutes(const ToDoList()));
    } else if (idx == 5) {
      Navigator.push(context, AnimatedPageRoutes(const MedicalClaimRequest()));
    } else if (idx == 6) {
      Navigator.push(context, AnimatedPageRoutes(const WorkOutsideRequest()));
    } else if (idx == 7) {
      Navigator.push(
          context, AnimatedPageRoutes(const BusinessTripClaimRequest()));
    } else if (idx == 8) {
      Navigator.push(context, AnimatedPageRoutes(const BusinessTripRequest()));
    } else if (idx == 9) {
      Navigator.push(context, AnimatedPageRoutes(const OffManagementRequest()));
    }
  }

  Widget addCard(CardData vo) {
    final double shortestSide = MediaQuery.of(context).size.shortestSide;
    final bool useMobileLayout = shortestSide < 600;
    var alpha = ((1 - vo.z / radio) / 2) * .6;
    return InkWell(
      onTap: () {
        callback(vo.idx);
      },
      child: Stack(
        children: [
          Container(
            width: useMobileLayout
                ? MediaQuery.of(context).size.width * 0.18
                : MediaQuery.of(context).size.width * 0.1,
            height: useMobileLayout
                ? MediaQuery.of(context).size.width * 0.18
                : MediaQuery.of(context).size.width * 0.1,
            // alignment: Alignment.center,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.black.withOpacity(alpha),
            ),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10)),
                        image: DecorationImage(
                            image: AssetImage(vo.assetImage),
                            fit: BoxFit.cover)),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Center(
                    child: Text(
                      vo.textData,
                      maxLines: 2,
                      style: TextStyle(fontSize: 7 * appData.fontValue()),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (vo.idx == 3)
            if (appData.totalApproval != null)
              if (appData.totalApproval.totalNotif > 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.red,
                    child: Text(
                      appData.totalApproval.totalNotif.toString(),
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 9 * appData.fontValue()),
                    ),
                  ),
                ),
          if (vo.idx == 2)
            StreamBuilder<int>(
                stream: widget.newsBloc.unReadNewsStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Positioned(top: 0, right: 0, child: Text(''));
                  }
                  if (snapshot.data == 0) {
                    return const Positioned(top: 0, right: 0, child: Text(''));
                  }
                  return Positioned(
                    top: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.red,
                      child: Text(
                        snapshot.data.toString(),
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 9 * appData.fontValue()),
                      ),
                    ),
                  );
                }),
        ],
      ),
    );
  }
}
