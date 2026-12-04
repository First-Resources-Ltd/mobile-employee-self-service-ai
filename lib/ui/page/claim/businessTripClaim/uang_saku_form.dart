import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/widget/button.dart';

class UangSakuForm extends StatefulWidget {
  const UangSakuForm(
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
  State<UangSakuForm> createState() => _UangSakuFormState();
}

class _UangSakuFormState extends State<UangSakuForm> {
  TypeClaim typeClaim = TypeClaim();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      widget.bloc.generateTunjanganDinas(widget.tunjanganPerjalananDinas);
    });
  }

  bool checkAllowUangSaku(DateTime date, TimeOfDay compareTime,
      TunjanganPerjalananDinas tunjanganDinas) {
    // check berangkat
    if (DateFormat('dd-MM-yyyy').format(date) ==
        DateFormat('dd-MM-yyyy').format(tunjanganDinas.dateStart)) {
      TimeOfDay requestHour = TimeOfDay(
          hour: int.parse(tunjanganDinas.timeStart.split(":")[0]),
          minute: int.parse(tunjanganDinas.timeStart.split(":")[1]));
      TimeOfDay jamBerangkat =
          TimeOfDay(hour: requestHour.hour - 3, minute: requestHour.minute);

      if (appData.timeInMinute(jamBerangkat) >
          appData.timeInMinute(compareTime)) {
        return false;
      } else {
        return true;
      }
    }
    //check pulang
    if (DateFormat('dd-MM-yyyy').format(date) ==
        DateFormat('dd-MM-yyyy').format(tunjanganDinas.dateStart)) {
      TimeOfDay requestHour = TimeOfDay(
          hour: int.parse(tunjanganDinas.timeEnd.split(":")[0]),
          minute: int.parse(tunjanganDinas.timeEnd.split(":")[1]));
      TimeOfDay jamTiba =
          TimeOfDay(hour: requestHour.hour + 5, minute: requestHour.minute);

      if (appData.timeInMinute(jamTiba) < appData.timeInMinute(compareTime)) {
        return false;
      } else {
        return true;
      }
    }

    return true;
  }

  List<DataRow> _createRows(List<BusinessTripClaimDetail> data) {
    return List<DataRow>.generate(
      data.length,
      (index) => DataRow(
        cells: [
          DataCell(Text(DateFormat('dd MMM').format(data[index].claimDate),
              style: const TextStyle(fontSize: 12))),
          DataCell(Text(NumberFormat.currency(
                  locale: 'id', symbol: 'Rp.', decimalDigits: 0)
              .format(data[index].nominal)))
        ],
      ),
    );
  }

  Widget tableUangSaku(List<BusinessTripClaimDetail> details) => SizedBox(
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
                label: Text('Uang Saku',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black))),
          ],
          rows: _createRows(details),
        ),
      );

  Widget header(TunjanganPerjalananDinas data) => Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rute',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15 * appData.fontValue())),
              Text('Tanggal',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15 * appData.fontValue()))
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('  :  ',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15 * appData.fontValue())),
              Text('  :  ',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15 * appData.fontValue()))
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  '${data.locationFrom ?? data.cityFrom} - ${data.locationTo ?? data.cityTo}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15 * appData.fontValue())),
              Text(
                  '${DateFormat('dd MMM').format(data.dateStart)} - ${DateFormat('dd MMM').format(data.dateEnd)}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15 * appData.fontValue()))
            ],
          )
        ],
      );

  Widget claimRoute(List<BusinessTripClaimDetail> details,
      TunjanganPerjalananDinas tunjanganPerjalananDinas) {
    List<BusinessTripClaimDetail> filter = [];
    for (var x in details) {
      x.totalDays = 0;
    }
    List<BusinessTripClaimDetail> tunjangan = details
        .where((e) =>
            e.kodeTypeTunjangan != typeClaim.tunjanganMakan &&
            e.kodeTypeTunjangan != typeClaim.tunjanganMakanPagi &&
            e.kodeTypeTunjangan != typeClaim.tunjanganMakanSiang &&
            e.kodeTypeTunjangan != typeClaim.tunjanganMakanMalam &&
            e.kodeTypeTunjangan != typeClaim.tunjanganLainLain &&
            e.routeId == tunjanganPerjalananDinas.routeId)
        .toList();
    for (var data in tunjangan) {
      BusinessTripClaimDetail find = filter.firstWhere(
          (e) => e == null
              ? null
              : (e.kodeTypeTunjangan == data.kodeTypeTunjangan),
          orElse: () => null);
      if (find == null) {
        data.totalDays += 1;
        filter.add(data);
      } else {
        find.totalDays += 1;
      }
    }

    return Container(
      padding: const EdgeInsets.all(8),
      child: filter.isEmpty
          ? const Text('Tidak ada tunjangan',
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
          : Column(
              children: List.generate(filter.length, (index) {
              return Row(
                children: [
                  Text('${filter[index].description} '),
                  const SizedBox(width: 20),
                  if (filter[index].currency == 'IDR')
                    Text(NumberFormat.currency(
                            locale: 'id', symbol: 'Rp.', decimalDigits: 0)
                        .format(
                            filter[index].nominal * filter[index].totalDays)),
                  if (filter[index].currency == 'USD')
                    Text(NumberFormat.currency(
                            locale: 'en_US', symbol: 'USD ', decimalDigits: 0)
                        .format(
                            filter[index].nominal * filter[index].totalDays))
                ],
              );
            })),
    );
  }

  @override
  Widget build(BuildContext context) {
    // return SingleChildScrollView(
    //   child: Column(
    //     crossAxisAlignment: CrossAxisAlignment.start,
    //     children: [
    //       const Padding(
    //         padding: EdgeInsets.all(8.0),
    //         child: Text(
    //           'Di generate oleh sistem sesuai dengan ketentuan yang berlaku',
    //           style: TextStyle(color: Colors.grey),
    //         ),
    //       ),
    //       // HeaderWidget(data: widget.businessTrip),
    //       tableUangSaku(),
    //     ],
    //   ),
    // );
    return Column(
      children: [
        const Text(
          'Di generate oleh sistem sesuai dengan ketentuan yang berlaku',
          style: TextStyle(color: Colors.grey),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: StreamBuilder<List<BusinessTripClaimDetail>>(
                stream: widget.bloc.lsDetailClaimStream,
                builder: (context, snapshot) {
                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          itemCount: widget.tunjanganPerjalananDinas.length,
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
                            if (widget.tunjanganPerjalananDinas[index]
                                    .cityToCode !=
                                appData.user.currentJob.cityCode) {
                              if (widget.tunjanganPerjalananDinas[index]
                                      .locationToCode !=
                                  appData.user.currentJob.kodeLokasi) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      header(widget
                                          .tunjanganPerjalananDinas[index]),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Rincian Tunjangan',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15 * appData.fontValue()),
                                      ),
                                      claimRoute(
                                          snapshot.data ?? [],
                                          widget
                                              .tunjanganPerjalananDinas[index]),
                                    ],
                                  ),
                                );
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
          ),
        ),
      ],
    );
  }
}
