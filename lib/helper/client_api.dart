import 'dart:convert';
import 'dart:io';

import 'package:dio/adapter.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:mobile_employee_self_service/ui/login/login_screen.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'app_setting.dart' as app;

class ClientApi {
  Dio dio;

  ClientApi() {
    BaseOptions options = BaseOptions(
      baseUrl: app.baseUrl,
      connectTimeout: 60000,
      receiveTimeout: 90000,
      responseType: ResponseType.plain,
    );
    dio = Dio(options);
    (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
        (HttpClient client) {
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };

    dio.interceptors.add(InterceptorsWrapper(
      onResponse: (response, handler) async {
        final decodeResponse = json.decode(response.data);
        if (decodeResponse['expired_token'] == true) {
          await Get.dialog(
            WillPopScope(
              onWillPop: () async => false,
              child: AlertDialog(
                title: const Text('Infomasi'),
                content:
                    const Text('Sesi telah berakhir, silahkan login ulang'),
                actions: [
                  button(
                      text: 'OK',
                      textColor: Colors.white,
                      color: kPrimaryColor,
                      btnCallback: () async {
                        const FlutterSecureStorage().deleteAll();
                        await Repository().logout();
                        Get.offAll(const LoginScreen());
                      }),
                ],
              ),
            ),
            barrierDismissible: false,
          );
        }
        return handler.next(response);
      },
      onError: (DioError e, handler) async {
        return handler.next(e); //continue
      },
      onRequest: (options, handler) async {
        String token =
            await const FlutterSecureStorage().read(key: 'api_token') ?? '';
        if (!options.uri.toString().contains('login') ||
            !options.uri.toString().contains('reset_password')) {
          options.headers["Authorization"] = 'Bearer ' + token;
        }
        return handler.next(options); //continue
      },
    ));
  }
}
