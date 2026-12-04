import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/widget/button.dart';

class UangMakanForm extends StatefulWidget {
  const UangMakanForm(
      {Key key,
      this.canvas,
      this.tunjanganPerjalananDinas,
      this.bloc,
      this.callBack})
      : super(key: key);
  final CanvasModel canvas;
  final List<TunjanganPerjalananDinas> tunjanganPerjalananDinas;
  final BusinessTripClaimBloc bloc;
  final Function callBack;
  @override
  State<UangMakanForm> createState() => _UangMakanFormState();
}

class _UangMakanFormState extends State<UangMakanForm> {
  TypeClaim typeClaim = TypeClaim();
  bool checkAll = false;
  @override
  void initState() {
    super.initState();

    // Future.delayed(const Duration(milliseconds: 500), () {
    //   generateDateClaim();
    // });
  }

  // Future generateDateClaim() async {
  //   if (widget.details
  //       .where((e) =>
  //           e.kodeTypeTunjangan != typeClaim.tunjanganMakan &&
  //           e.kodeTypeTunjangan != typeClaim.tunjanganMakanPagi &&
  //           e.kodeTypeTunjangan != typeClaim.tunjanganMakanSiang &&
  //           e.kodeTypeTunjangan != typeClaim.tunjanganMakanMalam &&
  //           e.kodeTypeTunjangan != typeClaim.tunjanganLainLain)
  //       .toList()
  //       .isEmpty) {
  //     for (var data in widget.tunjanganPerjalananDinas) {
  //       if (data.cityToCode != appData.user.currentJob.cityCode) {
  //         if (data.locationToCode != appData.user.currentJob.kodeLokasi) {
  //           List<DateTime> claimDate =
  //               appData.calculateDates(data.dateStart, data.dateEnd);
  //           if (widget.details.isEmpty) {
  //             if (appData.user.currentJob.kodeTingkatJabatan
  //                     .toUpperCase()
  //                     .contains('G') ||
  //                 appData.user.currentJob.kodeTingkatJabatan
  //                     .toUpperCase()
  //                     .contains('H')) {
  //               for (var x in claimDate) {
  //                 details.add(BusinessTripClaimDetail(
  //                     claimDate: x,
  //                     kodeTypeTunjangan: typeClaim.tunjanganMakan,
  //                     type: widget.canvas.type));
  //               }
  //             } else {
  //               for (var x in claimDate) {
  //                 details.add(BusinessTripClaimDetail(
  //                     claimDate: x,
  //                     kodeTypeTunjangan: typeClaim.tunjanganMakanPagi,
  //                     type: widget.canvas.type));
  //                 details.add(BusinessTripClaimDetail(
  //                     claimDate: x,
  //                     kodeTypeTunjangan: typeClaim.tunjanganMakanSiang,
  //                     type: widget.canvas.type));
  //                 details.add(BusinessTripClaimDetail(
  //                     claimDate: x,
  //                     kodeTypeTunjangan: typeClaim.tunjanganMakanMalam,
  //                     type: widget.canvas.type));
  //               }
  //             }
  //           } else {
  //             details = widget.details;
  //           }
  //         }
  //       }
  //     }
  //   } else {
  //     details = widget.details;
  //   }
  //   print(details);
  //   setState(() {});
  // }

  onchangeUangMakanPagi(
      bool val,
      DateTime date,
      TunjanganPerjalananDinas tunjanganDinas,
      BusinessTripClaimDetail detailClaim) {
    if (val) {
      ClaimDetail claimDetail = tunjanganDinas.claimDetail
          .firstWhere((e) => e.date == date, orElse: () => null);
      DetailTunjangan detailTunjangan = claimDetail.detail.firstWhere(
          (e) => e.kodeTunjanganDinas == typeClaim.tunjanganMakanPagi,
          orElse: () => null);
      if (detailTunjangan == null) {
        return Fluttertoast.showToast(
            msg:
                'Tidak mendapat claim makan pagi pada tanggal tersebut sesuai dengan ketentuan yang berlaku.');
      }
      BusinessTripClaimDetail data = BusinessTripClaimDetail(
          claimDate: date,
          kodeTypeTunjangan: typeClaim.tunjanganMakanPagi,
          type: 'uang_makan',
          nominal: detailTunjangan.nominal,
          routeId: tunjanganDinas.routeId);
      widget.bloc.insertClaimDetail(data);
    } else {
      widget.bloc.removeMakanPagi(detailClaim);
    }
  }

