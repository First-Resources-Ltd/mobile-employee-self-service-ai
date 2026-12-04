import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/ui/page/leave/off_management.dart';
import 'package:mobile_employee_self_service/ui/page/leave/off_management_form.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/indicator_align.dart';

class OffManagementRequest extends StatefulWidget {
  const OffManagementRequest({Key key}) : super(key: key);

  @override
  _OffManagementRequestState createState() => _OffManagementRequestState();
}

class _OffManagementRequestState extends State<OffManagementRequest> {
  List<LeaveTypeCanvas> leaveTypes = [];
  LeaveBloc bloc = LeaveBloc();
  int selectedType;
  PageController controller;
  GlobalKey<PageContainerState> key = GlobalKey();

  @override
  void initState() {
    super.initState();

    leaveTypes.add(LeaveTypeCanvas(
        code: 'C01',
        name: 'Cuti Tahunan',
        iconUrl: 'assets/icon/off_management/cuti_tahunan.png'));
    if (appData.user.jenisKelamin == "P") {
      leaveTypes.add(LeaveTypeCanvas(
          code: 'C02',
          name: 'Melahirkan / Keguguran',
          iconUrl: 'assets/icon/off_management/melahirkan.png'));
    }
    leaveTypes.add(LeaveTypeCanvas(
        code: 'C03',
        name: 'Khitanan/Baptis Anak',
        iconUrl: 'assets/icon/off_management/khitanan_anak.png'));
    leaveTypes.add(LeaveTypeCanvas(
        code: 'C04',
        name: 'Menikah',
        iconUrl: 'assets/icon/off_management/menikah.png'));
    leaveTypes.add(LeaveTypeCanvas(
        code: 'C05',
        name: 'Naik Haji',
        iconUrl: 'assets/icon/off_management/naik_haji.png'));
    leaveTypes.add(LeaveTypeCanvas(
        code: 'C06',
        name: 'Kedukaan',
        iconUrl: 'assets/icon/off_management/kedukaan.png'));
    leaveTypes.add(LeaveTypeCanvas(
        code: 'C07',
        name: 'Menikahkan Anak',
        iconUrl: 'assets/icon/off_management/menikahkan_anak.png'));
    if (appData.user.jenisKelamin == "L") {
      leaveTypes.add(LeaveTypeCanvas(
          code: 'C08',
          name: 'Istri Melahirkan / Keguguran',
          iconUrl: 'assets/icon/off_management/melahirkan.png'));
    }
    leaveTypes.add(LeaveTypeCanvas(
        code: 'I01',
        name: 'Izin',
        iconUrl: 'assets/icon/off_management/permission.png'));
    leaveTypes.add(LeaveTypeCanvas(
        code: 'I02',
        name: 'Sakit',
        iconUrl: 'assets/icon/off_management/sakit.png'));
  }

  Future offManagementDialog(LeaveTypeCanvas leave) async {
    await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return OffManagementForm(
          leaveType: leave,
          isEdit: false,
          bloc: bloc,
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
              .animate(anim),
          child: child,
        );
      },
    );
  }

  Widget cardLeaveWidget(LeaveTypeCanvas leaveType) => InkWell(
        onTap: () {
          offManagementDialog(leaveType);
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
                  leaveType.iconUrl,
                ),
              ),
              Text(
                leaveType.name,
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
          CustomAppBar(
              title: 'Pengajuan Off',
              iconButton: IconButton(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const OffManagement()));
                  },
                  icon: const Icon(
                    Icons.history,
                    color: Colors.white,
                  ))),
          const SizedBox(height: 50),
          Wrap(
              direction: Axis.horizontal,
              children: List.generate(
                  leaveTypes.length,
                  (index) => AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(seconds: 1),
                      child: SlideAnimation(
                          verticalOffset: 44.0,
                          child: FadeInAnimation(
                              child: cardLeaveWidget(leaveTypes[index])))))),
        ],
      ),
    ));
  }
}

class LeaveTypeCanvas {
  String code;
  String name;
  int maxDayLeave;
  String iconUrl;
  LeaveTypeCanvas({this.code, this.name, this.maxDayLeave, this.iconUrl});
}
