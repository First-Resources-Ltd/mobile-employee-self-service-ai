import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/forget_password_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/components/rounded_input_field.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({Key key}) : super(key: key);

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  String email;
  String username;
  final Repository _repository = Repository();

  Future forgetPassword() async {
    ForgetPasswordModel result = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_repository.forgetPassword(email, username)),
    );
    if (result.success) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: result.message,
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {
          Navigator.pop(context);
        },
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: result.message,
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Widget usernameWidget() => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Silahkan masukkan username anda',
              style: TextStyle(
                  color: Colors.white, fontSize: 13 * appData.fontValue()),
            ),
          ),
          RoundedInputField(
            hintText: "Username",
            icon: Icons.person,
            onChanged: (value) {
              username = value;
            },
          ),
        ],
      );

  Widget emailWidget() => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Silahkan masukkan email anda',
              style: TextStyle(
                  color: Colors.white, fontSize: 13 * appData.fontValue()),
            ),
          ),
          RoundedInputField(
            hintText: "Email",
            icon: Icons.email,
            onChanged: (value) {
              email = value;
            },
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Material(
        child: Container(
      height: MediaQuery.of(context).size.height,
      decoration: lightDecoration,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const CustomAppBar(title: 'Reset password'),
            const SizedBox(height: 30),
            usernameWidget(),
            emailWidget(),
            InkWell(
              onTap: () async {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.WARNING,
                  animType: AnimType.BOTTOMSLIDE,
                  title: 'Konfirmasi',
                  desc:
                      'Apakah anda yakin ingin mengubah password dengan email $email',
                  btnOkColor: kPrimaryColor,
                  btnOkText: "Ya, Yakin",
                  btnCancelOnPress: () {},
                  btnOkOnPress: () async {
                    await forgetPassword();
                  },
                ).show();
              },
              child: Container(
                margin: const EdgeInsets.only(top: 30),
                width: MediaQuery.of(context).size.width * 0.8,
                padding: const EdgeInsets.only(top: 15, bottom: 15),
                decoration: const BoxDecoration(
                    color: Colors.cyan,
                    borderRadius: BorderRadius.all(Radius.circular(10))),
                child: Center(
                  child: Text(
                    'Reset password',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16 * appData.fontValue(),
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }
}
