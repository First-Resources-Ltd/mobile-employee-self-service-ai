import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class BusinessTripRequestHotel extends StatefulWidget {
  const BusinessTripRequestHotel(
      {Key key, this.route, this.hotels, this.bloc, this.hotel, this.lastHotel})
      : super(key: key);
  final BusinessTripRoute route;
  final List<HotelModel> hotels;
  final BusinessTripBloc bloc;
  final BusinessTripHotelModel hotel;
  final BusinessTripHotelModel lastHotel;

  @override
  State<BusinessTripRequestHotel> createState() =>
      _BusinessTripRequestHotelState();
}

class _BusinessTripRequestHotelState extends State<BusinessTripRequestHotel> {
  BusinessTripRoute route;
  BusinessTripHotelModel selectedTripHotel = BusinessTripHotelModel();

  @override
  void initState() {
    route = widget.route;

    super.initState();
  }

  Future saveNewHotel() async {
    selectedTripHotel.businessTripId = route.businessTripId;
    selectedTripHotel.routeId = route.id;
    bool result = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(widget.bloc.saveNewHotel(selectedTripHotel)),
    );
    if (result) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Pengajuan hotel berhasil',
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
        desc: 'Terjadi kesalahan saat pengajuan hotel',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future editHotel() async {
    selectedTripHotel.businessTripId = route.businessTripId;
    selectedTripHotel.routeId = route.id;
    bool result = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(widget.bloc.editHotel(selectedTripHotel)),
    );
    if (result) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Pengubahan hotel berhasil',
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
        desc: 'Terjadi kesalahan saat pengubahan hotel',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Widget hotelsWidget(BusinessTripRoute route) => Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hotel',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13 * appData.fontValue()),
            ),
            DropdownButtonFormField<HotelModel>(
                decoration: InputDecoration(
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[300]),
                  ),
                ),
                isExpanded: true,
                value: selectedTripHotel.hotelCode == null
                    ? null
                    : widget.hotels.firstWhere(
                        (e) => e.hotelCode == selectedTripHotel.hotelCode,
                        orElse: () => null),
                hint: Text(
                  "Pilih Hotel ...",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 13 * appData.fontValue()),
                ),
                items: widget.hotels
                    .map((x) => DropdownMenuItem(
                        value: x,
                        child: Text(
                          x.hotelName,
                          style: TextStyle(fontSize: 13 * appData.fontValue()),
                        )))
                    .toList(),
                onChanged: (value) {
                  route.hotels ?? [];
                  selectedTripHotel.hotelCode = value.hotelCode;
                  selectedTripHotel.hotelName = value.hotelName;
                  setState(() {});
                }),
          ],
        ),
      );

  // DateTime maxDate() {
  //   if (widget.route.dateEnd == null) {
  //     return null;
  //   }
  //   if (DateFormat('yyyy-MM-dd').format(widget.route.dateStart) ==
  //       DateFormat('yyyy-MM-dd').format(widget.route.dateEnd)) {
  //     return widget.route.dateEnd.add(const Duration(hours: 23));
  //   }
  //   return widget.route.dateEnd;
  // }

  Widget calendarHotel() {
    DateTime start =
        widget.lastHotel == null ? route.dateStart : widget.lastHotel.checkOut;
    DateTime end;
    if (route.dateEnd != null) {
      end = route.dateEnd.add(const Duration(hours: 23));
    }
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.3,
      child: SfDateRangePicker(
          // minDate: widget.route.dateStart,
          // maxDate: maxDate(),
          minDate: start,
          maxDate: end,
          showNavigationArrow: true,
          todayHighlightColor: Colors.white,
          initialSelectedRange: PickerDateRange(
              selectedTripHotel.checkIn, selectedTripHotel.checkOut),
          navigationDirection: DateRangePickerNavigationDirection.vertical,
          onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
            selectedTripHotel.checkIn = args.value.startDate;
            selectedTripHotel.checkOut =
                args.value.endDate ?? args.value.startDate;
            setState(() {});
          },
          selectionMode: DateRangePickerSelectionMode.range),
    );
  }

  Widget hotelWidget(BusinessTripRoute route) => Column(
        children: [hotelsWidget(route), calendarHotel()],
      );

  Widget singleTripHotel() => SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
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
                        'Pengajuan Hotel',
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
            hotelWidget(route),
            InkWell(
              onTap: () {
                if (selectedTripHotel.hotelCode == null) {
                  Fluttertoast.showToast(msg: 'Hotel belum dipilih');
                  return;
                }
                if (selectedTripHotel.checkIn == null) {
                  Fluttertoast.showToast(
                      msg: 'Tanggal check in / check out belum dipilih');
                  return;
                }
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.WARNING,
                  animType: AnimType.BOTTOMSLIDE,
                  title: 'Konfirmasi',
                  desc: widget.hotel == null
                      ? 'Apakah anda yakin ingin mengajukan hotel baru ?'
                      : 'Apakah anda yakin ingin ubah permintaan hotel ini ?',
                  btnOkColor: kPrimaryColor,
                  btnOkText: "Ya, Yakin",
                  btnCancelOnPress: () {},
                  btnOkOnPress: () async {
                    if (widget.hotel == null) {
                      await saveNewHotel();
                    } else {
                      await editHotel();
                    }
                  },
                ).show();

                // if (route.hotels.isEmpty) {
                //   Fluttertoast.showToast(
                //       msg: 'Pilih Hotel & Tanggal Check in');
                //   return;
                // }
                // if (route.hotels[0].hotelCode == null ||
                //     routes[0].hotels[0].checkIn == null) {
                //   Fluttertoast.showToast(
                //       msg: 'Pilih Hotel & Tanggal Check in');
                //   return;
                // } else {
                //   Navigator.pop(context, routes);
                // }
              },
              child: Container(
                height: 60,
                decoration: const BoxDecoration(color: Color(0xFF187A95)),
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
      );

  @override
  Widget build(BuildContext context) {
    if (widget.hotel != null) {
      selectedTripHotel = widget.hotel;
      setState(() {});
    }

    return singleTripHotel();
  }
}
