import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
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
import 'package:mobile_employee_self_service/model/hotel_model.dart';
import 'package:mobile_employee_self_service/model/location_model.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_destination.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_hotel.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_transport.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_route.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';

class BusinessTripRequest extends StatefulWidget {
  const BusinessTripRequest({Key key, this.businessTrip}) : super(key: key);
  final BusinessTripModel businessTrip;
  // final List<BusinessTripModel> businessTripUnClose;
  @override
  _BusinessTripRequestState createState() => _BusinessTripRequestState();
}

class _BusinessTripRequestState extends State<BusinessTripRequest> {
  BusinessTripBloc bloc = BusinessTripBloc();
  List<BusinessTripModel> businessTripUnClose = [];
  BusinessTripModel selectedBusinessTripUnClosed;
  BusinessTripModel detectionTripUnclosed;
  List<CanvasModel> tripRoute = [];
  List<CanvasModel> transportations = [];
  List<CanvasModel> hotel = [];
  CanvasModel selectedDestination;
  CanvasModel selectedModulType;
  int selectedRoute;

  List<CitiesModel> cities = [];
  List<HotelModel> hotels = [];
  List<CountryModel> country = [];
  List<LocationModel> location = [];
  List<BusinessTripRoute> routeDetails = [];
  bool continueTrip = false;
  bool allowMisi = false;

