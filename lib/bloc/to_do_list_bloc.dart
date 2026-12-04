import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart';

class TodoListBloc {
  List<TodoListModel> toDoListNotComplete = [];
  List<TodoListModel> toDoListComplete = [];
  Uuid uuid = const Uuid();
  final Repository _repository = Repository();

  final toDoListNotCompleteFetcher = BehaviorSubject<List<TodoListModel>>();
  final toDoListCompleteFetcher = BehaviorSubject<List<TodoListModel>>();
  final empToDoListFetcher = BehaviorSubject<List<TodoListModel>>();
  final totalToDolistByMonthFetcher = BehaviorSubject<TotalToDoListByMonth>();
  final empToDolistByMonthFetcher = BehaviorSubject<EmpToDoListByMonth>();
  Stream<List<TodoListModel>> get toDoListNotCompleteStream =>
      toDoListNotCompleteFetcher.stream;
  Stream<List<TodoListModel>> get empToDoListStream =>
      empToDoListFetcher.stream;
  Stream<List<TodoListModel>> get toDoListHistoryStream =>
      toDoListCompleteFetcher.stream;
  Stream<TotalToDoListByMonth> get totalToDolistByMonthStream =>
      totalToDolistByMonthFetcher.stream;
  Stream<EmpToDoListByMonth> get empToDolistByMonthStream =>
      empToDolistByMonthFetcher.stream;

  Future getToDoListNotComplete() async {
    toDoListNotComplete = await _repository.getToDoListNotCompleteLocal();
    toDoListNotCompleteFetcher.sink.add(toDoListNotComplete);
  }

  Future getToDoListComplete() async {
    toDoListComplete = await _repository.getToDoListCompletedLocal();
    toDoListComplete.sort((b, a) {
      if (a.important) {
        return 1;
      }
      return -1;
    });
    toDoListCompleteFetcher.sink.add(toDoListComplete);
  }

  Future getEmpToDoList(String nik, String month) async {
    List<TodoListModel> empToDoList =
        await _repository.getToDoListByNik(nik, month);
    empToDoList.sort((b, a) {
      if (a.important) {
        return 1;
      }
      return -1;
    });
    empToDoListFetcher.sink.add(empToDoList);
  }

  Future<bool> syncTodoList() async {
    try {
      List<TodoListModel> empToDoList = await _repository.syncToDoList();
      for (var e in empToDoList) {
        e.isUpload = true;
        await _repository.saveTodoList(e);
      }
      await getToDoListNotComplete();
      await getToDoListNotComplete();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future addTask(String task) async {
    TodoListModel data = TodoListModel();
    data.id = uuid.v4();
    data.task = task;
    data.nik = appData.user.nik;
    data.important = false;
    data.createdAt = DateTime.now();
    data.isUpload = false;
    data.index = toDoListNotComplete.length;

    toDoListNotComplete.add(data);
    toDoListNotCompleteFetcher.add(toDoListNotComplete);
    _repository.saveTodoList(data);
  }

  Future editTask(TodoListModel data) async {
    int idx = toDoListNotComplete.indexWhere((e) => e.id == data.id);
    if (idx >= 0) {
      toDoListNotComplete[idx] = data;
      toDoListNotCompleteFetcher.add(toDoListNotComplete);
      _repository.saveTodoList(data);
    }
  }

  removeTask(TodoListModel data) {
    _repository.deleteTodoList(data.id);
    toDoListNotComplete.removeWhere((e) => e.id == data.id);
    toDoListNotCompleteFetcher.sink.add(toDoListNotComplete);
  }

  Future<List<TodoListModel>> reIndexTask(List<TodoListModel> lsTask) async {
    for (var i = 0; i < lsTask.length; ++i) {
      lsTask[i].index = i;
    }
    return lsTask;
  }

  reOrderTask(List<TodoListModel> lsTask) async {
    List<TodoListModel> reOrderTask = await reIndexTask(lsTask);
    Future.wait(reOrderTask.map((e) async {
      await _repository.saveTodoList(e);
    }));
    toDoListNotComplete = reOrderTask;
    toDoListNotCompleteFetcher.sink.add(toDoListNotComplete);
  }

  completeTodoList(TodoListModel data) {
    data.completeAt = DateTime.now();
    _repository.saveTodoList(data);
    _repository.postCompleteTodoList(data);
    toDoListNotComplete.removeWhere((e) => e.id == data.id);
    toDoListNotCompleteFetcher.sink.add(toDoListNotComplete);
  }

  unCompleteTodoList(TodoListModel data) {
    data.completeAt = null;
    _repository.saveTodoList(data);
    toDoListNotComplete.add(data);
    toDoListNotCompleteFetcher.sink.add(toDoListNotComplete);
  }

  importantTask(TodoListModel data) {
    data.important = !data.important;
    toDoListNotComplete.sort((b, a) {
      if (a.important) {
        return 1;
      }
      return -1;
    });
    _repository.saveTodoList(data);
    toDoListNotCompleteFetcher.sink.add(toDoListNotComplete);
  }

  Future<bool> submitTask(List<TodoListModel> toDoList) async {
    ToDoListHeader data = ToDoListHeader();
    data.toDoList = toDoList;
    bool res = await _repository.postToDoList(data);
    if (res) {
      Future.wait(toDoListNotComplete.map((e) async {
        e.isUpload = true;
        await _repository.saveTodoList(e);
      }));

      toDoListNotCompleteFetcher.sink.add(toDoListNotComplete);
    }
    return res;
  }

  Future totalToDolistByMonth() async {
    TotalToDoListByMonth toDoList = await _repository.totalToDolistByMonth();
    totalToDolistByMonthFetcher.sink.add(toDoList);
  }

  Future empToDolistByMonth(String date) async {
    EmpToDoListByMonth toDoList = await _repository.empToDolistByMonth(date);
    empToDolistByMonthFetcher.sink.add(toDoList);
  }
}
