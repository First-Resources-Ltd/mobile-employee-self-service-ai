import 'dart:async';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/ui/login/components/rounded_password_field.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class PdfViewerPage extends StatefulWidget {
  const PdfViewerPage({Key key, this.file, this.isPassword = false})
      : super(key: key);
  final File file;
  final bool isPassword;

  @override
  _PdfViewerPageState createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
            gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromARGB(255, 108, 183, 144),
            Color.fromARGB(255, 78, 157, 159),
            Color.fromARGB(255, 177, 225, 234),
          ],
        )),
        child: Column(
          children: [
            const CustomAppBar(title: 'Attachment'),
            Expanded(
              child: PDFView(
                filePath: widget.file.path,
                enableSwipe: true,
                swipeHorizontal: true,
                autoSpacing: false,
                pageFling: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaySlipViewer extends StatefulWidget {
  const PaySlipViewer({Key key, this.file, this.bytes, this.fileName})
      : super(key: key);
  final File file;
  final List<int> bytes;
  final String fileName;
  @override
  _PaySlipViewerState createState() => _PaySlipViewerState();
}

class _PaySlipViewerState extends State<PaySlipViewer> {
  String pdfPassword;
  bool obscureText = true;
  bool wrongPassword = true;
  String errorMsg;

  showPassword(bool val) {
    if (val == true) {
      obscureText = false;
    } else {
      obscureText = true;
    }
    setState(() {});
  }

  Widget inputPasswordWidget() => Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.all(10),
        // height: MediaQuery.of(context).size.height * 0.4,
        child: Material(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'This File is protected',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18 * appData.fontValue()),
              ),
              const SizedBox(
                height: 10,
              ),
              RoundedPasswordField(
                obscureText: obscureText,
                onChanged: (value) {
                  pdfPassword = value;
                },
                onPressed: (value) {
                  showPassword(value);
                },
              ),
              if (errorMsg != null)
                Text(
                  errorMsg,
                  style: TextStyle(
                      color: Colors.red, fontSize: 13 * appData.fontValue()),
                ),
              const SizedBox(
                height: 30,
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: 45,
                  child: button(
                      text: 'Open PDF',
                      color: kPrimaryColor,
                      textColor: Colors.white,
                      btnCallback: () async {
                        errorMsg = await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PDFViewer(
                                    password: pdfPassword,
                                    path: widget.file.path,
                                    bytes: widget.bytes,
                                    filename: widget.fileName)));
                        if (errorMsg != null) {
                          setState(() {});
                        }
                      }),
                ),
              )
            ],
          ),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: globalDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Payslip'),
            Expanded(
              child: Center(child: inputPasswordWidget()),
            ),
          ],
        ),
      ),
    );
  }
}

class PDFViewer extends StatelessWidget {
  const PDFViewer(
      {Key key, this.password, this.path, this.bytes, this.filename})
      : super(key: key);
  @required
  final String password;
  @required
  final String path;
  @required
  final List<int> bytes;
  @required
  final String filename;

  Future<String> downloadFIle() async {
    Directory directory;
    await _listenForPermission();
    //Get this App Document Directory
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
    newPath = newPath + "/Download/ESS/Payslip";
    directory = Directory(newPath);

    if (!await directory.exists()) {
      directory = await directory.create(recursive: true);
    }

    String fileName = '$filename.pdf';
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes);

    return file.path;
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

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SafeArea(
        child: Stack(
          children: [
            PDFView(
              password: password,
              filePath: path,
              enableSwipe: true,
              swipeHorizontal: true,
              autoSpacing: false,
              pageFling: false,
              onError: (error) {
                Navigator.pop(context, 'Wrong Password');
              },
            ),
            Container(
              padding: const EdgeInsets.only(left: 15, right: 15),
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Icon(Icons.keyboard_arrow_left_outlined,
                          color: Colors.black)),
                  InkWell(
                      onTap: () async {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.INFO,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Download',
                          desc: 'Want to download payslip to local storage ?',
                          btnCancelOnPress: () {},
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () async {
                            String path = await downloadFIle();
                            if (path != null) {
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.SUCCES,
                                animType: AnimType.BOTTOMSLIDE,
                                title: 'Informasi',
                                desc: 'Sukses save ke $path',
                                btnOkColor: kPrimaryColor,
                                btnOkOnPress: () {},
                              ).show();
                            } else {
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.SUCCES,
                                animType: AnimType.BOTTOMSLIDE,
                                title: 'Informasi',
                                desc: 'Gagal Unduh',
                                btnOkColor: kPrimaryColor,
                                btnOkOnPress: () {},
                              ).show();
                            }
                          },
                        ).show();
                      },
                      child: const Icon(Icons.download, color: Colors.black)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
