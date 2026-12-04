// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/model/user_model.dart';
import 'package:mobile_employee_self_service/service/leave_controller.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/components/background.dart';
import 'package:mobile_employee_self_service/ui/login/components/rounded_button.dart';
import 'package:mobile_employee_self_service/ui/login/components/rounded_input_field.dart';
import 'package:mobile_employee_self_service/ui/login/components/rounded_password_field.dart';
import 'package:mobile_employee_self_service/ui/login/forgot_password_page.dart';
import 'package:mobile_employee_self_service/ui/page/home_page/home.dart';
import 'package:mobile_employee_self_service/ui/page/home_page/user_manual_view.dart';
import 'package:mobile_employee_self_service/ui/profile/change_password.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class BodyLoginScreen extends StatefulWidget {
  const BodyLoginScreen({
    Key key,
  }) : super(key: key);

  @override
  State<BodyLoginScreen> createState() => _BodyLoginScreenState();
}

class _BodyLoginScreenState extends State<BodyLoginScreen> {
  bool obscureText = true;
  String username;
  String password;
  bool isLoading = false;
  final _repository = Repository();

  showPassword(bool val) {
    if (val == true) {
      obscureText = false;
    } else {
      obscureText = true;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Background(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(height: size.height * 0.03),
            SizedBox(
              height: size.height * 0.12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    color: Colors.white,
                    child: Image.asset(
                      "assets/images/ESS_Logo.png",
                    ),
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
            const SizedBox(height: 40),
            // SizedBox(height: size.height * 0.1),
            RoundedInputField(
              hintText: "Username",
              onChanged: (value) {
                username = value;
              },
            ),
            RoundedPasswordField(
              obscureText: obscureText,
              onChanged: (value) {
                password = value;
              },
              onPressed: (value) {
                showPassword(value);
              },
            ),
            RoundedButton(
              text: isLoading ? "Mohon Tunggu . . ." : "LOGIN",
              color: kPrimaryColor,
              isLoading: isLoading,
              press: () async {
                try {
                  setState(() => isLoading = true);
                  var deviceState = await OneSignal.shared.getDeviceState();
                  String playerId;
                  playerId =
                      (deviceState.userId != null) ? deviceState.userId : '';
                  OneSignal.shared.setExternalUserId(playerId);
                  UserModel user =
                      await _repository.doLogin(username, password, playerId);

                  if (user != null) {
                    bool isProtectScreen = await _repository.isProtectScreen();
                    if (!isProtectScreen ?? true) {
                      await FlutterWindowManager.clearFlags(
                          FlutterWindowManager.FLAG_SECURE);
                    }
                    TotalApproval totalApproval =
                        await LeaveController().getTotalApproval();
                    appData.totalApproval = totalApproval;
                    await _repository.getMstWifi();
                    setState(() => isLoading = false);
                    if (!user.changePassword) {
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ChangePasswordPage(canBack: false)));
                    } else {
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const Home()));
                    }
                  } else {
                    setState(() => isLoading = false);
                  }
                } catch (e) {
                  setState(() => isLoading = false);
                  // ignore: avoid_print
                  print(e);
                }
              },
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ForgotPasswordPage()),
                );
              },
              child: Text(
                'Lupa Password ?',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.book,
                  size: 15,
                  color: kPrimaryColor,
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const UserManualViewer(
                              title: 'Petunjuk Login',
                              pdfUrl: 'assets/files/login.pdf')),
                    );
                  },
                  child: Text(
                    'Petunjuk Login',
                    style: TextStyle(
                        fontSize: 15 * appData.fontValue(),
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                        color: kPrimaryColor),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