  LinearGradient unselectGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      const Color(0xFF78ffd6).withOpacity(0.1),
      const Color(0xFF007991),
    ],
  );
  LinearGradient selectedGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFf2fcfe),
      Color(0xFF1c92d2),
    ],
  );

  LinearGradient disableGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color.fromARGB(255, 145, 169, 174),
      Color.fromARGB(255, 97, 103, 110),
    ],
  );

  @override
  void initState() {
    TripType oneTrip = TripType.oneTrip;
    TripType roundTrip = TripType.roundTrip;
    TripType multiTrip = TripType.multiTrip;
    tripRoute.add(oneTrip.type);
    tripRoute.add(roundTrip.type);
    tripRoute.add(multiTrip.type);

    Transportation pesawat = Transportation.pesawat;
    Transportation kapal = Transportation.kapal;
    Transportation other = Transportation.other;
    transportations.add(pesawat.transport);
    transportations.add(kapal.transport);
    transportations.add(other.transport);

    Acomodation acomodation = Acomodation.hotel;
    hotel.add(acomodation.type);

    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      loadingInitData();
    });
  }

  initData() async {
    allowMisi = await bloc.isAllowMisi();
    cities = await bloc.getCities();
    country = await bloc.getCountry();
    location = await bloc.getLocation();
    if (widget.businessTrip == null) {
      businessTripUnClose = await bloc.getUnClosedTrip();
    }

    setState(() {});
  }

  loadingInitData() async {
    await showDialog(
        context: context,
        builder: (context) => FutureProgressDialog(
              initData(),
              message: Text(
                'Mengambil data master, Silahkan Tunggu ...',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * appData.fontValue()),
              ),
            ));
    // if (widget.businessTrip != null) initEdit();
    if (businessTripUnClose.isNotEmpty) {
      await showModalBottomSheet(
          isDismissible: false,
          context: context,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15.0),
                topRight: Radius.circular(15.0)),
          ),
          builder: (context) {
            return businessTripOutstanding();
          });
      setState(() {});
    }
  }

  Future forceCompleteTrip() async {
    if (businessTripUnClose.isNotEmpty) {
      await AwesomeDialog(
          context: context,
          dialogType: DialogType.WARNING,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Konfirmasi',
          desc:
              'Sistem mendeteksi bahwa ada perjalanan dinas yang belum kembali ke kota asal, silahkan selesaikan perjalanan dinas anda terdahulu. Terimakasih',
          btnOkColor: kPrimaryColor,
          btnOkText: 'OK',
          btnCancelText: 'Cancel',
          btnOkOnPress: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => BusinessTrip(
                          tabIdx: 1,
                          cities: cities,
                        )));
          }).show();
    }
  }

  Future<bool> saveAndEditUnCompleteTrip(BusinessTripModel model) async {
    bool res = await bloc.editBusinessTrip(model);
    businessTripUnClose = await bloc.getUnClosedTrip();
    return res;
  }

  Future doSave(BusinessTripModel model, bool isEdit) async {
    try {
      bool successSave = false;
      // if keyboard acrive then close keyboard
      FocusScopeNode currentFocus = FocusScope.of(context);
      if (!currentFocus.hasPrimaryFocus) {
        currentFocus.unfocus();
      }

      if (model.routes.where((e) => e.transportation == null).isNotEmpty) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.ERROR,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc: 'Silahkan pilih transportasi',
          btnOkColor: kPrimaryColor,
          btnOkOnPress: () {},
        ).show();
      } else {
        if (isEdit) {
          successSave = await showDialog(
            context: context,
            builder: (context) =>
                FutureProgressDialog(saveAndEditUnCompleteTrip(model)),
          );
        } else {
          successSave = await showDialog(
            context: context,
            builder: (context) =>
                FutureProgressDialog(bloc.saveBusinessTrip(model)),
          );
        }
      }

      if (successSave) {
        await AwesomeDialog(
          context: context,
          dialogType: DialogType.SUCCES,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc:
              'Sukses mengajukan perjalanan dinas, menunggu approval dari atasan',
          btnOkColor: kPrimaryColor,
          btnOkOnPress: () {
            routeDetails = [];
            Navigator.pop(context);
            selectedRoute = null;
          },
        ).show();
        // await forceCompleteTrip();
      } else {
        if (appData.message == '') {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.ERROR,
            animType: AnimType.BOTTOMSLIDE,
            title: 'Informasi',
            desc: 'Pengajuan gagal',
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
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal');
    }
  }

  Future saveBusinessTrip(bool continueTrip) async {
    BusinessTripModel model = BusinessTripModel();

    if (continueTrip == false) {
      if (widget.businessTrip != null) model.id = widget.businessTrip.id;
      model.requesterNIK = appData.user.nik;
      model.requesterName = appData.user.nama;
      model.requesterJobTitle = appData.user.currentJob.namaJabatan;
      model.latitude = appData.latitude.toString();
      model.longitude = appData.longitude.toString();
      model.ip = appData.wifiIP;
      model.requestedAt = DateTime.now();
      model.routes = routeDetails;
      if (selectedModulType != null) {
        model.modulType = selectedModulType.code;
      } else {
        ModulType dinas = ModulType.dinas;
        model.modulType = dinas.type.code;
      }

      await doSave(model, false);
    } else {
      if (selectedBusinessTripUnClosed != null) {
        model = selectedBusinessTripUnClosed;
      }
      if (detectionTripUnclosed != null) {
        model = detectionTripUnclosed;
      }

      model.routes.addAll(routeDetails);

      await doSave(model, true);
    }
  }

  Widget bTripOutstandingWidget(BusinessTripModel data) => ExpansionTile(
        textColor: Colors.black,
        iconColor: Colors.black,
        title: Column(
          children: [
            Row(
              children: [
                Text(
                  'Trip No  :',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                Text(
                  ' ${data.id}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                )
              ],
            ),
            Row(
              children: [
                Text(
                  'Tanggal       :',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                Text(' ${data.dateString}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue())),
              ],
            ),
          ],
        ),
        initiallyExpanded: false,
        children: [routeNoteList(data.routes)],
      );

  Widget lsBusinessTripOutstandingWidget(List<BusinessTripModel> data) =>
      StatefulBuilder(
        // You need this, notice the parameters below:
        builder: (BuildContext context, StateSetter setState) {
          return SingleChildScrollView(
            child: Column(
              children: List.generate(data.length, (index) {
                int selectedIdx = -1;
                if (selectedBusinessTripUnClosed != null) {
                  selectedIdx = data.indexWhere(
                      (e) => e.id == selectedBusinessTripUnClosed.id);
                }

                return Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Radio(
                      value: index,
                      groupValue: selectedIdx,
                      onChanged: (value) {
                        setState(() {
                          selectedBusinessTripUnClosed = data[index];
                        });
                      },
                      activeColor: Colors.green,
                    ),
                    Expanded(child: bTripOutstandingWidget(data[index])),
                  ],
                );
              }),
            ),
          );
        },
      );

  Widget routeNoteList(List<BusinessTripRoute> lsRoute) => ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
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

  Widget routeNote(BusinessTripRoute route) => Container(
      padding: const EdgeInsets.only(left: 25, right: 5),
      child: Column(
        children: [
          leftRightString(
              'Tujuan', route.tujuan, Icons.airplane_ticket, Colors.black),
          leftRightString(
              'Tanggal', route.dateRange, Icons.calendar_today, Colors.black),
          leftRightString('Transportasi', route.transportation,
              Icons.emoji_transportation, Colors.black)
        ],
      ));

  Widget action() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Expanded(
              flex: 1,
              child: Text(''),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              flex: 1,
              child: button(
                  text: 'OK, Lanjutkan',
                  textColor: Colors.white,
                  color: kPrimaryColor,
                  btnCallback: () {
                    if (selectedBusinessTripUnClosed != null) {
                      continueTrip = true;
                      Navigator.pop(context);
                    } else {
                      Fluttertoast.showToast(msg: 'Pilih Trip');
                    }
                  }),
            ),
          ],
        ),
      );

  Widget businessTripOutstanding() => SizedBox(
          // height: MediaQuery.of(context).size.height * 0.35,
          child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dibawah ini adalah list perjalanan dinas anda yang belum kembali tempat asal :',
              style: TextStyle(
                  fontSize: 17 * appData.fontValue(),
                  fontWeight: FontWeight.bold),
            ),
            Text(
              'Silahkan centang perjalanan dinas yang ingin anda lanjutkan :',
              style: TextStyle(
                  fontSize: 15 * appData.fontValue(),
                  fontWeight: FontWeight.normal,
                  color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Expanded(
                child: lsBusinessTripOutstandingWidget(businessTripUnClose)),
            const SizedBox(height: 15),
            action()
          ],
        ),
      ));

  Gradient gradientTipe(int idx) {
    if (selectedRoute == null) {
      return unselectGradient;
    }
    if (selectedRoute == idx) {
      return selectedGradient;
    }
    return disableGradient;
  }

  Widget cardType(CanvasModel canvas, int idx) => InkWell(
        onTap: () async {
          String lastLokasi = '';
          if (businessTripUnClose.isNotEmpty) {
            businessTripUnClose.last.routes.last.locationToCode;
          } else {
            lastLokasi = appData.user.currentJob.kodeLokasi;
          }

          if (businessTripUnClose.isNotEmpty) {
            if (selectedBusinessTripUnClosed == null) {
              Fluttertoast.showToast(
                  msg:
                      'Anda memiliki perjalanan dinas yang belum selesai, silahkan lanjutkan perjalanan dinas anda');
              return;
            }
          }

          if (selectedDestination == null && widget.businessTrip == null) {
            if (!allowMisi) {
              CanvasModel destinationType =
                  await destinationDialog(context, lastLokasi);
              selectedDestination = destinationType;
            } else {
              CanvasModel modulType = await modulTypeDialog(context);
              if (modulType != null) {
                selectedModulType = modulType;
                CanvasModel destinationType =
                    await destinationDialog(context, lastLokasi);
                selectedDestination = destinationType;
              }
            }
          }

          if (selectedDestination != null) {
            if (selectedRoute == null) {
              await tripRouteWidget([], canvas.name, idx);
              return;
            }
            if (selectedRoute == idx) {
              await tripRouteWidget(routeDetails, canvas.name, idx);
              return;
            }
          }
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: gradientTipe(idx),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (selectedRoute == idx)
                const BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              if (selectedRoute != idx)
                const BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(canvas.imgUrl),
              ),
              Text(
                canvas.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 12 * appData.fontValue()),
              )
            ],
          ),
        ),
      );

  Gradient gradientTransport(CanvasModel canvas) {
    if (selectedRoute == null) {
      return unselectGradient;
    }

    bool checkTransport = routeDetails.firstWhere(
                (e) => e.transportation == canvas.name ||
                        canvas.child.firstWhere((x) => x == e.transportation,
                                orElse: () => null) !=
                            null
                    ? true
                    : false,
                orElse: () => null) !=
            null
        ? true
        : false;
    if (selectedRoute == 0) {
      // jika belum pilih transport, maka enable
      if (routeDetails.first.transportation == null) {
        return unselectGradient;
      }

      if (checkTransport) {
        return selectedGradient;
      }
      return disableGradient;
    } else {
      List<BusinessTripRoute> unselectTransport =
          routeDetails.where((e) => e.transportation == null).toList();

      if (unselectTransport.isEmpty) {
        if (checkTransport) {
          return selectedGradient;
        } else {
          return disableGradient;
        }
      } else {
        if (checkTransport) {
          return selectedGradient;
        } else {
          return unselectGradient;
        }
      }
    }
  }

  bool checkTransport(CanvasModel canvas) {
    if (selectedRoute == null) {
      return false;
    }
    bool checkTransport = routeDetails.firstWhere(
                (e) => e.transportation == canvas.name ||
                        canvas.child.firstWhere((x) => x == e.transportation,
                                orElse: () => null) !=
                            null
                    ? true
                    : false,
                orElse: () => null) !=
            null
        ? true
        : false;
    if (selectedRoute == 0) {
      if (checkTransport) {
        return true;
      }
      return false;
    } else {
      List<BusinessTripRoute> unselectTransport =
          routeDetails.where((e) => e.transportation == null).toList();

      if (unselectTransport.isEmpty) {
        if (checkTransport) {
          return true;
        } else {
          return false;
        }
      } else {
        if (checkTransport) {
          return true;
        } else {
          return false;
        }
      }
    }
  }

  bool checkOnTapTransport(CanvasModel canvas) {
    bool checkTransport = routeDetails.firstWhere(
                (e) => e.transportation == canvas.name ||
                        canvas.child.firstWhere((x) => x == e.transportation,
                                orElse: () => null) !=
                            null
                    ? true
                    : false,
                orElse: () => null) !=
            null
        ? true
        : false;
    if (selectedRoute == 0) {
      if (routeDetails.first.transportation == null) {
        return true;
      }
      if (checkTransport) {
        return true;
      }
      return false;
    } else {
      List<BusinessTripRoute> unselectTransport =
          routeDetails.where((e) => e.transportation == null).toList();

      if (unselectTransport.isEmpty) {
        if (checkTransport) {
          return true;
        } else {
          return false;
        }
      } else {
        return true;
      }
    }
  }

  Widget cardTransport(CanvasModel canvas, int idx) => InkWell(
        onTap: () async {
          if (selectedRoute == null) {
            await AwesomeDialog(
              context: context,
              dialogType: DialogType.ERROR,
              animType: AnimType.BOTTOMSLIDE,
              title: 'Informasi',
              desc: 'Pilih Tipe Trip',
              btnOkColor: kPrimaryColor,
              btnOkOnPress: () {},
            ).show();
            return;
          }
          if (checkOnTapTransport(canvas)) {
            await transportDialog(routeDetails, canvas.name, idx);
          }

          setState(() {});
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: gradientTransport(canvas),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (checkTransport(canvas))
                const BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              if (!checkTransport(canvas))
                const BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(child: Image.asset(canvas.imgUrl)),
              Text(
                canvas.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 12 * appData.fontValue()),
              )
            ],
          ),
        ),
      );

  Gradient gradientHotel() {
    // if (selectedDestination != null && selectedDestination.code == "DP") {
    //   return disableGradient;
    // }

    List<BusinessTripRoute> selectedHotel = routeDetails.where((e) {
      e.hotels ??= [];
      return e.hotels.isNotEmpty;
    }).toList();
    if (selectedHotel.isNotEmpty) {
      return selectedGradient;
    }
    return unselectGradient;
  }

  Widget cardHotel(CanvasModel canvas, int idx) => InkWell(
        onTap: () async {
          // if (selectedDestination.code == "DP") {
          //   return;
          // }
          if (selectedRoute == null) {
            await AwesomeDialog(
              context: context,
              dialogType: DialogType.ERROR,
              animType: AnimType.BOTTOMSLIDE,
              title: 'Informasi',
              desc: 'Pilih Tipe Trip',
              btnOkColor: kPrimaryColor,
              btnOkOnPress: () {},
            ).show();
            return;
          }
          await hotelDialog(routeDetails, canvas.name, idx);
          setState(() {});
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: gradientHotel(),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (routeDetails
                  .where((e) {
                    e.hotels ??= [];
                    return e.hotels.isNotEmpty;
                  })
                  .toList()
                  .isNotEmpty)
                const BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              if (routeDetails
                  .where((e) {
                    e.hotels ??= [];
                    return e.hotels.isNotEmpty;
                  })
                  .toList()
                  .isEmpty)
                const BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(child: Image.asset(canvas.imgUrl)),
              Text(
                canvas.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 12 * appData.fontValue()),
              )
            ],
          ),
        ),
      );

  Future tripRouteWidget(
      List<BusinessTripRoute> routes, String title, int idx) async {
    List<BusinessTripRoute> resRoute = await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return BusinessTripRoutes(
          routes: routes,
          cities: cities,
          locations: location,
          title: title,
          type: idx,
          selectedDestination: selectedDestination,
          businessTripUnClose: selectedBusinessTripUnClosed,
          country: country,
          isEdit: widget.businessTrip == null ? false : true,
          continueTrip: continueTrip,
          selectedModulType: selectedModulType,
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
    if (resRoute != null) {
      if (resRoute.isNotEmpty) {
        selectedRoute = idx;
        routeDetails = resRoute;
        setState(() {});
      }
    } else {
      if (routeDetails.isEmpty && !continueTrip) {
        selectedDestination = null;
        setState(() {});
      }
    }
  }

  Future transportDialog(
      List<BusinessTripRoute> routes, String title, int idx) async {
    List<BusinessTripRoute> resRoute = await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return BusinessTripTransport(
          routes: routes,
          title: title,
          idxTransport: idx,
          selectedDestination: selectedDestination,
          selectedTransport: transportations[idx],
          selectedRute: selectedRoute,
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

    if (resRoute != null) {
      if (resRoute.isNotEmpty) {
        routeDetails = resRoute;
        setState(() {});
      }
    }
  }

  Future hotelDialog(
      List<BusinessTripRoute> routes, String title, int idx) async {
    List<BusinessTripRoute> resRoute = await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return BusinessTripHotel(
          routes: routes,
          title: title,
          hotelIdx: idx,
          bloc: bloc,
          location: location,
          isMisi: selectedModulType == null
              ? false
              : selectedModulType.name == 'Misi'
                  ? true
                  : false,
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
    if (resRoute != null) {
      if (resRoute.isNotEmpty) {
        routeDetails = resRoute;
        setState(() {});
      }
    }
  }

  Widget hotelsWidget(BusinessTripRoute route) => ListView.builder(
        shrinkWrap: true,
        itemCount: route.hotels.length,
        itemBuilder: (BuildContext context, int index) {
          return Column(
            children: [
              if (route.hotels.isNotEmpty)
                leftRightString(
                    route.hotels[index].hotelName,
                    route.hotels[index].dateRangeHotel,
                    Icons.hotel_sharp,
                    Colors.black),
            ],
          );
        },
      );

  Widget confirmRoute(BusinessTripRoute route) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leftRightString('Tujuan', route.tujuan, Icons.notes, Colors.black),
            leftRightString(
                'Keperluan', route.purpose, Icons.notes, Colors.black),
            leftRightString(
                'Tanggal Berangkat',
                DateFormat('dd MMM yyyy').format(route.dateStart),
                Icons.calendar_today,
                Colors.black),
            leftRightString('Jam Berangkat', route.boardingTime01,
                Icons.history, Colors.black),
            if (route.roundTrip ?? false)
              leftRightString(
                  'Tanggal Pulang',
                  DateFormat('dd MMM yyyy').format(route.dateEnd),
                  Icons.calendar_today,
                  Colors.black),
            if (route.roundTrip ?? false)
              leftRightString('Jam Pulang', route.boardingTime02, Icons.history,
                  Colors.black),
            leftRightString(
                'Transportasi',
                route.transportation ?? 'Not Selected',
                Icons.emoji_transportation,
                Colors.black),
            if (route.hotels.isNotEmpty)
              Align(
                alignment: Alignment.center,
                child: Text(
                  'Hotel',
                  style: TextStyle(
                      fontSize: 16 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
              ),
            hotelsWidget(route)
          ],
        ),
      );

  Widget confirmRoutes(List<BusinessTripRoute> routes) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: routes.length,
            itemBuilder: (BuildContext context, int index) {
              return Column(
                children: [
                  if (routes.length > 1)
                    Text(
                      'Rute ${index + 1}',
                      style: TextStyle(
                          fontSize: 18 * appData.fontValue(),
                          fontWeight: FontWeight.bold),
                    ),
                  confirmRoute(routes[index])
                ],
              );
            },
          ),
        ),
      );

  Future<bool> confirmationBTrip(List<BusinessTripRoute> routes) async {
    return await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.all(10),
              width: MediaQuery.of(context).size.width * 0.9,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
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
                              'KONFIRMASI PENGAJUAN',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18 * appData.fontValue(),
                                  fontWeight: FontWeight.bold),
                            ),
                          )),
                      confirmRoutes(routes)
                    ],
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context, false);
                            },
                            child: Container(
                              height: 60,
                              decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.8),
                                  borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(15))),
                              child: Center(
                                child: Text(
                                  'Ubah',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20 * appData.fontValue(),
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context, true);
                            },
                            child: Container(
                              height: 60,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF187A95),
                                  borderRadius: BorderRadius.only(
                                      bottomRight: Radius.circular(15))),
                              child: Center(
                                child: Text(
                                  'Simpan',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20 * appData.fontValue(),
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
  }

  Widget tripDetectionWidget(BusinessTripModel data) {
    return Column(
      children: [
        Text('System Trip Detection',
            style: TextStyle(
                fontSize: 17 * appData.fontValue(),
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
            'Sistem mendeteksi bahwa rute yang anda input teridentifikasi sebagai kelanjutan dari trip dibawah ini. ',
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontSize: 15 * appData.fontValue(),
              fontWeight: FontWeight.normal,
            )),
        bTripOutstandingWidget(data),
        Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Anda yakin ingin melanjutkan ?',
              style: TextStyle(fontSize: 13 * appData.fontValue()),
            )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        padding: const EdgeInsets.only(bottom: 20),
        decoration: lightDecoration,
        child: Column(
          children: [
            CustomAppBar(
              title: 'Perjalanan Dinas',
              iconButton: widget.businessTrip == null
                  ? IconButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => BusinessTrip(
                                      cities: cities,
                                      locations: location,
                                    )));
                      },
                      icon: const Icon(
                        Icons.history,
                        color: Colors.white,
                      ))
                  : const IconButton(onPressed: null, icon: Icon(Icons.abc)),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Column(
                      children: [
                        Text('TIPE TRIP',
                            style: TextStyle(
                                color: Colors.yellow,
                                fontSize: 21 * appData.fontValue(),
                                fontWeight: FontWeight.normal)),
                        const SizedBox(height: 20),
                        Wrap(
                            direction: Axis.horizontal,
                            children: List.generate(
                                tripRoute.length,
                                (index) => AnimationConfiguration.staggeredList(
                                    position: index,
                                    duration: const Duration(seconds: 1),
                                    child: SlideAnimation(
                                        verticalOffset: 44.0,
                                        child: FadeInAnimation(
                                            child: cardType(
                                                tripRoute[index], index)))))),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Text('TRANSPORTASI',
                        style: TextStyle(
                            color: Colors.yellow,
                            fontSize: 21 * appData.fontValue(),
                            fontWeight: FontWeight.normal)),
                    const SizedBox(height: 20),
                    Wrap(
                        direction: Axis.horizontal,
                        children: List.generate(
                            transportations.length,
                            (index) => AnimationConfiguration.staggeredList(
                                position: index,
                                duration: const Duration(seconds: 1),
                                child: SlideAnimation(
                                    verticalOffset: 44.0,
                                    child: FadeInAnimation(
                                        child: cardTransport(
                                            transportations[index], index)))))),
                    const SizedBox(height: 40),
                    Text('AKOMODASI',
                        style: TextStyle(
                            color: Colors.yellow,
                            fontSize: 21 * appData.fontValue(),
                            fontWeight: FontWeight.normal)),
                    const SizedBox(height: 20),
                    Wrap(
                        direction: Axis.horizontal,
                        children: List.generate(
                            hotel.length,
                            (index) => AnimationConfiguration.staggeredList(
                                position: index,
                                duration: const Duration(seconds: 1),
                                child: SlideAnimation(
                                    verticalOffset: 44.0,
                                    child: FadeInAnimation(
                                        child:
                                            cardHotel(hotel[index], index)))))),
                    const SizedBox(height: 50),
                    InkWell(
                      onTap: () async {
                        if (selectedRoute == null) {
                          Fluttertoast.showToast(msg: "Pilih tipe trip");
                          return;
                        }
                        List<BusinessTripRoute> checkTransport = routeDetails
                            .where((e) => e.transportation == null)
                            .toList();
                        if (checkTransport.isNotEmpty) {
                          Fluttertoast.showToast(
                              msg: "Transport tidak boleh kosong");
                          return;
                        }

                        bool status = false;
                        bool detectionTrip = false;
                        if (selectedBusinessTripUnClosed == null &&
                            selectedRoute == 0) {
                          BusinessTripModel hasOutstanding =
                              businessTripUnClose.firstWhere(
                                  (e) =>
                                      e.routes.last.cityToCode ==
                                      routeDetails.last.cityFromCode,
                                  orElse: () => null);

                          if (hasOutstanding != null) {
                            detectionTripUnclosed = hasOutstanding;
                            detectionTrip = true;
                          }
                        }
                        status = await confirmationBTrip(routeDetails);

                        if (status ?? false) {
                          if (detectionTrip) {
                            await AwesomeDialog(
                              context: context,
                              dialogType: DialogType.WARNING,
                              animType: AnimType.BOTTOMSLIDE,
                              body: tripDetectionWidget(detectionTripUnclosed),
                              btnOkColor: kPrimaryColor,
                              btnOkText: 'Ya, Lanjutkan',
                              btnOkOnPress: () async {
                                await saveBusinessTrip(detectionTrip);
                              },
                            ).show();
                          } else {
                            if (continueTrip) {
                              await saveBusinessTrip(true);
                            } else {
                              await saveBusinessTrip(false);
                            }
                          }
                        }
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.8,
                        padding: const EdgeInsets.only(top: 15, bottom: 15),
                        decoration: const BoxDecoration(
                            color: Colors.cyan,
                            borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.save,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Ajukan Sekarang',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16 * appData.fontValue(),
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (routeDetails.isNotEmpty)
                      InkWell(
                        onTap: () async {
                          routeDetails = [];
                          selectedRoute = null;
                          selectedDestination = null;
                          setState(() {});
                        },
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.8,
                          padding: const EdgeInsets.only(top: 15, bottom: 15),
                          decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10))),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Hapus',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16 * appData.fontValue(),
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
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
  }
}
