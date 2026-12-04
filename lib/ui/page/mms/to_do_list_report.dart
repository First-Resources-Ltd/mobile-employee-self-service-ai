import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/to_do_list_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/ui/page/mms/to_do_list_detail_report.dart';
import 'package:mobile_employee_self_service/model/to_do_list_model.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class ToDoListReport extends StatefulWidget {
  const ToDoListReport({Key key}) : super(key: key);

  @override
  _ToDoListReportState createState() => _ToDoListReportState();
}

class _ToDoListReportState extends State<ToDoListReport> {
  TodoListBloc bloc = TodoListBloc();

  @override
  void initState() {
    bloc.totalToDolistByMonth();
    super.initState();
  }

  selectedToDolistBar(String month) {
    String numberMonth;

    if (month == "January") {
      numberMonth = '01';
    } else if (month == "February") {
      numberMonth = '02';
    } else if (month == "March") {
      numberMonth = '03';
    } else if (month == "April") {
      numberMonth = '04';
    } else if (month == "May") {
      numberMonth = '05';
    } else if (month == "June") {
      numberMonth = '06';
    } else if (month == "July") {
      numberMonth = '07';
    } else if (month == "August") {
      numberMonth = '08';
    } else if (month == "September") {
      numberMonth = '09';
    } else if (month == "October") {
      numberMonth = '10';
    } else if (month == "November") {
      numberMonth = '11';
    } else {
      numberMonth = '12';
    }

    String date = '${DateFormat('yyyy').format(DateTime.now())}-$numberMonth';
    Navigator.push(
        context,
        AnimatedPageRoutes(
            ToDoListDetailReport(bloc: bloc, date: date, monthName: month)));
  }

  Widget toDoListBar(
          {TotalToDoListByMonthDetail data, int idx, double percent}) =>
      InkWell(
        onTap: () {
          selectedToDolistBar(data.month);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    data.month,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14 * appData.fontValue(),
                        letterSpacing: 1),
                  ),
                  Row(
                    children: [
                      Text(
                        '${data.totalTaskComplete}/${data.totalTask} Task',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14 * appData.fontValue(),
                            letterSpacing: 1),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              LinearPercentIndicator(
                animation: true,
                animationDuration: 1000,
                lineHeight: 20,
                percent: percent,
                barRadius: const Radius.circular(10),
                progressColor:
                    percent > 0.5 ? const Color(0xFF00CCFF) : Colors.red,
              ),
            ],
          ),
        ),
      );

  Widget progressToDoList(List<TotalToDoListByMonthDetail> data) =>
      MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: data.length,
          itemBuilder: (BuildContext context, int index) {
            return toDoListBar(
                data: data[index],
                idx: index,
                percent: data[index].totalTask == 0
                    ? 0
                    : (data[index].totalTaskComplete / data[index].totalTask)
                        .toDouble());
          },
        ),
      );

  Widget cardTotalTask(String urlIcon, int value) => Container(
        margin: const EdgeInsets.only(bottom: 20, top: 10, left: 5, right: 5),
        padding: const EdgeInsets.all(10),
        width: MediaQuery.of(context).size.width * 0.25,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(colors: [
            Color(0xFF28313b),
            Color(0xFF485461),
          ]),
          boxShadow: const [
            BoxShadow(
                color: Colors.white54, offset: Offset(3.0, 3.0), blurRadius: 5),
          ],
          color: const Color(0xFF2c3668),
        ),
        child: Column(
          children: [
            // Text(
            //   title,
            //   style: const TextStyle(
            //       color: Colors.amber,
            //       fontSize: 18,
            //       fontStyle: FontStyle.italic),
            // ),
            // const SizedBox(height: 15),
            Image.asset(
              urlIcon,
              width: 40,
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                      color: Colors.amber,
                      fontSize: 16 * appData.fontValue(),
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1),
                ),
                Text(
                  ' Task',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16 * appData.fontValue(),
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1),
                ),
              ],
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: globalDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Laporan Rencana Pekerjaan'),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(left: 15, right: 15),
                child: StreamBuilder<TotalToDoListByMonth>(
                    stream: bloc.totalToDolistByMonthStream,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              cardTotalTask('assets/icon/task.png',
                                  snapshot.data.totalTask),
                              cardTotalTask('assets/icon/complete.png',
                                  snapshot.data.totalComplete),
                              cardTotalTask('assets/icon/pending.png',
                                  snapshot.data.totalNotComplete)
                            ],
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                              child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: progressToDoList(
                                snapshot.data.totalToDoListDetail),
                          )),
                        ],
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
