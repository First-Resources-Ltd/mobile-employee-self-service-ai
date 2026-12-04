import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/cities_model.dart';
import 'package:mobile_employee_self_service/model/location_model.dart';
import 'package:mobile_employee_self_service/service/pdf_business_trip_controller.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_reschedule.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_route_hotel.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';
import 'package:mobile_employee_self_service/widget/view_file.dart';
import 'package:open_file/open_file.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class BusinessTrip extends StatefulWidget {
  const BusinessTrip({Key key, this.tabIdx = 0, this.cities, this.locations})
      : super(key: key);
  final int tabIdx;
  final List<CitiesModel> cities;
  final List<LocationModel> locations;
  @override
  _BusinessTripState createState() => _BusinessTripState();
}

class _BusinessTripState extends State<BusinessTrip>
    with SingleTickerProviderStateMixin {
  TabController _tabController;
  BusinessTripBloc bloc = BusinessTripBloc();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    bloc.getBusinessTrip();
    bloc.getUnClosedTrip();

    _tabController.index = widget.tabIdx;
  }

  // action(BusinessTripModel businessTripModel) {
  //   showModalBottomSheet(
  //       context: context,
  //       backgroundColor: Colors.white,
  //       shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.only(
  //             topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
  //       ),
  //       builder: (context) {
  //         return Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           mainAxisSize: MainAxisSize.min,
  //           children: <Widget>[
  //             if (businessTripModel.approverNIK == null &&
  //                 businessTripModel.rejecterNik == null)
  //               ListTile(
  //                 leading: const Icon(
  //                   Icons.cancel,
  //                   color: Colors.red,
  //                 ),
  //                 title: Text('Batalkan Request',
  //                     style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 13 * appData.fontValue())),
  //                 onTap: () async {
  //                   await AwesomeDialog(
  //                     context: context,
  //                     dialogType: DialogType.INFO,
  //                     animType: AnimType.BOTTOMSLIDE,
  //                     title: 'Pembatalan Request',
  //                     desc: 'Batalkan request ini ?',
  //                     btnCancelOnPress: () {},
  //                     btnOkColor: kPrimaryColor,
  //                     btnOkOnPress: () async {
  //                       bool successDelete = await showDialog(
  //                         context: context,
  //                         builder: (context) => FutureProgressDialog(
  //                             bloc.cancelBusinessTrip(businessTripModel)),
  //                       );

  //                       if (successDelete) {
  //                         AwesomeDialog(
  //                           context: context,
  //                           dialogType: DialogType.SUCCES,
  //                           animType: AnimType.BOTTOMSLIDE,
  //                           title: 'Informasi',
  //                           desc:
  //                               'Anda telah membatalkan pengajuan perjalanan dinas',
  //                           btnOkColor: kPrimaryColor,
  //                           btnOkOnPress: () {
  //                             Navigator.pop(context);
  //                           },
  //                         ).show();
  //                       } else {
  //                         AwesomeDialog(
  //                           context: context,
  //                           dialogType: DialogType.ERROR,
  //                           animType: AnimType.BOTTOMSLIDE,
  //                           title: 'Informasi',
  //                           desc:
  //                               'Gagal membatalkan request perjalanan dinas !',
  //                           btnOkColor: kPrimaryColor,
  //                           btnOkOnPress: () {},
  //                         ).show();
  //                       }
  //                     },
  //                   ).show();
  //                 },
  //               ),
  //           ],
  //         );
  //       });
  // }

  actionPrintDocument(BusinessTripModel businessTripModel) {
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
                  leading: Icon(
                    Icons.document_scanner,
                    color: kPrimaryColor,
                  ),
                  title: Text('SPPD',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue())),
                  onTap: () async {
                    List<String> tipePerjalanan = [];

                    for (var route in businessTripModel.routes) {
                      if (route.cityTo == null) {
                        tipePerjalanan.add('DP');
                      } else {
                        if (widget.cities.isNotEmpty) {
                          CitiesModel cityTo = widget.cities.firstWhere(
                              (e) => e.cityCode == route.cityToCode,
                              orElse: () => CitiesModel());
                          if (cityTo.countryName.toLowerCase() != "indonesia") {
                            tipePerjalanan.add('LN');
                          } else {
                            tipePerjalanan.add('LP');
                          }
                        }
                      }
                    }

                    // BusinessTripRoute rutePerjalanan =
                    //     businessTripModel.routes[0];
                    // if (rutePerjalanan.cityFrom == null &&
                    //     rutePerjalanan.cityTo == null) {
                    //   tipePerjalanan = 'DP';
                    // } else {
                    //   if (widget.cities.isNotEmpty) {
                    //     CitiesModel cityFrom = widget.cities.firstWhere(
                    //         (e) => e.cityCode == rutePerjalanan.cityFromCode,
                    //         orElse: () => CitiesModel());
                    //     CitiesModel cityTo = widget.cities.firstWhere(
                    //         (e) => e.cityCode == rutePerjalanan.cityToCode,
                    //         orElse: () => CitiesModel());
                    //     if (cityFrom.countryName.toLowerCase() != "indonesia" ||
                    //         cityTo.countryName.toLowerCase() != "indonesia") {
                    //       tipePerjalanan = 'LN';
                    //     } else {
                    //       tipePerjalanan = 'LP';
                    //     }
                    //   }
                    // }

                    List<int> bytes = await PdfBusinessTripController()
                        .businessTripCustomPDF(
                            businessTripModel, tipePerjalanan.toSet().toList());
                    File file =
                        await PdfBusinessTripController().storeFile(bytes);
                    OpenFile.open(file.path);
                  }),
              ListTile(
                  leading: Icon(
                    Icons.hotel,
                    color: kPrimaryColor,
                  ),
                  title: Text('Pengaturan Hotel',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue())),
                  onTap: () async {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => BusinessTripRouteHotel(
                              bloc: bloc,
                              locations: widget.locations,
                              tripNo: businessTripModel.id)),
                    );
                  }),
            ],
          );
        });
  }

  Widget dateCalendar(BusinessTripRoute route) => Center(
        child: Material(
          child: Container(
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Selesaikan Perjalanan Dinas',
                    style: TextStyle(
                        fontSize: 17 * appData.fontValue(),
                        fontWeight: FontWeight.bold)),
                Text('Silahkan pilih tanggal kepulangan',
                    style: TextStyle(
                        fontSize: 15 * appData.fontValue(),
                        color: Colors.grey)),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.3,
                  child: SfDateRangePicker(
                      showNavigationArrow: true,
                      navigationDirection:
                          DateRangePickerNavigationDirection.vertical,
                      minDate: DateTime.now(),
                      initialSelectedRange:
                          PickerDateRange(route.dateStart, route.dateEnd),
                      onSelectionChanged:
                          (DateRangePickerSelectionChangedArgs args) {
                        route.dateStart = args.value;
                      },
                      selectionMode: DateRangePickerSelectionMode.single),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      flex: 1,
                      child: button(
                          text: 'Batal',
                          textColor: Colors.red,
                          color: Colors.white,
                          btnCallback: () async {
                            Navigator.pop(context, false);
                          }),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      flex: 1,
                      child: button(
                          text: 'Selesaikan',
                          textColor: Colors.white,
                          color: kPrimaryColor,
                          btnCallback: () {
                            Navigator.pop(context, true);
                          }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  Future<bool> calendarDialog(BusinessTripRoute route) async {
    return await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return dateCalendar(route);
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
              .animate(anim),
          child: child,
        );
      },
    );
  }

  actionUncomplete(BusinessTripModel businessTripModel) {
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
                title: Text('Selesaikan Perjalanan Dinas',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue())),
                onTap: () async {
                  BusinessTripRoute route = BusinessTripRoute();
                  bool confirmation = await calendarDialog(route);
                  if (confirmation) {
                    route.locationFromCode =
                        businessTripModel.routes.last.locationToCode;
                    route.locationFromName =
                        businessTripModel.routes.last.locationToName;

                    route.locationToCode =
                        businessTripModel.routes.first.locationFromCode;
                    route.locationToName =
                        businessTripModel.routes.first.locationFromName;

                    route.cityFromCode =
                        businessTripModel.routes.last.cityToCode;
                    route.cityFrom = businessTripModel.routes.last.cityTo;

                    route.cityToCode =
                        businessTripModel.routes.first.cityFromCode;
                    route.cityTo = businessTripModel.routes.first.cityFrom;

                    route.transportation =
                        businessTripModel.routes.last.transportation;
                    route.requestedRouteAt = DateTime.now();

                    businessTripModel.routes.add(route);

                    await AwesomeDialog(
                      context: context,
                      dialogType: DialogType.INFO,
                      animType: AnimType.BOTTOMSLIDE,
                      title: 'Konfirmasi',
                      desc: 'Selesaikan perjalanan dinas ini ?',
                      btnCancelOnPress: () {},
                      btnOkColor: kPrimaryColor,
                      btnOkOnPress: () async {
                        bool successEdit = await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                              bloc.editBusinessTrip(businessTripModel)),
                        );

                        if (successEdit) {
                          await bloc.getUnClosedTrip();
                          AwesomeDialog(
                            context: context,
                            dialogType: DialogType.SUCCES,
                            animType: AnimType.BOTTOMSLIDE,
                            title: 'Informasi',
                            desc: 'Sukses menyelesaikan perjalanan dinas',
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
                            desc: 'Gagal menyelesaikan perjalanan dinas',
                            btnOkColor: kPrimaryColor,
                            btnOkOnPress: () {},
                          ).show();
                        }
                      },
                    ).show();
                  }
                },
              ),
            ],
          );
        });
  }

  Widget routeNoteList(
      BusinessTripModel businessTripModel,
      List<BusinessTripRoute> lsRoute,
      bool booked,
      bool issued,
      bool approved,
      bool request) {
    if (issued) {
      lsRoute = lsRoute.where((e) => e.issuedRoute.isNotEmpty).toList();
    }
    if (booked) {
      lsRoute = lsRoute.where((e) => e.issuedRoute.isEmpty).toList();
    }
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: lsRoute.length,
      separatorBuilder: (BuildContext context, int index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 5),
          child: Divider(
            height: 5,
            color: Colors.black,
          ),
        );
      },
      itemBuilder: (BuildContext context, int index) {
        bool lastRoute = false;
        if (lsRoute.length - 1 == index) {
          lastRoute = true;
        }
        return routeNote(lsRoute[index], booked, issued, approved, request,
            lastRoute: lastRoute);
      },
    );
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

  Widget actionBooking(BusinessTripRoute data) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              flex: 1,
              child: button(
                  text: 'Tolak',
                  textColor: Colors.red,
                  color: Colors.white,
                  btnCallback: () async {
                    String rejectNote = await rejectNoteDialog();
                    if (rejectNote != null) {
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.INFO,
                        animType: AnimType.BOTTOMSLIDE,
                        title: 'Konfirmasi',
                        desc: 'Apakah anda yakin tolak issued rute ini?',
                        btnCancelOnPress: () {},
                        btnOkColor: kPrimaryColor,
                        btnOkOnPress: () async {
                          bool success = await showDialog(
                            context: context,
                            builder: (context) => FutureProgressDialog(
                                bloc.rejectIssuedTicket(data, rejectNote)),
                          );

                          if (success ?? false) {
                            AwesomeDialog(
                              context: context,
                              dialogType: DialogType.SUCCES,
                              animType: AnimType.BOTTOMSLIDE,
                              title: 'Informasi',
                              desc: 'Sukses Pembatalan Issued Ticket ',
                              btnOkColor: kPrimaryColor,
                              btnOkOnPress: () {},
                            ).show();
                          } else {
                            AwesomeDialog(
                              context: context,
                              dialogType: DialogType.ERROR,
                              animType: AnimType.BOTTOMSLIDE,
                              title: 'Informasi',
                              desc: 'Gagal Pembatalan Issued Ticket ',
                              btnOkColor: kPrimaryColor,
                              btnOkOnPress: () {},
                            ).show();
                          }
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
                  text: 'Issued',
                  textColor: Colors.white,
                  color: kPrimaryColor,
                  btnCallback: () {
                    AwesomeDialog(
                        context: context,
                        dialogType: DialogType.INFO,
                        animType: AnimType.BOTTOMSLIDE,
                        title: 'Issued',
                        desc: 'Issued ticket?',
                        btnCancelOnPress: () {},
                        btnOkColor: kPrimaryColor,
                        btnOkOnPress: () async {
                          bool success = await showDialog(
                            context: context,
                            builder: (context) =>
                                FutureProgressDialog(bloc.issuedTicket(data)),
                          );

                          if (success ?? false) {
                            AwesomeDialog(
                              context: context,
                              dialogType: DialogType.SUCCES,
                              animType: AnimType.BOTTOMSLIDE,
                              title: 'Informasi',
                              desc: 'Sukses Issued Ticket ',
                              btnOkColor: kPrimaryColor,
                              btnOkOnPress: () {},
                            ).show();
                          } else {
                            AwesomeDialog(
                              context: context,
                              dialogType: DialogType.ERROR,
                              animType: AnimType.BOTTOMSLIDE,
                              title: 'Informasi',
                              desc: 'Gagal Issued Ticket ',
                              btnOkColor: kPrimaryColor,
                              btnOkOnPress: () {},
                            ).show();
                          }
                        }).show();
                  }),
            ),
          ],
        ),
      );

  Widget actionButton(
          {Function callback,
          String text,
          Color backgroundColor,
          Color textColor}) =>
      InkWell(
        onTap: callback,
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            height: 30,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: backgroundColor ?? Colors.white),
            child: Center(
              child: Text(text,
                  style: TextStyle(
                      color: textColor ?? Colors.black,
                      fontSize: 13 * appData.fontValue())),
            )),
      );

  Widget rescheduleCalendar(BusinessTripRoute route) {
    DateTime selectedCalendar = route.dateStart;
    return Center(
      child: Container(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.3,
              child: SfDateRangePicker(
                  showNavigationArrow: true,
                  navigationDirection:
                      DateRangePickerNavigationDirection.vertical,
                  minDate: DateTime.now(),
                  initialSelectedRange:
                      PickerDateRange(selectedCalendar, selectedCalendar),
                  onSelectionChanged:
                      (DateRangePickerSelectionChangedArgs args) {
                    selectedCalendar = args.value;
                  },
                  selectionMode: DateRangePickerSelectionMode.single),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  flex: 1,
                  child: button(
                      text: 'Tutup',
                      textColor: Colors.red,
                      color: Colors.white,
                      btnCallback: () async {
                        Navigator.pop(context);
                      }),
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  flex: 1,
                  child: button(
                      text: 'Simpan',
                      textColor: Colors.white,
                      color: kPrimaryColor,
                      btnCallback: () {
                        Navigator.pop(context, selectedCalendar);
                      }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<DateTime> calendarRescheduleDialog(BusinessTripRoute route) async {
    return await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return rescheduleCalendar(route);
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
              .animate(anim),
          child: child,
        );
      },
    );
  }

  Widget actionReschedule(BusinessTripRoute data) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              flex: 1,
              child: button(
                  text: 'Batal',
                  textColor: Colors.red,
                  color: Colors.white,
                  btnCallback: () async {
                    Navigator.pop(context);
                  }),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              flex: 1,
              child: button(
                  text: 'Reschedule',
                  textColor: Colors.white,
                  color: kPrimaryColor,
                  btnCallback: () {
                    AwesomeDialog(
                        context: context,
                        dialogType: DialogType.INFO,
                        animType: AnimType.BOTTOMSLIDE,
                        title: 'Konfirmasi',
                        desc: 'Yakin ingin reschedule rute ini?',
                        btnCancelOnPress: () {},
                        btnOkColor: kPrimaryColor,
                        btnOkOnPress: () async {
                          bool success = await showDialog(
                            context: context,
                            builder: (context) => FutureProgressDialog(
                                bloc.rescheduleRuoute(data)),
                          );

                          if (success ?? false) {
                            AwesomeDialog(
                              context: context,
                              dialogType: DialogType.SUCCES,
                              animType: AnimType.BOTTOMSLIDE,
                              title: 'Informasi',
                              desc: 'Sukses Reschedule Ticket ',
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
                              desc: 'Gagal Reschedule Ticket ',
                              btnOkColor: kPrimaryColor,
                              btnOkOnPress: () {},
                            ).show();
                          }
                        }).show();
                  }),
            ),
          ],
        ),
      );

  Widget routedWidget(BusinessTripRoute route) => StatefulBuilder(
          // You need this, notice the parameters below:
          builder: (BuildContext context, StateSetter setState) {
        return Container(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Reschedule Rute Perjalanan',
                  maxLines: 2,
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 18 * appData.fontValue())),
              const SizedBox(height: 15),
              if (route.locationFromName != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: rowText(
                      textLeft: 'Lokasi awal',
                      textRight: route.locationFromName),
                ),
              if (route.locationToName != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: rowText(
                      textLeft: 'Lokasi tujuan',
                      textRight: route.locationToName),
                ),
              if (route.cityFrom != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child:
                      rowText(textLeft: 'Kota awal', textRight: route.cityFrom),
                ),
              if (route.cityTo != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child:
                      rowText(textLeft: 'Kota tujuan', textRight: route.cityTo),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tanggal Berangkat :',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue()),
                    ),
                    Text(
                      DateFormat('dd MMM yyyy').format(route.dateStart),
                      style: TextStyle(fontSize: 13 * appData.fontValue()),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () async {
                        DateTime selectedDate =
                            await calendarRescheduleDialog(route);
                        if (selectedDate != null) {
                          route.dateStart = selectedDate;
                          setState(() {});
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.blue),
                        child: Text(
                          'Ganti',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13 * appData.fontValue()),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jam Berangkat :',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue()),
                    ),
                    Text(
                      route.boardingTime01,
                      style: TextStyle(fontSize: 13 * appData.fontValue()),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () async {
                        DateTime result = await DatePicker.showTimePicker(
                            context,
                            showSecondsColumn: false);
                        if (result != null) {
                          TimeOfDay time = TimeOfDay(
                              hour: result.hour, minute: result.minute);

                          route.boardingTime01 = appData.format24Hour(time);
                          setState(() {});
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.blue),
                        child: Text(
                          'Ganti',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13 * appData.fontValue()),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),
              actionReschedule(route)
            ],
          ),
        );
      });

  Future rescheduleBtmSheet(BusinessTripRoute route) async {
    return await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
        ),
        builder: (context) {
          return BusinessTripReschedule(route: route, bloc: bloc);
        });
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

  Widget hotelList(
      List<BusinessTripHotelModel> lsHotel, bool booked, bool issued) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: lsHotel.length,
      separatorBuilder: (BuildContext context, int index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 5),
          child: Divider(
            color: Colors.grey,
          ),
        );
      },
      itemBuilder: (BuildContext context, int index) {
        return Column(
          children: [
            if (lsHotel[index].canceledBy == null &&
                lsHotel[index].rejectedBy == null)
              leftRightString(
                  lsHotel[index].hotelName,
                  lsHotel[index].dateRangeHotel,
                  colorIcon(lsHotel[index]),
                  Colors.black),
            if ((booked || issued) &&
                lsHotel[index].bookedAttachment != null &&
                lsHotel[index].canceledBy == null &&
                lsHotel[index].rejectedBy == null)
              leftRightStringTap('Guarantee Letter', 'Lihat dokumen',
                  Icons.file_copy, Colors.blue, callBack: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ViewFile(
                            url: lsHotel[index].urlAttachment,
                          )),
                );
              }),
          ],
        );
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

  Widget routeNote(BusinessTripRoute route, bool booked, bool issued,
      bool approved, bool request,
      {bool lastRoute = false}) {
    return Container(
        padding: const EdgeInsets.only(left: 5, right: 5),
        child: Column(
          children: [
            Align(
              alignment: Alignment.center,
              child: Text(
                'Rute Perjalanan',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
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
            if (booked || issued)
              if (route.airlinesName != null)
                leftRightString('Maskapai', route.airlinesName ?? '',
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
            if (route.newRouteReschedule)
              Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Rescheduled',
                    style: TextStyle(
                        color: Colors.blue, fontSize: 13 * appData.fontValue()),
                  )),
            if (route.rescheduledFrom != null)
              detailReschedule(route.rescheduledFrom),

            if (booked && route.bookingTransport.isNotEmpty)
              leftRightStringTap('Booking Transport', 'Lihat dokumen',
                  Icons.file_copy, Colors.blue, callBack: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ViewFile(
                            url: route.bookingTransport[0].urlAttachment,
                          )),
                );
              }),
            if (booked)
              leftRightString(
                  'Status',
                  route.bookingTransport.isNotEmpty ? 'Booked' : 'On Process',
                  Icons.done,
                  route.bookingTransport.isNotEmpty
                      ? Colors.green
                      : Colors.red),
            if (issued)
              leftRightString('Status', 'Issued', Icons.done, Colors.green),
            if (issued && route.issuedRoute.isNotEmpty)
              leftRightStringTap(
                  'Tiket',
                  route.issuedRoute[0].ticketAttachment != null
                      ? 'Lihat tiket'
                      : 'Sedang di proses',
                  Icons.file_copy,
                  route.issuedRoute[0].ticketAttachment != null
                      ? Colors.blue
                      : Colors.red, callBack: () {
                if (route.issuedRoute[0].ticketAttachment != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ViewFile(
                              url: route.issuedRoute[0].urlAttachment,
                            )),
                  );
                }
              }),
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
            hotelList(route.hotels, booked, issued),
            // if (booked && route.bookingHotel.isNotEmpty)
            //   leftRightStringTap('Guarantee Letter', 'Lihat dokumen',
            //       Icons.file_copy, Colors.blue, callBack: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //           builder: (context) => ViewFile(
            //                 url: route.bookingHotel[0].urlAttachment,
            //               )),
            //     );
            //   }),
            const SizedBox(height: 15),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if ((approved || request) &&
                    route.canceledRouteBy == null &&
                    lastRoute &&
                    DateTime.now().isBefore(
                        route.dateStart.add(const Duration(hours: 23))))
                  actionButton(
                      callback: () {
                        AwesomeDialog(
                                context: context,
                                dialogType: DialogType.ERROR,
                                animType: AnimType.BOTTOMSLIDE,
                                title: 'Konfirmasi',
                                desc: 'Anda yakin ingin membatalkan rute ini ?',
                                btnOkColor: kPrimaryColor,
                                btnOkOnPress: () async {
                                  bool successCancel = await showDialog(
                                    context: context,
                                    builder: (context) => FutureProgressDialog(
                                        bloc.cancelRuoute(route)),
                                  );
                                  if (successCancel) {
                                    await AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.SUCCES,
                                      animType: AnimType.BOTTOMSLIDE,
                                      title: 'Informasi',
                                      desc: 'Sukses membatalkan rute',
                                      btnOkColor: kPrimaryColor,
                                      btnOkOnPress: () {},
                                    ).show();
                                  } else {
                                    AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.ERROR,
                                      animType: AnimType.BOTTOMSLIDE,
                                      title: 'Informasi',
                                      desc: 'Gagal membatalkan rute',
                                      btnOkColor: kPrimaryColor,
                                      btnOkOnPress: () {},
                                    ).show();
                                  }
                                },
                                btnCancelOnPress: () {})
                            .show();
                      },
                      text: 'Batalkan Rute',
                      backgroundColor: Colors.red,
                      textColor: Colors.white),
                const SizedBox(width: 10),
                if (issued &&
                    route.issuedRoute.isNotEmpty &&
                    route.canceledRouteBy == null &&
                    DateTime.now().isBefore(
                        route.dateStart.add(const Duration(hours: 23))))
                  actionButton(
                      callback: () {
                        rescheduleBtmSheet(route);
                      },
                      text: 'Reschedule',
                      backgroundColor: Colors.blue,
                      textColor: Colors.white),
              ],
            ),
            const SizedBox(height: 10),
            if (booked &&
                route.bookingTransport.isNotEmpty &&
                route.issuedRoute.isEmpty)
              actionBooking(route),
          ],
        ));
  }

  Widget businessTripWidget(
          BusinessTripModel businessTripModel,
          bool booked,
          bool issued,
          bool unclosed,
          bool showPrintDocument,
          bool approved,
          bool request) =>
      Container(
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
                  'Pengajuan Perjalanan Dinas',
                  style: TextStyle(
                      fontSize: 18 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                // if (businessTripModel.rejecterNik == null &&
                //     businessTripModel.canceledBy == null &&
                //     businessTripModel.approverNIK == null &&
                //     !unclosed &&
                //     request)
                //   InkWell(
                //     onTap: () {
                //       action(businessTripModel);
                //     },
                //     child: const Icon(
                //       Icons.more_vert,
                //       color: Colors.black,
                //     ),
                //   ),
                if (businessTripModel.approverNIK != null && showPrintDocument)
                  InkWell(
                    onTap: () {
                      actionPrintDocument(businessTripModel);
                    },
                    child: const Icon(
                      Icons.more_vert,
                      color: Colors.black,
                    ),
                  ),
                if (unclosed)
                  InkWell(
                    onTap: () {
                      actionUncomplete(businessTripModel);
                    },
                    child: const Icon(
                      Icons.more_vert,
                      color: Colors.black,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            rowText(textLeft: 'Trip No', textRight: businessTripModel.id),
            rowText(
                textLeft: 'Karyawan',
                textRight: businessTripModel.requesterName),
            if (businessTripModel.approverName != null)
              rowText(
                  textLeft: 'Disetujui oleh',
                  textRight: businessTripModel.approverName),
            if (businessTripModel.rejecterName != null)
              rowText(
                  textLeft: 'Ditolak oleh',
                  textRight: businessTripModel.rejecterName),
            if (businessTripModel.rejecterNik != null)
              rowText(
                  textLeft: 'Catatan',
                  textRight: businessTripModel.rejectNotes ?? '-'),
            const SizedBox(height: 10),
            routeNoteList(businessTripModel, businessTripModel.routes, booked,
                issued, approved, request),
          ],
        ),
      );

  Widget lsBusinessTrip(List<BusinessTripModel> data,
          {bool booked = false,
          bool issued = false,
          bool unComplete = false,
          bool showPrintDocument = false,
          bool approved = false,
          bool request = false}) =>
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
                        child: businessTripWidget(
                            data[index],
                            booked,
                            issued,
                            unComplete,
                            showPrintDocument,
                            approved,
                            request))));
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
              title: 'Perjalanan Dinas',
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
                    text: 'Batal/Tolak',
                  ),
                  Tab(
                    text: 'Disetujui',
                  ),
                  Tab(
                    text: 'Reschedule',
                  ),
                  Tab(
                    text: 'Booked',
                  ),
                  Tab(
                    text: 'Issued',
                  ),
                ],
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // REQUESTED
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripModel>>(
                      stream: bloc.lsTripRequestedStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          if (snapshot.data.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsBusinessTrip(snapshot.data, request: true);
                        }
                      },
                    ),
                  ),

                  // // HOTEL
                  // BusinessTripRouteHotel(
                  //   bloc: bloc,
                  //   locations: widget.locations,
                  // ),

                  // CANCELED
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripModel>>(
                      stream: bloc.lsTripCancelRejectStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          if (snapshot.data.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsBusinessTrip(snapshot.data);
                        }
                      },
                    ),
                  ),
                  // APPROVED
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripModel>>(
                      stream: bloc.lsTripApprovedStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          if (snapshot.data.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsBusinessTrip(snapshot.data,
                              showPrintDocument: true, approved: true);
                        }
                      },
                    ),
                  ),
                  // REJECTED
                  // Container(
                  //   padding: const EdgeInsets.only(top: 10),
                  //   child: StreamBuilder<List<BusinessTripModel>>(
                  //     stream: bloc.lsTripRejectedStream,
                  //     // ignore: missing_return
                  //     builder: (BuildContext context, snapshot) {
                  //       if (!snapshot.hasData) {
                  //         return const Center(
                  //             child: CircularProgressIndicator());
                  //       } else {
                  //         if (snapshot.data.isEmpty) {
                  //           return const Center(
                  //               child: Text(
                  //             'Tidak Ada Data',
                  //             style: TextStyle(color: Colors.white),
                  //           ));
                  //         }
                  //         return lsBusinessTrip(snapshot.data);
                  //       }
                  //     },
                  //   ),
                  // ),

                  //RESCHEDULE
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripModel>>(
                      stream: bloc.lsTripRequestedRescheduleStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          if (snapshot.data.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsBusinessTrip(snapshot.data, request: true);
                        }
                      },
                    ),
                  ),
                  // BOOKED
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripModel>>(
                      stream: bloc.lsTripBookedStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          if (snapshot.data.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsBusinessTrip(snapshot.data, booked: true);
                        }
                      },
                    ),
                  ),
                  //ISSUED
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    child: StreamBuilder<List<BusinessTripModel>>(
                      stream: bloc.lsTripIssuedStream,
                      // ignore: missing_return
                      builder: (BuildContext context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else {
                          if (snapshot.data.isEmpty) {
                            return Center(
                                child: Text(
                              'Tidak Ada Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13 * appData.fontValue()),
                            ));
                          }
                          return lsBusinessTrip(snapshot.data, issued: true);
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
