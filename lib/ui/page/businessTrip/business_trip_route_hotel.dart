import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:mobile_employee_self_service/model/location_model.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_request_hotel.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';

class BusinessTripRouteHotel extends StatefulWidget {
  const BusinessTripRouteHotel(
      {Key key, this.bloc, this.locations, this.tripNo})
      : super(key: key);
  final BusinessTripBloc bloc;
  final List<LocationModel> locations;
  final String tripNo;

  @override
  State<BusinessTripRouteHotel> createState() => _BusinessTripRouteHotelState();
}

class _BusinessTripRouteHotelState extends State<BusinessTripRouteHotel> {
  Future cancelHotel(BusinessTripHotelModel data) async {
    bool result = await showDialog(
      context: context,
      builder: (context) => FutureProgressDialog(widget.bloc.cancelHotel(data)),
    );
    if (result) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Pembatalan hotel berhasil',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Terjadi kesalahan saat pembatalan hotel',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Widget actionButton(
          {Function callback, Color backgroundColor, IconData icon}) =>
      InkWell(
        onTap: callback,
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            height: 30,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: backgroundColor ?? Colors.white),
            child: Center(
              child: Row(
                children: [
                  if (icon != null)
                    Icon(
                      icon,
                      color: Colors.white,
                    ),
                ],
              ),
            )),
      );

  Widget hotelList(
      List<BusinessTripHotelModel> lsHotel, BusinessTripRoute route) {
    bool isMisi = route.isMisi;
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: lsHotel.length,
      separatorBuilder: (BuildContext context, int index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 5),
          child: Divider(
            color: Colors.black,
          ),
        );
      },
      itemBuilder: (BuildContext context, int index) {
        return Column(
          children: [
            leftRightString(lsHotel[index].hotelName,
                lsHotel[index].dateRangeHotel, Icons.hotel, Colors.black),
            // if (lsHotel[index].bookedAttachment != null)
            //   leftRightStringTap('Guarantee Letter', 'Lihat dokumen',
            //       Icons.file_copy, Colors.blue, callBack: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //           builder: (context) => ViewFile(
            //                 url: lsHotel[index].urlAttachment,
            //               )),
            //     );
            //   }),
            leftRightString('Status', lsHotel[index].status, Icons.done,
                lsHotel[index].colorStatus,
                fontWeight: FontWeight.bold),
            const SizedBox(height: 5),
            if (lsHotel[index].rejectedBy == null &&
                lsHotel[index].canceledBy == null)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () async {
                      BusinessTripHotelModel lastHotel;
                      if (index > 0) {
                        List<BusinessTripHotelModel> filterHotel =
                            lsHotel.getRange(0, index - 1).toList();
                        List<BusinessTripHotelModel> hotelNotReject =
                            filterHotel
                                .where((e) =>
                                    e.canceledBy == null &&
                                    e.rejectedBy == null)
                                .toList();
                        if (hotelNotReject.isNotEmpty) {
                          lastHotel = hotelNotReject.last;
                        }
                      }

                      List<String> city = [];
                      if (route.locationToCode != null &&
                          route.cityToCode == null) {
                        LocationModel lokasiTujuan = widget.locations
                            .firstWhere(
                                (e) => e.locationCode == route.locationToCode,
                                orElse: () => null);
                        if (lokasiTujuan != null) {
                          city.add(lokasiTujuan.cityCode);
                        }
                      }
                      if (route.cityToCode != null) {
                        city.add(route.cityToCode);
                      }

                      List<HotelModel> hotels = await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                                widget.bloc
                                    .getHotels(appData.user.nik, city, isMisi),
                                message: Text(
                                  'Mengambil data hotel, Silahkan Tunggu ...',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                              ));
                      requestHotelBottomSheet(route, hotels, lastHotel,
                          hotel: lsHotel[index]);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      child: Text(
                        'Ubah',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13 * appData.fontValue()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () {
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.WARNING,
                        animType: AnimType.BOTTOMSLIDE,
                        title: 'Konfirmasi',
                        desc:
                            'Apakah anda yakin ingin membatalkan pengajuan hotel ini ?',
                        btnOkColor: kPrimaryColor,
                        btnOkText: "Ya, Yakin",
                        btnCancelOnPress: () {},
                        btnOkOnPress: () async {
                          await cancelHotel(lsHotel[index]);
                        },
                      ).show();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      child: Text(
                        'Batal',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13 * appData.fontValue()),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  Future requestHotelBottomSheet(BusinessTripRoute route,
      List<HotelModel> lsHotel, BusinessTripHotelModel lastHotel,
      {BusinessTripHotelModel hotel}) async {
    return await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
        ),
        builder: (context) {
          return BusinessTripRequestHotel(
            route: route,
            hotels: lsHotel,
            bloc: widget.bloc,
            hotel: hotel,
            lastHotel: lastHotel,
          );
        });
  }

  // Widget routeHotel(BusinessTripRoute route) => Container(
  //     padding: const EdgeInsets.only(left: 5, right: 5),
  //     child: Column(
  //       children: [
  //         if (route.cityFromCode != null)
  //           leftRightString(
  //               'Kota', route.routeCity, Icons.airplane_ticket, Colors.black),
  //         if (route.locationToCode != null)
  //           leftRightString('Lokasi', route.routeLocation,
  //               Icons.airplane_ticket, Colors.black),
  //         leftRightString(
  //             'Tanggal', route.dateRange, Icons.calendar_today, Colors.black),
  //         if (route.hotels.isNotEmpty)
  //           const Align(
  //             alignment: Alignment.center,
  //             child: Text(
  //               'Hotel',
  //               style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
  //             ),
  //           ),
  //         hotelList(route.hotels),
  //         const SizedBox(height: 15),
  //         if (route.canceledRouteBy != null)
  //           const Align(
  //             alignment: Alignment.centerRight,
  //             child: Text(
  //               'Dibatalkan',
  //               style: TextStyle(
  //                   color: Colors.red,
  //                   fontWeight: FontWeight.bold,
  //                   fontStyle: FontStyle.italic),
  //             ),
  //           ),
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.end,
  //           children: [
  //             actionButton(
  //                 callback: () async {
  //                   List<String> city = [];
  //                   if (route.locationToCode != null &&
  //                       route.cityToCode == null) {
  //                     LocationModel lokasiTujuan = widget.locations.firstWhere(
  //                         (e) => e.locationCode == route.locationToCode,
  //                         orElse: () => null);
  //                     if (lokasiTujuan != null) {
  //                       city.add(lokasiTujuan.cityCode);
  //                     }
  //                   }
  //                   if (route.cityToCode != null) {
  //                     city.add(route.cityToCode);
  //                   }

  //                   List<HotelModel> lsHotel = await showDialog(
  //                       context: context,
  //                       builder: (context) => FutureProgressDialog(
  //                             widget.bloc.getHotels(appData.user.nik, city),
  //                             message: const Text(
  //                               'Mengambil data hotel, Silahkan Tunggu ...',
  //                               style: TextStyle(fontWeight: FontWeight.bold),
  //                             ),
  //                           ));
  //                   requestHotelBottomSheet(route, lsHotel);
  //                 },
  //                 text: 'Ajukan hotel',
  //                 backgroundColor: Colors.blue,
  //                 textColor: Colors.white),
  //             const SizedBox(width: 10),
  //           ],
  //         ),
  //       ],
  //     ));

  Widget btnNewHotel(BusinessTripRoute route) => actionButton(
      callback: () async {
        List<String> city = [];
        BusinessTripHotelModel lastHotel;
        List<BusinessTripHotelModel> hotelNotReject = route.hotels
            .where((e) => e.canceledBy == null && e.rejectedBy == null)
            .toList();
        if (hotelNotReject.isNotEmpty) {
          lastHotel = hotelNotReject.last;
        }
        if (route.locationToCode != null && route.cityToCode == null) {
          LocationModel lokasiTujuan = widget.locations.firstWhere(
              (e) => e.locationCode == route.locationToCode,
              orElse: () => null);
          if (lokasiTujuan != null) {
            city.add(lokasiTujuan.cityCode);
          }
        }
        if (route.cityToCode != null) {
          city.add(route.cityToCode);
        }
        bool isMisi = route.isMisi;
        List<HotelModel> lsHotel = await showDialog(
            context: context,
            builder: (context) => FutureProgressDialog(
                  widget.bloc.getHotels(appData.user.nik, city, isMisi),
                  message: Text(
                    'Mengambil data hotel, Silahkan Tunggu ...',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue()),
                  ),
                ));
        requestHotelBottomSheet(route, lsHotel, lastHotel);
      },
      icon: Icons.add,
      backgroundColor: kPrimaryColor);

  Widget hotelsWidget(BusinessTripRoute route) => Container(
        margin: const EdgeInsets.fromLTRB(8, 3, 8, 8),
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pengajuan Hotel',
                  style: TextStyle(
                      fontSize: 16 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                btnNewHotel(route)
              ],
            ),
            const SizedBox(height: 15),
            rowText(textLeft: 'Trip No', textRight: route.businessTripId),
            rowText(textLeft: 'Tujuan', textRight: route.tujuan),
            rowText(textLeft: 'Tanggal', textRight: route.dateRange),
            if (route.hotels.isNotEmpty)
              Align(
                alignment: Alignment.center,
                child: Text('Hotel',
                    style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16 * appData.fontValue())),
              ),
            hotelList(route.hotels, route)
          ],
        ),
      );

  Widget lsHotels(List<BusinessTripRoute> data) => MediaQuery.removePadding(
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
                    child: ScaleAnimation(child: hotelsWidget(data[index]))));
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
        child: Container(
      height: MediaQuery.of(context).size.height,
      decoration: lightDecoration,
      child: Column(children: [
        const CustomAppBar(
          title: '',
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.only(top: 10),
            child: StreamBuilder<List<BusinessTripRoute>>(
              stream: widget.bloc.lsTripRouteHotelStream,
              // ignore: missing_return
              builder: (BuildContext context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                } else {
                  List<BusinessTripRoute> lsRoute = [];
                  lsRoute = snapshot.data
                      .where((e) => e.businessTripId == widget.tripNo)
                      .toList();

                  if (lsRoute.isEmpty) {
                    return Center(
                        child: Text(
                      'Tidak Ada Data',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 13 * appData.fontValue()),
                    ));
                  }

                  return lsHotels(lsRoute);
                }
              },
            ),
          ),
        )
      ]),
    ));
  }
}
