import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/ui/page/mms/attendance_daily_report.dart';
import 'package:mobile_employee_self_service/ui/page/mms/attendance_monthly_report.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class AttendanceReport extends StatefulWidget {
  const AttendanceReport({Key key}) : super(key: key);

  @override
  _AttendanceReportState createState() => _AttendanceReportState();
}

class _AttendanceReportState extends State<AttendanceReport>
    with SingleTickerProviderStateMixin {
  TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: globalDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Laporan Kehadiran'),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15),
              child: TabBar(
                unselectedLabelColor: Colors.white54,
                labelColor: Colors.white,
                labelStyle: const TextStyle(fontSize: 16.0),
                indicatorColor: Colors.white,
                tabs: const [
                  Tab(
                    text: 'Harian',
                  ),
                  Tab(
                    text: 'Bulanan',
                  ),
                ],
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
                child: TabBarView(
              children: const [
                AttendanceDailyReport(),
                AttendanceMonthlyReport()
              ],
              controller: _tabController,
            )),
          ],
        ),
      ),
    );
  }
}
