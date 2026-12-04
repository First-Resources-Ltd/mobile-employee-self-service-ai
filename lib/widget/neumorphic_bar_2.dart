import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/chart_data.dart';

const height = 300;

class NeumorphicBar2 extends StatelessWidget {
  const NeumorphicBar2(
      {Key key,
      @required this.width,
      @required this.textFooter,
      this.title,
      @required this.chartData})
      : super(key: key);

  final num width;
  final Widget title;
  final List<CustomValueBarChart> chartData;
  final String textFooter;

  @override
  Widget build(BuildContext context) {
    final innerContainerWidth = width * 0.95;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        title,
        SizedBox(
          height: height.toDouble() * 0.7,
          width: width.toDouble() / 4,
          child: Stack(
            children: <Widget>[
              DugContainer(width: width, height: height),
              InnerContainer(
                width: innerContainerWidth,
                chartData: chartData,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          textFooter,
          style: TextStyle(
              color: Colors.blueGrey[300], fontSize: 13 * appData.fontValue()),
        ),
      ],
    );
  }
}

class InnerContainer extends StatefulWidget {
  const InnerContainer({
    Key key,
    @required this.width,
    @required this.chartData,
  }) : super(key: key);

  final num width;
  final List<CustomValueBarChart> chartData;

  @override
  State<InnerContainer> createState() => _InnerContainerState();
}

class _InnerContainerState extends State<InnerContainer> {
  num width = 0.0;
  List<CustomValueBarChart> chartData = [];
  @override
  void initState() {
    super.initState();
  }

  String textTooltip(CustomValueBarChart data) {
    if (data.detail == null) {
      return '';
    }
    if (data.detail.status.toLowerCase() == "hadir") {
      return '\n'
          'Tanggal : ${DateFormat('dd MMM yyyy').format(DateTime.parse(data.detail.dateHeader))} \n'
          'Jam Masuk : ${data.detail.startTime == null ? "-" : data.detail.startTime.substring(0, 5)} \n'
          'Jam Keluar : ${data.detail.endTime == null ? "-" : data.detail.endTime.substring(0, 5)} \n'
          'Status : ${data.detail.status ?? "-"} \n';
    } else {
      return '\n'
          'Tanggal : ${DateFormat('dd MMM yyyy').format(DateTime.parse(data.detail.dateHeader))} \n'
          'Jam Awal : ${data.detail.startTime == null ? "-" : data.detail.startTime.substring(0, 5)} \n'
          'Jam Akhir : ${data.detail.endTime == null ? "-" : data.detail.endTime.substring(0, 5)} \n'
          'Status : ${data.detail.status ?? "-"} \n';
    }
  }

  Widget barWidget({CustomValueBarChart data, bool first, bool last}) {
    if (first && last) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Tooltip(
          message: textTooltip(data),
          triggerMode: TooltipTriggerMode.tap,
          child: AnimatedContainer(
            duration: const Duration(seconds: 1),
            height: data.heightBar * 600 / 922,
            width: widget.width * 85 / 414,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(95)),
              color: data.color ?? const Color.fromRGBO(235, 233, 232, 1),
            ),
          ),
        ),
      );
    }
    if (first) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Tooltip(
          message: textTooltip(data),
          triggerMode: TooltipTriggerMode.tap,
          child: AnimatedContainer(
            duration: const Duration(seconds: 1),
            height: data.heightBar * 600 / 922,
            width: widget.width * 85 / 414,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(95), topRight: Radius.circular(95)),
              color: data.color ?? const Color.fromRGBO(235, 233, 232, 1),
            ),
          ),
        ),
      );
    }
    if (last) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Tooltip(
          message: textTooltip(data),
          triggerMode: TooltipTriggerMode.tap,
          child: AnimatedContainer(
            duration: const Duration(seconds: 1),
            height: data.heightBar * 600 / 922,
            width: widget.width * 85 / 414,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(95),
                  bottomRight: Radius.circular(95)),
              color: data.color ?? const Color.fromRGBO(235, 233, 232, 1),
            ),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.bottomCenter,
      child: Tooltip(
        message: textTooltip(data),
        triggerMode: TooltipTriggerMode.tap,
        child: AnimatedContainer(
          duration: const Duration(seconds: 1),
          height: data.heightBar * 600 / 922,
          width: widget.width * 85 / 414,
          color: data.color ?? const Color.fromRGBO(235, 233, 232, 1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    chartData = widget.chartData;
    setState(() {});
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (chartData.isEmpty)
            barWidget(
                data: CustomValueBarChart(desc: '', value: 0),
                first: false,
                last: false),
          if (chartData.isNotEmpty)
            for (var i = 0; i < chartData.length; i++)
              barWidget(
                  data: widget.chartData[i],
                  first: i == 0 ? true : false,
                  last: i == widget.chartData.length - 1 ? true : false)
        ],
      ),
    );
  }
}

class DugContainer extends StatelessWidget {
  const DugContainer({
    Key key,
    @required this.height,
    @required this.width,
  }) : super(key: key);
  final num height;
  final num width;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: height * 600 / 896,
        width: width * 100 / 414,
        decoration: BoxDecoration(
          boxShadow: const [
            BoxShadow(
              color: exteriorShadow,
              offset: Offset(0.0, 0.0),
            ),
            BoxShadow(
              color: interiorShadow,
              offset: Offset(0.0, 0.0),
              spreadRadius: -1.0,
              blurRadius: 2.0,
            ),
          ],
          borderRadius: BorderRadius.circular(100.0),
        ),
      ),
    );
  }
}

const interiorShadow = Colors.white;
const exteriorShadow = Color.fromRGBO(209, 207, 205, 1);
