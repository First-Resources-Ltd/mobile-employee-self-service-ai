import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class BusinessTripReschedule extends StatefulWidget {
  const BusinessTripReschedule({Key key, this.route, this.bloc})
      : super(key: key);
  final BusinessTripRoute route;
  final BusinessTripBloc bloc;

  @override
  State<BusinessTripReschedule> createState() => _BusinessTripRescheduleState();
}

class _BusinessTripRescheduleState extends State<BusinessTripReschedule> {
  BusinessTripRoute route;
  BusinessTripHotelModel selectedTripHotel = BusinessTripHotelModel();

  @override
  void initState() {
    route = widget.route;
    super.initState();
  }

  Widget rescheduleCalendar() {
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

  Future<DateTime> calendarRescheduleDialog() async {
    return await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return rescheduleCalendar();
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

  Widget selectDate() => InkWell(
        onTap: () async {
          DateTime selectedDate = await calendarRescheduleDialog();
          if (selectedDate != null) {
            route.dateStart = selectedDate;
            setState(() {});
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Tanggal Berangkat',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.edit,
                  color: Colors.blue,
                  size: 16,
                )
              ],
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
                Text(
                  route.dateStart == null ? 'Pilih Tanggal' : route.dateRange,
                  style: TextStyle(fontSize: 13 * appData.fontValue()),
                ),
              ],
            )
          ],
        ),
      );

  Widget selectTime() => InkWell(
        onTap: () async {
          DateTime result = await DatePicker.showTimePicker(context,
              showSecondsColumn: false);
          if (result != null) {
            TimeOfDay time =
                TimeOfDay(hour: result.hour, minute: result.minute);

            route.boardingTime01 = appData.format24Hour(time);
            setState(() {});
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Jam Berangkat',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.edit,
                  color: Colors.blue,
                  size: 16,
                )
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.timelapse,
                  color: Colors.grey,
                  size: 16,
                ),
                const SizedBox(width: 5),
                Text(
                  route.boardingTime01 ?? 'Pilih jam',
                  style: TextStyle(fontSize: 13 * appData.fontValue()),
                ),
              ],
            )
          ],
        ),
      );

  Widget ruteDetail() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (route.locationFromName != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: rowText(
                    textLeft: 'Lokasi awal', textRight: route.locationFromName),
              ),
            if (route.locationToName != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: rowText(
                    textLeft: 'Lokasi tujuan', textRight: route.locationToName),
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
              padding: const EdgeInsets.only(bottom: 8),
              child: selectDate(),
            ),
            selectTime()
          ],
        ),
      );

  Widget rescheduleWidget() => SingleChildScrollView(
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
                        'Reschedule Perjalanan',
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
            ruteDetail(),
            InkWell(
              onTap: () {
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
                            widget.bloc.rescheduleRuoute(route)),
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
    return rescheduleWidget();
  }
}
