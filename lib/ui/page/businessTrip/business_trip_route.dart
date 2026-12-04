import 'dart:math';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/model/cities_model.dart';
import 'package:mobile_employee_self_service/model/country_model.dart';
import 'package:mobile_employee_self_service/model/location_model.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_destination.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class BusinessTripRoutes extends StatefulWidget {
  const BusinessTripRoutes(
      {Key key,
      this.routes,
      this.cities,
      this.locations,
      this.title,
      this.type,
      this.selectedDestination,
      this.businessTripUnClose,
      this.country,
      this.isEdit,
      this.continueTrip,
      this.selectedModulType})
      : super(key: key);
  final List<BusinessTripRoute> routes;
  final BusinessTripModel businessTripUnClose;
  final List<CitiesModel> cities;
  final List<LocationModel> locations;
  final String title;
  final int type;
  final CanvasModel selectedDestination;
  final List<CountryModel> country;
  final bool isEdit;
  final bool continueTrip;
  final CanvasModel selectedModulType;

  @override
  _BusinessTripRoutesState createState() => _BusinessTripRoutesState();
}

class _BusinessTripRoutesState extends State<BusinessTripRoutes> {
  List<BusinessTripRoute> routes = [];
  final _formKey = GlobalKey<FormState>();
  CountryModel selectedCountryFrom;
  CountryModel selectedCountryTo;
  final BusinessTripBloc _bloc = BusinessTripBloc();
  int _key;
  @override
  void initState() {
    super.initState();
    initialRoute();
    initCountryDalamKota();
    if (!widget.isEdit) initialUnclosedRoutes();
    if (widget.isEdit) {
      for (var x in routes) {
        x.enableFrom = false;
        x.enableTo = false;
      }
    }
  }

  initCountryDalamKota() {
    if (widget.selectedDestination.code == 'LP') {
      selectedCountryTo =
          CountryModel(countryCode: 'CT001', countryName: 'INDONESIA');
    }
  }

  Future initialRoute() async {
    if (widget.routes.isEmpty) {
      routes.add(BusinessTripRoute(
          destination: widget.selectedDestination,
          enableFrom: false,
          isMisi: widget.selectedModulType == null
              ? false
              : widget.selectedModulType.code == 'MISI'
                  ? true
                  : false));
    } else {
      routes = widget.routes.map((e) => e).toList();
    }

    setState(() {});
  }

  _collapse() {
    int newKey;
    do {
      _key = Random().nextInt(10000);
    } while (newKey == _key);
  }

  initialUnclosedRoutes() {
    if (widget.selectedDestination.code == "DP") {
      if (widget.businessTripUnClose != null) {
        if (widget.businessTripUnClose.routes.last.locationToCode != null) {
          routes[0].locationFromCode =
              widget.businessTripUnClose.routes.last.locationToCode;
          routes[0].locationFromName = widget.locations
              .where((e) =>
                  e.locationCode ==
                  widget.businessTripUnClose.routes.last.locationToCode)
              .first
              .locationName;
          for (var x in routes) {
            x.enableFrom = false;
          }
        } else {
          routes[0].cityFromCode =
              widget.businessTripUnClose.routes.last.cityToCode;
          routes[0].cityFrom = widget.businessTripUnClose.routes.last.cityTo;
        }
      } else {
        routes[0].locationFromCode = appData.user.currentJob.kodeLokasi;
        routes[0].locationFromName = widget.locations
            .firstWhere(
                (e) => e.locationCode == appData.user.currentJob.kodeLokasi,
                orElse: () => LocationModel())
            .locationName;
      }
      return;
    }

    if (widget.selectedDestination.code == "LP" ||
        widget.selectedDestination.code == "LN") {
      if (widget.businessTripUnClose != null) {
        CitiesModel uncloseCity = widget.cities.firstWhere(
            (e) =>
                e.cityCode == widget.businessTripUnClose.routes.last.cityToCode,
            orElse: () => null);

        if (widget.businessTripUnClose.routes.last.cityToCode != null) {
          routes[0].cityFromCode =
              widget.businessTripUnClose.routes.last.cityToCode;
          if (uncloseCity != null) {
            routes[0].cityFrom = uncloseCity.cityName;
          }
        } else {
          routes[0].locationFromCode =
              widget.businessTripUnClose.routes.last.locationToCode;
          routes[0].locationFromName =
              widget.businessTripUnClose.routes.last.locationToName;
        }
      } else {
        routes[0].cityFromCode = appData.user.currentJob.cityCode;
        routes[0].cityFrom = widget.cities
            .firstWhere((e) => e.cityCode == appData.user.currentJob.cityCode,
                orElse: () => CitiesModel())
            .cityName;
      }
    }

    setState(() {});
  }

