import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

class ToDoListHeader {
  List<TodoListModel> toDoList;

  ToDoListHeader({this.toDoList});
  Map<String, dynamic> toJson() => {
        'to_do_list': toDoList.map((x) => x.toJson()).toList(),
      };
}

class TodoListModel {
  String id;
  String name;
  String nik;
  String task;
  DateTime createdAt;
  DateTime completeAt;
  bool important;
  String notes;
  bool isUpload;
  int index;

  TodoListModel(
      {this.id,
      this.nik,
      this.name,
      this.task,
      this.createdAt,
      this.completeAt,
      this.important,
      this.notes,
      this.isUpload,
      this.index});

  Map<String, dynamic> toDb() => {
        'id': id,
        'nik': nik,
        'task': task,
        'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(createdAt),
        'completed_at': completeAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(completeAt),
        'important': important ?? false ? 1 : 0,
        'notes': notes,
        'is_upload': isUpload ?? false ? 1 : 0,
        'task_index': index
      };

  factory TodoListModel.fromDb(Map<String, dynamic> json) {
    return TodoListModel(
        id: json['id'],
        nik: json['nik'],
        task: json['task'],
        createdAt: DateTime.parse(json['created_at']),
        completeAt: json['completed_at'] == null
            ? null
            : DateTime.parse(json['completed_at']),
        important: json['important'] == 1 ? true : false,
        notes: json['notes'],
        isUpload: json['is_upload'] == 1 ? true : false,
        index: json['task_index']);
  }

  factory TodoListModel.fromJson(Map<String, dynamic> json) {
    return TodoListModel(
      id: json['id'],
      nik: json['nik'],
      task: json['task'],
      createdAt: DateTime.parse(json['created_at']),
      completeAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at']),
      important: json['important'] == 1 ? true : false,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nik': nik,
        'name': appData.user.nama,
        'task': task,
        'requested_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(createdAt),
        'complete_at': completeAt == null
            ? null
            : DateFormat('yyyy-MM-dd HH:mm:ss').format(completeAt),
        'notes': notes
      };
}

class TotalToDoListByMonth {
  int totalEmployee;
  List<TotalToDoListByMonthDetail> totalToDoListDetail;

  TotalToDoListByMonth({this.totalEmployee, this.totalToDoListDetail});

  factory TotalToDoListByMonth.fromJson(Map<String, dynamic> json) {
    List l = json['employee_to_do_list'] ?? [];
    return TotalToDoListByMonth(
        totalEmployee: json['total_employee'],
        totalToDoListDetail: l.isNotEmpty
            ? (l.map((x) => TotalToDoListByMonthDetail.fromJson(x))).toList()
            : []);
  }

  int get totalTask {
    int total = 0;
    for (var x in totalToDoListDetail) {
      total += x.totalTask;
    }
    return total;
  }

  int get totalComplete {
    int total = 0;
    for (var x in totalToDoListDetail) {
      total += x.totalTaskComplete;
    }
    return total;
  }

  int get totalNotComplete {
    int total = 0;
    for (var x in totalToDoListDetail) {
      total += x.totalNotComplete;
    }
    return total;
  }
}

class TotalToDoListByMonthDetail {
  String month;
  int totalTask;
  int totalTaskComplete;
  int totalNotComplete;

  TotalToDoListByMonthDetail(
      {this.month,
      this.totalTask,
      this.totalTaskComplete,
      this.totalNotComplete});

  factory TotalToDoListByMonthDetail.fromJson(Map<String, dynamic> json) {
    return TotalToDoListByMonthDetail(
        month: json['month'],
        totalTask: json['total_task'],
        totalTaskComplete: json['complete'],
        totalNotComplete: json['not_complete']);
  }
}

class EmpToDoListByMonth {
  int totalEmployee;
  List<EmpToDoListByMonthDetail> totalToDoListDetail;

  EmpToDoListByMonth({this.totalEmployee, this.totalToDoListDetail});

  factory EmpToDoListByMonth.fromJson(Map<String, dynamic> json) {
    List l = json['employee_to_do_list'] ?? [];
    return EmpToDoListByMonth(
        totalEmployee: json['total_employee'],
        totalToDoListDetail: l.isNotEmpty
            ? (l.map((x) => EmpToDoListByMonthDetail.fromJson(x))).toList()
            : []);
  }
}

class EmpToDoListByMonthDetail {
  String empNik;
  String empName;
  int totalTask;
  int totalTaskComplete;
  int totalTaskNotComplete;

  EmpToDoListByMonthDetail(
      {this.empNik,
      this.empName,
      this.totalTask,
      this.totalTaskComplete,
      this.totalTaskNotComplete});

  factory EmpToDoListByMonthDetail.fromJson(Map<String, dynamic> json) {
    return EmpToDoListByMonthDetail(
        empNik: json['nik'],
        empName: json['name'],
        totalTask: json['total_task'],
        totalTaskComplete: json['complete'],
        totalTaskNotComplete: json['not_complete']);
  }

  String get photoUrl {
    String url = '$baseUrl/get_photo/$empNik?api_token=${appData.token}';
    return url;
  }
}
