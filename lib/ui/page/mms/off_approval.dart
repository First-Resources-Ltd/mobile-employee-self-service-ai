import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/ui/page/mms/off_approve_reject_history.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';
import 'package:mobile_employee_self_service/widget/view_file.dart';

class OffApproval extends StatefulWidget {
  const OffApproval({Key key}) : super(key: key);

  @override
  _OffApprovalState createState() => _OffApprovalState();
}

class _OffApprovalState extends State<OffApproval> {
  final LeaveBloc _leaveBloc = LeaveBloc();

  @override
  void initState() {
    super.initState();
    _leaveBloc.getNeedApproval();
  }

  Future approveLeave(TransLeaveModel data) async {
    data.approverNIK = appData.user.nik;
    data.approverName = appData.user.nama;
    data.approverJobTitle = appData.user.currentJob.namaJabatan;
    data.approvedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_leaveBloc.approveTransLeave(data)),
    );
    if (!success) {
      if (appData.message == '') {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.ERROR,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc: 'Gagal menyetujui permintaan!',
          btnOkColor: kPrimaryColor,
          btnOkOnPress: () {},
        ).show();
      } else {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.ERROR,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc: '${appData.message} !',
          btnOkColor: kPrimaryColor,
          btnOkOnPress: () {},
        ).show();
      }
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Berhasil menyetujui permintaan',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future rejectLeave(TransLeaveModel data) async {
    data.rejecterNik = appData.user.nik;
    data.rejecterName = appData.user.nama;
    data.rejecterJobTitle = appData.user.currentJob.namaJabatan;
    data.rejectedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_leaveBloc.rejectTransLeave(data)),
    );

    if (!success) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Gagal menolak permintaan!',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Berhasil menolak permintaan',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future<String> rejectNoteDialog() async {
    String rejectNote = '';
    String returnDialog = await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.center,
          child: Material(
            child: Container(
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(10),
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: (val) {
                      rejectNote = val;
                    },
                    maxLines: 5,
                    keyboardType: TextInputType.multiline,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.teal)),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.orange, width: 1),
                      ),
                      focusColor: Colors.black,
                      labelText: 'Alasan penolakan',
                      labelStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: button(
                        text: 'Tolak',
                        color: kPrimaryColor,
                        textColor: Colors.white,
                        btnCallback: () {
                          Navigator.pop(context, rejectNote);
                        }),
                  )
                ],
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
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
    return returnDialog;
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
                  color: Colors.grey),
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

  Widget leaveWidget(TransLeaveModel leaveModel) {
    leaveModel.leavesDeduction ??= 0;
    leaveModel.salaryDeduction ??= 0;
    return Container(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                leaveModel.leavesName,
                style: TextStyle(
                    fontSize: 18 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            rowText(
                icon: Icons.person,
                textLeft: 'Karyawan',
                textRight: leaveModel.requesterName),
            rowText(
                textLeft: 'Tanggal',
                textRight: leaveModel.dateRange,
                text3: ' (${leaveModel.differenceDay})',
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
            rowText(
                textLeft: 'Jam',
                textRight: leaveModel.timeRange,
                icon: Icons.timelapse_sharp),
            if (leaveModel.leavesCode == 'I02')
              rowAttachment(
                  textLeft: 'Dokumen',
                  textRight:
                      leaveModel.attachment != null ? 'Lihat dokumen' : null,
                  attachmentUrl: leaveModel.urlDocument,
                  icon: Icons.attachment),
            rowText(
                textLeft: 'Catatan',
                textRight: leaveModel.leavesNotes,
                icon: Icons.note),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    flex: 1,
                    child: button(
                        text: 'Tolak',
                        color: Colors.white,
                        btnCallback: () async {
                          String rejectNote = await rejectNoteDialog();
                          if (rejectNote != null) {
                            leaveModel.rejectNotes = rejectNote;
                            AwesomeDialog(
                              context: context,
                              dialogType: DialogType.INFO,
                              animType: AnimType.BOTTOMSLIDE,
                              title: 'Konfirmasi',
                              desc:
                                  'Apakah anda yakin ingin menolak pengajuan ini?',
                              btnCancelOnPress: () {},
                              btnOkColor: kPrimaryColor,
                              btnOkOnPress: () async {
                                rejectLeave(leaveModel);
                              },
                            ).show();
                          }
                        }),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    flex: 1,
                    child: button(
                        text: 'Approve',
                        textColor: Colors.white,
                        color: kPrimaryColor,
                        btnCallback: () {
                          AwesomeDialog(
                            context: context,
                            dialogType: DialogType.INFO,
                            animType: AnimType.BOTTOMSLIDE,
                            title: 'Approve',
                            desc: 'Ingin menyetujui pengajuan ini?',
                            btnCancelOnPress: () {},
                            btnOkColor: kPrimaryColor,
                            btnOkOnPress: () async {
                              approveLeave(leaveModel);
                            },
                          ).show();
                        }),
                  ),
                ],
              ),
            )
          ],
        ));
  }

  Widget leaveList() => Container(
        margin: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<TransLeaveModel>>(
            stream: _leaveBloc.lsNeedApprovalStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.data.isEmpty) {
                return Center(
                    child: Text(
                  'No Data',
                  style: TextStyle(
                      color: Colors.white, fontSize: 13 * appData.fontValue()),
                ));
              }

              return MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView.builder(
                  itemCount: snapshot.data.length,
                  itemBuilder: (BuildContext context, int index) {
                    return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 500),
                        child: SlideAnimation(
                            verticalOffset: 44.0,
                            child: ScaleAnimation(
                                child: leaveWidget(snapshot.data[index]))));
                  },
                ),
              );
            }),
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
                title: 'Pengajuan Cuti / Izin',
                iconButton: IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const OffApproveRejectHistory()));
                    },
                    icon: const Icon(
                      Icons.history,
                      color: Colors.white,
                    ))),
            Expanded(child: leaveList())
          ],
        ),
      ),
    );
  }
}
