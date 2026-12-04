import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/attendance_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/trans_attendance_model.dart';

class AttendanceDailyReport extends StatefulWidget {
  const AttendanceDailyReport({Key key}) : super(key: key);

  @override
  _AttendanceDailyReportState createState() => _AttendanceDailyReportState();
}

class _AttendanceDailyReportState extends State<AttendanceDailyReport> {
  AttendanceBloc bloc = AttendanceBloc();
  @override
  void initState() {
    bloc.dailyAttendanceEmployee();
    super.initState();
  }

  Widget cardInfo({Color color, String imgUrl, int total, String text}) =>
      Container(
        margin: const EdgeInsetsDirectional.all(10),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(15)),
          boxShadow: [
            BoxShadow(
                color: Colors.white, offset: Offset(3.0, 3.0), blurRadius: 5),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 5, 5, 10),
          width: MediaQuery.of(context).size.width * 0.35,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(15)),
            gradient: LinearGradient(
              colors: [
                color,
                Colors.white38,
              ],
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
            ),
            boxShadow: [
              BoxShadow(
                  color: color, offset: const Offset(2.0, 2.0), blurRadius: 0),
            ],
          ),
          child: Row(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 10),
                child: Image.asset(
                  imgUrl,
                  width: 30,
                  color: Colors.black,
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      total.toString(),
                      style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 25 * appData.fontValue()),
                    ),
                    Text(
                      text,
                      maxLines: 2,
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 14 * appData.fontValue()),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      );

  Widget empInOut(EmpAttendance data) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.empName,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18 * appData.fontValue(),
                  letterSpacing: 1),
            ),
            const SizedBox(height: 5),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 15),
                  child: Row(
                    children: [
                      Text(
                        'Masuk : ',
                        style: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1,
                            fontSize: 13 * appData.fontValue()),
                      ),
                      Text(
                        data.clockIn == null
                            ? '--:--'
                            : data.clockIn.substring(0, 5),
                        style: TextStyle(
                            color: Colors.green,
                            letterSpacing: 1,
                            fontSize: 13 * appData.fontValue()),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(right: 15),
                  child: Row(
                    children: [
                      Text(
                        'Keluar : ',
                        style: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1,
                            fontSize: 13 * appData.fontValue()),
                      ),
                      Text(
                        data.clockOut == null
                            ? '--:--'
                            : data.clockOut.substring(0, 5),
                        style: TextStyle(
                            color: Colors.red,
                            letterSpacing: 1,
                            fontSize: 13 * appData.fontValue()),
                      ),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      );

  Widget statusKehadiran(EmpAttendance data) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.empName,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18 * appData.fontValue(),
                  letterSpacing: 1),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 15),
                  child: Row(
                    children: [
                      Text(
                        'Status : ',
                        style: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1,
                            fontSize: 13 * appData.fontValue()),
                      ),
                      Text(
                        data.status,
                        style: TextStyle(
                            color: data.status.toLowerCase() == 'tidak hadir'
                                ? Colors.red
                                : Colors.green,
                            letterSpacing: 1,
                            fontSize: 13 * appData.fontValue()),
                      ),
                    ],
                  ),
                )
              ],
            )
          ],
        ),
      );

  Widget empAttendance(EmpAttendance data) => Container(
      padding: const EdgeInsets.only(left: 15, right: 15, bottom: 5, top: 5),
      color: Colors.transparent,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
                border: Border.all(color: Colors.white),
                color: Colors.transparent,
                shape: BoxShape.circle,
                image: DecorationImage(
                    image: NetworkImage(data.photoUrl), fit: BoxFit.fill)),
            // child: const Center(
            //   child: Icon(Icons.person, color: Colors.white),
            // ),
          ),
          const SizedBox(width: 10),
          data.showAttendance ? empInOut(data) : statusKehadiran(data)
        ],
      ));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      child: SingleChildScrollView(
        child: StreamBuilder<DailyAttendanceEmployee>(
            stream: bloc.dailyAttendanceEmployeeStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: const Center(child: CircularProgressIndicator()));
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, dd MMM yyy').format(DateTime.now()),
                    style: TextStyle(
                        color: Colors.amber,
                        fontSize: 18 * appData.fontValue(),
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Wrap(
                      children: [
                        cardInfo(
                            color: attendColor,
                            imgUrl:
                                'assets/icon/manager_management/attend_report.png',
                            total: snapshot.data.totalOnTime,
                            text: 'Hadir Tepat Waktu'),
                        cardInfo(
                            color: const Color.fromARGB(255, 12, 216, 26),
                            imgUrl:
                                'assets/icon/manager_management/absent_report.png',
                            total: snapshot.data.totalLate,
                            text: 'Telat Hadir'),
                        cardInfo(
                            color: bTripColor,
                            imgUrl:
                                'assets/icon/manager_management/business_report.png',
                            total: snapshot.data.totalBusinessTrip,
                            text: 'Dinas'),
                        cardInfo(
                            color: Colors.green,
                            imgUrl:
                                'assets/icon/manager_management/attend_report.png',
                            total: snapshot.data.totalWorkOutside,
                            text: 'Tugas Luar'),
                        cardInfo(
                            color: const Color(0xffe65c00),
                            imgUrl:
                                'assets/icon/manager_management/off_report.png',
                            total: snapshot.data.totalLeave,
                            text: 'Izin / Cuti'),
                        cardInfo(
                            color: Colors.red,
                            imgUrl:
                                'assets/icon/manager_management/absent_report.png',
                            total: snapshot.data.totalAbsent,
                            text: 'Tidak Hadir'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Karyawan Saya',
                    style: TextStyle(
                        color: Colors.amber,
                        fontSize: 18 * appData.fontValue(),
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: snapshot.data.employeeAttendance.length,
                      separatorBuilder: (BuildContext context, int index) {
                        return Container(
                          margin: const EdgeInsets.only(left: 80),
                          child: const Divider(
                            color: Colors.white,
                          ),
                        );
                      },
                      itemBuilder: (BuildContext context, int index) {
                        return empAttendance(
                            snapshot.data.employeeAttendance[index]);
                      },
                    ),
                  ),
                ],
              );
            }),
      ),
    );
  }
}
