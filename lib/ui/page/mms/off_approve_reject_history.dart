import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';
import 'package:mobile_employee_self_service/widget/view_file.dart';

class OffApproveRejectHistory extends StatefulWidget {
  const OffApproveRejectHistory({Key key}) : super(key: key);

  @override
  _OffApproveRejectHistoryState createState() =>
      _OffApproveRejectHistoryState();
}

class _OffApproveRejectHistoryState extends State<OffApproveRejectHistory> {
  final LeaveBloc _leaveBloc = LeaveBloc();

  @override
  void initState() {
    super.initState();
    _leaveBloc.getApproveRejectLeaveHistory();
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
            rowText(
                textLeft: 'Jam',
                textRight: leaveModel.timeRange,
                icon: Icons.timelapse_sharp),
            if (leaveModel.leavesCode == 'I02')
              rowAttachment(
                  textLeft: 'Dokumen',
                  textRight:
                      leaveModel.attachment != null ? 'Lihat Dokumen' : null,
                  attachmentUrl: leaveModel.urlDocument,
                  icon: Icons.attachment),
            rowText(
                textLeft: 'Catatan',
                textRight: leaveModel.leavesNotes,
                icon: Icons.note),
            if (leaveModel.approvedAt != null)
              rowText(
                  textLeft: 'Disetujui pada',
                  textRight:
                      DateFormat('dd MMM yyyy').format(leaveModel.approvedAt),
                  icon: Icons.calendar_today),
            if (leaveModel.rejectedAt != null)
              rowText(
                  textLeft: 'Ditolak pada',
                  textRight:
                      DateFormat('dd MMM yyyy').format(leaveModel.rejectedAt),
                  icon: Icons.calendar_today),
            rowText(
                textLeft: 'Status',
                textRight: leaveModel.status == 1 ? 'Approved' : 'Rejected',
                textRightStyle: TextStyle(
                    color: leaveModel.status == 1 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold),
                icon: Icons.approval),
          ],
        ));
  }

  Widget leaveList() => Container(
        margin: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<TransLeaveModel>>(
            stream: _leaveBloc.lsApproveRejectHistoryStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.data.isEmpty) {
                return Center(
                    child: Text(
                  'Tidak ada data',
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
            const CustomAppBar(title: 'Riwayat '),
            Expanded(child: leaveList())
          ],
        ),
      ),
    );
  }
}
