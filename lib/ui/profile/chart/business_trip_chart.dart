import 'package:flutter/material.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/ui/profile/chart/spline_chart_trip.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class BusinessTripChart extends StatefulWidget {
  const BusinessTripChart({Key key, this.bloc}) : super(key: key);
  final BusinessTripBloc bloc;

  @override
  _BusinessTripChartState createState() => _BusinessTripChartState();
}

class _BusinessTripChartState extends State<BusinessTripChart> {
  @override
  void initState() {
    super.initState();
  }

  initData() {}

  Widget progressvisitedCity(List<TopVisitedCity> data) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (data.isEmpty)
            Center(
              child: Text(
                'Tidak ada data',
                style: TextStyle(
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                    fontSize: 13 * appData.fontValue()),
              ),
            ),
          if (data.isNotEmpty)
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: data.length,
              itemBuilder: (BuildContext context, int index) {
                int total = 0;
                for (var e in data) {
                  total = total + e.total;
                }
                return cityBar(
                    text: data[index].cityName,
                    value: data[index].total,
                    percent: (data[index].total / total).toDouble(),
                    idx: index,
                    cityCode: data[index].cityCode);
              },
            ),
          const SizedBox(
            height: 5,
          ),
          if (data.isNotEmpty)
            InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => FutureProgressDialog(
                      widget.bloc.getBusinessTripAllCityReport()),
                );
                widget.bloc.selectCity('Semua Kota', '');
              },
              child: Text(
                'Lihat semua kota',
                style: TextStyle(
                    color: const Color(0xFFfb8c00),
                    fontStyle: FontStyle.italic,
                    fontSize: 13 * appData.fontValue()),
              ),
            )
        ],
      );

  Widget cityBar(
          {String text, int value, double percent, int idx, String cityCode}) =>
      InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => FutureProgressDialog(
                widget.bloc.getBusinessTripByCityReport(cityCode)),
          );
          widget.bloc.selectCity(text, cityCode);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14 * appData.fontValue()),
                  ),
                  Text(
                    '$value hari',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14 * appData.fontValue()),
                  ),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              StreamBuilder<String>(
                  stream: widget.bloc.selectedCityCodeStream,
                  builder: (context, snapshot) {
                    String selectedCity = '';
                    if (snapshot.data != null) {
                      selectedCity = snapshot.data;
                    }
                    return LinearPercentIndicator(
                        animation: true,
                        animationDuration: 1000,
                        lineHeight: 20,
                        percent: percent,
                        barRadius: const Radius.circular(10),
                        progressColor: selectedCity == null
                            ? ''
                            : selectedCity == cityCode
                                ? Colors.amber
                                : bTripColor);
                  }),
            ],
          ),
        ),
      );

  Widget businessTripChart() => Container(
      padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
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
      child: SPLineChartTrip(
        bloc: widget.bloc,
      ));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistik - Perjalanan Dinas',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18 * appData.fontValue(),
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        businessTripChart(),
        const SizedBox(
          height: 20,
        ),
        Text(
          'Statistik - Kunjungan Kota',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18 * appData.fontValue(),
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(
          height: 20,
        ),
        Container(
            margin: const EdgeInsets.only(bottom: 20),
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
            child: StreamBuilder<List<TopVisitedCity>>(
                stream: widget.bloc.lsTopVisitedCityStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return progressvisitedCity(snapshot.data);
                }))
      ],
    );
  }
}
