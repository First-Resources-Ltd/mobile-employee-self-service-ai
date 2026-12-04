import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/ui/page/mms/attendance_report.dart';
import 'package:mobile_employee_self_service/ui/page/mms/business_trip_claim_approval.dart';
import 'package:mobile_employee_self_service/ui/page/mms/off_verified.dart';
import 'package:mobile_employee_self_service/ui/page/mms/to_do_list_report.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/ui/page/mms/business_trip_approval.dart';
import 'package:mobile_employee_self_service/ui/page/mms/medical_approval.dart';
import 'package:mobile_employee_self_service/ui/page/mms/off_approval.dart';
import 'package:mobile_employee_self_service/ui/page/mms/work_outside_approval.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class MMSPage extends StatefulWidget {
  const MMSPage({Key key}) : super(key: key);

  @override
  _MMSPageState createState() => _MMSPageState();
}

class _MMSPageState extends State<MMSPage> {
  List<CanvasModel> approvalMenus = [];
  List<CanvasModel> reportMenus = [];

  @override
  void initState() {
    super.initState();
    approvalMenus.add(CanvasModel(
        name: "Tugas Luar Kantor",
        imgUrl: "assets/icon/manager_management/work_outside.png",
        hasNotif: true));
    approvalMenus.add(CanvasModel(
        name: "Perjalanan Dinas",
        imgUrl: "assets/icon/manager_management/trip_approval.png",
        hasNotif: true));

    approvalMenus.add(CanvasModel(
        name: "Klaim Perjalanan Dinas",
        imgUrl: "assets/icon/manager_management/trip_claim_approval.png",
        hasNotif: true));
    approvalMenus.add(CanvasModel(
        name: "Klaim Kesehatan",
        imgUrl: "assets/icon/manager_management/medical_approval.png",
        hasNotif: true));
    approvalMenus.add(CanvasModel(
        name: "Off Management",
        imgUrl: "assets/icon/manager_management/leave_approval.png",
        hasNotif: true));

    if (appData.user.isAccessRegion ?? false) {
      approvalMenus.add(CanvasModel(
          name: "Pinjam Cuti",
          imgUrl: "assets/icon/manager_management/verify_leave.png",
          hasNotif: true));
    }
    reportMenus.add(CanvasModel(
      name: "Kehadiran",
      imgUrl: "assets/icon/manager_management/attendance_report.png",
    ));
    reportMenus.add(CanvasModel(
      name: "Rencana Pekerjaan",
      imgUrl: "assets/icon/manager_management/todolist_report.png",
    ));
  }

  Widget redDot(int val) => val == 0
      ? const SizedBox(width: 0, height: 0)
      : Positioned(
          top: 0,
          right: 0,
          child: CircleAvatar(
            radius: 11,
            backgroundColor: Colors.red,
            child: Text(
              val.toString(),
              style: TextStyle(
                  color: Colors.white, fontSize: 10 * appData.fontValue()),
            ),
          ),
        );

  Widget cardMenuApprovalWidget(CanvasModel menu, int idx) => InkWell(
        onTap: () async {
          if (idx == 0) {
            await Navigator.push(
                context, AnimatedPageRoutes(const WorkOutsideApproval()));
          } else if (idx == 1) {
            await Navigator.push(
                context, AnimatedPageRoutes(const BusinessTripApproval()));
          } else if (idx == 2) {
            await Navigator.push(
                context, AnimatedPageRoutes(const BusinessTripClaimApproval()));
          } else if (idx == 3) {
            await Navigator.push(
                context, AnimatedPageRoutes(const MedicalApproval()));
          } else if (idx == 4) {
            await Navigator.push(
                context, AnimatedPageRoutes(const OffApproval()));
          } else if (idx == 5) {
            await Navigator.push(
                context, AnimatedPageRoutes(const OffVerified()));
          }
          setState(() {});
        },
        child: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.width * 0.29,
              width: MediaQuery.of(context).size.width * 0.29,
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
              margin: const EdgeInsets.fromLTRB(5, 3, 5, 10),
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF78ffd6).withOpacity(0.1),
                      const Color(0xFF007991),
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black54,
                        offset: Offset(3.0, 3.0),
                        blurRadius: 5),
                  ],
                  borderRadius: const BorderRadius.all(Radius.circular(10))),
              child: Column(
                children: [
                  Expanded(
                    child: Image.asset(
                      menu.imgUrl,
                    ),
                  ),
                  Text(
                    menu.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12 * appData.fontValue()),
                  )
                ],
              ),
            ),
            if (menu.hasNotif ?? false)
              redDot(idx == 0
                  ? appData.totalApproval.workOutside
                  : idx == 1
                      ? appData.totalApproval.businessTrip
                      : idx == 2
                          ? appData.totalApproval.businessTripClaim
                          : idx == 3
                              ? appData.totalApproval.medical
                              : idx == 4
                                  ? appData.totalApproval.leave
                                  : appData.totalApproval.pinjamCuti)
          ],
        ),
      );

  Widget cardMenuReportlWidget(CanvasModel menu, int idx) => InkWell(
        onTap: () {
          if (idx == 0) {
            Navigator.push(
                context, AnimatedPageRoutes(const AttendanceReport()));
          } else if (idx == 1) {
            Navigator.push(context, AnimatedPageRoutes(const ToDoListReport()));
          }
        },
        child: Container(
          height: MediaQuery.of(context).size.width * 0.29,
          width: MediaQuery.of(context).size.width * 0.29,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
          margin: const EdgeInsets.fromLTRB(5, 10, 5, 10),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF78ffd6).withOpacity(0.1),
                  const Color(0xFF007991),
                ],
              ),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              ],
              borderRadius: const BorderRadius.all(Radius.circular(10))),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(
                  menu.imgUrl,
                ),
              ),
              Text(
                menu.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 12 * appData.fontValue()),
              )
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
        child: Container(
      height: MediaQuery.of(context).size.height,
      decoration: lightDecoration,
      child: Column(
        children: [
          const CustomAppBar(
            title: 'Manager Management System',
          ),
          Expanded(
            child: Column(
              children: [
                Text('PERSETUJUAN',
                    style: TextStyle(
                        color: Colors.yellow,
                        fontSize: 21 * appData.fontValue(),
                        fontWeight: FontWeight.normal)),
                const SizedBox(height: 20),
                Wrap(
                    direction: Axis.horizontal,
                    children: List.generate(
                        approvalMenus.length,
                        (index) => AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(seconds: 1),
                            child: SlideAnimation(
                                verticalOffset: 44.0,
                                child: FadeInAnimation(
                                    child: cardMenuApprovalWidget(
                                        approvalMenus[index], index)))))),
                const SizedBox(height: 50),
                Column(
                  children: [
                    Text('LAPORAN',
                        style: TextStyle(
                            color: Colors.yellow,
                            fontSize: 21 * appData.fontValue(),
                            fontWeight: FontWeight.normal)),
                    const SizedBox(height: 20),
                    Center(
                      child: Wrap(
                          direction: Axis.horizontal,
                          children: List.generate(
                              reportMenus.length,
                              (index) => AnimationConfiguration.staggeredList(
                                  position: index,
                                  duration: const Duration(seconds: 1),
                                  child: SlideAnimation(
                                      verticalOffset: 44.0,
                                      child: FadeInAnimation(
                                          child: cardMenuReportlWidget(
                                              reportMenus[index], index)))))),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}
