import 'dart:async';
import 'dart:ui';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:implicitly_animated_reorderable_list/transitions.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/to_do_list_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:mobile_employee_self_service/ui/page/to_do_list/to_do_list_history.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:implicitly_animated_reorderable_list/implicitly_animated_reorderable_list.dart';

class ToDoList extends StatefulWidget {
  const ToDoList({Key key}) : super(key: key);

  @override
  _ToDoListState createState() => _ToDoListState();
}

class _ToDoListState extends State<ToDoList> {
  bool visibleAddButton = true;
  FocusNode myFocusNode;
  TodoListBloc bloc = TodoListBloc();
  String task = "";
  StreamSubscription<bool> keyboardSubscription;
  var keyboardVisibilityController = KeyboardVisibilityController();
  TodoListModel selectedTask;
  TextEditingController taskController = TextEditingController();

  @override
  void initState() {
    bloc.getToDoListNotComplete();
    super.initState();
    myFocusNode = FocusNode();
    keyboardSubscription =
        keyboardVisibilityController.onChange.listen((bool visible) {
      if (!visible) {
        visibleAddButton = true;
      }
    });
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  addTask() {
    myFocusNode.requestFocus();
    setState(() {
      visibleAddButton = false;
    });
  }

  editTask(TodoListModel data) {
    selectedTask = data;
    taskController.text = data.task;
    myFocusNode.requestFocus();
    setState(() {
      visibleAddButton = false;
    });
  }

  saveTask() async {
    if (selectedTask == null) {
      visibleAddButton = true;
      await bloc.addTask(task);
      taskController.clear();
    } else {
      visibleAddButton = true;
      selectedTask.task = task;
      await bloc.editTask(selectedTask);
      selectedTask = null;
      taskController.clear();
    }
    setState(() {});
  }

  void removeItem(TodoListModel selectedData, int index,
      {bool complete = false}) async {
    if (!complete) {
      await bloc.removeTask(selectedData);
    } else {
      bloc.completeTodoList(selectedData);
    }
  }

  void importantItem(TodoListModel selectedData, int index) async {
    await bloc.importantTask(selectedData);
  }

  lsTaskWidget() => StreamBuilder<List<TodoListModel>>(
      stream: bloc.toDoListNotCompleteStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container();
        }
        if (snapshot.data.isEmpty) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: const Center(
              child: Text(
                'Tidak ada tugas',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        } else {
          return ImplicitlyAnimatedReorderableList<TodoListModel>(
            items: snapshot.data,
            areItemsTheSame: (oldItem, newItem) => oldItem.id == newItem.id,
            onReorderFinished: (item, from, to, newItems) {
              if (from != to) {
                setState(() {
                  snapshot.data
                    ..clear()
                    ..addAll(newItems);
                  bloc.reOrderTask(newItems);
                });
              }
            },
            itemBuilder: (context, itemAnimation, item, index) {
              // Each item must be wrapped in a Reorderable widget.
              return Reorderable(
                // Each item must have an unique key.
                key: ValueKey(item),
                builder: (context, dragAnimation, inDrag) {
                  final t = dragAnimation.value;
                  final elevation = lerpDouble(0, 8, t);
                  final color = Color.lerp(
                      Colors.white, Colors.white.withOpacity(0.8), t);
                  if (snapshot.data.length == index) {
                    return Container();
                  }
                  return SizeFadeTransition(
                    sizeFraction: 0.7,
                    curve: Curves.easeInOut,
                    animation: itemAnimation,
                    child: Handle(
                      delay: const Duration(milliseconds: 100),
                      child: Material(
                          color: color,
                          elevation: elevation,
                          type: MaterialType.transparency,
                          child: ListTaskWidget(
                            // animation: animation,
                            item: snapshot.data[index],
                            onRemove: () {
                              removeItem(snapshot.data[index], index);
                            },
                            onEdit: () {
                              editTask(snapshot.data[index]);
                            },
                            onComplete: () {
                              removeItem(snapshot.data[index], index,
                                  complete: true);
                            },
                            onImportant: () {
                              importantItem(snapshot.data[index], index);
                            },
                          )),
                    ),
                  );
                },
              );
            },
            // // Since version 0.2.0 you can also display a widget
            // // before the reorderable items...
            // header: Container(
            //   height: 200,
            //   color: Colors.red,
            // ),
            // // ...and after. Note that this feature - as the list itself - is still in beta!
            // footer: Container(
            //   height: 200,
            //   color: Colors.green,
            // ),
            // If you want to use headers or footers, you should set shrinkWrap to true
            shrinkWrap: true,
          );
        }
      });

