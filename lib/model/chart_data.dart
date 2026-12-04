import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';

class ChartData {
  ChartData(this.x, this.y, {this.textLabel, this.customValue});
  final String x;
  final int y;
  final String textLabel;
  final double customValue;
}

class ChartData2 {
  ChartData2({this.x, this.y, this.textLabel, this.customValue});
  final String x;
  final double y;
  final String textLabel;
  final double customValue;
}

class BarChartData {
  BarChartData({this.x, this.y, this.pointColor, this.textLabel});
  final String x;
  final int y;
  final Color pointColor;
  final String textLabel;
}

class DoughnutChartData {
  DoughnutChartData({this.x, this.y, this.pointColor});
  final String x;
  final int y;
  final Color pointColor;
}

class CustomModelChartMedical {
  CustomModelChartMedical(
      {this.x, this.y, this.totalUsed, this.totalRemain, this.customValue});
  final String x;
  final int y;
  final String totalUsed;
  final String totalRemain;
  final double customValue;
}

class CustomValueBarChart {
  CustomValueBarChart({this.desc, this.value, this.color, this.detail});
  final String desc;
  final double value;
  final Color color;
  final AttendanceDetails detail;

  double get heightBar {
    double height = 300;
    return height * value ?? 0 * 0.96;
  }
}
