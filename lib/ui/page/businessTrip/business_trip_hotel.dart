import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:mobile_employee_self_service/model/location_model.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class BusinessTripHotel extends StatefulWidget {
  const BusinessTripHotel(
      {Key key,
      this.routes,
      this.title,
      this.hotelIdx,
      this.routeIdx,
      this.bloc,
      this.location,
      this.isMisi})
      : super(key: key);
  final List<BusinessTripRoute> routes;
  final String title;
  final int hotelIdx;
  final int routeIdx;
  final List<LocationModel> location;
  final BusinessTripBloc bloc;
  final bool isMisi;

  @override
  _BusinessTripHotelState createState() => _BusinessTripHotelState();
}

class _BusinessTripHotelState extends State<BusinessTripHotel> {
  List<BusinessTripRoute> routes;
  List<HotelModel> hotels = [];
  List<BusinessTripHotelModel> businessTripHotel;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 100), () async {
      await initialRute();
      loadingInitData();
    });
  }

  initialRute() async {
    routes = await appData.copyObjectWithoutReference(widget.routes);
    // routes = widget.routes
    //     .map((e) => BusinessTripRoute(
    //         id: e.id,
    //         businessTripId: e.businessTripId,
    //         locationFromCode: e.locationFromCode,
    //         locationFromName: e.locationFromName,
    //         locationToCode: e.locationToCode,
    //         locationToName: e.locationToName,
    //         cityFromCode: e.cityFromCode,
    //         cityFrom: e.cityFrom,
    //         cityToCode: e.cityToCode,
    //         cityTo: e.cityTo,
    //         dateStart: e.dateStart,
    //         dateEnd: e.dateEnd,
    //         estimationDateEnd: e.estimationDateEnd,
    //         boardingTime01: e.boardingTime01,
    //         boardingTime02: e.boardingTime02,
    //         roundTrip: e.roundTrip,
    //         processByOM: e.processByOM,
    //         transportation: e.transportation,
    //         purpose: e.purpose,
    //         enableFrom: e.enableFrom,
    //         enableTo: e.enableTo,
    //         bookingTransport: e.bookingTransport,
    //         bookingHotel: e.bookingHotel,
    //         issuedRoute: e.issuedRoute,
    //         hotels: e.hotels ?? [],
    //         expanded: e.expanded))
    //     .toList();
  }

  loadingInitData() async {
    await showDialog(
        context: context,
        builder: (context) => FutureProgressDialog(
              getHotel(),
              message: Text(
                'Mengambil data hotel, Silahkan Tunggu ...',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * appData.fontValue()),
              ),
            ));
  }

  getHotel() async {
    List<String> cities = [];
    for (var x in routes) {
      if (x.locationToCode != null && x.cityToCode == null) {
        LocationModel lokasiTujuan = widget.location.firstWhere(
            (e) => e.locationCode == x.locationToCode,
            orElse: () => null);
        if (lokasiTujuan != null) {
          cities.add(lokasiTujuan.cityCode);
        }
      }
      if (x.cityToCode != null) {
        cities.add(x.cityToCode);
      }
    }
    hotels = await widget.bloc
        .getHotels(appData.user.nik, cities.toSet().toList(), widget.isMisi);
    setState(() {});
  }

  DateTime getMinDate(int idx, BusinessTripRoute route, DateTime minDate) {
    if (idx > 0) {
      if (route.hotels[idx - 1].checkIn != null) {
        return route.hotels[idx - 1].checkIn.add(const Duration(days: 1));
      } else {
        return minDate;
      }
    }
    return minDate;
  }

  Widget dateCalendar(BusinessTripHotelModel data, BusinessTripRoute route,
          DateTime minDate, DateTime maxDate, int indexHotel) =>
      Center(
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
                    minDate: getMinDate(indexHotel, route, minDate),
                    maxDate: maxDate,
                    initialSelectedRange:
                        PickerDateRange(data.checkIn, data.checkOut),
                    onSelectionChanged:
                        (DateRangePickerSelectionChangedArgs args) {
                      data.checkIn = args.value.startDate;
                      data.checkOut =
                          args.value.endDate ?? args.value.startDate;
                    },
                    selectionMode: DateRangePickerSelectionMode.range),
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
                          Navigator.pop(context);
                        }),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Future calendarDialog(BusinessTripHotelModel data, BusinessTripRoute route,
      DateTime minDate, DateTime maxDate, int indexHotel) async {
    await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return dateCalendar(data, route, minDate, maxDate, indexHotel);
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

  Widget dateHotel(BusinessTripHotelModel data, BusinessTripRoute route,
          DateTime minDate, DateTime maxDate, int indexHotel) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(15, 0, 8, 8),
        child: InkWell(
          onTap: () async {
            await calendarDialog(data, route, minDate, maxDate, indexHotel);
            setState(() {});
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tanggal Check in / out',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * appData.fontValue()),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month,
                    color: Colors.grey,
                    size: 16,
                  ),
                  const SizedBox(width: 5),
                  if (data.dateRangeHotel == '')
                    Text(
                      'Pilih Tanggal',
                      style: TextStyle(fontSize: 13 * appData.fontValue()),
                    ),
                  if (data.dateRangeHotel != '')
                    Text(
                      data.dateRangeHotel,
                      style: TextStyle(fontSize: 13 * appData.fontValue()),
                    ),
                ],
              )
            ],
          ),
        ),
      );

  Widget hotelsWidget(BusinessTripRoute route, BusinessTripHotelModel hotel) {
    String cityTo = '';
    if (route.cityToCode != null) {
      cityTo = route.cityToCode;
    }
    if (route.locationToCode != null) {
      LocationModel lokasiTujuan = widget.location.firstWhere(
          (e) => e.locationCode == route.locationToCode,
          orElse: () => null);
      if (lokasiTujuan != null) {
        cityTo = lokasiTujuan.cityCode;
      }
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hotel',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          InkWell(
            onTap: () {
              if (hotels.where((e) => e.cityCode == cityTo).toList().isEmpty) {
                Fluttertoast.showToast(
                    msg: 'Hotel tidak ada, silahkan hubungi HRD');
              }
            },
            child: DropdownButtonFormField<HotelModel>(
                decoration: InputDecoration(
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[300]),
                  ),
                ),
                isExpanded: true,
                value: hotel == null
                    ? null
                    : route.hotels.isEmpty
                        ? null
                        : hotels.firstWhere(
                            (e) => e.hotelCode == hotel.hotelCode,
                            orElse: () => null),
                hint: Text(
                  "Pilih Hotel ...",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 13 * appData.fontValue()),
                ),
                items: hotels
                    .where((e) => e.cityCode == cityTo)
                    .toList()
                    .map((x) => DropdownMenuItem(
                        value: x,
                        child: Text(
                          x.hotelName,
                          style: TextStyle(fontSize: 13 * appData.fontValue()),
                        )))
                    .toList(),
                onChanged: (value) {
                  hotel.hotelCode = value.hotelCode;
                  hotel.hotelName = value.hotelName;
                  setState(() {});
                }),
          ),
        ],
      ),
    );
  }

  DateTime getMaxDate(int idx) {
    if (idx + 1 < routes.length) {
      return routes[idx + 1].dateStart;
    }
    return null;
  }

  Widget hotelWidget(BusinessTripRoute route, int idx, DateTime maxDate) =>
      ListView.separated(
        shrinkWrap: true,
        itemCount: route.hotels.length,
        separatorBuilder: (BuildContext context, int index) {
          return const Padding(
            padding: EdgeInsets.only(left: 5, right: 5),
            child: Divider(
              height: 5,
              color: Colors.black,
            ),
          );
        },
        itemBuilder: (BuildContext context, int index) {
          DateTime minDate;

          if (index > 0) {
            minDate = route.hotels[index - 1].checkOut;
          }
          minDate ??= route.dateStart;
          if (maxDate != null) {
            if (minDate.compareTo(maxDate) == 0) {
              maxDate = minDate.add(const Duration(hours: 1));
            }
          }

          return Column(
            children: [
              hotelsWidget(route, route.hotels[index]),
              dateHotel(route.hotels[index], route, minDate, maxDate, index)
            ],
          );
        },
      );

  Widget titleRoute(BusinessTripRoute route, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rute ${index + 1}',
          style: TextStyle(
              fontSize: 14 * appData.fontValue(), fontWeight: FontWeight.bold),
        ),
        // if (route.cityFrom != null && route.cityTo != null)
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tujuan',
                  style: TextStyle(
                      fontSize: 12 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'Tanggal',
                  style: TextStyle(
                      fontSize: 12 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                )
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ' : ${route.tujuan}',
                  style: TextStyle(
                      fontSize: 12 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  " :  ${route.dateStart == null ? 'Belum dipilih' : DateFormat('dd MMM yyyy').format(route.dateStart)}",
                  style: TextStyle(
                      fontSize: 12 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                )
              ],
            ),
          ],
        ),
      ],
    );
  }

  bool enableHotel(int idx) {
    if (routes[idx].cityToCode == appData.user.currentJob.cityCode) {
      return false;
    }
    // return true;
    List<BusinessTripRoute> checkRouteSameDay = routes
        .where((e) =>
            DateFormat('yyyy-MM-dd').format(e.dateStart) ==
            DateFormat('yyyy-MM-dd').format(routes[idx].dateStart))
        .toList();
    // JIK TIDAK MULTIPLE DATE, MAKA ENABLE
    if (checkRouteSameDay.length == 1) {
      return true;
    } else {
      //CHECK JIKA HOTEL BELUM DIPILIH, MAKA ENABLE
      BusinessTripRoute ruteSameDaySelectHotel = checkRouteSameDay.firstWhere(
          (x) =>
              DateFormat('yyyy-MM-dd').format(x.dateStart) ==
                  DateFormat('yyyy-MM-dd').format(routes[idx].dateStart) &&
              x.hotels.isNotEmpty,
          orElse: () => null);

      if (ruteSameDaySelectHotel == null) {
        return true;
      }
      if (routes[idx].hotels.isNotEmpty) {
        if (ruteSameDaySelectHotel.hotels[0].hotelCode ==
                routes[idx].hotels[0].hotelCode ??
            '') {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    }
  }

  Widget btnAddHotel(BusinessTripRoute route) => InkWell(
        onTap: () async {
          route.hotels.add(BusinessTripHotelModel());
          setState(() {});
        },
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.all(Radius.circular(5))),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, color: Colors.white),
              Text(
                'Tambah',
                style: TextStyle(
                    color: Colors.white, fontSize: 13 * appData.fontValue()),
              ),
            ],
          ),
        ),
      );

  Widget generateHotel(List<BusinessTripRoute> routes) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: routes.length,
            itemBuilder: (BuildContext context, int index) {
              if (routes[index].hotels == null) {
                routes[index].hotels = [];
              }
              DateTime maxDate;
              if (index < routes.length - 1) {
                maxDate = routes[index + 1].dateStart;
              }
              return IgnorePointer(
                ignoring: !enableHotel(index),
                child: ExpansionTile(
                  collapsedTextColor: Colors.white,
                  textColor: Colors.black,
                  collapsedIconColor: Colors.white,
                  collapsedBackgroundColor: Colors.cyan,
                  title: Container(child: titleRoute(routes[index], index)),
                  initiallyExpanded: index == 0 ? true : false,
                  children: [
                    hotelWidget(routes[index], index, maxDate),
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(15, 10, 10, 10),
                          child: btnAddHotel(routes[index]),
                        )),
                    const SizedBox(
                      height: 10,
                    )
                  ],
                ),
              );
            },
          ),
        ),
      );

  Widget hotelTripWidget() => Align(
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.all(10),
          width: MediaQuery.of(context).size.width * 0.9,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                        height: 50,
                        decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(15),
                                topRight: Radius.circular(15))),
                        child: Center(
                          child: Text(
                            widget.title,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20 * appData.fontValue(),
                                fontWeight: FontWeight.bold),
                          ),
                        )),
                    Positioned(
                        top: 5,
                        bottom: 5,
                        right: 10,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                  shape: BoxShape.circle, color: Colors.white),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.black,
                                size: 15,
                              )),
                        ))
                  ],
                ),
                generateHotel(routes),
                Column(
                  children: [
                    InkWell(
                      onTap: () {
                        List<BusinessTripHotelModel> lsHotelNotComplete = [];
                        for (var route in routes) {
                          for (var hotel in route.hotels) {
                            if (hotel != null) {
                              if (hotel.hotelCode == null ||
                                  hotel.checkIn == null) {
                                lsHotelNotComplete.add(hotel);
                              }
                            }
                          }
                        }
                        if (lsHotelNotComplete.isNotEmpty) {
                          Fluttertoast.showToast(
                              msg: 'Pilih Hotel & Tanggal Check in');
                          return;
                        } else {
                          Navigator.pop(context, routes);
                        }
                      },
                      child: Container(
                        height: 60,
                        decoration: const BoxDecoration(
                            color: Color(0xFF187A95),
                            borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(15),
                                bottomRight: Radius.circular(15))),
                        child: Center(
                          child: Text(
                            'SIMPAN',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20 * appData.fontValue(),
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      backgroundColor: Colors.transparent,
      body: routes == null ? Container() : hotelTripWidget(),
    ));
  }
}
