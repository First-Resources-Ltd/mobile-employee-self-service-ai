import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/bloc/to_do_list_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:mobile_employee_self_service/ui/page/mms/employee_to_do_list_detail.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class ToDoListDetailReport extends StatefulWidget {
  const ToDoListDetailReport({Key key, this.date, this.bloc, this.monthName})
      : super(key: key);
  final String date;
  final TodoListBloc bloc;
  final String monthName;

  @override
  _ToDoListDetailReportState createState() => _ToDoListDetailReportState();
}

class _ToDoListDetailReportState extends State<ToDoListDetailReport> {
  @override
  void initState() {
    super.initState();
    widget.bloc.empToDolistByMonth(widget.date);
  }

  Widget empToDoList(EmpToDoListByMonthDetail data) => InkWell(
        onTap: () {
          Navigator.push(
              context,
              AnimatedPageRoutes(EmployeeToDoListDetail(
                  nik: data.empNik, name: data.empName, month: widget.date)));
        },
        child: Container(
            padding:
                const EdgeInsets.only(left: 15, right: 15, bottom: 5, top: 5),
            color: (data.totalTaskComplete / data.totalTask) > 0.5
                ? Colors.transparent
                : Colors.red.withOpacity(0.3),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.white),
                      color: Colors.transparent,
                      shape: BoxShape.circle,
                      image: DecorationImage(
                          image: NetworkImage(data.photoUrl),
                          fit: BoxFit.fill)),
                  // child: const Center(
                  //   child: Icon(Icons.person, color: Colors.white),
                  // ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.empName,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14 * appData.fontValue(),
                            letterSpacing: 1),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 15),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/icon/task.png',
                                  width: 25,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${data.totalTask}',
                                  style: TextStyle(
                                      color: Colors.amber,
                                      letterSpacing: 1,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                                Text(
                                  ' Task',
                                  style: TextStyle(
                                      color: Colors.white,
                                      letterSpacing: 1,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(right: 15),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/icon/complete.png',
                                  width: 25,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${data.totalTaskComplete}',
                                  style: TextStyle(
                                      color: Colors.amber,
                                      letterSpacing: 1,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                                Text(
                                  ' Task',
                                  style: TextStyle(
                                      color: Colors.white,
                                      letterSpacing: 1,
                                      fontSize: 13 * appData.fontValue()),
                                )
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(right: 15),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/icon/pending.png',
                                  width: 25,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${data.totalTask - data.totalTaskComplete}',
                                  style: TextStyle(
                                      color: Colors.amber,
                                      letterSpacing: 1,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                                Text(
                                  ' Task',
                                  style: TextStyle(
                                      color: Colors.white,
                                      letterSpacing: 1,
                                      fontSize: 13 * appData.fontValue()),
                                )
                              ],
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            )),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: globalDecoration,
        child: Column(
          children: [
            CustomAppBar(title: '${widget.monthName} Overview'),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: StreamBuilder<EmpToDoListByMonth>(
                    stream: widget.bloc.empToDolistByMonthStream,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return ListView.separated(
                        itemCount: snapshot.data.totalToDoListDetail.length,
                        separatorBuilder: (BuildContext context, int index) {
                          return Container(
                            margin: const EdgeInsets.only(left: 80),
                            child: const Divider(
                              color: Colors.white,
                            ),
                          );
                        },
                        itemBuilder: (BuildContext context, int index) {
                          return empToDoList(
                              snapshot.data.totalToDoListDetail[index]);
                        },
                      );
                    }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
