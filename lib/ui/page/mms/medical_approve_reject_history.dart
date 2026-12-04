import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/preview_attachment.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';

class MedicalApproveRejectHistory extends StatefulWidget {
  const MedicalApproveRejectHistory({Key key}) : super(key: key);

  @override
  _MedicalApproveRejectHistoryState createState() =>
      _MedicalApproveRejectHistoryState();
}

class _MedicalApproveRejectHistoryState
    extends State<MedicalApproveRejectHistory> {
  List<HubunganKeluarga> lsHubungan = [];
  final MedicalClaimBloc _medicalClaimBloc = MedicalClaimBloc();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      initHubunganKeluarga();
    });
    _medicalClaimBloc.getApproveRejectMedicalHistory();
  }

  Future initHubunganKeluarga() async {
    lsHubungan = await _medicalClaimBloc.getHubunganKeluarga();
    setState(() {});
  }

  Widget leftRightDocument(String left, String right, Function callback) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                    margin: const EdgeInsets.only(bottom: 5),
                    decoration: const BoxDecoration(
                      color: Color(0xFF187A95),
                      shape: BoxShape.circle,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(3),
                      child: Icon(Icons.note, size: 13, color: Colors.white),
                    )),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  left,
                  maxLines: 2,
                  style: TextStyle(fontSize: 13 * appData.fontValue()),
                ),
              ],
            ),
          ),
          Expanded(
              flex: 1,
              child: InkWell(
                onTap: () {
                  callback();
                },
                child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      right,
                      maxLines: 5,
                      style: TextStyle(
                          color: Colors.blue,
                          fontSize: 13 * appData.fontValue()),
                    )),
              ))
        ],
      );

  Widget viewDocument(MedicalClaimDetail detail) => MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: leftRightDocument('Dokumen', 'Lihat File', () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => PreviewAttachment(
                      entry: false,
                      lsDocuments: detail.documents,
                    )));
      }));

  Widget medicalDetailWidget(MedicalClaimDetail detail) => Container(
      padding: const EdgeInsets.only(left: 5, right: 5),
      child: Column(
        children: [
          leftRightString(
              'Tanggal Pengobatan',
              DateFormat('dd MMM yyyy').format(detail.medicalDate),
              Icons.calendar_today,
              Colors.black),
          leftRightString('Diagnosa', detail.reason, Icons.note, Colors.black),
          leftRightString(
              'Total Klaim',
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(detail.totalClaim ?? 0),
              Icons.money,
              Colors.black),
          leftRightString(
              'Dibayar oleh perusahaan',
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(detail.totalPaidByCompany ?? 0),
              Icons.money,
              Colors.black,
              fontWeight: FontWeight.bold),
          leftRightString(
              'Dibayar oleh karyawan',
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(detail.totalPaidByEmployee ?? 0),
              Icons.money,
              Colors.black),
          viewDocument(detail)
        ],
      ));

  Widget medicalClaimDetails(List<MedicalClaimDetail> details) =>
      ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: details.length,
        separatorBuilder: (BuildContext context, int index) {
          return const Divider(
            color: Colors.grey,
          );
        },
        itemBuilder: (BuildContext context, int index) {
          return medicalDetailWidget(details[index]);
        },
      );

  Widget medicalClaimWidget(MedicalClaimModel medicalClaimModel) => Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        color: Colors.white,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                medicalClaimModel.id,
                style: TextStyle(
                    fontSize: 18 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            rowText(
                textLeft: 'Karyawan',
                textRight: medicalClaimModel.requesterName),
            rowText(
                textLeft: 'Tipe Klaim',
                textRight: medicalClaimModel.medicalTypeName),
            rowText(
                textLeft: 'Hubungan Pasien',
                textRight: lsHubungan
                        .firstWhere(
                            (e) =>
                                e.kodeHubunganKeluarga ==
                                medicalClaimModel
                                    .medicalDetail.first.kodeHubunganKeluarga,
                            orElse: () => HubunganKeluarga())
                        .statusHubunganKeluarga ??
                    'Diri Sendiri'),
            if (medicalClaimModel.rejecterNik != null)
              rowText(
                  textLeft: 'Catatan',
                  textRight: medicalClaimModel.rejectNotes ?? '-'),
            if (medicalClaimModel.approvedAt != null)
              rowText(
                  textLeft: 'Tanggal distetujui',
                  textRight: DateFormat('dd MMM yyyy')
                      .format(medicalClaimModel.approvedAt)),
            if (medicalClaimModel.rejectedAt != null)
              rowText(
                  textLeft: 'Tanggal penolakan',
                  textRight: DateFormat('dd MMM yyyy')
                      .format(medicalClaimModel.rejectedAt)),
            rowText(
                textLeft: 'Status',
                textRight:
                    medicalClaimModel.status == 1 ? 'Approved' : 'Rejected',
                textRightStyle: TextStyle(
                    color: medicalClaimModel.status == 1
                        ? Colors.green
                        : Colors.red,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.center,
              child: Text(
                'Detail',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
            medicalClaimDetails(medicalClaimModel.medicalDetail),
            const SizedBox(
              height: 15,
            ),
          ],
        ),
      );

  Widget lsMedicalClaim(List<MedicalClaimModel> data) =>
      MediaQuery.removePadding(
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
                        child: medicalClaimWidget(data[index]))));
          },
        ),
      );

  Widget medicalList() => Container(
        padding: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<MedicalClaimModel>>(
          stream: _medicalClaimBloc.lsApproveRejectHistoryStream,
          // ignore: missing_return
          builder: (BuildContext context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            } else {
              if (snapshot.data.isEmpty) {
                return Center(
                    child: Text(
                  'Tidak ada data',
                  style: TextStyle(
                      color: Colors.white, fontSize: 13 * appData.fontValue()),
                ));
              }
              return lsMedicalClaim(snapshot.data);
            }
          },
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
              title: 'Riwayat ',
            ),
            Expanded(child: medicalList())
          ],
        ),
      ),
    );
  }
}
