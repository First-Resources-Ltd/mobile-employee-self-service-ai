import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/leave_balance_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/ui/profile/chart/spline_chart_off_management.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class OffManagementChart extends StatefulWidget {
  const OffManagementChart({Key key, this.bloc}) : super(key: key);
  final LeaveBloc bloc;

  @override
  _OffManagementChartState createState() => _OffManagementChartState();
}

class _OffManagementChartState extends State<OffManagementChart> {
  Color leaveBalanceColor = const Color(0xFF00CCFF);

  @override
  void initState() {
    super.initState();
  }

  String detailLeaveDed(LeaveBalanceYearModel data) {
    List<String> lsText = [];
    if (data.hangus > 0) {
      lsText.add(
          'Cuti anda tahun ${int.parse(data.year)} hangus ${data.hangus} hari. \n');
    }
    if (data.leaveDeductionDetail.isNotEmpty) {
      lsText.add(
          'Cuti anda tahun ${int.parse(data.year) + 1}  akan dipotong sebanyak ${data.totalLeaveDed} hari, karena anda pernah meminjam cuti pada :');

      for (var i = 0; i < data.leaveDeductionDetail.length; i++) {
        lsText.add(
            '- ${DateFormat('dd MMMM yyyy').format(data.leaveDeductionDetail[i].requestedAt)} : ${data.leaveDeductionDetail[i].leaveDeduction} Hari');
      }
    }

    return lsText.join('\n');
  }

  Widget centerWidget(int idx,
          {double value,
          String text,
          String title,
          LeaveBalanceYearModel data}) =>
      LiquidCircularProgressIndicator(
        value: value, // Defaults to 0.5.
        valueColor: AlwaysStoppedAnimation(
            leaveBalanceColor), // Defaults to the current Theme's accentColor.
        backgroundColor:
            Colors.white, // Defaults to the current Theme's backgroundColor.
        borderColor: Colors.white,
        borderWidth: 1.0,
        direction: Axis
            .vertical, // The direction the liquid moves (Axis.vertical = bottom to top, Axis.horizontal = left to right). Defaults to Axis.vertical.
        center: Stack(
          children: [
            if (data.leaveDeductionDetail.isNotEmpty ||
                (data.hangus != null && data.hangus > 0))
              Tooltip(
                message: detailLeaveDed(data),
                triggerMode: TooltipTriggerMode.tap,
                child: const Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Icon(
                      Icons.info_outline,
                      color: Colors.amber,
                    ),
                  ),
                ),
              ),
            Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 13 * appData.fontValue(),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    text,
                    maxLines: 2,
                    style: TextStyle(
                        fontSize: 16 * appData.fontValue(),
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget leaveBalanceWidget(LeaveBalanceYearModel data, int idx) =>
      CircularPercentIndicator(
        animation: true,
        animationDuration: 1200,
        radius: MediaQuery.of(context).size.width * 0.2,
        lineWidth: 7.0,
        percent: data.remainingLeave > data.totalLeave
            ? 1
            : data.remainingLeave / data.totalLeave,
        center: Padding(
          padding: const EdgeInsets.all(12.0),
          child: centerWidget(idx,
              value: data.remainingLeave > data.totalLeave
                  ? 1
                  : data.remainingLeave / data.totalLeave,
              text: '${data.remainingLeave} hari',
              title: idx == 0 ? 'Saldo <= ${data.year}' : 'Saldo ${data.year}',
              data: data),
        ),
        backgroundColor: Colors.white,
        progressColor: leaveBalanceColor,
        circularStrokeCap: CircularStrokeCap.round,
      );

  Widget offManagementReport(List<LeaveReport> data) => Container(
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
                color: Colors.white54, offset: Offset(3.0, 3.0), blurRadius: 5),
          ],
          color: const Color(0xFF2c3668),
        ),
        child: SPLineChartOffManagement(data: data),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistik - Saldo Cuti',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18 * appData.fontValue(),
              fontWeight: FontWeight.bold),
        ),
        StreamBuilder<List<LeaveBalanceYearModel>>(
            stream: widget.bloc.lsLeaveBalanceYearStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return SizedBox(
                  height: MediaQuery.of(context).size.width * 0.7,
                  child: const Center(child: CircularProgressIndicator()),
                );
              }
              return Container(
                  padding: const EdgeInsets.all(10),
                  alignment: Alignment.center,
                  child: Wrap(
                      spacing: 15,
                      direction: Axis.horizontal,
                      children: List.generate(
                          snapshot.data.length,
                          (index) => leaveBalanceWidget(
                              snapshot.data[index], index))));
            }),
        const SizedBox(height: 20),
        Text(
          'Statistik - Cuti / Izin',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18 * appData.fontValue(),
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        StreamBuilder<List<LeaveReport>>(
            stream: widget.bloc.lsLeaveReportStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return offManagementReport(snapshot.data);
            })
      ],
    );
  }
}