  Widget addTaskWidget() => Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        color: Colors.white,
        child: Row(
          children: [
            Container(
              margin: const EdgeInsets.only(right: 15),
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black)),
            ),
            Expanded(
              child: TextField(
                controller: taskController,
                onChanged: (val) {
                  task = val;
                  setState(() {});
                },
                onSubmitted: (val) {
                  saveTask();
                },
                focusNode: myFocusNode,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Task Baru',
                  hintStyle: const TextStyle(color: Colors.grey),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: () {
                if (task != "") {
                  saveTask();
                }
              },
              child: Container(
                margin: const EdgeInsets.only(left: 15),
                height: 25,
                width: 25,
                decoration: BoxDecoration(
                    color: task == "" ? Colors.grey : Colors.blue,
                    borderRadius: const BorderRadius.all(Radius.circular(5))),
                child: const Icon(
                  Icons.arrow_upward,
                  color: Colors.white,
                ),
              ),
            )
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  height: MediaQuery.of(context).size.height * 0.1,
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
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
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Rencana Pekerjaan',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.INFO,
                                animType: AnimType.BOTTOMSLIDE,
                                title: 'Sinkronisasi',
                                desc: 'Apakah Anda yakin untuk menyinkronkan ?',
                                btnCancelOnPress: () {},
                                btnOkColor: kPrimaryColor,
                                btnOkOnPress: () async {
                                  bool success = await showDialog(
                                      context: context,
                                      builder: (context) =>
                                          FutureProgressDialog(
                                            bloc.syncTodoList(),
                                            message: const Text(
                                              'Silahkan tunggu ...',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ));

                                  if (success) {
                                    await AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.SUCCES,
                                      animType: AnimType.BOTTOMSLIDE,
                                      title: 'Informasi',
                                      desc: 'Berhasil sinkron',
                                      btnOkColor: kPrimaryColor,
                                      btnOkOnPress: () {},
                                    ).show();
                                  } else {
                                    await AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.ERROR,
                                      animType: AnimType.BOTTOMSLIDE,
                                      title: 'Informasi',
                                      desc: 'Gagal sinkron',
                                      btnOkColor: kPrimaryColor,
                                      btnOkOnPress: () {},
                                    ).show();
                                  }
                                },
                              ).show();
                            },
                            child: const Icon(
                              Icons.sync,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    AnimatedPageRoutes(
                                        const ToDoListHistory()));
                              },
                              icon: const Icon(
                                Icons.history,
                                color: Colors.white,
                              )),
                        ],
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      lsTaskWidget(),
                      StreamBuilder<List<TodoListModel>>(
                          stream: bloc.toDoListNotCompleteFetcher,
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return Container();
                            }
                            if (snapshot.data.isEmpty) {
                              return Container();
                            }
                            List<TodoListModel> unSubmitted = snapshot.data
                                .where((e) => !e.isUpload)
                                .toList();
                            if (unSubmitted.isEmpty) {
                              return Container();
                            }
                            return InkWell(
                              onTap: () async {
                                bool successSave = await showDialog(
                                  context: context,
                                  builder: (context) => FutureProgressDialog(
                                      bloc.submitTask(unSubmitted)),
                                );
                                if (successSave) {
                                  AwesomeDialog(
                                    context: context,
                                    dialogType: DialogType.SUCCES,
                                    animType: AnimType.BOTTOMSLIDE,
                                    title: 'Informasi',
                                    desc: 'Sukses simpan tugas',
                                    btnOkColor: kPrimaryColor,
                                    btnOkOnPress: () {},
                                  ).show();
                                } else {
                                  AwesomeDialog(
                                    context: context,
                                    dialogType: DialogType.ERROR,
                                    animType: AnimType.BOTTOMSLIDE,
                                    title: 'Informasi',
                                    desc: 'Gagal simpan tugas',
                                    btnOkColor: kPrimaryColor,
                                    btnOkOnPress: () {},
                                  ).show();
                                }
                              },
                              child: Container(
                                margin:
                                    const EdgeInsets.fromLTRB(30, 20, 30, 30),
                                padding:
                                    const EdgeInsets.only(top: 15, bottom: 15),
                                decoration: const BoxDecoration(
                                    color: Colors.cyan,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20))),
                                child: const Center(
                                  child: Text(
                                    'SIMPAN',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 20),
                                  ),
                                ),
                              ),
                            );
                          }),
                    ],
                  ),
                ),
              ],
            ),
            if (!visibleAddButton)
              Positioned(bottom: 0, child: addTaskWidget()),
          ],
        ),
      ),
      floatingActionButton: visibleAddButton
          ? FloatingActionButton.extended(
              onPressed: () {
                addTask();
              },
              label: const Text(
                'Tugas Baru',
                style: TextStyle(color: Colors.white),
              ),
              icon: const Icon(
                Icons.add,
                color: Colors.white,
              ),
              backgroundColor: Colors.blue,
            )
          : Container(),
    );
  }
}

