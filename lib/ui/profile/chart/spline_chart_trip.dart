import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class SPLineChartTrip extends StatefulWidget {
  const SPLineChartTrip({Key key, this.bloc}) : super(key: key);
  final BusinessTripBloc bloc;
  @override
  _SPLineChartTripState createState() => _SPLineChartTripState();
}

class _SPLineChartTripState extends State<SPLineChartTrip> {
  TooltipBehavior _tooltipBehavior;
  LinearGradient borderGradientColors;

  LinearGradient gradient1 = LinearGradient(colors: [
    bTripColor.withOpacity(0.9),
    bTripColor.withOpacity(0.2),
    bTripColor.withOpacity(0.08)
  ], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  LinearGradient gradient2 = LinearGradient(colors: [
    const Color(0xFFfb8c00).withOpacity(0.9),
    const Color(0xFFfb8c00).withOpacity(0.2),
    const Color(0xFFfb8c00).withOpacity(0.08)
  ], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  @override
  void initState() {
    super.initState();
    initData();
    _tooltipBehavior = TooltipBehavior(enable: true);
  }

  initData() {}

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BusinessTripReport>>(
        stream: widget.bloc.lsBusinessTripReportStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          List<ChartData> _chartData = [];
          for (var e in snapshot.data) {
            _chartData.add(ChartData(e.month, e.totalBusinessTrip));
          }
          int total = 0;
          for (var e in snapshot.data) {
            total += e.totalBusinessTrip;
          }

          return Center(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StreamBuilder<String>(
                      stream: widget.bloc.selectedCityStream,
                      builder: (context, snapshot) {
                        return Text(
                            "Statistik - ${!snapshot.hasData ? '' : snapshot.data} ",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13 * appData.fontValue()));
                      }),
                  Text("Total : $total Hari",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 13 * appData.fontValue())),
                ],
              ),
              StreamBuilder<bool>(
                  stream: widget.bloc.viewCityStream,
                  builder: (context, snapshot) {
                    return SfCartesianChart(
                        zoomPanBehavior: ZoomPanBehavior(
                          enablePanning: true,
                        ),
                        plotAreaBorderWidth: 0,
                        primaryXAxis: CategoryAxis(
                            labelStyle: const TextStyle(color: Colors.white),
                            axisLine: const AxisLine(
                                color: Color(0xff3b4162), width: 1),
                            majorGridLines: const MajorGridLines(
                                color: Colors.transparent, width: 1),
                            majorTickLines: const MajorTickLines(size: 0),
                            autoScrollingMode: AutoScrollingMode.start,
                            autoScrollingDelta: 6,
                            interval: 1,
                            labelPlacement: LabelPlacement.onTicks),
                        primaryYAxis: NumericAxis(
                          title: AxisTitle(
                              text: 'Total (Hari)',
                              textStyle: const TextStyle(color: Colors.white)),
                          labelStyle: const TextStyle(color: Colors.white),
                          //Customize the axis line.
                          axisLine: const AxisLine(
                              color: Color(0xff3b4162), width: 1),
                          majorGridLines: const MajorGridLines(
                              color: Colors.transparent, width: 1),
                          majorTickLines: const MajorTickLines(size: 0),
                          edgeLabelPlacement: EdgeLabelPlacement.shift,
                        ),
                        tooltipBehavior: _tooltipBehavior,
                        series: <ChartSeries>[
                          SplineAreaSeries<ChartData, String>(
                              markerSettings:
                                  const MarkerSettings(isVisible: true),
                              name: 'Perjalanan Dinas',
                              color: !snapshot.hasData
                                  ? bTripColor
                                  : snapshot.data
                                      ? Colors.amber
                                      : bTripColor,
                              opacity: 0.5,
                              dataSource: _chartData,
                              animationDelay: 1,
                              gradient: !snapshot.hasData
                                  ? gradient1
                                  : snapshot.data
                                      ? gradient2
                                      : gradient1,
                              borderColor: !snapshot.hasData
                                  ? bTripColor
                                  : snapshot.data
                                      ? Colors.amber
                                      : bTripColor,
                              splineType: SplineType.monotonic,
                              cardinalSplineTension: 0.5,
                              borderWidth: 1.5,
                              xValueMapper: (ChartData sales, _) => sales.x,
                              yValueMapper: (ChartData sales, _) => sales.y,
                              dataLabelSettings: const DataLabelSettings(
                                textStyle:
                                    TextStyle(color: Colors.white, fontSize: 8),
                                isVisible: true,
                                labelAlignment: ChartDataLabelAlignment.top,
                                angle: 2,
                                opacity: 0.2,
                                useSeriesColor: true,
                              )),
                        ]);
                  }),
            ],
          ));
        });
  }
}
