import 'dart:convert';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/indicator_align.dart';
import 'package:mobile_employee_self_service/widget/pdf_viewer_page.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';
import 'package:mobile_employee_self_service/widget/view_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class OffManagement extends StatefulWidget {
  const OffManagement({Key key}) : super(key: key);

  @override
  _OffManagementState createState() => _OffManagementState();
}

class _OffManagementState extends State<OffManagement>
    with SingleTickerProviderStateMixin {
  List<LeaveTypeModel> leaveType = [];
  TabController _tabController;
  PageController controller;
  GlobalKey<PageContainerState> key = GlobalKey();
  LeaveBloc bloc = LeaveBloc();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    bloc.getOffManagemnt();
    bloc.getLeaveBalance();
  }

  Future<File> storeFile(List<int> bytes) async {
    const fileName = 'attachment';
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file;
  }

  viewPdf(String base64) async {
    File pdfFile = await storeFile(base64Decode(base64));
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => PdfViewerPage(
                  file: pdfFile,
                )));
  }

  Widget rowAttachment({
    String textLeft,
    String textRight,
    String attachmentUrl,
    IconData icon,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(
          children: [
            Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF187A95),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(icon, size: 13, color: Colors.white),
                )),
            const SizedBox(
              width: 5,
            ),
            Text(
              '$textLeft :  ',
              style: TextStyle(
                  fontSize: 15 * appData.fontValue(),
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ViewFile(
                            url: attachmentUrl,
                          )),
                );
              },
              child: Text(
                textRight ?? '-',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(), color: Colors.blue),
              ),
            ),
          ],
        ),
      );

  action(TransLeaveModel leaveModel) {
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
                            FutureProgressDialog(bloc.canceLeave(leaveModel)),
                      );
                      if (successDelete) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.SUCCES,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Anda telah membatalkan pengajuan',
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

  Widget leaveWidget(TransLeaveModel leaveModel) {
    leaveModel.leavesDeduction ??= 0;
    leaveModel.salaryDeduction ??= 0;
    return Container(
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
                  leaveModel.leavesName,
                  style: TextStyle(
                      fontSize: 17 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (leaveModel.approverNIK == null &&
                        leaveModel.rejecterNik == null &&
                        leaveModel.canceledBy == null)
                      InkWell(
                        onTap: () {
                          action(leaveModel);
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
                textRight: leaveModel.requesterName),
            if (leaveModel.leavesCode != 'I01')
              rowText(
                  textLeft: 'Tanggal',
                  textRight: leaveModel.dateRange,
                  text3: ' (${leaveModel.differenceDay})',
                  textRightStyle: const TextStyle(fontWeight: FontWeight.bold),
                  icon: Icons.calendar_today),
            if (leaveModel.leavesCode == 'I01')
              rowText(
                  textLeft: 'Tanggal',
                  textRight:
                      DateFormat('dd MMM').format(leaveModel.leaveDate.first),
                  text3: ' (${leaveModel.timeRange})',
                  textRightStyle: const TextStyle(fontWeight: FontWeight.bold),
                  icon: Icons.calendar_today),
            if (leaveModel.leavesDeduction > 0)
              rowText(
                  textLeft: 'Pinjam Cuti',
                  textRight: '${leaveModel.leavesDeduction.toString()} Hari',
                  textRightStyle: const TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold),
                  // textRightColor: Colors.red,
                  // textRightFontWeight: FontWeight.bold,
                  icon: Icons.confirmation_number_outlined),
            if (leaveModel.salaryDeduction > 0)
              rowText(
                  textLeft: 'Potong Gaji',
                  textRight: '${leaveModel.salaryDeduction.toString()} Hari',
                  textRightStyle: const TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold),
                  // textRightColor: Colors.red,
                  // textRightFontWeight: FontWeight.bold,
                  icon: Icons.confirmation_number_outlined),
            if (leaveModel.leavesCode == 'I02')
              rowAttachment(
                  textLeft: 'Dokumen',
                  textRight: leaveModel.attachment != null
                      ? 'Click to View Attachment'
                      : null,
                  attachmentUrl: leaveModel.urlDocument,
                  icon: Icons.attachment),
            rowText(
                textLeft: 'Deskripsi',
                textRight: leaveModel.leavesNotes,
                icon: Icons.note),
            if (leaveModel.approverName != null)
              rowText(
                  textLeft: 'Disetujui oleh',
                  icon: Icons.person,
                  textRight: leaveModel.approverName),
            if (leaveModel.rejecterName != null)
              rowText(
                  textLeft: 'Ditolak oleh', textRight: leaveModel.rejecterName),
            if (leaveModel.rejecterNik != null)
              rowText(
                  textLeft: 'Catatan',
                  textRight: leaveModel.rejectNotes ?? '-'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: rowText(
                      icon: Icons.approval_rounded,
                      textLeft: 'Status',
                      textRight: leaveModel.statusString,
                      textRightStyle: TextStyle(
                          color: leaveModel.colorStatus,
                          fontWeight: FontWeight.bold)),
                ),
                Text(
                  DateFormat('dd MMM yyyy').format(leaveModel.requestedAt),
                  style: TextStyle(
                    fontSize: 14 * appData.fontValue(),
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  Widget permissionList(List<TransLeaveModel> data) => data.isEmpty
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
                      child: ScaleAnimation(child: leaveWidget(data[index]))));
              // return leaveWidget(data[index]);
            },
          ),
        );

  Widget leaveList(List<TransLeaveModel> data) => data.isEmpty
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
                      child: ScaleAnimation(child: leaveWidget(data[index]))));
            },
          ),
        );

  leavePage(List<TransLeaveModel> data) => Container(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
      height: MediaQuery.of(context).size.height * 0.6,
      child: leaveList(data));

  permissionPage(List<TransLeaveModel> data) => Container(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
      height: MediaQuery.of(context).size.height * 0.6,
      child: permissionList(data));

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Off Management'),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15),
              child: TabBar(
                unselectedLabelColor: Colors.white54,
                labelColor: Colors.white,
                labelStyle: const TextStyle(fontSize: 16.0),
                indicatorColor: Colors.white,
                tabs: const [
                  Tab(
                    text: 'Cuti',
                  ),
                  Tab(
                    text: 'Izin',
                  ),
                ],
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
              child: StreamBuilder<List<TransLeaveModel>>(
                  stream: bloc.lsOffManagementStream,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    return TabBarView(
                      children: [
                        // ignore: avoid_unnecessary_containers
                        leavePage(
                          snapshot.data
                              .where((e) => e.leavesCode.substring(0, 1) == 'C')
                              .toList(),
                        ),
                        permissionPage(snapshot.data
                            .where((e) => e.leavesCode.substring(0, 1) != 'C')
                            .toList()),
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
