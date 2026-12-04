import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class MedicalClaimChart extends StatefulWidget {
  const MedicalClaimChart({Key key, this.bloc}) : super(key: key);
  final MedicalClaimBloc bloc;

  @override
  _MedicalClaimChartState createState() => _MedicalClaimChartState();
}

class _MedicalClaimChartState extends State<MedicalClaimChart> {
  TooltipBehavior _tooltipBehavior;
  TooltipBehavior _tooltipBehavior2;
  List<Color> color = [];
  LinearGradient gradientColors;
  LinearGradient borderGradientColors;
  MedicalClaimBloc medicalClaimBloc = MedicalClaimBloc();
  Color usedColor = const Color(0xFFFF5668);
  Color remainColor = const Color(0xFF00CCFF);
  List<MedicalTypeModel> lsMedicalType = [];
  MedicalTypeModel selectedMedicalType;

  @override
  void initState() {
    super.initState();
    initMedicalType();
    initData();
    _tooltipBehavior = TooltipBehavior(enable: true);
    _tooltipBehavior2 = TooltipBehavior(
        enable: true,
        // Templating the tooltip
        builder: (dynamic data, dynamic point, dynamic series, int pointIndex,
            int seriesIndex) {
          return Container(
              padding: const EdgeInsets.all(5),
              child: Text(
                'Digunakan : ${data.totalUsed}, Sisa : ${data.totalRemain}',
                style: TextStyle(
                    color: Colors.white, fontSize: 13 * appData.fontValue()),
              ));
        });
    gradientColors = LinearGradient(colors: [
      remainColor.withOpacity(0.2),
      remainColor.withOpacity(0.1),
      remainColor.withOpacity(0.08)
    ], begin: Alignment.topCenter, end: Alignment.bottomCenter);
    borderGradientColors = LinearGradient(
        colors: [
          remainColor.withOpacity(0.3),
          remainColor.withOpacity(0.5),
          remainColor.withOpacity(0.7)
        ],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        stops: const [0.2, 0.6, 1]);
  }

  initData() async {
    setState(() {});
  }

  initMedicalType() {
    lsMedicalType.add(MedicalTypeModel(code: 'MT01', name: 'RAWAT JALAN'));
    lsMedicalType.add(MedicalTypeModel(code: 'MT02', name: 'RAWAT INAP'));
    selectedMedicalType = lsMedicalType[0];
    setState(() {});
  }

  onChangeMedicalType(MedicalTypeModel data) async {
    selectedMedicalType = data;
    await widget.bloc.getRemainPlafonByMonth(data.code);
    setState(() {});
  }

