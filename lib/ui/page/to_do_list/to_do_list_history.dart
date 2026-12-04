import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/to_do_list_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class ToDoListHistory extends StatefulWidget {
  const ToDoListHistory({Key key}) : super(key: key);

  @override
  _ToDoListHistoryState createState() => _ToDoListHistoryState();
}

class _ToDoListHistoryState extends State<ToDoListHistory> {
  bool visibleAddButton = true;
  FocusNode myFocusNode;
  TodoListBloc bloc = TodoListBloc();
  String task = "";
  final GlobalKey<AnimatedListState> _listKey = GlobalKey();
  StreamSubscription<bool> keyboardSubscription;
  var keyboardVisibilityController = KeyboardVisibilityController();

  @override
  void initState() {
    bloc.getToDoListComplete();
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

  saveTask() {
    visibleAddButton = true;
    bloc.addTask(task);
    int insertIndex = 0;
    _listKey.currentState.insertItem(insertIndex);
    setState(() {});
  }

  Widget lsTaskWidget() => StreamBuilder<List<TodoListModel>>(
      stream: bloc.toDoListHistoryStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container();
        }
        return AnimatedList(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          key: _listKey,
          initialItemCount: snapshot.data.length,
          itemBuilder: (context, index, animation) {
            return ListTaskWidget(
              animation: animation,
              item: snapshot.data[index],
            );
          },
        );
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Rencana Pekerjaan Selesai'),
            Expanded(child: SingleChildScrollView(child: lsTaskWidget())),
          ],
        ),
      ),
    );
  }
}

class ListTaskWidget extends StatefulWidget {
  final TodoListModel item;
  final Animation<double> animation;

  const ListTaskWidget({Key key, this.item, this.animation}) : super(key: key);

  @override
  State<ListTaskWidget> createState() => _ListTaskWidgetState();
}

class _ListTaskWidgetState extends State<ListTaskWidget> {
  Widget taskWidget(TodoListModel data) => SizeTransition(
        sizeFactor: widget.animation,
        child: Container(
          margin: const EdgeInsets.only(left: 10, right: 10, bottom: 5),
          // padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            leading: Container(
              margin: const EdgeInsets.only(right: 15),
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black)),
            ),
            title: Transform.translate(
              offset: const Offset(-25, 0),
              child: Text(
                data.task,
                style: TextStyle(
                    decoration: data.completeAt == null
                        ? TextDecoration.none
                        : TextDecoration.lineThrough,
                    fontSize: 13 * appData.fontValue()),
              ),
            ),
            subtitle: Transform.translate(
              offset: const Offset(-25, 0),
              child: Text(
                '${DateFormat('dd MMM yyyy').format(data.completeAt)} / ${DateFormat('dd MMM yyyy').format(data.completeAt)}',
                style: TextStyle(
                    color: Colors.blue, fontSize: 13 * appData.fontValue()),
              ),
            ),
            trailing: IconButton(
                onPressed: () {
                  setState(() {
                    widget.item.important = true;
                  });
                },
                icon: widget.item.important ?? false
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
