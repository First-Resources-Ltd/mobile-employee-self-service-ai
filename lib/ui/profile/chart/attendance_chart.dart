import 'package:flip_card/flip_card_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/attendance_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';
import 'package:mobile_employee_self_service/ui/profile/chart/spline_chart_attendance.dart';
import 'package:mobile_employee_self_service/widget/neumorphic_bar_2.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';
import 'package:flip_card/flip_card.dart';

class AttendanceChart extends StatefulWidget {
  const AttendanceChart({Key key, this.bloc}) : super(key: key);
  final AttendanceBloc bloc;

  @override
  _AttendanceChartState createState() => _AttendanceChartState();
}

class _AttendanceChartState extends State<AttendanceChart> {
  FlipCardController _controller;
  bool showWeekly = true;
  bool showDailyAttendance = false;

  @override
  void initState() {
    super.initState();
    _controller = FlipCardController();
  }

  Widget centerWidget({double value, String text, String title}) =>
      LiquidCircularProgressIndicator(
        value: value, // Defaults to 0.5.
        valueColor: const AlwaysStoppedAnimation(
            attendColor), // Defaults to the current Theme's accentColor.
        backgroundColor:
            Colors.white, // Defaults to the current Theme's backgroundColor.
        borderColor: Colors.white,
        borderWidth: 1.0,
        direction: Axis
            .vertical, // The direction the liquid moves (Axis.vertical = bottom to top, Axis.horizontal = left to right). Defaults to Axis.vertical.
        center: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: 2,
              style: TextStyle(
                fontSize: 15 * appData.fontValue(),
              ),
            ),
            Text(
              text,
              maxLines: 2,
              style: TextStyle(
                  fontSize: 15 * appData.fontValue(),
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );

  Widget cardChildWeekly(DailyAttendance today) {
    String todayCheckIn;
    String todayCheckOut;
    if (today.details != null) {
      List<AttendanceDetails> lsHadir = today.details
          .where((e) => e.status.toLowerCase() == "hadir")
          .toList();

      if (lsHadir.isNotEmpty) {
        lsHadir.sort((a, b) => a.startTime.compareTo(b.startTime));
        todayCheckIn = lsHadir.first.startTime;
        todayCheckOut = lsHadir.last.endTime;
      }
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kehadiran',
          style: TextStyle(
              fontSize: 16 * appData.fontValue(), color: Colors.white),
        ),
        Text(
          '${DateFormat('dd MMM yyyy').format(appData.getFirstWeek(DateTime.now()))} - ${DateFormat('dd MMM yyyy').format(appData.getLastWeek(DateTime.now()))}',
          style:
              TextStyle(fontSize: 13 * appData.fontValue(), color: Colors.cyan),
        ),
        const Divider(
          color: Colors.white,
        ),
        Text(
          'Hari Ini, ${DateFormat('dd MMM yyy').format(DateTime.now())}',
          style:
              TextStyle(fontSize: 13 * appData.fontValue(), color: Colors.cyan),
        ),
        Row(
          children: [
            Column(
              children: [
                Text(
                  'Jam Masuk',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                Text(
                  today == null
                      ? '--:--'
                      : todayCheckIn == null
                          ? '--:--'
                          : todayCheckIn.substring(0, 5),
                  style: TextStyle(
                      fontSize: 18 * appData.fontValue(),
                      fontWeight: FontWeight.bold,
                      color: attendColor),
                )
              ],
            ),
            const SizedBox(
              width: 15,
            ),
            Column(
              children: [
                Text(
                  'Jam Keluar',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                Text(
                  today == null
                      ? '--:--'
                      : todayCheckOut == null
                          ? '--:--'
                          : todayCheckOut.substring(0, 5),
                  style: TextStyle(
                      fontSize: 18 * appData.fontValue(),
                      fontWeight: FontWeight.bold,
                      color: attendColor),
                )
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget totalWeeklyWidget(int weeklyHour) => Align(
        alignment: Alignment.centerRight,
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color.fromARGB(255, 29, 41, 90),
          ),
          child: CircularPercentIndicator(
            animation: true,
            animationDuration: 1200,
            radius: MediaQuery.of(context).size.width * 0.2,
            lineWidth: 10.0,
            percent: (weeklyHour / 45) > 1 ? 1 : (weeklyHour / 45),
            center: Padding(
              padding: const EdgeInsets.all(15.0),
              child: centerWidget(
                  value: (weeklyHour / 45) > 1 ? 1 : (weeklyHour / 45),
                  text: "$weeklyHour Jam",
                  title: 'Minggu Ini'),
            ),
            backgroundColor: Colors.white,
            progressColor: attendColor,
            circularStrokeCap: CircularStrokeCap.round,
          ),
        ),
      );

  Widget totalDailyWidget(int todayhour) => Align(
        alignment: Alignment.centerRight,
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
          ),
          child: CircularPercentIndicator(
            animation: true,
            animationDuration: 1200,
            radius: MediaQuery.of(context).size.width * 0.2,
            lineWidth: 10.0,
            percent: (todayhour / 9) > 1 ? 1 : (todayhour / 9),
            center: Padding(
              padding: const EdgeInsets.all(15.0),
              child: centerWidget(
                  value: (todayhour / 9) > 1 ? 1 : (todayhour / 9),
                  text: "$todayhour Jam",
                  title: 'Hari Ini'),
            ),
            backgroundColor: Colors.white,
            progressColor: attendColor,
            circularStrokeCap: CircularStrokeCap.round,
          ),
        ),
      );

  Widget attendOverviewCard(
          DailyAttendance today, int weeklyHour, int todayHour) =>
      SizedBox(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.75,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(colors: [
                    Color(0xFF28313b),
                    Color(0xFF485461),
                  ]),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.white54,
                        offset: Offset(3.0, 3.0),
                        blurRadius: 5),
                  ],
                  color: const Color(0xFF2c3668),
                ),
                child: cardChildWeekly(today),
              ),
            ),
            FlipCard(
              controller: _controller,
              onFlipDone: (bool value) {
                setState(() {
                  showWeekly = !value;
                });
              },
              fill: Fill
                  .fillBack, // Fill the back side of the card to make in the same size as the front.
              direction: FlipDirection.HORIZONTAL,
              front: totalWeeklyWidget(weeklyHour),
              back: totalDailyWidget(todayHour),
            ),
          ],
        ),
      );

  Widget legend(String text, Color color) => Container(
        padding: const EdgeInsets.only(right: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: TextStyle(
                  color: Colors.white, fontSize: 11 * appData.fontValue()),
            ),
            const SizedBox(
              width: 5,
            ),
            CircleAvatar(
              backgroundColor: color,
              radius: 5,
            ),
          ],
        ),
      );

  Widget legendBar() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.only(bottom: 10, top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    legend('Hadir', attendColor),
                    legend('Tugas Luar', workOutsideColor),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    legend('Telat', lateColor),
                    legend('Off', offColor),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    legend('Tidak Hadir', absentColor),
                    legend('Libur', holidayColor),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    legend('Dinas', bTripColor),
                  ],
                )
              ],
            )),
      );

  Widget attendanceMonthHeader() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: () {
              if (showDailyAttendance) showDailyAttendance = false;
              setState(() {});
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              child: Text('Jam',
                  style: TextStyle(
                      color: showDailyAttendance ? Colors.grey : Colors.white,
                      fontSize: 15 * appData.fontValue(),
                      letterSpacing: 1)),
              decoration: BoxDecoration(
                  border: Border(
                      bottom: BorderSide(
                          color: showDailyAttendance
                              ? Colors.transparent
                              : Colors.white))),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () {
              if (!showDailyAttendance) showDailyAttendance = true;
              setState(() {});
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              child: Text('Hari',
                  style: TextStyle(
                      color: showDailyAttendance ? Colors.white : Colors.grey,
                      fontSize: 15 * appData.fontValue(),
                      letterSpacing: 1)),
              decoration: BoxDecoration(
                  border: Border(
                      bottom: BorderSide(
                          color: showDailyAttendance
                              ? Colors.white
                              : Colors.transparent))),
            ),
          )
        ],
      );

  Widget attendanceMonthChart(List<MonthlyAttendance> data) => Container(
        margin: const EdgeInsets.only(bottom: 20, top: 10),
        padding: const EdgeInsets.all(10),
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
        child: data == null
            ? const SizedBox(
                height: 300,
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                children: [
                  attendanceMonthHeader(),
                  if (!showDailyAttendance)
                    SPLineChartAttendance(
                      data: data,
                    ),
                  if (showDailyAttendance)
                    SPLineChartAttendanceDay(
                      data: data,
                    ),
                ],
              ),
      );

  Color checkColor(String status) {
    if (status.toLowerCase() == "present") {
      return attendColor;
    } else if (status.toLowerCase() == "business trip") {
      return bTripColor;
    } else if (status.toLowerCase() == "leave") {
      return offColor;
    } else if (status.toLowerCase() == "holiday") {
      return holidayColor;
    } else if (status.toLowerCase() == "work outside") {
      return workOutsideColor;
    } else {
      return absentColor;
    }
  }

  int diferentTime(TimeOfDay time1, TimeOfDay time2) {
    int t1 = (time1.hour * 60 + time1.minute);
    int t2 = (time2.hour * 60 + time2.minute);
    int dif = t2 - t1;
    return dif;
  }

  Widget title(String text) => SizedBox(
        height: 15,
        child: Text(
          text,
          style: TextStyle(
              color: Colors.blueGrey[300], fontSize: 13 * appData.fontValue()),
        ),
      );

  Widget titleNoCheckOut() => InkWell(
        onTap: () {
          Fluttertoast.showToast(
              msg: 'you are not clocked out, please contact HRD');
        },
        child: const SizedBox(
          height: 15,
          width: 15,
          child: Center(
            child: Icon(
              CupertinoIcons.info,
              color: Colors.yellow,
              size: 15,
            ),
          ),
        ),
      );

  Widget attendanceBar(DailyAttendance data) {
    List<CustomValueBarChart> chartData = [];
    double totalValueBar = 0;
    for (var x in data.details) {
      totalValueBar += x.percentageTime;
    }
    if (totalValueBar < 9) {
      totalValueBar = 9;
    }
    for (var x in data.details) {
      double valueTime = x.percentageTime / totalValueBar;
      chartData.add(CustomValueBarChart(
          desc: x.status, value: valueTime, color: x.color, detail: x));
    }
    return NeumorphicBar2(
      width: 150,
      chartData: chartData,
      textFooter: DateFormat('EEE').format(DateTime.parse(data.date)),
      title: Text(
        data.details.isEmpty ? '~' : '${data.totalWorkingHour} jam',
        style:
            TextStyle(color: Colors.white, fontSize: 13 * appData.fontValue()),
      ),
    );
  }

  Widget weeklyAttendance(List<DailyAttendance> data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kehadiran Saya',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18 * appData.fontValue(),
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (data == null)
            const SizedBox(
              height: 380,
              child: Center(child: CircularProgressIndicator()),
            ),
          if (data != null)
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                    data.length, (index) => attendanceBar(data[index]))),
          legendBar(),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamBuilder<List<DailyAttendance>>(
            stream: widget.bloc.dailyAttendanceStream,
            builder: (context, snapshot) {
              return weeklyAttendance(snapshot.data);
            }),
        StreamBuilder<List<DailyAttendance>>(
            stream: widget.bloc.dailyAttendanceStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container();
              }
              int weeklyHour = 0;

              for (var x in snapshot.data) {
                weeklyHour += x.totalWorkingHour;
              }

              // int todayHour = 0;
              // for (var e in snapshot.data) {
              //   if (e.checkIn != null) {
              //     String now = DateFormat('yyyy-MM-dd').format(DateTime.now());
              //     if (now != e.date && e.checkOut == null) {
              //       // do nothing
              //     } else {
              //       DateTime dateTime1 = DateFormat("HH:mm").parse(e.checkIn);
              //       TimeOfDay checkIn = TimeOfDay.fromDateTime(dateTime1);

              //       DateTime dateTime2 = DateFormat("HH:mm").parse(e.checkOut ??
              //           '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}');
              //       TimeOfDay checkOut = TimeOfDay.fromDateTime(dateTime2);

              //       int value = (diferentTime(checkIn, checkOut) / 60).round();
              //       weeklyHour += value;
              //     }
              //   }
              // }
              DailyAttendance today = snapshot.data.firstWhere(
                  (e) =>
                      e.date == DateFormat('yyyy-MM-dd').format(DateTime.now()),
                  orElse: () => DailyAttendance());
              // // DailyAttendance today
              // if (today != null) {
              //   if (today.checkIn != null) {
              //     DateTime dateTime1 = DateFormat("HH:mm").parse(today.checkIn);
              //     TimeOfDay checkIn = TimeOfDay.fromDateTime(dateTime1);

              //     DateTime dateTime2 = DateFormat("HH:mm").parse(today
              //             .checkOut ??
              //         '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}');
              //     TimeOfDay checkOut = TimeOfDay.fromDateTime(dateTime2);

              //     int value = (diferentTime(checkIn, checkOut) / 60).round();
              //     todayHour = value;
              //   }
              // }
              return attendOverviewCard(
                  today, weeklyHour, today.totalWorkingHour);
            }),
        const SizedBox(height: 10),
        Text(
          'Kehadiran Bulanan',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18 * appData.fontValue(),
              fontWeight: FontWeight.bold),
        ),
        StreamBuilder<List<MonthlyAttendance>>(
            stream: widget.bloc.monthlyAttendanceFetcher,
            builder: (context, snapshot) {
              return attendanceMonthChart(snapshot.data);
            }),
      ],
    );
  }
}
