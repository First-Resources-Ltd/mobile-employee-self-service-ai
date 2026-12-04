import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/service/pdf_trip_claim_controller.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/business_trip_claim_view_detail.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';
import 'package:open_file/open_file.dart';

class BusinessTripClaim extends StatefulWidget {
  const BusinessTripClaim({Key key}) : super(key: key);
  @override
  _BusinessTripClaimState createState() => _BusinessTripClaimState();
}

class _BusinessTripClaimState extends State<BusinessTripClaim>
    with SingleTickerProviderStateMixin {
  TabController _tabController;
  BusinessTripClaimBloc bloc = BusinessTripClaimBloc();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    bloc.getBusinessTripClaim();
  }

  action(BusinessTripClaimModel data) {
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
              if (data.approverNIK == null)
                ListTile(
                  leading: const Icon(
                    Icons.cancel,
                    color: Colors.red,
                  ),
                  title: const Text('Batalkan Pengajuan Claim',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () async {
                    AwesomeDialog(
                      context: context,
                      dialogType: DialogType.INFO,
                      animType: AnimType.BOTTOMSLIDE,
                      title: 'Cancel',
                      desc: 'Ingin membatalkan pengajuan claim ?',
                      btnCancelOnPress: () {},
                      btnOkColor: kPrimaryColor,
                      btnOkOnPress: () async {
                        bool successDelete = await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                              bloc.cancelBusinessTripClaim(data)),
                        );
                        if (successDelete) {
                          AwesomeDialog(
                            context: context,
                            dialogType: DialogType.SUCCES,
                            animType: AnimType.BOTTOMSLIDE,
                            title: 'Informasi',
                            desc:
                                'Anda telah membatalkan claim perjalanan dinas',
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
                            desc: 'Gagal membatalkan perjalanan dinas !',
                            btnOkColor: kPrimaryColor,
                            btnOkOnPress: () {},
                          ).show();
                        }
                      },
                    ).show();
                  },
                ),
              if (data.approverNIK != null)
                ListTile(
                  leading: const Icon(
                    Icons.document_scanner,
                    color: Colors.blue,
                  ),
                  title: const Text('Form Klaim',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () async {
                    List<int> bytes = await PdfTripClaimController()
                        .bTripClaimCustomPdf(data);
                    File file = await PdfTripClaimController().storeFile(bytes);
                    OpenFile.open(file.path);
                  },
                ),
            ],
          );
        });
  }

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
          margin: const EdgeInsets.fromLTRB(8, 3, 8, 8),
          padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: rowText(
                        icon: CupertinoIcons.person_alt,
                        textLeft: 'Karyawan',
                        textRight: data.requesterName,
                      ),
                    ),
                  ),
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
                  textRightStyle: const TextStyle(fontWeight: FontWeight.bold)),
              if (data.approverName != null)
                rowText(
                    textLeft: 'Disetujui oleh', textRight: data.approverName),
              if (data.rejecterName != null)
                rowText(textLeft: 'Ditolak oleh', textRight: data.rejecterName),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Text(
                    'Tap untuk melihat detail >>>',
                    style: TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Widget lsBusinessTripClaim(List<BusinessTripClaimModel> data) =>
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
                        child: businessTripClaimWidget(data[index]))));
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
            const CustomAppBar(title: 'Klaim Perjalanan Dinas'),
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
                    child: StreamBuilder<List<BusinessTripClaimModel>>(
                      stream: bloc.lsBusinessTripClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<BusinessTripClaimModel> lsOpen = snapshot.data
                              .where((e) =>
                                  e.rejecterNik == null &&
                                  e.approverNIK == null &&
                                  e.canceledAt == null)
                              .toList();
                          if (lsOpen.isEmpty) {
                            return const Center(
                                child: Text(
                              'Tidak ada data',
                              style: TextStyle(color: Colors.white),
                            ));
                          }
                          return lsBusinessTripClaim(lsOpen);
                        }
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripClaimModel>>(
                      stream: bloc.lsBusinessTripClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<BusinessTripClaimModel> lsApprove = snapshot.data
                              .where((e) => e.canceledBy != null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return const Center(
                                child: Text(
                              'Tidak ada data',
                              style: TextStyle(color: Colors.white),
                            ));
                          }
                          return lsBusinessTripClaim(lsApprove);
                        }
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripClaimModel>>(
                      stream: bloc.lsBusinessTripClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<BusinessTripClaimModel> lsApprove = snapshot.data
                              .where((e) => e.approverNIK != null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return const Center(
                                child: Text(
                              'Tidak ada data',
                              style: TextStyle(color: Colors.white),
                            ));
                          }
                          return lsBusinessTripClaim(lsApprove);
                        }
                      },
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripClaimModel>>(
                      stream: bloc.lsBusinessTripClaimStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          List<BusinessTripClaimModel> lsApprove = snapshot.data
                              .where((e) => e.rejecterNik != null)
                              .toList();
                          if (lsApprove.isEmpty) {
                            return const Center(
                                child: Text(
                              'Tidak ada data',
                              style: TextStyle(color: Colors.white),
                            ));
                          }
                          return lsBusinessTripClaim(lsApprove);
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