class ListTaskWidget extends StatefulWidget {
  final TodoListModel item;
  final VoidCallback onRemove;
  final VoidCallback onEdit;
  final VoidCallback onComplete;
  final VoidCallback onImportant;

  const ListTaskWidget(
      {Key key,
      this.item,
      this.onRemove,
      this.onEdit,
      this.onComplete,
      this.onImportant})
      : super(key: key);

  @override
  State<ListTaskWidget> createState() => _ListTaskWidgetState();
}

class _ListTaskWidgetState extends State<ListTaskWidget> {
  Widget taskWidget(TodoListModel data) => Slidable(
        key: const ValueKey(0),
        startActionPane: ActionPane(
          motion: const ScrollMotion(),
          // dismissible: DismissiblePane(onDismissed: () {
          //   print('dismiss');
          // }),
          children: [
            SlidableAction(
              backgroundColor: !data.isUpload ? Colors.amber : Colors.grey,
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Ubah',
              onPressed: (BuildContext context) {
                if (!data.isUpload) {
                  widget.onEdit();
                }
              },
            ),
            SlidableAction(
              backgroundColor:
                  !data.isUpload ? const Color(0xFFFE4A49) : Colors.grey,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Hapus',
              onPressed: (BuildContext context) {
                if (!data.isUpload) {
                  widget.onRemove();
                }
              },
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              backgroundColor: data.isUpload ? Colors.green : Colors.grey,
              foregroundColor: Colors.white,
              icon: Icons.done,
              label: 'Selesai',
              onPressed: (BuildContext context) {
                if (data.isUpload) {
                  widget.onComplete();
                }
              },
            )
          ],
        ),
        child: Container(
          margin: const EdgeInsets.only(left: 10, right: 10, bottom: 5),
          // padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: data.isUpload ?? false ? Colors.green[100] : Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.black54,
              radius: 12,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                radius: 10,
              ),
            ),
            title: Transform.translate(
              offset: const Offset(-25, 0),
              child: Text(data.task),
            ),
            subtitle: Transform.translate(
              offset: const Offset(-25, 0),
              child: Text(DateFormat('dd MMM yyyy').format(data.createdAt)),
            ),
            trailing: IconButton(
                onPressed: () {
                  widget.onImportant();
                },
                icon: data.important ?? false
                    ? Icon(
                        Icons.star,
                        color: kPrimaryColor,
                      )
                    : const Icon(Icons.star_border_outlined)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return taskWidget(widget.item);
  }
}