  onchangeUangMakanSiang(
      bool val,
      DateTime date,
      TunjanganPerjalananDinas tunjanganDinas,
      BusinessTripClaimDetail detailClaim) {
    if (val) {
      ClaimDetail claimDetail = tunjanganDinas.claimDetail
          .firstWhere((e) => e.date == date, orElse: () => null);
      DetailTunjangan detailTunjangan = claimDetail.detail.firstWhere(
          (e) => e.kodeTunjanganDinas == typeClaim.tunjanganMakanSiang,
          orElse: () => null);
      if (detailTunjangan == null) {
        return Fluttertoast.showToast(
            msg:
                'Tidak mendapat claim makan siang pada tanggal tersebut sesuai dengan ketentuan yang berlaku.');
      }
      BusinessTripClaimDetail data = BusinessTripClaimDetail(
          claimDate: date,
          kodeTypeTunjangan: typeClaim.tunjanganMakanSiang,
          type: 'uang_makan',
          nominal: detailTunjangan.nominal,
          routeId: tunjanganDinas.routeId);
      widget.bloc.insertClaimDetail(data);
    } else {
      widget.bloc.removeMakanSiang(detailClaim);
    }
  }

  onchangeUangMakanMalam(
      bool val,
      DateTime date,
      TunjanganPerjalananDinas tunjanganDinas,
      BusinessTripClaimDetail detailClaim) {
    if (val) {
      ClaimDetail claimDetail = tunjanganDinas.claimDetail
          .firstWhere((e) => e.date == date, orElse: () => null);
      DetailTunjangan detailTunjangan = claimDetail.detail.firstWhere(
          (e) => e.kodeTunjanganDinas == typeClaim.tunjanganMakanMalam,
          orElse: () => null);
      if (detailTunjangan == null) {
        return Fluttertoast.showToast(
            msg:
                'Tidak mendapat claim makan malam pada tanggal tersebut sesuai dengan ketentuan yang berlaku.');
      }
      BusinessTripClaimDetail data = BusinessTripClaimDetail(
          claimDate: date,
          kodeTypeTunjangan: typeClaim.tunjanganMakanMalam,
          type: 'uang_makan',
          nominal: detailTunjangan.nominal,
          routeId: tunjanganDinas.routeId);
      widget.bloc.insertClaimDetail(data);
    } else {
      widget.bloc.removeMakanMalam(detailClaim);
    }
  }

