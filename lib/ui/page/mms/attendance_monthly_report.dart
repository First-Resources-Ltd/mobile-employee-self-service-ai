import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/bloc/attendance_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';
import 'package:mobile_employee_self_service/widget/neumorphic_bar.dart';
import 'package:mobile_employee_self_service/widget/neuporphic_bar_day.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class AttendanceMonthlyReport extends StatefulWidget {
  const AttendanceMonthlyReport({Key key}) : super(key: key);

  @override
  _AttendanceMonthlyReportState createState() =>
      _AttendanceMonthlyReportState();
}

class _AttendanceMonthlyReportState extends State<AttendanceMonthlyReport> {
  AttendanceBloc bloc = AttendanceBloc();
  List<Color> color = [];
  LinearGradient gradientColors;
  LinearGradient gradientColors2;
  int totalHourEmployeeByMonth = 2000;
  bool showDailyAttendance = false;

  @override
  void initState() {
    super.initState();
    bloc.monthlyAttendanceEmployee();
    gradientColors = LinearGradient(colors: [
      attendColor.withOpacity(0.9),
      attendColor.withOpacity(0.2),
      attendColor.withOpacity(0.08)
    ], begin: Alignment.topCenter, end: Alignment.bottomCenter);

    gradientColors2 = LinearGradient(colors: [
      lateColor.withOpacity(0.9),
      lateColor.withOpacity(0),
      lateColor.withOpacity(0)
    ], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  }

  double valueHourBar(MonthlyAttendanceDetailEmployee data, int totalEmp) {
    if (data.totalHourAttend == 0) {
      return 0;
    } else {
      double value = data.totalHourAttend.toDouble();
      double maxValue = (totalEmp * 9 * 20).toDouble();
      return value / maxValue > 1 ? 1 : value / maxValue;
    }
  }

  double valueDayBar(MonthlyAttendanceDetailEmployee data, int totalEmp) {
    if (data.totalDayAttend == 0) {
      return 0;
    } else {
      double value = data.totalDayAttend.toDouble();
      double maxValue = (totalEmp * 20).toDouble();
      return value / maxValue > 1 ? 1 : value / maxValue;
    }
  }

  Widget attendanceHourBar(
          MonthlyAttendanceDetailEmployee data, int totalEmp) =>
      Container(
        padding: const EdgeInsets.only(left: 5, right: 5),
        child: NeumorphicBar(
          width: 150,
          height: 350,
          value: valueHourBar(data, totalEmp),
          value2: 0,
          text: data.month,
          title: Text(
            '${data.totalHourAttend} j',
            style: TextStyle(
                color: Colors.blueGrey[300],
                fontSize: 13 * appData.fontValue()),
          ),
          color: attendColor,
        ),
      );

  Widget attendanceDayBar(MonthlyAttendanceDetailEmployee data, int totalEmp) =>
      Container(
        padding: const EdgeInsets.only(left: 5, right: 5),
        child: NewmorphicBarday(
          width: 150,
          height: 350,
          value: valueDayBar(data, totalEmp),
          value2: 0,
          text: data.month,
          title: '${data.totalDayAttend} h',
          color: attendColor,
        ),
      );

  Widget workHourChart(MonthlyAttendanceEmployee data) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
                data.employeeAttendance.length,
                (index) => attendanceHourBar(
                    data.employeeAttendance[index], data.totalEmployee))),
      );

  Widget workDayChart(MonthlyAttendanceEmployee data) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
                data.employeeAttendance.length,
                (index) => attendanceDayBar(
                    data.employeeAttendance[index], data.totalEmployee))),
      );

  Widget attendVsAbsentChart(
          List<ChartData> chartData, List<ChartData> chartData2) =>
      SfCartesianChart(
          title: ChartTitle(
              text: 'Hadir vs Tidak Hadir',
              alignment: ChartAlignment.center,
              textStyle: const TextStyle(
                color: Colors.amber,
                fontStyle: FontStyle.italic,
                fontSize: 14,
              )),
          legend: Legend(
              isVisible: true,
              position: LegendPosition.bottom,
              overflowMode: LegendItemOverflowMode.wrap,
              textStyle: const TextStyle(color: Colors.white)),
          plotAreaBorderWidth: 0,
          primaryXAxis: CategoryAxis(
              labelStyle: const TextStyle(color: Colors.white),
              axisLine: const AxisLine(color: Color(0xff3b4162), width: 1),
              majorGridLines:
                  const MajorGridLines(color: Colors.transparent, width: 1),
              majorTickLines: const MajorTickLines(size: 0),
              //  labelAlignment:LabelAlignment.start
              labelPlacement: LabelPlacement.onTicks),
          primaryYAxis: NumericAxis(
            title: AxisTitle(
                text: 'Total (Person)',
                textStyle: const TextStyle(color: Colors.white)),
            labelStyle: const TextStyle(color: Colors.white),
            //Customize the axis line.
            axisLine: const AxisLine(color: Color(0xff3b4162), width: 0),
            majorGridLines:
                const MajorGridLines(color: Colors.transparent, width: 1),
            majorTickLines: const MajorTickLines(size: 0),
          ),
          series: <ChartSeries>[
            SplineAreaSeries<ChartData, String>(
                name: 'Attend',
                markerSettings: const MarkerSettings(
                    isVisible: true, borderColor: attendColor),
                color: attendColor,
                opacity: 0.5,
                dataSource: chartData,
                gradient: gradientColors,
                borderColor: attendColor,
                splineType: SplineType.monotonic,
                cardinalSplineTension: 0.5,
                borderWidth: 1.5,
                xValueMapper: (ChartData sales, _) => sales.x,
                yValueMapper: (ChartData sales, _) => sales.y,
                dataLabelSettings: const DataLabelSettings(
                  textStyle: TextStyle(color: Colors.white, fontSize: 8),
                  isVisible: true,
                  labelAlignment: ChartDataLabelAlignment.top,
                  angle: 2,
                  opacity: 0.2,
                  useSeriesColor: true,
                )),
            SplineAreaSeries<ChartData, String>(
                markerSettings: const MarkerSettings(
                    isVisible: true, borderColor: lateColor),
                name: 'Absent',
                color: lateColor,
                opacity: 0.5,
                dataSource: chartData2,
                gradient: gradientColors2,
                borderColor: lateColor,
                splineType: SplineType.monotonic,
                cardinalSplineTension: 0.5,
                borderWidth: 1.5,
                xValueMapper: (ChartData sales, _) => sales.x,
                yValueMapper: (ChartData sales, _) => sales.y,
                dataLabelSettings: const DataLabelSettings(
                  textStyle: TextStyle(color: Colors.white, fontSize: 8),
                  isVisible: true,
                  labelAlignment: ChartDataLabelAlignment.top,
                  angle: 2,
                  opacity: 0.2,
                  useSeriesColor: true,
                )),
          ]);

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: StreamBuilder<MonthlyAttendanceEmployee>(
          stream: bloc.monthlyAttendanceEmployeeStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: const Center(child: CircularProgressIndicator()));
            }
            List<ChartData> chartData = [];
            List<ChartData> chartData2 = [];
            for (var e in snapshot.data.employeeAttendance) {
              chartData.add(ChartData(e.month, e.totalDayAttend));
              chartData2.add(ChartData(e.month, 0));
            }

            return Column(
              children: [
                Container(
                    margin: const EdgeInsets.only(
                        bottom: 20, top: 10, left: 10, right: 10),
                    child: Column(
                      children: [
                        Text(
                          'Jam kerja karyawan / Hari',
                          style: TextStyle(
                              color: Colors.amber,
                              fontSize: 18 * appData.fontValue(),
                              fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: [
                            attendanceMonthHeader(),
                            const SizedBox(height: 10),
                            if (!showDailyAttendance)
                              workHourChart(snapshot.data),
                            if (showDailyAttendance)
                              workDayChart(snapshot.data),
                          ],
                        ),
                      ],
                    )),
                Container(
                  margin: const EdgeInsets.only(
                      bottom: 20, top: 10, left: 10, right: 10),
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
                  child: attendVsAbsentChart(chartData, chartData2),
                )
              ],
            );
          }),
    );
  }
}
