import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/business_trip_claim_view_detail.dart';
import 'package:mobile_employee_self_service/ui/page/mms/trip_claim_approve_reject_history.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/view_file.dart';

class BusinessTripClaimApproval extends StatefulWidget {
  const BusinessTripClaimApproval({Key key}) : super(key: key);

  @override
  _BusinessTripClaimApprovalState createState() =>
      _BusinessTripClaimApprovalState();
}

class _BusinessTripClaimApprovalState extends State<BusinessTripClaimApproval> {
  final BusinessTripClaimBloc _bloc = BusinessTripClaimBloc();

  @override
  void initState() {
    super.initState();
    _bloc.getNeedApproval();
  }

  Future approveBusinessTripClaim(BusinessTripClaimModel data) async {
    data.approverNIK = appData.user.nik;
    data.approverName = appData.user.nama;
    data.approverJobTitle = appData.user.currentJob.namaJabatan;
    data.approvedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) => FutureProgressDialog(_bloc.approveBTripClaim(data)),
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

  Future rejectBusinessTripClaim(BusinessTripClaimModel data) async {
    data.rejecterNik = appData.user.nik;
    data.rejecterName = appData.user.nama;
    data.rejecterJobTitle = appData.user.currentJob.namaJabatan;
    data.rejectedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) => FutureProgressDialog(_bloc.rejectBTripClaim(data)),
    );

    if (!success) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Gagal menolak permintaan',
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

  Widget rowText(
          {String textLeft,
          String textRight,
          FontWeight fontWeightLeft,
          FontWeight fontWeightRight,
          IconData icon}) =>
      Row(
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: kPrimaryColor,
                size: 20,
              ),
              const SizedBox(
                width: 5,
              ),
              Text(
                '$textLeft :  ',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: fontWeightLeft ?? FontWeight.normal,
                    color: Colors.black),
              ),
            ],
          ),
          Expanded(
            child: Text(
              textRight,
              maxLines: 3,
              style: TextStyle(
                fontSize: 15,
                fontWeight: fontWeightRight ?? FontWeight.normal,
              ),
            ),
          )
        ],
      );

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
                      labelText: 'Alasan Penolakan',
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
              style: const TextStyle(
                  fontSize: 15,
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
                style: const TextStyle(fontSize: 15, color: Colors.blue),
              ),
            ),
          ],
        ),
      );

  String textGrandTotal(BusinessTripClaimModel data) {
    if (data.grandTotalIDR > 0 && data.grandTotalUSD > 0) {
      return '${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.grandTotalIDR ?? 0)} +  ${NumberFormat.currency(locale: 'en_US', symbol: 'USD ', decimalDigits: 0).format(data.grandTotalUSD ?? 0)}';
    }
    if (data.grandTotalIDR > 0) {
      return '${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.grandTotalIDR ?? 0)} ';
    }
    return NumberFormat.currency(
            locale: 'en_US', symbol: 'USD ', decimalDigits: 0)
        .format(data.grandTotalUSD ?? 0);
  }

  Widget businessTripClaimWidget(BusinessTripClaimModel data) => InkWell(
        onTap: () {
          Navigator.push(context,
              AnimatedPageRoutes(BusinessTripClaimViewDetail(data: data)));
        },
        child: Container(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 2),
            padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: rowText(
                      icon: CupertinoIcons.person_alt,
                      textLeft: 'Karyawan',
                      textRight: data.requesterName,
                      fontWeightLeft: FontWeight.bold,
                      fontWeightRight: FontWeight.bold),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: rowText(
                      icon: Icons.airplane_ticket,
                      textLeft: 'Trip No',
                      textRight: data.businessTrip.id),
                ),
                if (data.rejecterNik != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: rowText(
                        icon: Icons.note,
                        textLeft: 'Catatan',
                        textRight: data.rejectNotes ?? '-'),
                  ),
                rowText(
                    icon: CupertinoIcons.money_dollar,
                    textLeft: 'Total Klaim',
                    textRight: textGrandTotal(data),
                    fontWeightRight: FontWeight.bold),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    Text(
                      'Ketuk untuk lihat detail >>>',
                      style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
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
                                data.rejectNotes = rejectNote;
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
                                    rejectBusinessTripClaim(data);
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
                                  approveBusinessTripClaim(data);
                                },
                              ).show();
                            }),
                      ),
                    ],
                  ),
                )
              ],
            )),
      );

  Widget businessTripClaimList() => Container(
        margin: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<BusinessTripClaimModel>>(
            stream: _bloc.lsNeedApprovalStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.data.isEmpty) {
                return const Center(
                    child: Text(
                  'Tidak ada data',
                  style: TextStyle(color: Colors.white),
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
                                child: businessTripClaimWidget(
                                    snapshot.data[index]))));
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
                title: 'Klaim Perjalanan Dinas',
                iconButton: IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const TripClaimApproveRejectHistory()));
                    },
                    icon: const Icon(
                      Icons.history,
                      color: Colors.white,
                    ))),
            Expanded(child: businessTripClaimList())
          ],
        ),
      ),
    );
  }
}
