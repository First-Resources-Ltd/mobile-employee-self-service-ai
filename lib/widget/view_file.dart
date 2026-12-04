import 'dart:collection';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class ViewFile extends StatefulWidget {
  const ViewFile({Key key, this.url}) : super(key: key);
  final String url;

  @override
  _ViewFileState createState() => _ViewFileState();
}

class _ViewFileState extends State<ViewFile> {
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewGroupOptions options = InAppWebViewGroupOptions(
      crossPlatform: InAppWebViewOptions(
        useShouldOverrideUrlLoading: true,
        mediaPlaybackRequiresUserGesture: false,
      ),
      // android: AndroidInAppWebViewOptions(
      //   useHybridComposition: true,
      // ),
      ios: IOSInAppWebViewOptions(
        allowsInlineMediaPlayback: true,
      ));
  InAppWebViewController webViewController;
  bool errorPage = false;
  bool isLoading = true;
  int loadProgress = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // _chewieController.dispose();
    // _chewieController.pause();
    super.dispose();
  }

  void handleError() {
    setState(() {
      errorPage = true;
    });
  }

  void stopLoading() {
    setState(() {
      isLoading = false;
    });
  }

  void reload() {
    setState(() {
      errorPage = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SafeArea(
          child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            'Attachment',
            style: TextStyle(
                color: Colors.black, fontSize: 13 * appData.fontValue()),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: !errorPage
            ? Stack(
                children: [
                  InAppWebView(
                    key: webViewKey,
                    // contextMenu: contextMenu,
                    initialUrlRequest: URLRequest(url: Uri.parse(widget.url)),
                    // initialFile: "assets/index.html",
                    initialUserScripts: UnmodifiableListView<UserScript>([]),
                    onProgressChanged:
                        (InAppWebViewController controller, int i) {
                      loadProgress = i;
                      if (i == 100) stopLoading();
                      setState(() {});
                    },
                    onLoadError: (InAppWebViewController controller, Uri url,
                        int i, String s) {
                      handleError();
                    },
                    onLoadHttpError: (InAppWebViewController controller,
                        Uri url, int i, String s) {
                      handleError();
                    },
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
                  if (isLoading)
                    Center(
                      child: CircularPercentIndicator(
                        radius: 30.0,
                        lineWidth: 4.0,
                        percent: loadProgress / 100,
                        center: Text(
                          '${loadProgress.toString()}%',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13 * appData.fontValue()),
                        ),
                        progressColor: Colors.blue,
                      ),
                    )
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Container(
                        margin: const EdgeInsets.only(left: 10, right: 10),
                        child: Text(
                          'Failed load file \n please check your internet network & try again',
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13 * appData.fontValue()),
                        )),
                  ),
                  IconButton(
                      onPressed: () {
                        reload();
                      },
                      icon: const Icon(
                        CupertinoIcons.refresh,
                        size: 25,
                        color: Colors.black,
                      ))
                ],
              ),
      )),
    );
  }
}
