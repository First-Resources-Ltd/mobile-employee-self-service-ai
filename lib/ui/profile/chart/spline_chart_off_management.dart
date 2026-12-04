import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class SPLineChartOffManagement extends StatefulWidget {
  const SPLineChartOffManagement({Key key, this.data}) : super(key: key);
  final List<LeaveReport> data;

  @override
  _SPLineChartOffManagementState createState() =>
      _SPLineChartOffManagementState();
}

class _SPLineChartOffManagementState extends State<SPLineChartOffManagement> {
  TooltipBehavior _tooltipBehavior;
  List<Color> color = [];
  LinearGradient gradientColors;
  LinearGradient gradientColors2;
  LinearGradient gradientColors3;
  SplineModel selectedChart;
  int totalSelectedChart;
  List<ChartData> chartDataLeave = [];
  List<ChartData> chartDataPermission = [];
  List<ChartData> chartDataSick = [];

  @override
  void initState() {
    super.initState();
    initData();
    _tooltipBehavior = TooltipBehavior(enable: true);
    gradientColors = LinearGradient(colors: [
      Colors.green.withOpacity(0.9),
      Colors.green.withOpacity(0.2),
      Colors.green.withOpacity(0.08)
    ], begin: Alignment.topCenter, end: Alignment.bottomCenter);

    gradientColors2 = LinearGradient(colors: [
      const Color(0xFFE4B02E).withOpacity(0.9),
      const Color(0xFFE4B02E).withOpacity(0),
      const Color(0xFFE4B02E).withOpacity(0)
    ], begin: Alignment.topCenter, end: Alignment.bottomCenter);

    gradientColors3 = LinearGradient(colors: [
      const Color(0xFF00CCFF).withOpacity(0.9),
      const Color(0xFF00CCFF).withOpacity(0),
      const Color(0xFF00CCFF).withOpacity(0)
    ], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  }

  initData() {
    for (var e in widget.data) {
      chartDataLeave.add(ChartData(e.month, e.totalLeave));
      chartDataPermission.add(ChartData(e.month, e.totalPermission));
      chartDataSick.add(ChartData(e.month, e.totalSick));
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selectedChart == null)
                  const Icon(Icons.visibility_off, color: Colors.grey),
                if (selectedChart != null)
                  Icon(Icons.visibility,
                      color: selectedChart == null
                          ? Colors.white
                          : selectedChart.color),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  selectedChart == null ? '' : selectedChart.text,
                  style: TextStyle(
                      color: selectedChart == null
                          ? Colors.white
                          : selectedChart.color,
                      fontSize: 13 * appData.fontValue()),
                ),
              ],
            ),
            Text(
              selectedChart == null
                  ? ''
                  : 'Total : ${totalSelectedChart ?? 0} ${selectedChart.satuan}',
              style: TextStyle(
                  color: selectedChart == null
                      ? Colors.white
                      : selectedChart.color,
                  fontSize: 13 * appData.fontValue()),
            ),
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
                labelPlacement: LabelPlacement.onTicks),
            primaryYAxis: NumericAxis(
              labelStyle: const TextStyle(color: Colors.white),
              //Customize the axis line.
              axisLine: const AxisLine(color: Color(0xff3b4162), width: 1),
              majorGridLines:
                  const MajorGridLines(color: Colors.transparent, width: 1),
              majorTickLines: const MajorTickLines(size: 0),
            ),
            tooltipBehavior: _tooltipBehavior,
            series: <ChartSeries>[
              SplineAreaSeries<ChartData, String>(
                  onPointTap: (val) {
                    int total = 0;
                    Future.wait(chartDataLeave.map((e) async {
                      total = total + e.y;
                    }));
                    totalSelectedChart = total;
                    selectedChart = SplineModel(
                        id: 0,
                        color: Colors.green,
                        text: 'Cuti',
                        satuan: 'Hari');
                    setState(() {});
                  },
                  markerSettings: selectedChart == null
                      ? null
                      : selectedChart.id == 0
                          ? const MarkerSettings(
                              isVisible: true, borderColor: Colors.green)
                          : null,
                  name: 'Cuti',
                  color: Colors.green,
                  opacity: 0.5,
                  dataSource: chartDataLeave,
                  gradient: gradientColors,
                  borderColor: Colors.green,
                  splineType: SplineType.monotonic,
                  cardinalSplineTension: 0.5,
                  borderWidth: 1.5,
                  xValueMapper: (ChartData sales, _) => sales.x,
                  yValueMapper: (ChartData sales, _) => sales.y,
                  dataLabelSettings: selectedChart == null
                      ? null
                      : selectedChart.id == 0
                          ? const DataLabelSettings(
                              textStyle:
                                  TextStyle(color: Colors.white, fontSize: 8),
                              isVisible: true,
                              labelAlignment: ChartDataLabelAlignment.top,
                              angle: 2,
                              opacity: 0.2,
                              useSeriesColor: true,
                            )
                          : null),
              SplineAreaSeries<ChartData, String>(
                  onPointTap: (val) {
                    int total = 0;
                    Future.wait(chartDataPermission.map((e) async {
                      total = total + e.y;
                    }));
                    totalSelectedChart = total;
                    selectedChart = SplineModel(
                        id: 1,
                        color: const Color(0xFFE4B02E),
                        text: 'Izin',
                        satuan: 'Kali');
                    setState(() {});
                  },
                  markerSettings: selectedChart == null
                      ? null
                      : selectedChart.id == 1
                          ? const MarkerSettings(
                              isVisible: true, borderColor: Color(0xFFE4B02E))
                          : null,
                  name: 'Izin',
                  color: const Color(0xFFE4B02E),
                  opacity: 0.5,
                  dataSource: chartDataPermission,
                  gradient: gradientColors2,
                  borderColor: const Color(0xFFE4B02E),
                  splineType: SplineType.monotonic,
                  cardinalSplineTension: 0.5,
                  borderWidth: 1.5,
                  xValueMapper: (ChartData sales, _) => sales.x,
                  yValueMapper: (ChartData sales, _) => sales.y,
                  dataLabelSettings: selectedChart == null
                      ? null
                      : selectedChart.id == 1
                          ? const DataLabelSettings(
                              textStyle:
                                  TextStyle(color: Colors.white, fontSize: 8),
                              isVisible: true,
                              labelAlignment: ChartDataLabelAlignment.top,
                              angle: 2,
                              opacity: 0.2,
                              useSeriesColor: true,
                              //  useSeriesColor: true
                            )
                          : null),
              SplineAreaSeries<ChartData, String>(
                  onPointTap: (val) {
                    int total = 0;
                    Future.wait(chartDataSick.map((e) async {
                      total = total + e.y;
                    }));
                    totalSelectedChart = total;
                    selectedChart = SplineModel(
                        id: 2,
                        color: Colors.cyan,
                        text: 'Sakit',
                        satuan: 'Hari');
                    setState(() {});
                  },
                  markerSettings: selectedChart == null
                      ? null
                      : selectedChart.id == 2
                          ? const MarkerSettings(
                              isVisible: true, borderColor: Colors.cyan)
                          : null,
                  name: 'Sakit',
                  color: Colors.cyan,
                  opacity: 0.5,
                  dataSource: chartDataSick,
                  gradient: gradientColors3,
                  borderColor: const Color(0xFF00CCFF),
                  splineType: SplineType.monotonic,
                  cardinalSplineTension: 0.5,
                  borderWidth: 1.5,
                  xValueMapper: (ChartData sales, _) => sales.x,
                  yValueMapper: (ChartData sales, _) => sales.y,
                  dataLabelSettings: selectedChart == null
                      ? null
                      : selectedChart.id == 2
                          ? const DataLabelSettings(
                              textStyle:
                                  TextStyle(color: Colors.white, fontSize: 8),
                              isVisible: true,
                              labelAlignment: ChartDataLabelAlignment.top,
                              angle: 2,
                              opacity: 0.2,
                              useSeriesColor: true,
                              //  useSeriesColor: true
                            )
                          : null)
            ]),
      ],
    ));
  }
}

class SplineModel {
  SplineModel({this.id, this.color, this.text, this.satuan});

  final int id;
  final Color color;
  final String text;
  final String satuan;
}