  Widget singleCalendarWidget(BusinessTripRoute route) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.3,
        child: SfDateRangePicker(
            showNavigationArrow: true,
            todayHighlightColor: Colors.white,
            initialSelectedDate: route.dateStart,
            navigationDirection: DateRangePickerNavigationDirection.vertical,
            enablePastDates: false,
            onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
              route.dateStart = args.value;
            },
            selectionMode: DateRangePickerSelectionMode.single),
      );

  DateTime getMinDate(int idx) {
    if (idx > 0) {
      if (routes[idx - 1].dateStart != null) {
        return routes[idx - 1].dateStart;
      } else {
        return DateTime.now();
      }
    }
    if (widget.businessTripUnClose != null) {
      return widget.businessTripUnClose.routes.last.dateStart;
    }
    return DateTime.now();
  }

  Widget singleDateCalendar(BusinessTripRoute route, int idx) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.3,
        child: SfDateRangePicker(
            showNavigationArrow: true,
            navigationDirection: DateRangePickerNavigationDirection.vertical,
            minDate: getMinDate(idx),
            initialSelectedRange:
                PickerDateRange(route.dateStart, route.dateEnd),
            onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
              route.dateStart = args.value;
            },
            selectionMode: DateRangePickerSelectionMode.single),
      );

  Widget multiDateCalendar(BusinessTripRoute route) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.3,
        child: SfDateRangePicker(
            showNavigationArrow: true,
            navigationDirection: DateRangePickerNavigationDirection.vertical,
            initialSelectedRange:
                PickerDateRange(route.dateStart, route.dateEnd),
            onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
              route.dateStart = args.value.startDate;
              route.dateEnd = args.value.endDate;
            },
            selectionMode: DateRangePickerSelectionMode.range),
      );

  Widget dateCalendar(BusinessTripRoute route, int idx, bool multiDate) =>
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
                    minDate: getMinDate(idx),
                    initialSelectedRange:
                        PickerDateRange(route.dateStart, route.dateEnd),
                    onSelectionChanged:
                        (DateRangePickerSelectionChangedArgs args) {
                      if (multiDate) {
                        route.dateStart = args.value.startDate;
                        route.dateEnd =
                            args.value.endDate ?? args.value.startDate;
                      } else {
                        route.dateStart = args.value;
                      }
                    },
                    selectionMode: multiDate
                        ? DateRangePickerSelectionMode.range
                        : DateRangePickerSelectionMode.single),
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

  Widget estimationDateCalendar(
    BusinessTripRoute route,
  ) =>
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
                    minDate: route.dateStart,
                    initialSelectedRange:
                        PickerDateRange(route.dateStart, route.dateEnd),
                    onSelectionChanged:
                        (DateRangePickerSelectionChangedArgs args) {
                      route.estimationDateEnd = args.value;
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
                          Navigator.pop(context);
                        }),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Widget countryFromWidget() => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: TypeAheadFormField(
          textFieldConfiguration: TextFieldConfiguration(
              controller: TextEditingController(
                  text: selectedCountryFrom == null
                      ? ''
                      : selectedCountryFrom.countryName),
              decoration: InputDecoration(
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey[100]),
                ),
                hintText: 'Pilih Negara',
                hintStyle: TextStyle(
                    fontSize: 16,
                    color: selectedCountryFrom == null
                        ? Colors.grey
                        : Colors.black),
              )),
          direction: AxisDirection.up,
          hideOnEmpty: false,
          hideOnError: true,
          suggestionsCallback: (pattern) async {
            if (selectedCountryFrom != null) {
              return widget.country
                  .where((x) => x.countryName
                      .toLowerCase()
                      .contains(pattern.toLowerCase()))
                  .toList();
            }
            return widget.country
                .where((x) =>
                    x.countryName.toLowerCase().contains(pattern.toLowerCase()))
                .toList();
          },
          itemBuilder: (context, CountryModel suggestion) {
            return ListTile(
              dense: true,
              title: Text(
                suggestion.countryName,
                style: TextStyle(fontSize: 16 * appData.fontValue()),
              ),
            );
          },
          transitionBuilder: (context, suggestionsBox, controller) {
            return suggestionsBox;
          },
          onSuggestionSelected: (CountryModel suggestion) async {
            selectedCountryFrom = suggestion;
            setState(() {});
          },
        ),
      );

  Widget countryToWidget() => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: TypeAheadFormField(
          textFieldConfiguration: TextFieldConfiguration(
              controller: TextEditingController(
                  text: selectedCountryTo == null
                      ? ''
                      : selectedCountryTo.countryName),
              decoration: InputDecoration(
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey[100]),
                ),
                hintText: 'Pilih Negara',
                hintStyle: TextStyle(
                    fontSize: 16,
                    color:
                        selectedCountryTo == null ? Colors.grey : Colors.black),
              )),
          direction: AxisDirection.up,
          hideOnEmpty: false,
          hideOnError: true,
          suggestionsCallback: (pattern) async {
            if (selectedCountryTo != null) {
              return widget.country
                  .where((x) => x.countryName
                      .toLowerCase()
                      .contains(pattern.toLowerCase()))
                  .toList();
            }
            return widget.country
                .where((x) =>
                    x.countryName.toLowerCase().contains(pattern.toLowerCase()))
                .toList();
          },
          itemBuilder: (context, CountryModel suggestion) {
            return ListTile(
              dense: true,
              title: Text(
                suggestion.countryName,
                style: TextStyle(fontSize: 16 * appData.fontValue()),
              ),
            );
          },
          transitionBuilder: (context, suggestionsBox, controller) {
            return suggestionsBox;
          },
          onSuggestionSelected: (CountryModel suggestion) async {
            selectedCountryTo = suggestion;
            setState(() {});
          },
        ),
      );

  Widget cityToDisableWidget(BusinessTripRoute route) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Text(
              route.cityTo ?? '',
              style: TextStyle(
                  fontSize: 16 * appData.fontValue(), color: Colors.grey),
            ),
          ],
        ),
      );

  Widget cityToWidget(BusinessTripRoute route, int idx) => TypeAheadFormField(
        textFieldConfiguration: TextFieldConfiguration(
            controller: TextEditingController(text: route.cityTo ?? ''),
            decoration: InputDecoration(
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[100]),
              ),
              hintText: 'Pilih Kota',
              hintStyle: TextStyle(
                  fontSize: 16,
                  color: route.cityTo == null ? Colors.grey : Colors.black),
            )),
        direction: AxisDirection.up,
        hideOnEmpty: false,
        hideOnError: true,
        validator: (value) =>
            widget.selectedDestination.code != 'DP' && route.cityTo == null
                ? 'Wajib diisi'
                : null,
        suggestionsCallback: (pattern) async {
          if (selectedCountryTo != null) {
            return widget.cities
                .where((x) =>
                    x.cityName.toLowerCase().contains(pattern.toLowerCase()) &&
                    x.countryCode == selectedCountryTo.countryCode)
                .toList();
          }
          List<CitiesModel> cityFilter = widget.cities
              .where((e) => e.cityCode != route.cityFromCode ?? '')
              .toList();
          return cityFilter
              .where((x) =>
                  x.cityName.toLowerCase().contains(pattern.toLowerCase()))
              .toList();
        },
        itemBuilder: (context, CitiesModel suggestion) {
          return ListTile(
            dense: true,
            title: Text(
              suggestion.cityName,
              style: TextStyle(fontSize: 16 * appData.fontValue()),
            ),
          );
        },
        transitionBuilder: (context, suggestionsBox, controller) {
          return suggestionsBox;
        },
        onSuggestionSelected: (CitiesModel suggestion) async {
          route.cityTo = suggestion.cityName;
          route.cityToCode = suggestion.cityCode;
          if (idx < routes.length - 1) {
            routes[idx + 1].cityFrom = suggestion.cityName;
            routes[idx + 1].cityFromCode = suggestion.cityCode;
          }
        },
      );

  Widget cityOrLocationFromDisableWidget(BusinessTripRoute route) => Container(
        padding: const EdgeInsets.only(top: 10, bottom: 10),
        color: Colors.grey[100],
        child: Row(
          children: [
            if (route.locationFromCode != null)
              Text(
                route.locationFromName ?? '',
                style: TextStyle(
                    fontSize: 16 * appData.fontValue(), color: Colors.grey),
              ),
            if (route.cityFrom != null)
              Text(
                route.cityFrom ?? '',
                style: TextStyle(
                    fontSize: 16 * appData.fontValue(), color: Colors.grey),
              ),
          ],
        ),
      );

  Widget cityFromWidget(BusinessTripRoute route) => TypeAheadFormField(
        textFieldConfiguration: TextFieldConfiguration(
            controller: TextEditingController(text: route.cityFrom ?? ''),
            decoration: InputDecoration(
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[100]),
              ),
              hintText: 'Pilih Kota',
              hintStyle: TextStyle(
                  fontSize: 16 * appData.fontValue(),
                  color: route.cityFrom == null ? Colors.grey : Colors.black),
            )),
        direction: AxisDirection.up,
        hideOnEmpty: false,
        hideOnError: true,
        validator: (value) =>
            widget.selectedDestination.code != 'DP' && route.cityFrom == null
                ? 'Wajib diisi'
                : null,
        suggestionsCallback: (pattern) async {
          if (selectedCountryFrom != null) {
            return widget.cities
                .where((x) =>
                    x.cityName.toLowerCase().contains(pattern.toLowerCase()) &&
                    x.countryCode == selectedCountryFrom.countryCode)
                .toList();
          }
          return widget.cities
              .where((x) =>
                  x.cityName.toLowerCase().contains(pattern.toLowerCase()))
              .toList();
        },
        itemBuilder: (context, CitiesModel suggestion) {
          return ListTile(
            dense: true,
            title: Text(
              suggestion.cityName,
              style: TextStyle(fontSize: 16 * appData.fontValue()),
            ),
          );
        },
        transitionBuilder: (context, suggestionsBox, controller) {
          return suggestionsBox;
        },
        onSuggestionSelected: (CitiesModel suggestion) async {
          route.cityFrom = suggestion.cityName;
          route.cityFromCode = suggestion.cityCode;
          setState(() {});
        },
      );

  Widget locationToWidget(BusinessTripRoute route, int idx) =>
      TypeAheadFormField(
        textFieldConfiguration: TextFieldConfiguration(
            controller: TextEditingController(text: route.locationToName ?? ''),
            decoration: InputDecoration(
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[100]),
              ),
              hintText: 'Pilih Lokasi',
              hintStyle: TextStyle(
                  fontSize: 16,
                  color: route.locationToCode == null
                      ? Colors.grey
                      : Colors.black),
            )),
        direction: AxisDirection.up,
        hideOnEmpty: false,
        hideOnError: true,
        validator: (value) => widget.selectedDestination.code == 'DP' &&
                route.locationToCode == null
            ? 'Wajib diisi'
            : null,
        suggestionsCallback: (pattern) async {
          List<LocationModel> locationFilter = widget.locations
              .where((e) => e.locationCode != route.locationFromCode ?? '')
              .toList();
          return locationFilter
              .where((x) =>
                  x.locationName.toLowerCase().contains(pattern.toLowerCase()))
              .toList();
        },
        itemBuilder: (context, LocationModel suggestion) {
          return ListTile(
            dense: true,
            title: Text(
              suggestion.locationName,
              style: TextStyle(fontSize: 16 * appData.fontValue()),
            ),
          );
        },
        transitionBuilder: (context, suggestionsBox, controller) {
          return suggestionsBox;
        },
        onSuggestionSelected: (LocationModel suggestion) async {
          route.locationToName = suggestion.locationName;
          route.locationToCode = suggestion.locationCode;
          if (idx < routes.length - 1) {
            routes[idx + 1].cityFrom = suggestion.locationName;
            routes[idx + 1].cityFromCode = suggestion.locationCode;
          }
        },
      );

  Widget locationFormWidget(BusinessTripRoute route) => TypeAheadFormField(
        textFieldConfiguration: TextFieldConfiguration(
            controller:
                TextEditingController(text: route.locationFromName ?? ''),
            decoration: InputDecoration(
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[100]),
              ),
              hintText: 'Pilih Lokasi',
              hintStyle: TextStyle(
                  fontSize: 16,
                  color: route.locationToCode == null
                      ? Colors.grey
                      : Colors.black),
            )),
        direction: AxisDirection.up,
        hideOnEmpty: false,
        hideOnError: true,
        validator: (value) => widget.selectedDestination.code == 'DP' &&
                route.locationFromCode == null
            ? 'Wajib diisi'
            : null,
        suggestionsCallback: (pattern) async {
          return widget.locations
              .where((x) =>
                  x.locationName.toLowerCase().contains(pattern.toLowerCase()))
              .toList();
        },
        itemBuilder: (context, LocationModel suggestion) {
          return ListTile(
            dense: true,
            title: Text(
              suggestion.locationName,
              style: TextStyle(fontSize: 16 * appData.fontValue()),
            ),
          );
        },
        transitionBuilder: (context, suggestionsBox, controller) {
          return suggestionsBox;
        },
        onSuggestionSelected: (LocationModel suggestion) async {
          route.locationFromName = suggestion.locationName;
          route.locationFromCode = suggestion.locationCode;
          setState(() {});
        },
      );

  Widget chooseLocationWidget(BusinessTripRoute route, int idx) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kota/Lokasi Awal',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                route.enableFrom ?? true
                    ? locationFormWidget(route)
                    : cityOrLocationFromDisableWidget(route)
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lokasi Tujuan',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                locationToWidget(route, idx)
              ],
            ),
          ),
        ],
      );

  Widget chooseCityWidget(BusinessTripRoute route, int idx) => Column(
        children: [
          // if (route.destination.code == "LN")
          //   Padding(
          //     padding: const EdgeInsets.only(left: 8, right: 8),
          //     child: Column(
          //       crossAxisAlignment: CrossAxisAlignment.start,
          //       children: [
          //         const Text(
          //           'Negara Asal',
          //           style: TextStyle(fontWeight: FontWeight.bold),
          //         ),
          //         countryFromWidget()
          //       ],
          //     ),
          //   ),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kota/Lokasi Asal',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                route.enableFrom ?? true
                    ? cityFromWidget(route)
                    : cityOrLocationFromDisableWidget(route)
              ],
            ),
          ),
          if (route.destination.code == "LN")
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Negara Tujuan',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue()),
                  ),
                  countryToWidget()
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8, top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kota Tujuan',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                route.enableTo ?? true
                    ? cityToWidget(route, idx)
                    : cityToDisableWidget(route)
              ],
            ),
          ),
        ],
      );

  Future calendarDialog(BusinessTripRoute route, int idx, bool multiDate,
      bool isEstimation) async {
    await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        if (isEstimation) {
          return estimationDateCalendar(route);
        }
        return dateCalendar(route, idx, multiDate);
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

  Widget selectDate(BusinessTripRoute route, int idx) => Padding(
        padding: const EdgeInsets.all(8),
        child: InkWell(
          onTap: () async {
            await calendarDialog(
                route, idx, widget.type == 1 ? true : false, false);
            setState(() {});
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tanggal',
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
                  Text(
                    route.dateStart == null ? 'Pilih Tanggal' : route.dateRange,
                    style: TextStyle(fontSize: 13 * appData.fontValue()),
                  ),
                ],
              )
            ],
          ),
        ),
      );

  Widget selectEstimationDate(BusinessTripRoute route, int idx) => Padding(
        padding: const EdgeInsets.all(8),
        child: InkWell(
          onTap: () async {
            await calendarDialog(
                route, idx, widget.type == 1 ? true : false, true);
            setState(() {});
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimasi Tanggal Pulang',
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
                  Text(
                    route.estimationDateEnd == null
                        ? 'Select Date'
                        : route.estimationStringDate,
                    style: TextStyle(fontSize: 13 * appData.fontValue()),
                  ),
                ],
              )
            ],
          ),
        ),
      );

  Widget purposeWidget(BusinessTripRoute route) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Keperluan ',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15 * appData.fontValue())),
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
              decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.black),
                  borderRadius: BorderRadius.circular(5)),
              child: TextFormField(
                key: Key(route.purpose ?? ''),
                initialValue: route.purpose,
                maxLines: 3,
                onChanged: (value) => route.purpose = value,
                validator: (value) =>
                    route.purpose == null ? 'Wajib diisi' : null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    errorStyle: const TextStyle(color: Colors.red),
                    hintText: 'Keperluan perjalanan dinas anda',
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey[300],
                      ),
                    )),
              ),
            ),
          ],
        ),
      );

  Widget routedWidget(BusinessTripRoute route, int idx,
          {bool isMultiRoute = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Tipe : ${route.destination.name}',
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 15 * appData.fontValue(),
                  fontWeight: FontWeight.bold),
            ),
          ),
          if (route.destination.code != "DP") chooseCityWidget(route, idx),
          if (route.destination.code == "DP") chooseLocationWidget(route, idx),
          purposeWidget(route),
          selectDate(route, idx),
          if (widget.type == 0 && route.destination.code != 'DP')
            if (route.cityToCode != appData.user.currentJob.cityCode)
              selectEstimationDate(route, idx),
          if (widget.type == 0 && route.destination.code == 'DP')
            if (route.locationToCode != appData.user.currentJob.kodeLokasi)
              selectEstimationDate(route, idx)
        ],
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

  Widget generateRouted(List<BusinessTripRoute> routes) => SizedBox(
        // height: MediaQuery.of(context).size.height * 0.7,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: routes.length,
            itemBuilder: (BuildContext context, int index) {
              return ExpansionTile(
                key: Key(_key.toString()),
                collapsedTextColor: Colors.white,
                collapsedIconColor: Colors.white,
                textColor: Colors.black,
                collapsedBackgroundColor: Colors.cyan,
                title: titleRoute(routes[index], index),
                initiallyExpanded: false,
                onExpansionChanged: (val) {
                  setState(() {
                    routes[index].expanded = val;
                  });
                },
                children: [
                  routedWidget(routes[index], index, isMultiRoute: true),
                ],
              );
            },
          ),
        ),
      );

  Future checkRouteTrip() async {
    BusinessTripModel model = BusinessTripModel();
    model.requesterNIK = appData.user.nik;
    model.requesterName = appData.user.nama;
    model.requesterJobTitle = appData.user.currentJob.namaJabatan;
    model.latitude = appData.latitude.toString();
    model.longitude = appData.longitude.toString();
    model.ip = appData.wifiIP;
    model.requestedAt = DateTime.now();
    model.routes = routes;
    bool resCheck = false;
    resCheck = await showDialog(
      context: context,
      builder: (context) => FutureProgressDialog(_bloc.checkRouteTrip(model)),
    );
    if (resCheck) {
      Navigator.pop(context, routes);
    } else {
      if (appData.message == '') {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.ERROR,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc: 'Check Rute Gagal, coba beberapa saat lagi',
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
          btnOkOnPress: () {
            appData.message = '';
          },
        ).show();
      }
    }
  }

  Widget singleRouteWidget() => Align(
        alignment: Alignment.center,
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.all(10),
            width: MediaQuery.of(context).size.width * 0.95,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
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
                                        shape: BoxShape.circle,
                                        color: Colors.white),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.black,
                                      size: 15,
                                    )),
                              ))
                        ],
                      ),
                      routedWidget(routes[0], 0)
                    ],
                  ),
                  Column(
                    children: [
                      InkWell(
                        onTap: () async {
                          if (routes[0].dateStart == null) {
                            Fluttertoast.showToast(
                                msg: 'Silahkan pilih tanggal berangkat');
                            return;
                          }
                          if (widget.type == 0 &&
                              routes[0].destination.code != 'DP') {
                            if (routes[0].cityToCode !=
                                appData.user.currentJob.cityCode) {
                              if (routes[0].estimationDateEnd == null) {
                                Fluttertoast.showToast(
                                    msg:
                                        'Silahkan pilih estimasi tanggal pulang');
                                return;
                              }
                            }
                          }
                          if (widget.type == 0 &&
                              routes[0].destination.code == 'DP') {
                            if (routes[0].locationToCode !=
                                appData.user.currentJob.kodeLokasi) {
                              if (routes[0].estimationDateEnd == null) {
                                Fluttertoast.showToast(
                                    msg:
                                        'Silahkan pilih estimasi tanggal pulang');
                                return;
                              }
                            }
                          }

                          if (_formKey.currentState.validate()) {
                            bool agrementHotel = true;
                            if (widget.businessTripUnClose != null) {
                              if (widget.businessTripUnClose.routes.last.hotels
                                  .isNotEmpty) {
                                BusinessTripHotelModel lastRouteHotelUnClose =
                                    widget.businessTripUnClose.routes.last
                                        .hotels.last;

                                if (lastRouteHotelUnClose.checkOut
                                        .compareTo(routes.first.dateStart) >
                                    0) {
                                  await AwesomeDialog(
                                    context: context,
                                    dialogType: DialogType.WARNING,
                                    animType: AnimType.BOTTOMSLIDE,
                                    title: 'Konfirmasi',
                                    desc:
                                        'Pengajuan hotel anda di ${lastRouteHotelUnClose.hotelName} berakhir sampai tanggal ${DateFormat('dd MMM yyyy').format(lastRouteHotelUnClose.checkOut)}. Anda yakin ingin membuat rute baru ?',
                                    btnOkColor: kPrimaryColor,
                                    btnCancelOnPress: () {
                                      agrementHotel = false;
                                    },
                                    btnOkOnPress: () async {
                                      agrementHotel = true;
                                    },
                                  ).show();
                                }
                              }
                            }

                            if (!agrementHotel) {
                              Navigator.pop(context);
                              return;
                            }
                            // CHECK JIKA ROUND TRIP, MAKA GENERATE TRIP PULANG
                            if (routes.length == 1 && widget.type == 1) {
                              BusinessTripRoute route = BusinessTripRoute();
                              route.locationFromCode =
                                  routes.first.locationToCode;
                              route.locationFromName =
                                  routes.first.locationToName;
                              route.locationToCode =
                                  routes.first.locationFromCode;
                              route.locationToName =
                                  routes.first.locationFromName;
                              route.cityFrom = routes.first.cityTo;
                              route.cityFromCode = routes.first.cityToCode;
                              route.cityTo = routes.first.cityFrom;
                              route.cityToCode = routes.first.cityFromCode;
                              route.dateStart = routes.first.dateEnd;
                              route.boardingTime01 =
                                  routes.first.boardingTime02;
                              route.transportation =
                                  routes.first.transportation;

                              routes.add(route);
                            }
                            if (routes.length == 2 && widget.type == 1) {
                              routes.last.locationFromCode =
                                  routes.first.locationToCode;
                              routes.last.locationFromName =
                                  routes.first.locationToName;
                              routes.last.locationToCode =
                                  routes.first.locationFromCode;
                              routes.last.locationToName =
                                  routes.first.locationFromName;
                              routes.last.cityFrom = routes.first.cityTo;
                              routes.last.cityFromCode =
                                  routes.first.cityToCode;
                              routes.last.cityTo = routes.first.cityFrom;
                              routes.last.cityToCode =
                                  routes.first.cityFromCode;
                              routes.last.dateStart = routes.first.dateEnd;
                            }

                            await checkRouteTrip();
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
        ),
      );

  Widget multiRouteWidget() => Align(
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.all(10),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
            minWidth: MediaQuery.of(context).size.width * 0.95,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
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
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      generateRouted(routes),
                      InkWell(
                        onTap: () async {
                          String lastLokasi = '';
                          if (routes.isNotEmpty) {
                            routes.last.locationToCode;
                          } else {
                            lastLokasi = appData.user.currentJob.kodeLokasi;
                          }

                          CanvasModel destinationType =
                              await destinationDialog(context, lastLokasi);
                          if (destinationType != null) {
                            Future.wait(routes.map((e) async {
                              e.expanded = false;
                            }));
                            _collapse();
                            routes.add(BusinessTripRoute(
                                cityFromCode: routes.last.cityToCode,
                                cityFrom: routes.last.cityTo,
                                locationFromCode: routes.last.locationToCode,
                                locationFromName: routes.last.locationToName,
                                destination: destinationType,
                                enableFrom: false,
                                isMisi: widget.selectedModulType == null
                                    ? false
                                    : widget.selectedModulType.code == 'MISI'
                                        ? true
                                        : false));
                            setState(() {});
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.only(top: 20, bottom: 20),
                          decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8))),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_circle,
                                color: kPrimaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'TAMBAH RUTE',
                                style: TextStyle(
                                    color: kPrimaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * appData.fontValue()),
                              )
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          for (var route in routes) {
                            if (route.dateStart == null) {
                              Fluttertoast.showToast(
                                  msg:
                                      'Tanggal berangkat belum lengkap, silahkan diperiksa kembali pengajuan anda.');
                              return;
                            }
                            if (route.locationToCode == null &&
                                route.cityToCode == null) {
                              Fluttertoast.showToast(
                                  msg:
                                      'Tujuan belum lengkap, silahkan diperiksa kembali pengajuan anda.');
                              return;
                            }
                            if (route.locationFromCode == null &&
                                route.cityFromCode == null) {
                              Fluttertoast.showToast(
                                  msg:
                                      'Tujuan belum lengkap, silahkan diperiksa kembali pengajuan anda.');
                              return;
                            }
                          }

                          await checkRouteTrip();
                        },
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          height: 60,
                          decoration: const BoxDecoration(
                              color: Color(0xFF187A95),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15))),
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
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.transparent,
      body: Form(
          key: _formKey,
          child: widget.type == 2 ? multiRouteWidget() : singleRouteWidget()),
    ));
  }
}
