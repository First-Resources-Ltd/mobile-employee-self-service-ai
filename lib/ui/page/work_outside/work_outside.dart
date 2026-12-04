import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/work_outside_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/work_outside_model.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/indicator_align.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';

class WorkOutside extends StatefulWidget {
  const WorkOutside({Key key}) : super(key: key);

  @override
  _WorkOutsideState createState() => _WorkOutsideState();
}

class _WorkOutsideState extends State<WorkOutside>
    with SingleTickerProviderStateMixin {
  List<LeaveTypeModel> leaveType = [];
  TabController _tabController;
  PageController controller;
  GlobalKey<PageContainerState> key = GlobalKey();
  WorkOutsideBloc bloc = WorkOutsideBloc();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    bloc.getWorkOutside();
  }

  action(WorkOutsideModel data) {
    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
        ),
        builder: (context) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(
                  Icons.cancel,
                  color: Colors.red,
                ),
                title: Text('Batalkan Request',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue())),
                onTap: () async {
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.INFO,
                    animType: AnimType.BOTTOMSLIDE,
                    title: 'Pembatalan',
                    desc: 'Ingain membatalkan pengajuan ?',
                    btnCancelOnPress: () {},
                    btnOkColor: kPrimaryColor,
                    btnOkOnPress: () async {
                      bool successDelete = await showDialog(
                        context: context,
                        builder: (context) =>
                            FutureProgressDialog(bloc.cancelWorkOutside(data)),
                      );
                      if (successDelete) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.SUCCES,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Anda telah membatalkan Pengajuan',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {
                            Navigator.pop(context);
                          },
                        ).show();
                      } else {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.ERROR,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Gagal membatalkan request !',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {},
                        ).show();
                      }
                    },
                  ).show();
                },
              ),
            ],
          );
        });
  }

  Widget workOutsideWidget(WorkOutsideModel data) => Container(
      // color: Colors.white,
      margin: const EdgeInsets.fromLTRB(8, 3, 8, 8),
      padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tugas Luar Kantor',
                style: TextStyle(
                    fontSize: 17 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (data.approverNIK == null &&
                      data.rejecterNik == null &&
                      data.canceledBy == null)
                    InkWell(
                      onTap: () {
                        action(data);
                      },
                      child: const Icon(
                        Icons.more_vert,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          rowText(
              icon: Icons.person,
              textLeft: 'Karyawan',
              textRight: data.requesterName),
          rowText(
              textLeft: 'Tanggal',
              textRight: DateFormat('dd-MMM-yyyy').format(data.requestedAt),
              textRightStyle: const TextStyle(fontWeight: FontWeight.bold),
              icon: Icons.calendar_today),
          rowText(
              textLeft: 'Jam Awal',
              textRight: data.timeStart,
              textRightStyle: const TextStyle(fontWeight: FontWeight.bold),
              icon: Icons.history),
          rowText(
              textLeft: 'Jam Akhir',
              textRight: data.timeEnd,
              textRightStyle: const TextStyle(fontWeight: FontWeight.bold),
              icon: Icons.history),
          rowText(
              textLeft: 'Deskripsi', textRight: data.reason, icon: Icons.note),
          if (data.approverName != null)
            rowText(
                icon: Icons.person,
                textLeft: 'Disetujui oleh',
                textRight: data.approverName),
          if (data.rejecterName != null)
            rowText(
                icon: Icons.person,
                textLeft: 'Ditolak oleh',
                textRight: data.rejecterName),
        ],
      ));

  Widget workOutsideList(List<WorkOutsideModel> data) => data.isEmpty
      ? Center(
          child: Text(
          'Tidak ada data',
          style: TextStyle(
              color: Colors.white, fontSize: 13 * appData.fontValue()),
        ))
      : MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (BuildContext context, int index) {
              return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 500),
                  child: SlideAnimation(
                      verticalOffset: 44.0,
                      child: ScaleAnimation(
                          child: workOutsideWidget(data[index]))));
              // return leaveWidget(data[index]);
            },
          ),
        );

  workOutsidePage(List<WorkOutsideModel> data) => Container(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
      height: MediaQuery.of(context).size.height * 0.6,
      child: workOutsideList(data));

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Tugas Luar Kantor'),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15),
              child: TabBar(
                unselectedLabelColor: Colors.white54,
                labelColor: Colors.white,
                labelStyle: const TextStyle(fontSize: 16.0),
                indicatorColor: Colors.white,
                tabs: const [
                  Tab(
                    text: 'Permintaan',
                  ),
                  Tab(
                    text: 'Dibatalkan',
                  ),
                  Tab(
                    text: 'Disetujui',
                  ),
                  Tab(
                    text: 'Ditolak',
                  ),
                ],
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
              child: StreamBuilder<List<WorkOutsideModel>>(
                  stream: bloc.lsWorkOutsideStream,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    return TabBarView(
                      children: [
                        workOutsidePage(
                          snapshot.data
                              .where((e) =>
                                  e.approverNIK == null &&
                                  e.rejecterNik == null &&
                                  e.canceledBy == null)
                              .toList(),
                        ),
                        workOutsidePage(
                          snapshot.data
                              .where((e) => e.canceledBy != null)
                              .toList(),
                        ),
                        workOutsidePage(
                          snapshot.data
                              .where((e) => e.approverNIK != null)
                              .toList(),
                        ),
                        workOutsidePage(
                          snapshot.data
                              .where((e) => e.rejecterNik != null)
                              .toList(),
                        ),
                      ],
                      controller: _tabController,
                    );
                  }),
            ),
          ],
        ),
      ),
    );
  }
}
