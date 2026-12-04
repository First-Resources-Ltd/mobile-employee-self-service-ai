import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/preview_attachment.dart';
import 'package:mobile_employee_self_service/ui/page/mms/medical_approve_reject_history.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';

class MedicalApproval extends StatefulWidget {
  const MedicalApproval({Key key}) : super(key: key);

  @override
  _MedicalApprovalState createState() => _MedicalApprovalState();
}

class _MedicalApprovalState extends State<MedicalApproval> {
  List<HubunganKeluarga> lsHubungan = [];
  final MedicalClaimBloc _medicalClaimBloc = MedicalClaimBloc();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      initHubunganKeluarga();
    });
    _medicalClaimBloc.getNeedApproval();
  }

  Future initHubunganKeluarga() async {
    lsHubungan = await _medicalClaimBloc.getHubunganKeluarga();
    setState(() {});
  }

  Future approveMedical(MedicalClaimModel data) async {
    data.approverNIK = appData.user.nik;
    data.approverName = appData.user.nama;
    data.approverJobTitle = appData.user.currentJob.namaJabatan;
    data.approvedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_medicalClaimBloc.approveMedical(data)),
    );
    if (!success) {
      if (appData.message == '') {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.ERROR,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc: 'Gagal menyetujui permintaan !',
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
          btnOkOnPress: () {
            appData.message = '';
          },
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

  Future rejectMedical(MedicalClaimModel data) async {
    data.rejecterNik = appData.user.nik;
    data.rejecterName = appData.user.nama;
    data.rejecterJobTitle = appData.user.currentJob.namaJabatan;
    data.rejectedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_medicalClaimBloc.rejectMedical(data)),
    );

    if (!success) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Gagal menolak permintaan !',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Suksess menolak permintaan',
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
            rowText(
                textLeft: 'Nama Pasien',
                textRight: medicalClaimModel.medicalDetail.first.namaKeluarga ??
                    medicalClaimModel.requesterName),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.center,
              child: Text(
                medicalClaimModel.medicalDetail.length == 1
                    ? 'Medical Detail'
                    : 'Medical Details',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
            medicalClaimDetails(medicalClaimModel.medicalDetail),
            const SizedBox(
              height: 15,
            ),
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
                            medicalClaimModel.rejectNotes = rejectNote;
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
                                rejectMedical(medicalClaimModel);
                              },
                            ).show();
                          }
                        }),
                  ),
                  const SizedBox(
                    width: 30,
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
                              approveMedical(medicalClaimModel);
                            },
                          ).show();
                        }),
                  ),
                ],
              ),
            )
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
          stream: _medicalClaimBloc.lsNeedApprovalStream,
          // ignore: missing_return
          builder: (BuildContext context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            } else {
              if (snapshot.data.isEmpty) {
                return Center(
                    child: Text(
                  'No Data',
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
            CustomAppBar(
              title: 'Pengajuan Klaim Kesehatan',
              iconButton: IconButton(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const MedicalApproveRejectHistory()));
                  },
                  icon: const Icon(
                    Icons.history,
                    color: Colors.white,
                  )),
            ),
            Expanded(child: medicalList())
          ],
        ),
      ),
    );
  }
}
