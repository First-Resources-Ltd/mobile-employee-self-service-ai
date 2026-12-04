import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:network_info_plus/network_info_plus.dart';

class CompanyProfile extends StatefulWidget {
  const CompanyProfile({Key key}) : super(key: key);

  @override
  _CompanyProfileState createState() => _CompanyProfileState();
}

class _CompanyProfileState extends State<CompanyProfile> {
  // ChewieController _chewieController;
  String url;
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewGroupOptions options = InAppWebViewGroupOptions(
      crossPlatform: InAppWebViewOptions(
        useShouldOverrideUrlLoading: true,
        mediaPlaybackRequiresUserGesture: false,
      ),
      android: AndroidInAppWebViewOptions(
        useHybridComposition: true,
      ),
      ios: IOSInAppWebViewOptions(
        allowsInlineMediaPlayback: true,
      ));
  InAppWebViewController webViewController;

  @override
  void initState() {
    getUrl();
    super.initState();
  }

  @override
  void dispose() {
    // _chewieController.dispose();
    // _chewieController.pause();
    super.dispose();
  }

  getUrl() async {
    final NetworkInfo _wifiInfo = NetworkInfo();
    String wifiIp = await _wifiInfo.getWifiIP();
    String apiToken =
        await const FlutterSecureStorage().read(key: 'api_token') ?? '';
    url = '$baseUrl/company_profile2/$wifiIp?api_token=$apiToken';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SafeArea(
        child: Scaffold(
          body: url == null
              ? Container()
              : InAppWebView(
                  key: webViewKey,
                  // contextMenu: contextMenu,
                  initialUrlRequest: URLRequest(url: Uri.parse(url)),
                  // initialFile: "assets/index.html",
                  initialUserScripts: UnmodifiableListView<UserScript>([]),

                  initialOptions: options,
                  onWebViewCreated: (controller) {
                    webViewController = controller;
                  },
                  onEnterFullscreen: (controller) async {
                    await SystemChrome.setPreferredOrientations([
                      DeviceOrientation.landscapeRight,
                      DeviceOrientation.landscapeLeft,
                    ]);
                  },
                  onExitFullscreen: (controller) async {
                    await SystemChrome.setPreferredOrientations([
                      DeviceOrientation.portraitUp,
                    ]);
                  },
                ),
        ),
      ),
    );
  }
}
