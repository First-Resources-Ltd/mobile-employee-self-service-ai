import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/service/pdf_medical_claim_controller.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/medical_claim_request.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/preview_attachment.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';
import 'package:open_file/open_file.dart';

class MedicalClaim extends StatefulWidget {
  const MedicalClaim({Key key}) : super(key: key);
  @override
  _MedicalClaimState createState() => _MedicalClaimState();
}

class _MedicalClaimState extends State<MedicalClaim>
    with SingleTickerProviderStateMixin {
  TabController _tabController;
  List<HubunganKeluarga> lsHubungan = [];
  MedicalClaimBloc bloc = MedicalClaimBloc();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    Future.delayed(const Duration(milliseconds: 500), () {
      initHubunganKeluarga();
    });
    bloc.getMedicalClaim();
  }

  Future initHubunganKeluarga() async {
    lsHubungan = await bloc.getHubunganKeluarga();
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
                  left ?? "",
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
          detail.reason == null
              ? Container()
              : leftRightString(
                  'Diagnosa', detail.reason, Icons.note, Colors.black),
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

  action(MedicalClaimModel medicalClaimModel) {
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
              if (medicalClaimModel.approverNIK != null)
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.blue),
                  title: Text('Tambah Dokumen',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue())),
                  onTap: () async {
                    bool val = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => MedicalClaimRequest(
                                medicalClaimModel: medicalClaimModel,
                                editAttachment: true,
                              )),
                    );
                    if (val ?? false) {
                      await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                                bloc.getMedicalClaim(),
                                message: Text(
                                  'Refresh Data, Silahkan Tunggu ...',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                              ));
                    }

                    Navigator.pop(context);
                  },
                ),
              if (medicalClaimModel.approverNIK == null)
                ListTile(
                  leading: const Icon(Icons.cancel, color: Colors.red),
                  title: Text('Batalkan Pengajuan Klaim',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue())),
                  onTap: () async {
                    AwesomeDialog(
                      context: context,
                      dialogType: DialogType.INFO,
                      animType: AnimType.BOTTOMSLIDE,
                      title: 'Cancel Request',
                      desc: 'Ingin membatalkan pengajuan klaim ?',
                      btnCancelOnPress: () {},
                      btnOkColor: kPrimaryColor,
                      btnOkOnPress: () async {
                        bool successDelete = await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                              bloc.cancelMedicalClaim(medicalClaimModel)),
                        );
                        if (successDelete) {
                          AwesomeDialog(
                            context: context,
                            dialogType: DialogType.SUCCES,
                            animType: AnimType.BOTTOMSLIDE,
                            title: 'Informasi',
                            desc: 'Anda telah membatalkan pengajuan klaim',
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
                            desc: 'Gagal membatalkan !',
                            btnOkColor: kPrimaryColor,
                            btnOkOnPress: () {},
                          ).show();
                        }
                      },
                    ).show();
                  },
                ),
              if (medicalClaimModel.approverNIK != null)
                ListTile(
                  leading: const Icon(
                    Icons.document_scanner,
                    color: Colors.blue,
                  ),
                  title: Text('Preview Laporan',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue())),
                  onTap: () async {
                    List<int> bytes = await PdfMedicalClaimController()
                        .medicalCustomPDF(medicalClaimModel, lsHubungan);
                    File file =
                        await PdfMedicalClaimController().storeFile(bytes);
                    OpenFile.open(file.path);
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => PdfViewerPage(
                    //               file: file,
                    //             )));
                  },
                ),
            ],
          );
        });
  }

  Widget medicalClaimWidget(MedicalClaimModel medicalClaimModel) => Container(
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
                  medicalClaimModel.id,
                  style: TextStyle(
                      fontSize: 18 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                if (medicalClaimModel.rejecterNik == null &&
                    medicalClaimModel.canceledBy == null &&
                    medicalClaimModel.deniedBy == null)
                  InkWell(
                    onTap: () {
                      action(medicalClaimModel);
                    },
                    child: const Icon(
                      Icons.more_vert,
                      color: Colors.black,
                    ),
                  ),
              ],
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
            if (medicalClaimModel.approverName != null)
              rowText(
                  textLeft: 'Disetujui oleh',
                  textRight: medicalClaimModel.approverName),
            if (medicalClaimModel.rejecterName != null)
              rowText(
                  textLeft: 'Ditolak oleh',
                  textRight: medicalClaimModel.rejecterName),
            if (medicalClaimModel.rejecterNik != null)
              rowText(
                  textLeft: 'Catatan',
                  textRight: medicalClaimModel.rejectNotes ?? '-'),
            if (medicalClaimModel.deniedBy != null)
              rowText(
                  textLeft: 'Catatan',
                  textRight: medicalClaimModel.deniedReason ?? '-'),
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

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            const CustomAppBar(
              title: 'Medical Claim',
            ),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15),
              child: TabBar(
                isScrollable: true,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(fontSize: 16.0),
                labelColor: Colors.white,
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
                  Tab(
                    text: 'Diverifikasi',
                  ),
                  Tab(
                    text: 'Ditolak HR',
                  ),
                ],
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // ignore: avoid_unnecessary_containers
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<MedicalClaimModel>>(
                      stream: bloc.lsMedicalClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<MedicalClaimModel> lsOpen = snapshot.data
                              .where((e) =>
                                  e.rejecterNik == null &&
                                  e.approverNIK == null &&
                                  e.canceledBy == null)
                              .toList();
                          if (lsOpen.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsMedicalClaim(lsOpen);
                        }
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<MedicalClaimModel>>(
                      stream: bloc.lsMedicalClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<MedicalClaimModel> lsApprove = snapshot.data
                              .where((e) => e.canceledBy != null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsMedicalClaim(lsApprove);
                        }
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<MedicalClaimModel>>(
                      stream: bloc.lsMedicalClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<MedicalClaimModel> lsApprove = snapshot.data
                              .where((e) =>
                                  e.approverNIK != null &&
                                  e.verifiedBy == null &&
                                  e.deniedBy == null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsMedicalClaim(lsApprove);
                        }
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<MedicalClaimModel>>(
                      stream: bloc.lsMedicalClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<MedicalClaimModel> lsApprove = snapshot.data
                              .where((e) => e.rejecterNik != null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsMedicalClaim(lsApprove);
                        }
                      },
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<MedicalClaimModel>>(
                      stream: bloc.lsMedicalClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<MedicalClaimModel> lsApprove = snapshot.data
                              .where((e) => e.verifiedBy != null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsMedicalClaim(lsApprove);
                        }
                      },
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<MedicalClaimModel>>(
                      stream: bloc.lsMedicalClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<MedicalClaimModel> lsApprove = snapshot.data
                              .where((e) => e.deniedBy != null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsMedicalClaim(lsApprove);
                        }
                      },
                    ),
                  ),
                ],
                controller: _tabController,
              ),
            )
          ],
        ),
      ),
    );
  }
}
