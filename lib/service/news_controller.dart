// ignore_for_file: unused_import, avoid_print, duplicate_ignore

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/client_db.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/news_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';

class NewsController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;
  final _db = ClientDb();

  Future<NewsModel> saveNews(NewsModel newsModel) async {
    try {
      var dataEncode = json.encode(newsModel);
      final responseApi = await api.post('/news',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final NewsModel news = NewsModel.fromJson(result['data']);
      return news;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<bool> deleteNews(NewsModel newsModel) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        'id': newsModel.id,
      };
      var dataEncode = json.encode(jsonData);
      final responseApi = await api.post('/delete_news',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      return result['success'];
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<NewsModel>> getNews() async {
    try {
      final responseApi = await api.get('/get_news/${appData.appGroupCompany}');
      final result = json.decode(responseApi.data);

      List l = result['data'];
      return l.map((x) => NewsModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<bool> isPostNews() async {
    try {
      final responseApi =
          await api.get('/check_is_post_news/${appData.user.nik}');
      final result = json.decode(responseApi.data);

      return result['data'];
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<List<NewsModel>> getNewsLocalLocal() async {
    try {
      List<NewsModel> news = [];
      final data = await _db.queryRaw("Select * From News");
      if (data.isNotEmpty) {
        news = data.map((x) => NewsModel.fromDb(x)).toList();
      }
      return news;
    } catch (e) {
      return throw (e.toString());
    }
  }
}
