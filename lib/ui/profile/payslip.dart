import 'dart:convert';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/components/rounded_password_field.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/pdf_viewer_page.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';

class Payslip extends StatefulWidget {
  const Payslip({Key key}) : super(key: key);

  @override
  _PayslipState createState() => _PayslipState();
}

class _PayslipState extends State<Payslip> {
  final Repository _repository = Repository();
  String password;
  final obscureTextFetcher = BehaviorSubject<bool>();
  Stream<bool> get obscureTextStream => obscureTextFetcher.stream;
  List<int> pdfBytes;
  List<String> year = [];
  List<String> month = [
    "01",
    '02',
    "03",
    "04",
    "05",
    "06",
    "06",
    "07",
    "08",
    "09",
    "10",
    "11",
    "12"
  ];
  List type = [
    {"id": 1, "name": "Upah"},
    {"id": 2, "name": "Non Upah"}
  ];
  String selectedYear;
  String selectedMonth;
  int selectedType;

  @override
  void initState() {
    super.initState();
    breakdownYear();
  }

  void breakdownYear() {
    for (var i = 2021; i <= DateTime.now().year; i++) {
      year.add(i.toString());
    }
  }

  showPassword(bool val) {
    if (val == true) {
      obscureTextFetcher.sink.add(false);
    } else {
      obscureTextFetcher.sink.add(true);
    }
  }

  Future<File> storeFile(List<int> bytes) async {
    const fileName = 'payslip.pdf';
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file;
  }

  Future<File> generatePdf(String tahun, String bulan, int type) async {
    String secretHash = utf8.decode(base64.decode(appData.user.currentPass));
    bool correctPassword =
        await _repository.checkPassword(secretHash, password);
    if (correctPassword) {
      List<int> bytes = await _repository.getPayslip(tahun, bulan, type);
      if (bytes.isEmpty) {
        if (appData.message != '') {
          await AwesomeDialog(
            context: context,
            dialogType: DialogType.ERROR,
            animType: AnimType.BOTTOMSLIDE,
            title: 'Informasi',
            desc: '${appData.message} !',
            btnOkColor: kPrimaryColor,
            btnOkOnPress: () {
              appData.message = '';
            },
          ).show();
          return null;
        }
      }
      pdfBytes = bytes;
      File payslip = await storeFile(bytes);
      return payslip;
    } else {
      await AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Salah password',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
      return null;
    }
  }

  Widget drpYear() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey, width: 1.1)),
        child: DropdownButton<String>(
            isExpanded: true,
            value: selectedYear,
            hint: const Text(
              "Pilih Tahun",
              style: TextStyle(color: Colors.grey),
            ),
            items: year
                .map((x) => DropdownMenuItem(
                    value: x,
                    child: Text(
                      x,
                      style: TextStyle(fontSize: 13 * appData.fontValue()),
                    )))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedYear = value;
              });
            }),
      );

  Widget drpMonth() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey, width: 1.1)),
        child: DropdownButton<String>(
            isExpanded: true,
            value: selectedMonth,
            hint: Text(
              "Pilih Bulan",
              style: TextStyle(
                  color: Colors.grey, fontSize: 13 * appData.fontValue()),
            ),
            items: month
                .map((x) => DropdownMenuItem(
                    value: x,
                    child: Text(
                      DateFormat('MMMM').format(DateTime(0, int.parse(x))),
                      style: TextStyle(fontSize: 13 * appData.fontValue()),
                    )))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedMonth = value;
              });
            }),
      );

  Widget drpType() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey, width: 1.1)),
        child: DropdownButton<dynamic>(
            isExpanded: true,
            value: selectedType,
            hint: Text(
              "Pilih Tipe",
              style: TextStyle(
                  color: Colors.grey, fontSize: 13 * appData.fontValue()),
            ),
            items: type
                .map((x) => DropdownMenuItem(
                    value: x["id"],
                    child: Text(
                      x['name'],
                      style: TextStyle(fontSize: 13 * appData.fontValue()),
                    )))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedType = value;
              });
            }),
      );

  void passwordDialog() {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.center,
          child: Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            // height: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Material(
                  child: StreamBuilder<bool>(
                      stream: obscureTextStream,
                      builder: (context, snapshot) {
                        return RoundedPasswordField(
                          obscureText: snapshot.data ?? false,
                          onChanged: (value) {
                            password = value;
                          },
                          onPressed: (value) {
                            showPassword(value);
                          },
                        );
                      }),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: button(
                      text: 'Generate',
                      color: kPrimaryColor,
                      textColor: Colors.white,
                      btnCallback: () async {
                        Navigator.pop(context);
                        File pdfFile = await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                              generatePdf(
                                  selectedYear, selectedMonth, selectedType)),
                        );
                        if (pdfFile != null) {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => PaySlipViewer(
                                        file: pdfFile,
                                        bytes: pdfBytes,
                                        fileName:
                                            'payslip$selectedMonth$selectedYear',
                                      )));
                        }
                      }),
                )
              ],
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
              .animate(anim),
          child: child,
        );
      },
    );
  }

  Widget generatedButton() => Align(
        alignment: Alignment.center,
        child: Container(
          height: 50,
          width: MediaQuery.of(context).size.width * 0.6,
          margin: const EdgeInsets.only(top: 60, bottom: 10),
          child: button(
              text: 'UNDUH PAYSLIP',
              textColor: Colors.white,
              fontSize: 18,
              color: Colors.green,
              btnCallback: () {
                passwordDialog();
              }),
        ),
      );

  Widget generatedPayslip() => InkWell(
        onTap: () {
          passwordDialog();
        },
        child: Container(
          margin: const EdgeInsets.only(top: 60, bottom: 10),
          width: MediaQuery.of(context).size.width * 0.6,
          padding: const EdgeInsets.only(top: 15, bottom: 15),
          decoration: const BoxDecoration(
              color: Colors.cyan,
              borderRadius: BorderRadius.all(Radius.circular(20))),
          child: Center(
            child: Text(
              'Unduh Payslip',
              style: TextStyle(
                  color: Colors.white, fontSize: 20 * appData.fontValue()),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.5,
      child: Center(
        child: Text(
          'Fitur ini sedang dalam pengembangan',
          style: TextStyle(
              color: Colors.white, fontSize: 13 * appData.fontValue()),
        ),
      ),
    );

    // Container(
    //     padding: const EdgeInsets.all(10),
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(10),
    //       gradient: const LinearGradient(colors: [
    //         Color(0xFF28313b),
    //         Color(0xFF485461),
    //       ]),
    //       boxShadow: const [
    //         BoxShadow(
    //             color: Colors.white54, offset: Offset(3.0, 3.0), blurRadius: 5),
    //       ],
    //       color: const Color(0xFF2c3668),
    //     ),
    //     child: Column(
    //       children: [
    //         const Text(
    //           'PAYSLIP',
    //           style: TextStyle(
    //               color: Colors.white,
    //               fontSize: 20,
    //               fontWeight: FontWeight.bold),
    //         ),
    //         const SizedBox(height: 20),
    //         drpYear(),
    //         drpMonth(),
    //         drpType(),
    //         generatedPayslip()
    //       ],
    //     ));
  }
}