  Widget drpType() => Container(
        width: MediaQuery.of(context).size.width * 0.3,
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF28313b),
              Color(0xFF485461),
            ],
          ),
          boxShadow: [
            BoxShadow(
                color: remainColor,
                offset: const Offset(2.0, 2.0),
                blurRadius: 2),
            BoxShadow(
                color: remainColor,
                offset: const Offset(-2.0, -2.0),
                blurRadius: 2),
          ],
        ),
        child: Theme(
          data:
              Theme.of(context).copyWith(canvasColor: const Color(0xFF485461)),
          child: DropdownButton<MedicalTypeModel>(
              underline: const SizedBox(),
              isExpanded: true,
              value: selectedMedicalType,
              hint: Text(
                "Tipe",
                style: TextStyle(
                    color: Colors.grey, fontSize: 13 * appData.fontValue()),
              ),
              items: lsMedicalType
                  .map((x) => DropdownMenuItem(
                      value: x,
                      child: Text(x.name,
                          style: TextStyle(
                              fontSize: 10 * appData.fontValue(),
                              color: Colors.white))))
                  .toList(),
              onChanged: (value) {
                onChangeMedicalType(value);
              }),
        ),
      );

  Widget doughnutChart(String title, List<BarChartData> dataSource) => SizedBox(
        width: MediaQuery.of(context).size.width * 0.45,
        height: MediaQuery.of(context).size.height * 0.2,
        child: SfCircularChart(
            title: ChartTitle(
                text: title,
                alignment: ChartAlignment.center,
                textStyle: const TextStyle(
                  color: Colors.amber,
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                )),
            margin: const EdgeInsets.all(0),
            series: <CircularSeries>[
              DoughnutSeries<BarChartData, String>(
                explodeAll: true,
                explode: true,
                explodeOffset: '0%',
                innerRadius: '85%',
                radius: '40',
                dataSource: dataSource,
                strokeColor: Colors.white.withOpacity(0.3),
                dataLabelSettings: const DataLabelSettings(
                    margin: EdgeInsets.all(0),
                    // angle: 40,
                    labelAlignment: ChartDataLabelAlignment.auto,
                    isVisible: true,
                    // Positioning the data label
                    labelPosition: ChartDataLabelPosition.outside,
                    connectorLineSettings: ConnectorLineSettings(
                        type: ConnectorType.curve, length: '3%'),
                    textStyle: TextStyle(color: Colors.white, fontSize: 10)),
                xValueMapper: (BarChartData data, _) => data.x,
                yValueMapper: (BarChartData data, _) => data.y,
                pointColorMapper: (BarChartData data, _) => data.pointColor,
                dataLabelMapper: (BarChartData data, _) => data.textLabel,
                cornerStyle: CornerStyle.bothCurve,
              )
            ]),
      );

  Widget radialChart() => SizedBox(
        height: MediaQuery.of(context).size.height * 0.25,
        child: StreamBuilder<List<CustomModelChartMedical>>(
            stream: widget.bloc.dataPlafondStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.data.isEmpty) {
                return Center(
                    child: Text('Tidak ada plafon',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13 * appData.fontValue())));
              }
              return SfCircularChart(
                legend: Legend(
                    textStyle: const TextStyle(color: Colors.white),
                    isVisible: true,
                    overflowMode: LegendItemOverflowMode.wrap,
                    position: LegendPosition.bottom),
                tooltipBehavior: _tooltipBehavior2,
                series: <CircularSeries>[
                  RadialBarSeries<CustomModelChartMedical, String>(
                      trackColor: Colors.transparent,
                      dataSource: snapshot.data,
                      radius: '100%',
                      innerRadius: '50%',
                      xValueMapper: (CustomModelChartMedical data, _) => data.x,
                      yValueMapper: (CustomModelChartMedical data, _) =>
                          data.customValue,
                      dataLabelMapper: (CustomModelChartMedical data, _) =>
                          data.totalRemain,
                      maximumValue: 1,
                      cornerStyle: CornerStyle.bothCurve,
                      dataLabelSettings: const DataLabelSettings(
                          isVisible: true,
                          textStyle: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      pointColorMapper: (CustomModelChartMedical sales, int i) {
                        if (i == 0) {
                          return const Color.fromARGB(255, 5, 219, 41);
                        }
                        if (i == 1) {
                          return const Color.fromARGB(255, 21, 179, 218);
                        } else {
                          return Colors.green[400];
                        }
                      },
                      enableTooltip: true)
                ],
              );
            }),
      );

  Widget medicalClaimChart() => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            margin: const EdgeInsets.only(left: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Klaim Kesehatan - Bulanan',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                drpType(),
              ],
            ),
          ),
          StreamBuilder<List<ChartData>>(
              stream: widget.bloc.chartDataStream,
              builder: (context, chartdata1) {
                if (!chartdata1.hasData) {
                  return const Expanded(
                      child: Center(child: CircularProgressIndicator()));
                }
                return StreamBuilder<List<ChartData>>(
                    stream: widget.bloc.chartData2Stream,
                    builder: (context, chartData2) {
                      return Expanded(
                        child: SfCartesianChart(
                            plotAreaBorderWidth: 0,
                            primaryXAxis: CategoryAxis(
                                autoScrollingDelta: 6,
                                labelStyle:
                                    const TextStyle(color: Colors.white),
                                axisLine: const AxisLine(
                                    color: Color(0xff3b4162), width: 1),
                                majorGridLines: const MajorGridLines(
                                    color: Colors.transparent, width: 1),
                                majorTickLines: const MajorTickLines(size: 3),
                                autoScrollingMode: AutoScrollingMode.end,
                                interval: 1,
                                //  labelAlignment:LabelAlignment.start
                                labelPlacement: LabelPlacement.onTicks),
                            primaryYAxis: NumericAxis(
                              maximum: chartdata1.data.first.customValue,
                              numberFormat: NumberFormat.compactCurrency(
                                  locale: 'id', symbol: '', decimalDigits: 0),
                              maximumLabelWidth: 50,
                              labelStyle: const TextStyle(
                                  color: Colors.white, fontSize: 10),
                              //Customize the axis line.
                              axisLine: const AxisLine(
                                  color: Colors.transparent, width: 1),
                              majorGridLines: const MajorGridLines(
                                  color: Colors.transparent, width: 1),
                              majorTickLines: const MajorTickLines(size: 3),
                              edgeLabelPlacement: EdgeLabelPlacement.shift,
                            ),
                            zoomPanBehavior: ZoomPanBehavior(
                              enablePanning: true,
                            ),
                            tooltipBehavior: _tooltipBehavior,
                            series: <ChartSeries>[
                              StackedAreaSeries<ChartData, String>(
                                  markerSettings:
                                      const MarkerSettings(isVisible: true),
                                  name: 'Klaim Kesehatan',
                                  color: remainColor,
                                  opacity: 0.8,
                                  dataSource: chartdata1.data,
                                  animationDelay: 1,
                                  gradient: gradientColors,
                                  borderGradient: borderGradientColors,
                                  borderWidth: 3,
                                  // borderColor: Colors.red,
                                  // pointColorMapper: (ChartData sales, _) =>
                                  //     Colors.red,
                                  xValueMapper: (ChartData sales, _) => sales.x,
                                  yValueMapper: (ChartData sales, _) => sales.y,
                                  dataLabelMapper: (ChartData data, _) =>
                                      data.textLabel,
                                  dataLabelSettings: const DataLabelSettings(
                                    textStyle: TextStyle(
                                        color: Colors.white, fontSize: 8),
                                    isVisible: true,
                                    labelAlignment: ChartDataLabelAlignment.top,
                                    angle: 2,
                                    opacity: 0.2,
                                    useSeriesColor: true,
                                  )),
                              LineSeries<ChartData, String>(
                                dashArray: <double>[5, 5],
                                name: 'Klaim Kesehatan',
                                color: usedColor,
                                opacity: 0.5,
                                dataSource: chartData2.data,
                                animationDelay: 1,
                                xValueMapper: (ChartData sales, _) => sales.x,
                                yValueMapper: (ChartData sales, _) => sales.y,
                                dataLabelMapper: (ChartData data, _) =>
                                    data.textLabel,
                              ),
                            ]),
                      );
                    });
              }),
        ],
      );

  Widget statusWidget(bool status, String text) => Row(
        children: [
          CircleAvatar(
            backgroundColor: status ? Colors.green : Colors.red,
            radius: 10,
            child: Icon(
              status ? Icons.done : Icons.close,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
                color: Colors.white, fontSize: 15 * appData.fontValue()),
          ),
        ],
      );

  Widget medicalStatusWidget() => StreamBuilder<AvailableMedical>(
      stream: widget.bloc.availableMedicalStrean,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return Container(
          margin: const EdgeInsets.only(top: 10, bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  statusWidget(snapshot.data.frameLens, 'Kacamata'),
                  const SizedBox(height: 5),
                  statusWidget(snapshot.data.lens, 'Hanya Lensa'),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  statusWidget(
                      snapshot.data.persalinanNormal, 'Persalinan Normal'),
                  const SizedBox(height: 5),
                  statusWidget(
                      snapshot.data.persalinanCaecar, 'Persalinan Caecar'),
                ],
              )
            ],
          ),
        );
      });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saldo Klaim',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18 * appData.fontValue(),
              fontWeight: FontWeight.bold),
        ),
        radialChart(),
        const Divider(color: Colors.grey),
        medicalStatusWidget(),
        Container(
            height: MediaQuery.of(context).size.height * 0.4,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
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
            child: medicalClaimChart())
      ],
    );
  }
}
