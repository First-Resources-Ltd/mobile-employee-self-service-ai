import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/to_do_list_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class EmployeeToDoListDetail extends StatefulWidget {
  const EmployeeToDoListDetail({Key key, this.nik, this.name, this.month})
      : super(key: key);
  final String nik;
  final String name;
  final String month;

  @override
  _EmployeeToDoListDetailState createState() => _EmployeeToDoListDetailState();
}

class _EmployeeToDoListDetailState extends State<EmployeeToDoListDetail> {
  TodoListBloc bloc = TodoListBloc();

  @override
  void initState() {
    bloc.getEmpToDoList(widget.nik, widget.month);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  lsTaskWidget() => StreamBuilder<List<TodoListModel>>(
      stream: bloc.empToDoListStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container();
        }
        if (snapshot.data.isEmpty) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Center(
              child: Text(
                'Tidak ada Task',
                style: TextStyle(
                    color: Colors.white, fontSize: 13 * appData.fontValue()),
              ),
            ),
          );
        } else {
          return ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: snapshot.data.length,
            itemBuilder: (BuildContext context, int index) {
              return ListTaskWidget(
                // animation: animation,
                item: snapshot.data[index], idx: index,
              );
            },
          );
        }
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            CustomAppBar(title: widget.name),
            Expanded(
                child: SingleChildScrollView(
              child: lsTaskWidget(),
            )),
          ],
        ),
      ),
    );
  }
}

class ListTaskWidget extends StatefulWidget {
  final TodoListModel item;
  final int idx;

  const ListTaskWidget({Key key, this.item, this.idx}) : super(key: key);

  @override
  State<ListTaskWidget> createState() => _ListTaskWidgetState();
}

class _ListTaskWidgetState extends State<ListTaskWidget> {
  Widget taskWidget(TodoListModel data, int idx) => Container(
        margin: const EdgeInsets.only(left: 10, right: 10, bottom: 5),
        // padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: data.isUpload ?? false ? Colors.green[100] : Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: ListTile(
          leading: Transform.translate(
            offset: const Offset(-5, 0),
            child: SizedBox(
                height: 30,
                width: 30,
                child: Center(
                    child: Text(
                  '${idx + 1}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15 * appData.fontValue()),
                ))),
          ),
          title: Transform.translate(
            offset: const Offset(-25, 0),
            child: Text(
              data.task,
              style: TextStyle(fontSize: 13 * appData.fontValue()),
            ),
          ),
          subtitle: Transform.translate(
            offset: const Offset(-25, 0),
            child: Row(
              children: [
                Text(
                  DateFormat('dd MMM yyyy').format(data.createdAt),
                  style: TextStyle(fontSize: 13 * appData.fontValue()),
                ),
                if (data.completeAt == null)
                  Text('  On Progress',
                      style: TextStyle(
                          color: Colors.red,
                          fontSize: 13 * appData.fontValue())),
                if (data.completeAt != null)
                  Text('  Complete',
                      style: TextStyle(
                          color: Colors.green,
                          fontSize: 13 * appData.fontValue()))
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return taskWidget(widget.item, widget.idx);
  }
}
