import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class UpdatedApplication extends StatefulWidget {
  const UpdatedApplication(
      {Key key,
      this.content,
      this.msg,
      this.btnCallBack,
      this.version,
      this.url})
      : super(key: key);
  final String content;
  final String msg;
  final Function btnCallBack;
  final String version;
  final String url;
  @override
  _UpdatedApplicationState createState() => _UpdatedApplicationState();
}

class _UpdatedApplicationState extends State<UpdatedApplication> {
  String progressString;
  double progress = 0;
  bool downloading = false;
  Directory directory;
  Dio dio = Dio();

  Future<void> downloadFileApk(String version, String url) async {
    try {
      await _listenForPermission();
      directory = await getExternalStorageDirectory();
      String newPath = "";
      List<String> paths = directory.path.split("/");
      for (int x = 1; x < paths.length; x++) {
        String folder = paths[x];
        if (folder != "Android") {
          newPath += "/" + folder;
        } else {
          break;
        }
      }
      newPath = newPath + "/Download/ESS/APK";
      directory = Directory(newPath);

      if (!await directory.exists()) {
        directory = await directory.create(recursive: true);
      }

      await dio.download(url, "${directory.path}/ess_apk.apk",
          onReceiveProgress: (rec, total) {
        setState(() {
          downloading = true;
          progressString = ((rec / total) * 100).toStringAsFixed(0) + "%";
          progress = (rec / total) * 100;
        });
      });
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal download, silahkan coba lagi');
    }

    setState(() {
      downloading = false;
      progressString = "Completed";
    });
  }

  Future _listenForPermission() async {
    final statusStorage = await Permission.storage.status;
    final mediaLocation = await Permission.accessMediaLocation.status;
    final externalStorage = await Permission.manageExternalStorage.status;

    if (!statusStorage.isGranted) {
      await Permission.storage.request();
    }
    if (!mediaLocation.isGranted) {
      await Permission.accessMediaLocation.request();
    }
    if (!externalStorage.isGranted) {
      await Permission.manageExternalStorage.request();
    }
  }

  Widget dowloadWidget() => Center(
        child: SizedBox(
          height: 120.0,
          width: 200.0,
          child: Card(
            color: Colors.black,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const CircularProgressIndicator(),
                const SizedBox(
                  height: 20.0,
                ),
                Text(
                  "Downloading File: $progressString",
                  style: TextStyle(
                      color: Colors.white, fontSize: 13 * appData.fontValue()),
                )
              ],
            ),
          ),
        ),
      );

  Widget buttonWidget() {
    if (!downloading) {
      if (progress == 0) {
        return Text('Unduh',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16 * appData.fontValue(),
              color: Colors.white,
            ));
      }
      if (progress == 100) {
        return Text(
          'Perbaharui',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16 * appData.fontValue(),
            color: Colors.white,
          ),
        );
      }
    }
    return Row(
      children: [
        const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 3,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          "Sedang Mengunduh : $progressString",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16 * appData.fontValue(),
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Material(
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.only(
              top: 10,
              left: 15,
              right: 15,
            ),
            height: MediaQuery.of(context).size.height * 0.95,
            child: Column(
              children: [
                SizedBox(
                    height: MediaQuery.of(context).size.height * 0.12,
                    child: Image.asset(
                      "assets/images/ESS_Logo.png",
                      width: MediaQuery.of(context).size.width * 0.1,
                    )),
                //   SizedBox(height: 15),
                Text(
                  widget.content,
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16 * appData.fontValue()),
                  maxLines: 10,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                      // mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 4,
                                  backgroundColor: Colors.green,
                                ),
                                Container(
                                    padding: const EdgeInsets.only(left: 3),
                                    child: Text(
                                        "What's new in ${widget.version} ?",
                                        style: TextStyle(
                                            fontSize: 15 * appData.fontValue(),
                                            fontWeight: FontWeight.w600))),
                              ],
                            )),
                        Container(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            widget.msg,
                            style:
                                TextStyle(fontSize: 15 * appData.fontValue()),
                            maxLines: 100,
                          ),
                        ),
                      ]),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      splashColor: Colors.grey,
                      radius: 25,
                      onTap: () async {
                        if (!downloading) {
                          if (progress == 0) {
                            await downloadFileApk(widget.version, widget.url);
                            return;
                          }
                          if (progress == 100) {
                            await OpenFile.open(
                                '${directory.path}/ess_apk.apk');
                            return;
                          }
                        }
                      },
                      child: Container(
                          alignment: Alignment.center,
                          height: 45,
                          // width: 125,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: kPrimaryColor,
                            border: Border.all(color: kPrimaryColor, width: 1),
                            borderRadius:
                                const BorderRadius.all(Radius.circular(15)),
                          ),
                          child: buttonWidget()),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
