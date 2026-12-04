import 'dart:convert';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/model/cities_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/business_trip_claim.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/header_wiidget.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/preview_file.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/tunjangan_dinas.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/indicator_align.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';

class BusinessTripClaimRequest extends StatefulWidget {
  const BusinessTripClaimRequest({Key key}) : super(key: key);

  @override
  _BusinessTripClaimRequestState createState() =>
      _BusinessTripClaimRequestState();
}

class _BusinessTripClaimRequestState extends State<BusinessTripClaimRequest> {
  BusinessTripClaimBloc bloc = BusinessTripClaimBloc();
  BusinessTripBloc businessTripBloc = BusinessTripBloc();
  List<CanvasModel> lsBTrip = [];
  List<CanvasModel> lsTypeClaim = [];
  List<CanvasModel> lsAttachment = [];
  List<BusinessTripModel> lsBusinessTrip = [];
  List<CitiesModel> cities = [];
  BusinessTripModel selectedBusinessTrip;
  int selectedType;
  GlobalKey<PageContainerState> key = GlobalKey();
  List<BusinessTripClaimAttachment> claimAttachment = [];
  TypeClaim typeClaim = TypeClaim();
  String kodeWilayah;
  final ImagePicker _picker = ImagePicker();
  List<TunjanganPerjalananDinas> tunjanganPerjalananDinas = [];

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

  // @override
  // void initState() {
  //   super.initState();
  //   kodeWilayah = appData.user.currentJob.kodeWilayah;

  //   lsBTrip.add(CanvasModel(
  //       name: 'Perjalanan Dinas',
  //       imgUrl: 'assets/icon/business_trip/single_trip.png'));
  //   lsTypeClaim.add(CanvasModel(
  //       name: 'Tunjangan Dinas',
  //       imgUrl: 'assets/icon/business_trip_claim/meal_claim.png',
  //       type: 'tunjangan'));
  //   lsAttachment.add(CanvasModel(
  //       name: 'File Attachment',
  //       imgUrl: 'assets/icon/medical_claim/bill.png',
  //       width: 80));

  //   Future.delayed(const Duration(milliseconds: 500), () {
  //     loadingInitData();
  //   });
  // }

  initData() async {
    cities = await businessTripBloc.getCities();
    lsBusinessTrip = await bloc.getBusinessTripForClaim();
    setState(() {});
  }

