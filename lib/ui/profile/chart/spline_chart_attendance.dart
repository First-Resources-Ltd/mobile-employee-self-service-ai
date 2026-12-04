import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class SPLineChartAttendance extends StatefulWidget {
  const SPLineChartAttendance({Key key, this.data}) : super(key: key);
  final List<MonthlyAttendance> data;

  @override
  _SPLineChartAttendanceState createState() => _SPLineChartAttendanceState();
}

class _SPLineChartAttendanceState extends State<SPLineChartAttendance> {
  List<Color> color = [];
  LinearGradient gradientColors;
  LinearGradient gradientColors2;
  List<ChartData2> chartDataAttend = [];
  List<ChartData2> chartDataLate = [];
  int totalAttend = 0;
  int totalLate = 0;

  @override
  void initState() {
    super.initState();
    initData();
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

  initData() {
    for (var e in widget.data) {
      chartDataAttend
          .add(ChartData2(x: e.month, y: e.totalHourAttend.toDouble()));
      chartDataLate.add(ChartData2(
          x: e.month, y: double.parse((e.totalLate / 60).toStringAsFixed(1))));
      totalAttend += e.totalHourAttend;
      totalLate += (e.totalLate / 60).round();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'hadir : $totalAttend Jam',
              style: TextStyle(
                  color: attendColor, fontSize: 13 * appData.fontValue()),
            ),
            Text(
              'Terlambat : $totalLate Jam',
              style: TextStyle(
                  color: lateColor, fontSize: 13 * appData.fontValue()),
            )
          ],
        ),
        SfCartesianChart(
            zoomPanBehavior: ZoomPanBehavior(
              enablePanning: true,
            ),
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
                autoScrollingDelta: 6,
                autoScrollingMode: AutoScrollingMode.start,
                interval: 1,
                //  labelAlignment:LabelAlignment.start
                labelPlacement: LabelPlacement.onTicks),
            primaryYAxis: NumericAxis(
              title: AxisTitle(
                  text: 'Total (Jam)',
                  textStyle: const TextStyle(color: Colors.white)),
              labelStyle: const TextStyle(color: Colors.white),
              //Customize the axis line.
              axisLine: const AxisLine(color: Color(0xff3b4162), width: 0),
              majorGridLines:
                  const MajorGridLines(color: Colors.transparent, width: 1),
              majorTickLines: const MajorTickLines(size: 0),
            ),
            series: <ChartSeries>[
              SplineAreaSeries<ChartData2, String>(
                  name: 'Attend',
                  markerSettings: const MarkerSettings(
                      isVisible: true, borderColor: attendColor),
                  color: attendColor,
                  opacity: 0.5,
                  dataSource: chartDataAttend,
                  gradient: gradientColors,
                  borderColor: attendColor,
                  splineType: SplineType.monotonic,
                  cardinalSplineTension: 0.5,
                  borderWidth: 1.5,
                  xValueMapper: (ChartData2 sales, _) => sales.x,
                  yValueMapper: (ChartData2 sales, _) => sales.y,
                  dataLabelSettings: const DataLabelSettings(
                    textStyle: TextStyle(color: Colors.white, fontSize: 8),
                    isVisible: true,
                    labelAlignment: ChartDataLabelAlignment.top,
                    angle: 2,
                    opacity: 0.2,
                    useSeriesColor: true,
                  )),
              SplineAreaSeries<ChartData2, String>(
                  markerSettings: const MarkerSettings(
                      isVisible: true, borderColor: lateColor),
                  name: 'Terlambat',
                  color: lateColor,
                  opacity: 0.5,
                  dataSource: chartDataLate,
                  gradient: gradientColors2,
                  borderColor: lateColor,
                  splineType: SplineType.monotonic,
                  cardinalSplineTension: 0.5,
                  borderWidth: 1.5,
                  xValueMapper: (ChartData2 sales, _) => sales.x,
                  yValueMapper: (ChartData2 sales, _) => sales.y,
                  dataLabelSettings: const DataLabelSettings(
                    textStyle: TextStyle(color: Colors.white, fontSize: 8),
                    isVisible: true,
                    labelAlignment: ChartDataLabelAlignment.top,
                    angle: 2,
                    opacity: 0.2,
                    useSeriesColor: true,
                  )),
            ]),
      ],
    ));
  }
}

class SPLineChartAttendanceDay extends StatefulWidget {
  const SPLineChartAttendanceDay({Key key, this.data}) : super(key: key);
  final List<MonthlyAttendance> data;

  @override
  _SPLineChartAttendanceDayState createState() =>
      _SPLineChartAttendanceDayState();
}

class _SPLineChartAttendanceDayState extends State<SPLineChartAttendanceDay> {
  List<Color> color = [];
  LinearGradient gradientColors;
  List<ChartData2> chartDataAttend = [];
  int totalAttend = 0;

  @override
  void initState() {
    super.initState();
    initData();
    gradientColors = LinearGradient(colors: [
      attendColor.withOpacity(0.9),
      attendColor.withOpacity(0.2),
      attendColor.withOpacity(0.08)
    ], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  }

  initData() {
    for (var e in widget.data) {
      chartDataAttend
          .add(ChartData2(x: e.month, y: e.totalDayAttend.toDouble()));
      totalAttend += e.totalDayAttend;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Total : $totalAttend Hari',
              style: TextStyle(
                  color: attendColor, fontSize: 13 * appData.fontValue()),
            )
          ],
        ),
        SfCartesianChart(
            zoomPanBehavior: ZoomPanBehavior(
              enablePanning: true,
            ),
            plotAreaBorderWidth: 0,
            primaryXAxis: CategoryAxis(
                labelStyle: const TextStyle(color: Colors.white),
                axisLine: const AxisLine(color: Color(0xff3b4162), width: 1),
                majorGridLines:
                    const MajorGridLines(color: Colors.transparent, width: 1),
                majorTickLines: const MajorTickLines(size: 0),
                autoScrollingDelta: 6,
                autoScrollingMode: AutoScrollingMode.start,
                interval: 1,
                //  labelAlignment:LabelAlignment.start
                labelPlacement: LabelPlacement.onTicks),
            primaryYAxis: NumericAxis(
              title: AxisTitle(
                  text: 'Total (Hari)',
                  textStyle: const TextStyle(color: Colors.white)),
              labelStyle: const TextStyle(color: Colors.white),
              //Customize the axis line.
              axisLine: const AxisLine(color: Color(0xff3b4162), width: 0),
              majorGridLines:
                  const MajorGridLines(color: Colors.transparent, width: 1),
              majorTickLines: const MajorTickLines(size: 0),
            ),
            series: <ChartSeries>[
              SplineAreaSeries<ChartData2, String>(
                  name: 'Hadir',
                  markerSettings: const MarkerSettings(
                      isVisible: true, borderColor: attendColor),
                  color: attendColor,
                  opacity: 0.5,
                  dataSource: chartDataAttend,
                  gradient: gradientColors,
                  borderColor: attendColor,
                  splineType: SplineType.monotonic,
                  cardinalSplineTension: 0.5,
                  borderWidth: 1.5,
                  xValueMapper: (ChartData2 sales, _) => sales.x,
                  yValueMapper: (ChartData2 sales, _) => sales.y,
                  dataLabelSettings: const DataLabelSettings(
                    textStyle: TextStyle(color: Colors.white, fontSize: 8),
                    isVisible: true,
                    labelAlignment: ChartDataLabelAlignment.top,
                    angle: 2,
                    opacity: 0.2,
                    useSeriesColor: true,
                  )),
            ]),
      ],
    ));
  }
}