  List<DataRow> _createRows1(
      List<DateTime> date,
      TunjanganPerjalananDinas tunjanganDinas,
      List<BusinessTripClaimDetail> details) {
    return List<DataRow>.generate(date.length, (index) {
      BusinessTripClaimDetail makanPagi = details.firstWhere(
          (e) =>
              DateFormat('yyyy-MM-dd').format(e.claimDate) ==
                  DateFormat('yyyy-MM-dd').format(date[index]) &&
              e.routeId == tunjanganDinas.routeId &&
              e.kodeTypeTunjangan == typeClaim.tunjanganMakanPagi,
          orElse: () => null);

      BusinessTripClaimDetail makanSiang = details.firstWhere(
          (e) =>
              DateFormat('yyyy-MM-dd').format(e.claimDate) ==
                  DateFormat('yyyy-MM-dd').format(date[index]) &&
              e.routeId == tunjanganDinas.routeId &&
              e.kodeTypeTunjangan == typeClaim.tunjanganMakanSiang,
          orElse: () => null);

      BusinessTripClaimDetail makanMalam = details.firstWhere(
          (e) =>
              DateFormat('yyyy-MM-dd').format(e.claimDate) ==
                  DateFormat('yyyy-MM-dd').format(date[index]) &&
              e.routeId == tunjanganDinas.routeId &&
              e.kodeTypeTunjangan == typeClaim.tunjanganMakanMalam,
          orElse: () => null);

      return DataRow(
        cells: [
          DataCell(Center(
            child: Text(DateFormat('dd MMM').format(date[index]),
                style: const TextStyle(fontSize: 12)),
          )),
          DataCell(Center(
            child: Checkbox(
                value: details
                        .where((e) =>
                            e.claimDate == date[index] &&
                            e.nominal != null &&
                            e.routeId == tunjanganDinas.routeId &&
                            e.kodeTypeTunjangan == typeClaim.tunjanganMakanPagi)
                        .toList()
                        .isEmpty
                    ? false
                    : true,
                activeColor: kPrimaryColor,
                onChanged: (val) {
                  onchangeUangMakanPagi(
                      val, date[index], tunjanganDinas, makanPagi);
                }),
          )),
          DataCell(Center(
            child: Checkbox(
                value: details
                        .where((e) =>
                            e.claimDate == date[index] &&
                            e.nominal != null &&
                            e.routeId == tunjanganDinas.routeId &&
                            e.kodeTypeTunjangan ==
                                typeClaim.tunjanganMakanSiang)
                        .toList()
                        .isEmpty
                    ? false
                    : true,
                activeColor: kPrimaryColor,
                onChanged: (val) {
                  onchangeUangMakanSiang(
                      val, date[index], tunjanganDinas, makanSiang);
                }),
          )),
          DataCell(Center(
            child: Checkbox(
                value: details
                        .where((e) =>
                            e.claimDate == date[index] &&
                            e.nominal != null &&
                            e.routeId == tunjanganDinas.routeId &&
                            e.kodeTypeTunjangan ==
                                typeClaim.tunjanganMakanMalam)
                        .toList()
                        .isEmpty
                    ? false
                    : true,
                activeColor: kPrimaryColor,
                onChanged: (val) {
                  onchangeUangMakanMalam(
                      val, date[index], tunjanganDinas, makanMalam);
                }),
          )),
        ],
      );
    });
  }

