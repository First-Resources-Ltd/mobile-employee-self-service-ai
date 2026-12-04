import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/login_screen.dart';
import 'package:mobile_employee_self_service/widget/button.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({Key key, this.canBack = true}) : super(key: key);
  final bool canBack;

  @override
  _ChangePasswordPageState createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  bool _obscureText0 = true;
  bool _obscureText1 = true;
  bool _obscureText2 = true;
  final _formKey = GlobalKey<FormState>();
  String oldPassword;
  String password;
  String confirmPassword;

  Future<bool> changePassword() async {
    String apiToken =
        await const FlutterSecureStorage().read(key: 'api_token') ?? '';
    Map<String, dynamic> jsonData;
    jsonData = <String, dynamic>{
      'nik': appData.user.nik,
      'username': appData.user.username,
      'api_token': apiToken,
      'old_pass': oldPassword,
      'new_pass': password,
      'apk_version': appData.appVersion,
      'mac_addr_wifi': appData.wifiMacAdress,
      'latitude': appData.latitude.toString() ?? '',
      'longitude': appData.longitude.toString() ?? ''
    };
    bool res = await showDialog(
      context: context,
      builder: (context) => FutureProgressDialog(
          Repository().changePassword(jsonEncode(jsonData))),
    );
    return res;
  }

  Widget oldPasswordWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Password Lama',
              maxLines: 3,
              style: TextStyle(
                  fontSize: 16 * appData.fontValue(), color: Colors.grey)),
          const SizedBox(
            height: 5,
          ),
          TextFormField(
              autofocus: false,
              obscureText: _obscureText0,
              keyboardType: TextInputType.text,
              validator: (value) =>
                  value.isEmpty ? 'Password lama harus di isi' : null,
              onChanged: (newVal) {
                oldPassword = newVal;
              },
              decoration: InputDecoration(
                hintText: '',
                contentPadding:
                    const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0)),
                suffixIcon: GestureDetector(
                  onTap: () {
                    setState(() {
                      _obscureText0 = !_obscureText0;
                    });
                  },
                  child: Icon(
                    _obscureText0 ? Icons.visibility : Icons.visibility_off,
                    color: kPrimaryColor,
                    semanticLabel:
                        _obscureText0 ? 'show password' : 'hide password',
                  ),
                ),
              )),
        ],
      );

  Widget newPasswordWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Password Baru',
              maxLines: 3,
              style: TextStyle(
                  fontSize: 16 * appData.fontValue(), color: Colors.grey)),
          const SizedBox(
            height: 5,
          ),
          TextFormField(
              autofocus: false,
              obscureText: _obscureText1,
              keyboardType: TextInputType.text,
              validator: (value) =>
                  value.isEmpty ? 'Password baru tidak boleh kosong' : null,
              onChanged: (newVal) {
                password = newVal;
              },
              decoration: InputDecoration(
                hintText: '',
                contentPadding:
                    const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0)),
                suffixIcon: GestureDetector(
                  onTap: () {
                    setState(() {
                      _obscureText1 = !_obscureText1;
                    });
                  },
                  child: Icon(
                    _obscureText1 ? Icons.visibility : Icons.visibility_off,
                    color: kPrimaryColor,
                    semanticLabel:
                        _obscureText1 ? 'show password' : 'hide password',
                  ),
                ),
              )),
        ],
      );

  Widget confirmPasswordWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Konfirmasi',
              maxLines: 3,
              style: TextStyle(
                  fontSize: 16 * appData.fontValue(), color: Colors.grey)),
          const SizedBox(
            height: 5,
          ),
          TextFormField(
              autofocus: false,
              obscureText: _obscureText2,
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value.isEmpty) {
                  return 'Confirm Password harus di isi';
                } else {
                  if (password != confirmPassword) {
                    return 'password tidak sesuai';
                  } else {
                    return null;
                  }
                }
              },
              onChanged: (newVal) {
                confirmPassword = newVal;
              },
              decoration: InputDecoration(
                hintText: '',
                contentPadding:
                    const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0)),
                suffixIcon: GestureDetector(
                  onTap: () {
                    setState(() {
                      _obscureText2 = !_obscureText2;
                    });
                  },
                  child: Icon(
                    _obscureText2 ? Icons.visibility : Icons.visibility_off,
                    color: kPrimaryColor,
                    semanticLabel:
                        _obscureText2 ? 'show password' : 'hide password',
                  ),
                ),
              )),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              height: MediaQuery.of(context).size.height,
              decoration: lightDecoration,
              child: Column(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.1,
                    padding:
                        const EdgeInsets.only(left: 20, right: 20, top: 30),
                    child: widget.canBack
                        ? Row(
                            children: [
                              InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Icon(
                                      Icons.keyboard_arrow_left_outlined,
                                      color: Colors.white)),
                              const SizedBox(
                                width: 15,
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text('Kembali',
                                    style: TextStyle(
                                        fontSize: 17 * appData.fontValue(),
                                        color: Colors.white)),
                              ),
                            ],
                          )
                        : Container(),
                  ),
                  Container(
                      width: MediaQuery.of(context).size.width,
                      padding: const EdgeInsets.fromLTRB(15, 15, 15, 30),
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Change Password',
                              style: TextStyle(
                                  fontSize: 25 * appData.fontValue(),
                                  color: Colors.black)),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                              'Password baru harus berbeda dari password sebelumnya',
                              maxLines: 3,
                              style: TextStyle(
                                  fontSize: 16 * appData.fontValue(),
                                  color: Colors.grey)),
                          const SizedBox(
                            height: 20,
                          ),
                          oldPasswordWidget(),
                          const SizedBox(
                            height: 20,
                          ),
                          newPasswordWidget(),
                          const SizedBox(
                            height: 20,
                          ),
                          confirmPasswordWidget(),
                          const SizedBox(
                            height: 30,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.9,
                            height: 50,
                            child: button(
                                text: 'GANTI',
                                fontSize: 18,
                                color: kPrimaryColor,
                                textColor: Colors.white,
                                btnCallback: () {
                                  if (_formKey.currentState.validate()) {
                                    AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.INFO,
                                      animType: AnimType.BOTTOMSLIDE,
                                      title: 'Ganti Password',
                                      desc:
                                          'Anda yakin ingin mengganti password?',
                                      btnCancelOnPress: () {},
                                      btnOkColor: kPrimaryColor,
                                      btnOkOnPress: () async {
                                        bool res = await changePassword();
                                        if (res) {
                                          AwesomeDialog(
                                            context: context,
                                            dialogType: DialogType.SUCCES,
                                            animType: AnimType.BOTTOMSLIDE,
                                            title: 'Informasi',
                                            desc: appData.message,
                                            btnOkColor: kPrimaryColor,
                                            btnOkOnPress: () async {
                                              const FlutterSecureStorage()
                                                  .deleteAll();
                                              await Repository().logout();
                                              Navigator.pushAndRemoveUntil(
                                                  context,
                                                  MaterialPageRoute<dynamic>(
                                                    builder: (BuildContext
                                                            context) =>
                                                        const LoginScreen(),
                                                  ),
                                                  (route) => false);
                                            },
                                          ).show();
                                        } else {
                                          AwesomeDialog(
                                            context: context,
                                            dialogType: DialogType.ERROR,
                                            animType: AnimType.BOTTOMSLIDE,
                                            title: 'Informasi',
                                            desc: appData.message,
                                            btnOkColor: kPrimaryColor,
                                            btnOkOnPress: () async {},
                                          ).show();
                                        }
                                      },
                                    ).show();
                                  }
                                }),
                          ),
                        ],
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
