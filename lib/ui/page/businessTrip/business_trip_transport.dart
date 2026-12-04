import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:mobile_employee_self_service/widget/button.dart';

class BusinessTripTransport extends StatefulWidget {
  const BusinessTripTransport(
      {Key key,
      this.routes,
      this.title,
      this.idxTransport,
      this.selectedTransport,
      this.selectedDestination,
      this.selectedRute})
      : super(key: key);
  final List<BusinessTripRoute> routes;
  final String title;
  final int idxTransport;
  final CanvasModel selectedTransport;
  final CanvasModel selectedDestination;
  final int selectedRute;
  @override
  _BusinessTripTransportState createState() => _BusinessTripTransportState();
}

class _BusinessTripTransportState extends State<BusinessTripTransport> {
  List<BusinessTripRoute> routes = [];
  int selectedIdxOtherTransport;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    initialRoute();
  }

  Future initialRoute() async {
    if (widget.selectedRute != 0) {
      routes = await appData.copyObjectWithoutReference(widget.routes);
    } else {
      routes = widget.routes
          .map((e) => BusinessTripRoute(
              id: e.id,
              isMisi: e.isMisi,
              businessTripId: e.businessTripId,
              locationFromCode: e.locationFromCode,
              locationFromName: e.locationFromName,
              locationToCode: e.locationToCode,
              locationToName: e.locationToName,
              cityFromCode: e.cityFromCode,
              cityFrom: e.cityFrom,
              cityToCode: e.cityToCode,
              cityTo: e.cityTo,
              dateStart: e.dateStart,
              dateEnd: e.dateEnd,
              estimationDateEnd: e.estimationDateEnd,
              boardingTime01: e.transportation == widget.selectedTransport.name ||
                      widget.selectedTransport.child.firstWhere((x) => x == e.transportation, orElse: () => null) !=
                          null
                  ? e.boardingTime01
                  : null,
              boardingTime02:
                  e.transportation == widget.selectedTransport.name ||
                          widget.selectedTransport.child.firstWhere(
                                  (x) => x == e.transportation,
                                  orElse: () => null) !=
                              null
                      ? e.boardingTime02
                      : null,
              roundTrip: e.roundTrip,
              processByOM: e.processByOM,
              transportation: e.transportation == widget.selectedTransport.name ||
                      widget.selectedTransport.child.firstWhere((x) => x == e.transportation, orElse: () => null) != null
                  ? e.transportation
                  : null,
              purpose: e.purpose,
              enableFrom: e.enableFrom,
              enableTo: e.enableTo,
              bookingTransport: e.bookingTransport,
              bookingHotel: e.bookingHotel,
              issuedRoute: e.issuedRoute,
              expanded: e.expanded,
              destination: e.destination))
          .toList();
    }

    setState(() {});
  }

  Widget transportWidget(BusinessTripRoute route) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (route.destination.code != 'DP')
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
              child: Text(
                'Kota : ${route.cityFrom} - ${route.cityTo}',
                style: TextStyle(
                    color: Colors.grey, fontSize: 16 * appData.fontValue()),
                maxLines: 2,
              ),
            ),
          if (route.destination.code == 'DP')
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
              child: Text(
                'Lokasi : ${route.locationFromName} - ${route.locationToName}',
                style: TextStyle(
                    color: Colors.grey, fontSize: 16 * appData.fontValue()),
                maxLines: 2,
              ),
            ),
          Row(
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
                            child: Text(
                              'Tanggal Berangkat :',
                              style: TextStyle(
                                  fontSize: 16 * appData.fontValue(),
                                  color: Colors.grey),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                            child: Text(
                              DateFormat('dd MMM yyyy').format(route.dateStart),
                              style: TextStyle(
                                  fontSize: 16 * appData.fontValue(),
                                  color: Colors.grey),
                            ),
                          ),
                          Padding(
                              padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jam Berangkat',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13 * appData.fontValue()),
                                  ),
                                  InkWell(
                                    onTap: () async {
                                      DateTime result =
                                          await DatePicker.showTimePicker(
                                              context,
                                              showSecondsColumn: false);
                                      if (result != null) {
                                        TimeOfDay time = TimeOfDay(
                                            hour: result.hour,
                                            minute: result.minute);
                                        if (widget.idxTransport != 2) {
                                          route.transportation =
                                              widget.selectedTransport.name;
                                        }

                                        route.boardingTime01 =
                                            appData.format24Hour(time);
                                        setState(() {});
                                      }
                                    },
                                    child: TextFormField(
                                      validator: (value) =>
                                          route.boardingTime01 == null
                                              ? 'Wajib diisi'
                                              : null,
                                      enabled: false,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      decoration: InputDecoration(
                                        errorStyle:
                                            const TextStyle(color: Colors.red),
                                        hintText:
                                            route.boardingTime01 ?? 'Pilih Jam',
                                        hintStyle: TextStyle(
                                            fontWeight: FontWeight.normal,
                                            color: route.boardingTime01 == null
                                                ? Colors.grey
                                                : Colors.black),
                                        enabledBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.grey[400],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: route.roundTrip ?? false
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 2, 8, 0),
                                  child: Text(
                                    'Tanggal Pulang :',
                                    style: TextStyle(
                                        fontSize: 16 * appData.fontValue(),
                                        color: Colors.grey),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 2, 8, 8),
                                  child: Text(
                                    DateFormat('dd MMM yyyy')
                                        .format(route.dateEnd),
                                    style: TextStyle(
                                        fontSize: 16 * appData.fontValue(),
                                        color: Colors.grey),
                                  ),
                                ),
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(8, 2, 8, 8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Jam Pulang',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize:
                                                  13 * appData.fontValue()),
                                        ),
                                        InkWell(
                                          onTap: () async {
                                            DateTime result =
                                                await DatePicker.showTimePicker(
                                                    context,
                                                    showSecondsColumn: false);
                                            if (result != null) {
                                              TimeOfDay time = TimeOfDay(
                                                  hour: result.hour,
                                                  minute: result.minute);
                                              route.boardingTime02 =
                                                  appData.format24Hour(time);
                                              setState(() {});
                                            }
                                          },
                                          child: TextFormField(
                                            validator: (value) => route
                                                        .roundTrip &&
                                                    route.boardingTime02 == null
                                                ? 'Wajib diisi'
                                                : null,
                                            enabled: false,
                                            textCapitalization:
                                                TextCapitalization.sentences,
                                            decoration: InputDecoration(
                                              errorStyle: const TextStyle(
                                                  color: Colors.red),
                                              hintText: route.boardingTime02 ??
                                                  'Pilih Jam',
                                              hintStyle: TextStyle(
                                                  fontWeight: FontWeight.normal,
                                                  color: route.boardingTime02 ==
                                                          null
                                                      ? Colors.grey
                                                      : Colors.black),
                                              enabledBorder:
                                                  UnderlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Colors.grey[400],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )),
                              ],
                            )
                          : Container(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.idxTransport == 2)
            Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transportasi',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue()),
                    ),
                    InkWell(
                      onTap: () async {
                        String transport = await otherTransportBtmSheet();
                        setState(() {
                          route.transportation = transport;
                        });
                      },
                      child: TextFormField(
                        enabled: false,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          errorStyle: const TextStyle(color: Colors.red),
                          hintText:
                              route.transportation ?? 'Pilih Transportasi',
                          hintStyle: TextStyle(
                              fontWeight: FontWeight.normal,
                              color: route.transportation == null
                                  ? Colors.grey
                                  : Colors.black),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.grey[400],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )),
        ],
      );

  btnCancelSingleRoute() => InkWell(
        onTap: () {
          routes.first.boardingTime01 = null;
          routes.first.boardingTime02 = null;
          routes.first.transportation = null;
          Navigator.pop(context, routes);
        },
        child: Container(
          height: 60,
          decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.8),
              borderRadius:
                  const BorderRadius.only(bottomLeft: Radius.circular(15))),
          child: Center(
            child: Text(
              'BATAL',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 17 * appData.fontValue(),
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );

  btnSaveSingleRoute({bool leftRadius = false}) => InkWell(
        onTap: () {
          if (routes[0].transportation == null && widget.idxTransport == 2) {
            Fluttertoast.showToast(msg: 'Silahkan Pilih transportasi');
            return;
          }

          if (_formKey.currentState.validate()) {
            Navigator.pop(context, routes);
          }
        },
        child: Container(
          height: 60,
          decoration: BoxDecoration(
              color: const Color(0xFF187A95),
              borderRadius: BorderRadius.only(
                  bottomLeft: leftRadius
                      ? const Radius.circular(15)
                      : const Radius.circular(0),
                  bottomRight: const Radius.circular(15))),
          child: Center(
            child: Text(
              'SIMPAN',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 17 * appData.fontValue(),
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );

  Widget singleTripTransport() => Align(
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
                transportWidget(routes[0]),
                Row(
                  children: [
                    if (widget.routes.first.transportation != null)
                      Expanded(flex: 1, child: btnCancelSingleRoute()),
                    Expanded(
                        flex: 1,
                        child: btnSaveSingleRoute(
                            leftRadius:
                                widget.routes.first.transportation == null
                                    ? true
                                    : false))
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  Widget otherTransportWidget(List<BusinessTripRoute> route) => StatefulBuilder(
          // You need this, notice the parameters below:
          builder: (BuildContext context, StateSetter setState) {
        return SizedBox(
            child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Silahkan pilih transportasi anda',
                  style: TextStyle(
                      fontSize: 17 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: widget.selectedTransport.child.length,
                  separatorBuilder: (BuildContext context, int index) {
                    return const Divider();
                  },
                  itemBuilder: (BuildContext context, int index) {
                    return Row(
                      children: [
                        Radio(
                          value: index,
                          groupValue: selectedIdxOtherTransport,
                          onChanged: (value) {
                            setState(() {
                              selectedIdxOtherTransport = index;
                            });
                          },
                          activeColor: Colors.green,
                        ),
                        Expanded(
                            child: Text(
                          widget.selectedTransport.child[index],
                          style: TextStyle(fontSize: 13 * appData.fontValue()),
                        )),
                      ],
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    button(
                        text: 'OK, Lanjutkan',
                        textColor: Colors.white,
                        color: kPrimaryColor,
                        btnCallback: () {
                          Navigator.pop(
                              context,
                              widget.selectedTransport
                                  .child[selectedIdxOtherTransport]);
                        }),
                  ],
                ),
              ],
            ),
          ),
        ));
      });

  Future<String> otherTransportBtmSheet() async {
    return await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
        ),
        builder: (context) {
          return otherTransportWidget(routes);
        });
  }

  Widget chooseRoute() => MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: routes.length,
          itemBuilder: (BuildContext context, int index) {
            bool other = widget.selectedTransport.child.firstWhere(
                        (x) => x == routes[index].transportation,
                        orElse: () => null) !=
                    null
                ? true
                : false;
            if (routes[index].transportation != null &&
                routes[index].transportation != widget.selectedTransport.name &&
                !other) {
              return Container();
            }

            return Row(
              children: [
                Checkbox(
                  value: routes[index].transportation ==
                              widget.selectedTransport.name ||
                          widget.selectedTransport.child.firstWhere(
                                  (x) => x == routes[index].transportation,
                                  orElse: () => null) !=
                              null
                      ? true
                      : false,
                  onChanged: (bool value) async {
                    if (value) {
                      DateTime result = await DatePicker.showTimePicker(context,
                          showSecondsColumn: false);
                      if (result != null) {
                        TimeOfDay time =
                            TimeOfDay(hour: result.hour, minute: result.minute);

                        if (routes.length > 1) {
                          int idxDoubleDate;
                          // CHECK TANGGAL YANGA SAMA PADA RUTE
                          for (var i = 0; i < index; i++) {
                            if (DateFormat('yyyy-MM-dd')
                                    .format(routes[index].dateStart) ==
                                DateFormat('yyyy-MM-dd')
                                    .format(routes[i].dateStart)) {
                              idxDoubleDate = i;
                              break;
                            }
                          }

                          if (idxDoubleDate != null) {
                            try {
                              TimeOfDay startTime = appData.stringToTimeOfDay(
                                  routes.first.boardingTime01);
                              if (appData.diferentTime(startTime, time) <= 0) {
                                Fluttertoast.showToast(
                                    msg: 'Jam pulang tidak valid');
                                return;
                              }
                            } catch (e) {
                              Fluttertoast.showToast(
                                  msg:
                                      'Pilih jam perjalanan rute ${routes[idxDoubleDate].locationFromName ?? routes[idxDoubleDate].cityFrom} - ${routes[idxDoubleDate].locationToName ?? routes[idxDoubleDate].cityTo} terlebih dahulu');
                              return;
                            }
                          }
                        }

                        routes[index].boardingTime01 =
                            appData.format24Hour(time);
                        if (widget.idxTransport != 2) {
                          routes[index].transportation =
                              widget.selectedTransport.name;
                        } else {
                          String transport = await otherTransportBtmSheet();
                          setState(() {
                            routes[index].transportation = transport;
                          });
                        }
                        setState(() {});
                      }
                    } else {
                      routes[index].transportation = null;
                      routes[index].boardingTime01 = null;
                    }
                    setState(() {});
                  },
                ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            '${DateFormat('dd MMM yyyy').format(routes[index].dateStart)} ${routes[index].boardingTime01 ?? ""}',
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 13 * appData.fontValue()),
                          ),
                          Expanded(
                            child: Text(
                              ' (${routes[index].tujuan})',
                              style: TextStyle(
                                  fontSize: 13 * appData.fontValue(),
                                  color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            );
          },
        ),
      );

  Widget multiTriptransport() => Align(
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
                chooseRoute(),
                InkWell(
                  onTap: () {
                    if (_formKey.currentState.validate()) {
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
                            fontSize: 17 * appData.fontValue(),
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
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
      body: Form(
          key: _formKey,
          child: routes.length == 1
              ? singleTripTransport()
              : multiTriptransport()),
    ));
  }
}
