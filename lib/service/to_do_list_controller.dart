// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/client_db.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:http/http.dart' as http;

class ToDolistController {
  final _db = ClientDb();
  final ioc = HttpClient();
  Dio api = ClientApi().dio;

  Future<List<TodoListModel>> getToDoListNotCompleteLocal() async {
    try {
      List<TodoListModel> todolist;
      final data = await _db.queryRaw(
          "SELECT * FROM ToDoList WHERE completed_at IS NULL ORDER BY important DESC, task_index ASC");
      todolist = data.map((x) => TodoListModel.fromDb(x)).toList();
      return todolist;
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<List<TodoListModel>> getToDoListCompletedLocal() async {
    try {
      List<TodoListModel> todolist;
      final data = await _db
          .queryRaw("SELECT * FROM ToDoList Where completed_at IS NOT NULL");
      todolist = data.map((x) => TodoListModel.fromDb(x)).toList();
      return todolist;
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<List<TodoListModel>> getToDoListByNik(String nik, String month) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{'nik': nik, 'month': month};

      var dataEncode = json.encode(jsonData);

      final responseApi = await api.post('/to_do_list_nik',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      List l = result['data'];
      return l.map((x) => TodoListModel.fromJson(x)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<TodoListModel>> syncToDoList() async {
    try {
      final responseApi = await api.get('/to_do_list_sync/${appData.user.nik}');
      final result = json.decode(responseApi.data);

      List l = result['data'];
      return l.map((x) => TodoListModel.fromJson(x)).toList();
    } catch (e) {
      return [];
    }
  }

  Future saveToDoList(TodoListModel todolist) async {
    await _db.insert('ToDoList', todolist.toDb());
  }

  void deleteTodoList(String id) async {
    await _db.queryRaw('Delete From ToDoList where id="$id"');
  }

  Future<bool> postToDoList(ToDoListHeader todolist) async {
    try {
      var dataEncode = json.encode(todolist);
      final responseApi = await api.post('/save_to_do_list',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> postCompleteToDoList(TodoListModel todolist) async {
    try {
      var dataEncode = json.encode(todolist);
      final responseApi = await api.post('/complete_to_do_list',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      todolist.completeAt = null;
      saveToDoList(todolist);
      return false;
    }
  }

  Future<bool> postUpdateToDolist(TodoListModel todolist) async {
    try {
      var dataEncode = json.encode(todolist);
      final responseApi = await api.post('/update_to_do_list',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      todolist.completeAt = null;
      saveToDoList(todolist);
      return false;
    }
  }

  Future<TotalToDoListByMonth> totalToDolistByMonth() async {
    final responseApi = await api
        .get('/total_employee_to_do_list_by_month/${appData.user.nik}');
    final result = json.decode(responseApi.data);

    final TotalToDoListByMonth todoList =
        TotalToDoListByMonth.fromJson(result['data']);

    return todoList;
  }

  Future<EmpToDoListByMonth> empToDolistByMonth(String date) async {
    Map<String, dynamic> jsonData;
    jsonData = <String, dynamic>{
      "superior_nik": appData.user.nik,
      "date": date
    };
    var dataEncode = json.encode(jsonData);

    final responseApi = await api.post('/employee_to_do_list_by_month',
        data: dataEncode, options: Options(contentType: "application/json"));
    final result = json.decode(responseApi.data);

    final EmpToDoListByMonth toDolist =
        EmpToDoListByMonth.fromJson(result['data']);

    return toDolist;
  }
}
