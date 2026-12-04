import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/ui/page/mms/trip_approve_reject_history.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';

class BusinessTripApproval extends StatefulWidget {
  const BusinessTripApproval({Key key}) : super(key: key);

  @override
  _BusinessTripApprovalState createState() => _BusinessTripApprovalState();
}

class _BusinessTripApprovalState extends State<BusinessTripApproval>
    with SingleTickerProviderStateMixin {
  TabController _tabController;
  final BusinessTripBloc _businessTripBloc = BusinessTripBloc();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _businessTripBloc.getNeedApproval();
    _businessTripBloc.getHotelNeedApproval();
  }

  Future approveBusinessTrip(BusinessTripModel data) async {
    data.approverNIK = appData.user.nik;
    data.approverName = appData.user.nama;
    data.approverJobTitle = appData.user.currentJob.namaJabatan;
    data.approvedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_businessTripBloc.approveBTrip(data)),
    );
    if (!success) {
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
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Berhasil menyetujui permintaan',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future approveHotel(BusinessTripHotelModel data) async {
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_businessTripBloc.approveHotel(data)),
    );
    if (!success) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Gagal menyetujui permintaan hotel !',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Berhasil menyetujui permintaan hotel',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future rejectBusinessTrip(BusinessTripModel data) async {
    data.rejecterNik = appData.user.nik;
    data.rejecterName = appData.user.nama;
    data.rejecterJobTitle = appData.user.currentJob.namaJabatan;
    data.rejectedAt = DateTime.now();
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_businessTripBloc.rejectBTrip(data)),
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
        desc: 'Sukses menolak permintaan',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future rejectHotel(BusinessTripHotelModel data) async {
    bool success = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(_businessTripBloc.rejectHotel(data)),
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
        desc: 'Sukses menolak permintaan',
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

  IconData colorIcon(BusinessTripHotelModel hotel) {
    if (hotel.approvedby != null) {
      return Icons.done;
    }
    if (hotel.rejectedBy != null) {
      return Icons.close;
    }
    return Icons.pending;
  }

  Widget hotelList(List<BusinessTripHotelModel> lsHotel) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: lsHotel.length,
      itemBuilder: (BuildContext context, int index) {
        return leftRightString(
            lsHotel[index].hotelName,
            lsHotel[index].dateRangeHotel,
            colorIcon(lsHotel[index]),
            Colors.black);
      },
    );
  }

  Widget detailReschedule(BusinessTripRoute route) => ExpansionTile(
        collapsedTextColor: Colors.white,
        textColor: Colors.black,
        collapsedIconColor: Colors.white,
        collapsedBackgroundColor: Colors.cyan,
        childrenPadding: const EdgeInsets.all(10),
        title: Text(
          'Rute sebelumnya',
          style: TextStyle(
              fontWeight: FontWeight.bold, fontSize: 13 * appData.fontValue()),
        ),
        children: [
          leftRightString(
              'Tujuan', route.tujuan, Icons.airplane_ticket, Colors.black),
          leftRightString(
              'Tanggal', route.dateRange, Icons.calendar_today, Colors.black),
          leftRightString('Jam', route.boardingTime01.substring(0, 5),
              Icons.history, Colors.black),
          leftRightString(
              'Keperluan', route.purpose, Icons.notes, Colors.black),
          leftRightString('Transportasi', route.transportation,
              Icons.emoji_transportation, Colors.black),
          if (route.rejectedRouteName != null)
            leftRightString('Ditolak oleh', route.rejectedRouteName,
                Icons.person, Colors.black),
          if (route.canceledRoutename != null)
            leftRightString('Dibatalkan oleh', route.canceledRoutename,
                Icons.person, Colors.black),
          if (route.approvedRouteName != null)
            leftRightString('Disetujui oleh', route.approvedRouteName,
                Icons.person, Colors.black),
        ],
      );

  Widget routeNote(BusinessTripRoute route) => Container(
      padding: const EdgeInsets.only(left: 5, right: 5),
      child: Column(
        children: [
          leftRightString(
              'Tujuan', route.tujuan, Icons.airplane_ticket, Colors.black),
          leftRightString(
              'Tanggal', route.dateRange, Icons.calendar_today, Colors.black),
          leftRightString('Jam', route.boardingTime01.substring(0, 5),
              Icons.history, Colors.black),
          leftRightString(
              'Keperluan', route.purpose, Icons.notes, Colors.black),
          leftRightString('Transportasi', route.transportation,
              Icons.emoji_transportation, Colors.black),
          if (route.rescheduledFrom != null)
            Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Rescheduled',
                  style: TextStyle(
                      color: Colors.blue, fontSize: 13 * appData.fontValue()),
                )),
          if (route.rescheduledFrom != null)
            detailReschedule(route.rescheduledFrom),
          if (route.hotels.isNotEmpty)
            Align(
              alignment: Alignment.center,
              child: Text(
                'Hotel',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
          hotelList(route.hotels),
          if (route.canceledRouteBy != null)
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Dibatalkan',
                style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    fontSize: 13 * appData.fontValue()),
              ),
            ),
        ],
      ));

  Widget routeNoteList(List<BusinessTripRoute> lsRoute) => ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: lsRoute.length,
        separatorBuilder: (BuildContext context, int index) {
          return const Divider(
            color: Colors.grey,
          );
        },
        itemBuilder: (BuildContext context, int index) {
          return routeNote(lsRoute[index]);
        },
      );

  Widget businessTripWidget(BusinessTripModel businessTripModel) => Container(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Perjalanan Dinas',
                  style: TextStyle(
                      fontSize: 18 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                Text(
                    DateFormat(
                      'yyyy/MM/dd',
                    ).format(businessTripModel.requestedAt),
                    style: TextStyle(
                        fontSize: 14 * appData.fontValue(),
                        fontWeight: FontWeight.bold,
                        color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            rowText(textLeft: 'Trip No', textRight: businessTripModel.id),
            rowText(
                textLeft: 'Karyawan',
                textRight: businessTripModel.requesterName),
            rowText(
                textLeft: 'Notes',
                textRight: businessTripModel.description ?? '-'),
            Align(
              alignment: Alignment.center,
              child: Text(
                'Detail Perjalanan',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
            routeNoteList(businessTripModel.routes),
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
                            businessTripModel.rejectNotes = rejectNote;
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
                                rejectBusinessTrip(businessTripModel);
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
                            desc: 'Ingin menyutuji pengajuan ini?',
                            btnCancelOnPress: () {},
                            btnOkColor: kPrimaryColor,
                            btnOkOnPress: () async {
                              approveBusinessTrip(businessTripModel);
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

  Widget hotelWidget(BusinessTripHotelModel data) => Container(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengajuan Hotel',
              style: TextStyle(
                  fontSize: 18 * appData.fontValue(),
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            rowText(textLeft: 'Trip No', textRight: data.tripNo),
            rowText(textLeft: 'Karyawan', textRight: data.requesterName),
            if (data.routeLocationFrom != null && data.routeLocationTo != null)
              rowText(
                  textLeft: 'Rute',
                  textRight:
                      '${data.routeLocationFrom} - ${data.routeLocationTo}'),
            if (data.routeCityFrom != null && data.routeCityTo != null)
              rowText(
                  textLeft: 'Rute',
                  textRight: '${data.routeCityFrom} - ${data.routeCityTo}'),
            rowText(textLeft: 'Hotel', textRight: data.hotelName),
            rowText(textLeft: 'Check in / Out', textRight: data.dateRangeHotel),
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
                              rejectHotel(data);
                            },
                          ).show();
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
                            desc: 'Ingin menyutuji pengajuan ini?',
                            btnCancelOnPress: () {},
                            btnOkColor: kPrimaryColor,
                            btnOkOnPress: () async {
                              approveHotel(data);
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

  Widget lsBusinessTrip(List<BusinessTripModel> data) =>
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
                        child: businessTripWidget(data[index]))));
          },
        ),
      );

  Widget lsHotel(List<BusinessTripHotelModel> data) => MediaQuery.removePadding(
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
                    child: ScaleAnimation(child: hotelWidget(data[index]))));
          },
        ),
      );

  Widget bTripList() => Container(
        padding: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<BusinessTripModel>>(
          stream: _businessTripBloc.lsNeedApprovalStream,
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
              return lsBusinessTrip(snapshot.data);
            }
          },
        ),
      );

  Widget reqHotelList() => Container(
        padding: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<BusinessTripHotelModel>>(
          stream: _businessTripBloc.lsHotelNeedApprovalStream,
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
              return lsHotel(snapshot.data);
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
                title: 'Perjalanan Dinas',
                iconButton: IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const TripApproveRejectHistory()));
                    },
                    icon: const Icon(
                      Icons.history,
                      color: Colors.white,
                    ))),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15),
              child: TabBar(
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(fontSize: 16.0),
                labelColor: Colors.white,
                indicatorColor: Colors.white,
                tabs: [
                  Tab(
                    child: StreamBuilder<List<BusinessTripModel>>(
                        stream: _businessTripBloc.lsNeedApprovalStream,
                        builder: (context, snapshot) {
                          int countData = 0;
                          if (snapshot.hasData) {
                            if (snapshot.data.isNotEmpty) {
                              countData = snapshot.data.length;
                            }
                          }
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Dinas',
                                style: TextStyle(
                                    fontSize: 13 * appData.fontValue()),
                              ),
                              if (countData > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.red,
                                    child: Text(
                                      countData.toString(),
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9 * appData.fontValue()),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),
                  ),
                  Tab(
                    child: StreamBuilder<List<BusinessTripHotelModel>>(
                        stream: _businessTripBloc.lsHotelNeedApprovalStream,
                        builder: (context, snapshot) {
                          int countData = 0;
                          if (snapshot.hasData) {
                            if (snapshot.data.isNotEmpty) {
                              countData = snapshot.data.length;
                            }
                          }
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Hotel',
                                style: TextStyle(
                                    fontSize: 13 * appData.fontValue()),
                              ),
                              if (countData > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.red,
                                    child: Text(
                                      countData.toString(),
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9 * appData.fontValue()),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),
                  ),
                ],
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
                child: TabBarView(
              controller: _tabController,
              children: [bTripList(), reqHotelList()],
            ))
          ],
        ),
      ),
    );
  }
}