  Widget checkAllWidget(TunjanganPerjalananDinas tunjanganDinas) => Container(
        padding: const EdgeInsets.only(right: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: 24.0,
              width: 24.0,
              child: Checkbox(
                  value: tunjanganDinas.selectAll ?? false,
                  activeColor: kPrimaryColor,
                  onChanged: (val) async {
                    tunjanganDinas.selectAll ??= false;
                    if (!tunjanganDinas.selectAll) {
                      tunjanganDinas.selectAll =
                          await widget.bloc.selectAllClaimMakan(tunjanganDinas);
                    } else {
                      tunjanganDinas.selectAll = await widget.bloc
                          .unSelectAllClaimMakan(tunjanganDinas);
                    }
                    setState(() {});
                  }),
            ),
            const SizedBox(width: 10),
            const Text(
              'Pilih semua',
              style: TextStyle(fontSize: 15),
            )
          ],
        ),
      );

  Widget tableUangMakan1(TunjanganPerjalananDinas tunjanganDinas,
          List<BusinessTripClaimDetail> details) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header(tunjanganDinas),
              Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                      width: MediaQuery.of(context).size.width * 0.98,
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                      child: checkAllWidget(tunjanganDinas))),
              DataTable(
                // showCheckboxColumn: false,
                columnSpacing: 20,

                // horizontalMargin: 20,
                showBottomBorder: true,
                columns: [
                  DataColumn(
                      label: Container(
                    padding: const EdgeInsets.only(left: 5, right: 5),
                    child: const Center(
                      child: Text(
                        'Tanggal',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black),
                      ),
                    ),
                  )),
                  DataColumn(
                      label: Container(
                    padding: const EdgeInsets.only(left: 5, right: 5),
                    child: const Center(
                      child: Text('Pagi',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                    ),
                  )),
                  DataColumn(
                      label: Container(
                    padding: const EdgeInsets.only(left: 5, right: 5),
                    child: const Center(
                      child: Text('Siang',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                    ),
                  )),
                  DataColumn(
                      label: Container(
                    padding: const EdgeInsets.only(left: 5, right: 5),
                    child: const Center(
                      child: Text('Malam',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                    ),
                  )),
                ],
                rows: _createRows1(
                    appData.calculateDates(
                        tunjanganDinas.dateStart, tunjanganDinas.dateEnd),
                    tunjanganDinas,
                    details),
              ),
            ],
          ),
        ),
      );

  onChangeTotalMakan(String value, BusinessTripClaimDetail data) {
    try {
      data.nominal = int.parse(value);
    } catch (e) {
      data.nominal = 0;
    }

    setState(() {});
  }

  List<DataRow> _createRows2(List<BusinessTripClaimDetail> data) {
    return List<DataRow>.generate(
      data.length,
      (index) => DataRow(
        cells: [
          DataCell(Text(DateFormat('dd MMM').format(data[index].claimDate),
              style: const TextStyle(fontSize: 12))),
          DataCell(TextFormField(
            // ignore: prefer_null_aware_operators
            initialValue: data[index].nominal == null
                ? null
                : data[index].nominal.toString(),
            keyboardType: TextInputType.number,
            maxLines: 1,
            onChanged: (val) {
              onChangeTotalMakan(val, data[index]);
              // detail.costPerNight = int.parse(val);
            },
            decoration: const InputDecoration(
              hintText: 'Nominal',
              hintStyle: TextStyle(fontWeight: FontWeight.normal),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.transparent,
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget header(TunjanganPerjalananDinas data) => Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Rute', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold))
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('  :  ', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('  :  ', style: TextStyle(fontWeight: FontWeight.bold))
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  '${data.locationFrom ?? data.cityFrom} - ${data.locationTo ?? data.cityTo}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                  '${DateFormat('dd MMM yyyy').format(data.dateStart)} - ${DateFormat('dd MMM yyyy').format(data.dateEnd)}',
                  style: const TextStyle(fontWeight: FontWeight.bold))
            ],
          )
        ],
      );

  Widget claimRoute(TunjanganPerjalananDinas data,
          List<BusinessTripClaimDetail> details) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HeaderWidget(data: widget.businessTrip),

          appData.user.currentJob.kodeTingkatJabatan
                      .toUpperCase()
                      .contains('G') ||
                  appData.user.currentJob.kodeTingkatJabatan
                      .toUpperCase()
                      .contains('H')
              ? tableUangMakan2(details)
              : tableUangMakan1(data, details),
          const SizedBox(height: 50),
        ],
      );

  Widget tableUangMakan2(List<BusinessTripClaimDetail> details) => SizedBox(
        width: MediaQuery.of(context).size.width,
        child: DataTable(
          showCheckboxColumn: false,
          showBottomBorder: true,
          columns: const [
            DataColumn(
                label: Text(
              'Tanggal',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            )),
            DataColumn(
                label: Text('Biaya Makan',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black))),
          ],
          rows: _createRows2(details),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: StreamBuilder<List<BusinessTripClaimDetail>>(
          stream: widget.bloc.lsDetailClaimStream,
          builder: (context, snapshot) {
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.tunjanganPerjalananDinas.length,
                    itemBuilder: (BuildContext context, int index) {
                      if (widget.tunjanganPerjalananDinas[index].cityToCode !=
                          appData.user.currentJob.cityCode) {
                        if (widget.tunjanganPerjalananDinas[index]
                                .locationToCode !=
                            appData.user.currentJob.kodeLokasi) {
                          return claimRoute(
                              widget.tunjanganPerjalananDinas[index],
                              snapshot.data ?? []);
                        }
                      }
                      return Container();
                    },
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: button(
                      text: 'Berikutnya',
                      textColor: Colors.white,
                      color: kPrimaryColor,
                      btnCallback: () {
                        widget.callBack();
                      }),
                ),
              ],
            );
          }),
    );
  }
}