  loadingInitData() async {
    await showDialog(
        context: context,
        builder: (context) => FutureProgressDialog(
              initData(),
              message: const Text(
                'Mengambil data master, Silahkan Tunggu ...',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ));
  }

  Widget customRow(String text1, String text2, FontWeight fontWeight,
          {double fontsize}) =>
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Row(
            children: [
              Expanded(
                  child: Text(
                text1,
                style: TextStyle(
                    fontSize: fontsize ?? 15,
                    fontWeight: fontWeight ?? FontWeight.normal),
              )),
              Expanded(
                  child: Text(
                text2,
                style: TextStyle(
                    fontSize: fontsize ?? 15,
                    fontWeight: fontWeight ?? FontWeight.normal),
              ))
            ],
          ),
        ),
      );

  String textUangSaku(BusinessTripClaimModel data) {
    if (data.totalTunjanganSakuIDR > 0 && data.totalTunjanganSakuUSD > 0) {
      return '${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.totalTunjanganSakuIDR ?? 0)} +  ${NumberFormat.currency(locale: 'en_US', symbol: 'USD ', decimalDigits: 0).format(data.totalTunjanganSakuUSD ?? 0)}';
    }
    if (data.totalTunjanganSakuIDR > 0) {
      return '${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.totalTunjanganSakuIDR ?? 0)} ';
    }
    return NumberFormat.currency(
            locale: 'en_US', symbol: 'USD ', decimalDigits: 0)
        .format(data.totalTunjanganSakuUSD ?? 0);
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

  Widget detailsWidget(BusinessTripClaimModel data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeaderWidget(data: selectedBusinessTrip),
        const Padding(
          padding: EdgeInsets.only(left: 8),
          child: Text(
            'Berikut adalah Rincian Claim perjalanan dinas anda :',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        customRow(
            'Uang Makan',
            NumberFormat.currency(
                    locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                .format(data.totalTunjanganMakan),
            FontWeight.normal),
        customRow('Uang Saku', textUangSaku(data), FontWeight.normal),
        customRow(
            'Tunjangan Menginap',
            NumberFormat.currency(
                    locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                .format(data.totalTunjanganMenginap),
            FontWeight.normal),
        customRow('Other', "", FontWeight.bold),
        for (var x in data.details
            .where((e) => e.kodeTypeTunjangan == typeClaim.tunjanganLainLain)
            .toList())
          customRow(
              x.description,
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(x.nominal ?? 0),
              FontWeight.normal),
        const Divider(),
        customRow('Grand Total', textGrandTotal(data), FontWeight.bold,
            fontsize: 17),
      ],
    );
  }

  // Widget tableOther(List<BusinessTripClaimDetail> data) => SizedBox(
  //       width: MediaQuery.of(context).size.width,
  //       child: SingleChildScrollView(
  //         scrollDirection: Axis.horizontal,
  //         child: DataTable(
  //           columnSpacing: 50,
  //           showCheckboxColumn: false,
  //           showBottomBorder: true,
  //           columns: [
  //             DataColumn(
  //                 label: SizedBox(
  //               width: MediaQuery.of(context).size.width * 0.45,
  //               child: const Text(
  //                 'Description',
  //                 style: TextStyle(
  //                     fontSize: 15,
  //                     fontWeight: FontWeight.bold,
  //                     color: Colors.black),
  //               ),
  //             )),
  //             DataColumn(
  //                 label: SizedBox(
  //               width: MediaQuery.of(context).size.width * 0.45,
  //               child: const Text('Nominal',
  //                   style: TextStyle(
  //                       fontSize: 15,
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.black)),
  //             )),
  //           ],
  //           rows: _createRowsOther(data),
  //         ),
  //       ),
  //     );

  Widget previewDataWidget(BusinessTripClaimModel data) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: Column(
            children: [
              Container(
                height: 60,
                decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    )),
                child: const Center(
                  child: Text('Klaim Perjalanan Dinas',
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              Expanded(
                child: Scrollbar(
                  child: SingleChildScrollView(
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          detailsWidget(data),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context, false);
                    },
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.35,
                      padding: const EdgeInsets.only(top: 15, bottom: 15),
                      decoration: const BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.all(Radius.circular(20))),
                      child: const Center(
                        child: Text(
                          'Batal',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context, true);
                    },
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.35,
                      padding: const EdgeInsets.only(top: 15, bottom: 15),
                      decoration: const BoxDecoration(
                          color: Colors.cyan,
                          borderRadius: BorderRadius.all(Radius.circular(20))),
                      child: const Center(
                        child: Text(
                          'Ajukan',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      );

  Future<bool> confirmation(BusinessTripClaimModel data) async {
    return await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
        ),
        builder: (context) {
          return previewDataWidget(data);
        });
  }

  Future saveBusinessTripClaim(BusinessTripClaimModel model) async {
    bool successSave = false;

    successSave = await showDialog(
      context: context,
      builder: (context) =>
          FutureProgressDialog(bloc.saveBusinessTripClaim(model)),
    );
    if (successSave) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc:
            'Sukses mengajukan klaim perjalanan dinas, menunggu persetujuan atasan',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {
          selectedBusinessTrip = null;
          claimAttachment = [];
          selectedType = null;
          setState(() {});
        },
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.ERROR,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Gagal mengajukan klaim perjalanan dinas',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future<List<int>> compressFile(File file) async {
    var result = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: 780,
      minHeight: 780,
      quality: 80,
    );
    return result;
  }

  Future _getMultipleImage() async {
    FilePickerResult result = await FilePicker.platform
        .pickFiles(allowMultiple: true, type: FileType.image);
    if (result != null) {
      for (var i = 0; i < result.paths.length; i++) {
        List<int> imageBytes = await compressFile(File(result.paths[i]));
        String base64 = base64Encode(imageBytes);
        String imageName = result.names[i];
        claimAttachment.removeWhere((e) => e.attachment == base64);
        claimAttachment.add(BusinessTripClaimAttachment(
            attachmentName: imageName, attachment: base64));
      }

      setState(() {});
    } else {
      // User canceled the picker
    }
  }

  browseImage() {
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
                leading: Icon(Icons.camera, color: kPrimaryColor),
                title: const Text('Kamera',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () async {
                  await _imgFromCamera();
                  setState(() {});
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder, color: Colors.amber),
                title: const Text('Galeri',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () async {
                  await _getMultipleImage();
                  setState(() {});
                  Navigator.pop(context);
                },
              ),
            ],
          );
        });
  }

  actionAttachment() {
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
                  Icons.preview_outlined,
                  color: kPrimaryColor,
                ),
                title: const Text(
                  'Preview File',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => PreviewFile(
                                claimAttachment: claimAttachment,
                              )));
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.add,
                  color: kPrimaryColor,
                ),
                title: const Text(
                  'Tambah File',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  await _getMultipleImage();
                },
              ),
            ],
          );
        });
  }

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

  Widget routeNote(BusinessTripRoute route) => Container(
      padding: const EdgeInsets.only(left: 25, right: 5),
      child: Column(
        children: [
          leftRightString(
              'Tujuan', route.tujuan, Icons.airplane_ticket, Colors.black),
          leftRightString(
              'Date', route.dateRange, Icons.calendar_today, Colors.black),
          leftRightString('Transportasi', route.transportation,
              Icons.emoji_transportation, Colors.black),
        ],
      ));

  Widget bTripWidget(BusinessTripModel data) => ExpansionTile(
        textColor: Colors.black,
        iconColor: Colors.black,
        title: Column(
          children: [
            Row(
              children: [
                const Text(
                  'Trip No  :',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  ' ${data.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                )
              ],
            ),
            Row(
              children: [
                const Text(
                  'Tanggal       :',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(' ${data.dateString}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        initiallyExpanded: false,
        children: [routeNoteList(data.routes)],
      );

  Widget lsBusinessTripWidget(List<BusinessTripModel> data) => StatefulBuilder(
        // You need this, notice the parameters below:
        builder: (BuildContext context, StateSetter setState) {
          return Expanded(
            // height: MediaQuery.of(context).size.height * 0.35,
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(data.length, (index) {
                  int selectedIdx = -1;
                  if (selectedBusinessTrip != null) {
                    selectedIdx =
                        data.indexWhere((e) => e.id == selectedBusinessTrip.id);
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
                            selectedBusinessTrip = data[index];
                          });
                        },
                        activeColor: Colors.green,
                      ),
                      Expanded(child: bTripWidget(data[index])),
                    ],
                  );
                }),
              ),
            ),
          );
        },
      );

  Widget action() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              flex: 1,
              child: button(
                  text: 'Cancel',
                  textColor: Colors.white,
                  color: Colors.red,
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
                  text: 'OK',
                  textColor: Colors.white,
                  color: kPrimaryColor,
                  btnCallback: () async {
                    if (selectedBusinessTrip == null) {
                      return Fluttertoast.showToast(
                          msg: 'Silahkan pilih perjalanan dinas');
                    } else {
                      tunjanganPerjalananDinas = await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                                bloc.getTunjanganPerjalananDinas(
                                    selectedBusinessTrip.id),
                                message: const Text(
                                  'Proses Data, silahkan tunggu ...',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ));

                      Navigator.pop(context);
                    }
                  }),
            ),
          ],
        ),
      );

  Widget tripClaimWidget() => SizedBox(
          child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Perjalanan Dinas',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Silahkan centang perjalanan dinas yang ingin anda claim :',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.normal,
                  color: Colors.grey),
            ),
            const SizedBox(height: 10),
            lsBusinessTripWidget(lsBusinessTrip),
            const SizedBox(height: 15),
            action()
          ],
        ),
      ));

  Future businessTripSelector() async {
    await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
        ),
        builder: (context) {
          return tripClaimWidget();
        });
  }

  Widget cardBtrip(CanvasModel document, int idx) => InkWell(
        onTap: () async {
          await businessTripSelector();
          setState(() {});
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: selectedBusinessTrip != null
                ? selectedGradient
                : unselectGradient,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (selectedBusinessTrip != null)
                const BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              if (selectedBusinessTrip == null)
                const BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(child: Image.asset(document.imgUrl)),
              Text(
                document.name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              )
            ],
          ),
        ),
      );

  Widget cardClaimType(CanvasModel canvas, int idx) => InkWell(
        onTap: () async {
          if (selectedBusinessTrip == null) {
            Fluttertoast.showToast(
                msg: "Pilih perjalanan dinas yang akan di klaim");
          } else {
            bool res = await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => TunjanganDinas(
                          tunjanganPerjalananDinas: tunjanganPerjalananDinas,
                          canvas: canvas,
                          bloc: bloc,
                        )));
            if (res ?? false) {
              selectedType = 0;
              setState(() {});
            }
          }

          // else {
          //   String countryCode;
          //   String cityCode = selectedBusinessTrip.routes.last.cityToCode;
          //   if (cityCode != null) {
          //     countryCode = cities
          //         .firstWhere((e) => e.cityCode == cityCode, orElse: () => null)
          //         .countryCode;
          //   }
          //   if (idx == 0) {
          //     List<BusinessTripClaimDetail> tunjanganMakan =
          //         await Navigator.push(
          //             context,
          //             MaterialPageRoute(
          //                 builder: (context) => UangMakanForm(
          //                       canvas: canvas,
          //                       claimDate: appData.calculateDates(
          //                         selectedBusinessTrip.startDate,
          //                         selectedBusinessTrip.endDate,
          //                       ),
          //                       kodeLokasi: selectedBusinessTrip
          //                           .routes.last.locationToCode,
          //                       details: claimDetail
          //                           .where((e) => e.type == canvas.type)
          //                           .toList(),
          //                       countryCode: countryCode,
          //                       businessTrip: selectedBusinessTrip,
          //                     )));
          //     if (tunjanganMakan != null) {
          //       if (tunjanganMakan.isNotEmpty) {
          //         selectedType.removeWhere((e) => e == idx);
          //         claimDetail.removeWhere((e) => e.type == canvas.type);
          //         claimDetail.addAll(tunjanganMakan);
          //         selectedType.add(idx);
          //       }
          //     }
          //   }
          //   if (idx == 1) {
          //     List<BusinessTripClaimDetail> tunjanganSaku =
          //         await Navigator.push(
          //             context,
          //             MaterialPageRoute(
          //                 builder: (context) => UangSakuForm(
          //                     canvas: canvas,
          //                     claimDate: appData.calculateDates(
          //                         selectedBusinessTrip.startDate,
          //                         selectedBusinessTrip.endDate),
          //                     kodeLokasi: selectedBusinessTrip
          //                         .routes.last.locationToCode,
          //                     countryCode: countryCode,
          //                     businessTrip: selectedBusinessTrip)));
          //     if (tunjanganSaku != null) {
          //       if (tunjanganSaku.isNotEmpty) {
          //         selectedType.removeWhere((e) => e == idx);
          //         claimDetail.removeWhere((e) => e.type == canvas.type);
          //         claimDetail.addAll(tunjanganSaku);
          //         selectedType.add(idx);
          //       }
          //     }
          //   }
          //   if (idx == 2) {
          //     List<BusinessTripClaimDetail> other = await Navigator.push(
          //         context,
          //         MaterialPageRoute(
          //             builder: (context) => OtherForm(
          //                   canvas: canvas,
          //                   claimDate: appData.calculateDates(
          //                       selectedBusinessTrip.startDate,
          //                       selectedBusinessTrip.endDate),
          //                   kodeLokasi:
          //                       selectedBusinessTrip.routes.last.locationToCode,
          //                   details: claimDetail,
          //                   countryCode: countryCode,
          //                   businessTrip: selectedBusinessTrip,
          //                 )));
          //     if (other != null) {
          //       if (other.isNotEmpty) {
          //         selectedType.removeWhere((e) => e == idx);
          //         claimDetail.removeWhere((e) => e.type == canvas.type);
          //         claimDetail.addAll(other);
          //         selectedType.add(idx);
          //       }
          //     }
          //   }
          //   setState(() {});
          // }
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: selectedType != null
                ? selectedType == 0
                    ? selectedGradient
                    : unselectGradient
                : unselectGradient,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (selectedType != null)
                if (selectedType == 0)
                  const BoxShadow(
                      color: Colors.white54,
                      offset: Offset(3.0, 3.0),
                      blurRadius: 5),
              if (selectedType == null)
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
                style: const TextStyle(color: Colors.white, fontSize: 12),
              )
            ],
          ),
        ),
      );

  _imgFromCamera() async {
    XFile result = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 100,
      maxWidth: 780,
      maxHeight: 780,
    );

    if (result != null) {
      List<int> imageBytes = await compressFile(File(result.path));
      String base64 = base64Encode(imageBytes);
      String imageName = result.name;
      claimAttachment.removeWhere((e) => e.attachment == base64);
      claimAttachment.add(BusinessTripClaimAttachment(
          attachmentName: imageName, attachment: base64));
    }
  }

  Widget cardAttachment(CanvasModel document, int idx) => InkWell(
        onTap: () async {
          if (selectedBusinessTrip == null) {
            Fluttertoast.showToast(
                msg: "Pilih perjalanan dinas yang akan di klaim");
          } else {
            if (claimAttachment.isEmpty) {
              browseImage();
            } else {
              actionAttachment();
            }
            setState(() {});
          }
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: claimAttachment.isNotEmpty
                ? selectedGradient
                : unselectGradient,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (claimAttachment.isNotEmpty)
                const BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              if (claimAttachment.isEmpty)
                const BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(child: Image.asset(document.imgUrl)),
              Text(
                document.name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              )
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
        child: Container(
      height: MediaQuery.of(context).size.height,
      decoration: lightDecoration,
      child: Column(
        children: const [
          CustomAppBar(
            title: 'Klaim Perjalanan Dinas',
            // iconButton: IconButton(
            //     onPressed: () {
            //       Navigator.push(
            //           context,
            //           MaterialPageRoute(
            //               builder: (context) => const BusinessTripClaim()));
            //     },
            //     icon: const Icon(
            //       Icons.history,
            //       color: Colors.white,
            //     )),
          ),
          Expanded(
              child: Center(
            child: Text(
              'Fitur ini sedang dalam pengembangan',
              style: TextStyle(color: Colors.white),
            ),
          ))
          // Expanded(
          //   child: SingleChildScrollView(
          //     child: Column(
          //       children: [
          //         Column(
          //           children: [
          //             const Text('PILIH PERJALANAN DINAS',
          //                 style: TextStyle(
          //                     color: Colors.yellow,
          //                     fontSize: 20,
          //                     fontWeight: FontWeight.normal)),
          //             const SizedBox(height: 10),
          //             Wrap(
          //                 direction: Axis.horizontal,
          //                 children: List.generate(
          //                     lsBTrip.length,
          //                     (index) => AnimationConfiguration.staggeredList(
          //                         position: index,
          //                         duration: const Duration(seconds: 1),
          //                         child: SlideAnimation(
          //                             verticalOffset: 44.0,
          //                             child: FadeInAnimation(
          //                                 child: cardBtrip(
          //                                     lsBTrip[index], index)))))),
          //           ],
          //         ),
          //         const SizedBox(height: 20),
          //         Column(
          //           children: [
          //             const Text('TIPE KLAIM',
          //                 style: TextStyle(
          //                     color: Colors.yellow,
          //                     fontSize: 20,
          //                     fontWeight: FontWeight.normal)),
          //             const SizedBox(height: 10),
          //             Wrap(
          //                 direction: Axis.horizontal,
          //                 children: List.generate(
          //                     lsTypeClaim.length,
          //                     (index) => AnimationConfiguration.staggeredList(
          //                         position: index,
          //                         duration: const Duration(seconds: 1),
          //                         child: SlideAnimation(
          //                             verticalOffset: 44.0,
          //                             child: FadeInAnimation(
          //                                 child: cardClaimType(
          //                                     lsTypeClaim[index], index)))))),
          //           ],
          //         ),
          //         const SizedBox(height: 20),
          //         Column(
          //           children: [
          //             const Text('DOKUMEN',
          //                 style: TextStyle(
          //                     color: Colors.yellow,
          //                     fontSize: 20,
          //                     fontWeight: FontWeight.normal)),
          //             const SizedBox(height: 10),
          //             Wrap(
          //                 direction: Axis.horizontal,
          //                 children: List.generate(
          //                     lsAttachment.length,
          //                     (index) => AnimationConfiguration.staggeredList(
          //                         position: index,
          //                         duration: const Duration(seconds: 1),
          //                         child: SlideAnimation(
          //                             verticalOffset: 44.0,
          //                             child: FadeInAnimation(
          //                                 child: cardAttachment(
          //                                     lsAttachment[index], index)))))),
          //           ],
          //         ),
          //         StreamBuilder<List<BusinessTripClaimDetail>>(
          //             stream: bloc.lsDetailClaimStream,
          //             builder: (context, snapshot) {
          //               return Align(
          //                 alignment: Alignment.bottomCenter,
          //                 child: InkWell(
          //                   onTap: () async {
          //                     if (!snapshot.hasData) {
          //                       Fluttertoast.showToast(
          //                           msg:
          //                               'Tidak ada data yang diproses, silahkan check pengajuan anda');
          //                     }
          //                     List<BusinessTripClaimDetail> biayaLain = snapshot
          //                         .data
          //                         .where((e) => e.type == 'other')
          //                         .toList();
          //                     if (claimAttachment.isEmpty &&
          //                         biayaLain.isNotEmpty) {
          //                       Fluttertoast.showToast(
          //                           msg: 'Silahkan upload dokumen');
          //                     } else {
          //                       BusinessTripClaimModel model =
          //                           BusinessTripClaimModel();
          //                       model.businessTripId = selectedBusinessTrip.id;
          //                       model.requesterNIK = appData.user.nik;
          //                       model.requesterName = appData.user.nama;
          //                       model.requesterJobTitle =
          //                           appData.user.currentJob.kodeJabatan;
          //                       model.latitude = appData.latitude.toString();
          //                       model.longitude = appData.longitude.toString();
          //                       model.requestedAt = DateTime.now();

          //                       model.details = snapshot.data;
          //                       model.attachments = claimAttachment;

          //                       bool res = await confirmation(model);
          //                       if (res ?? false) {
          //                         AwesomeDialog(
          //                           context: context,
          //                           dialogType: DialogType.INFO,
          //                           animType: AnimType.BOTTOMSLIDE,
          //                           title: 'Konfirmasi',
          //                           desc:
          //                               'Anda yakin ingin mengajukan klaim perjalanan dinas ?',
          //                           btnCancelOnPress: () {},
          //                           btnOkColor: kPrimaryColor,
          //                           btnOkOnPress: () async {
          //                             await saveBusinessTripClaim(model);
          //                           },
          //                         ).show();
          //                       }
          //                     }
          //                   },
          //                   child: Container(
          //                     margin:
          //                         const EdgeInsets.fromLTRB(30, 100, 30, 30),
          //                     padding:
          //                         const EdgeInsets.only(top: 15, bottom: 15),
          //                     decoration: const BoxDecoration(
          //                         color: Colors.cyan,
          //                         borderRadius:
          //                             BorderRadius.all(Radius.circular(10))),
          //                     child: const Center(
          //                       child: Text(
          //                         'Ajukan Sekarang',
          //                         style: TextStyle(
          //                             color: Colors.white,
          //                             fontSize: 16,
          //                             fontWeight: FontWeight.bold),
          //                       ),
          //                     ),
          //                   ),
          //                 ),
          //               );
          //             }),
          //       ],
          //     ),
          //   ),
          // )
        ],
      ),
    ));
  }
}
