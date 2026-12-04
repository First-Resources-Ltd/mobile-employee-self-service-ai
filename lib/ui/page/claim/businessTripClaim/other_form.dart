import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/widget/button.dart';

class OtherForm extends StatefulWidget {
  const OtherForm(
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
  State<OtherForm> createState() => _OtherFormState();
}

class _OtherFormState extends State<OtherForm> {
  List<BusinessTripClaimDetail> details = [];
  TypeClaim typeClaim = TypeClaim();
  List<OtherType> otherType = [];
  List<DateTime> claimDate = [];
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      initData();
      initOtherType();
    });
  }

  initOtherType() {
    otherType.add(OtherType(code: 'T0001', name: 'Makan Pagi'));
    otherType.add(OtherType(code: 'T0002', name: 'Makan Siang'));
    otherType.add(OtherType(code: 'T0003', name: 'Makan Malam'));
    otherType.add(OtherType(code: 'Other', name: 'Lain-lain'));
    setState(() {});
  }

  Future initData() async {
    details = await widget.bloc.getClaimLainLain();
    claimDate = appData.calculateDates(
        widget.tunjanganPerjalananDinas.first.dateStart,
        widget.tunjanganPerjalananDinas.last.dateEnd);
    print(claimDate);
    setState(() {});
  }

  Widget drpDate(BusinessTripClaimDetail data) => DropdownButton<DateTime>(
      isExpanded: true,
      value: data.claimDate,
      hint: const Text(
        "Tanggal",
        style: TextStyle(color: Colors.grey),
      ),
      items: claimDate
          .map((x) => DropdownMenuItem(
              value: x, child: Text(DateFormat('dd MMM').format(x))))
          .toList(),
      onChanged: (value) {
        setState(() {
          data.claimDate = value;
        });
      });

  Widget drpType(BusinessTripClaimDetail data) => DropdownButton<OtherType>(
      isExpanded: true,
      value: otherType.firstWhere((e) => e.code == data.otherType,
          orElse: () => null),
      hint: const Text(
        "Pilih Tipe",
        style: TextStyle(color: Colors.grey),
      ),
      items: otherType
          .map((x) => DropdownMenuItem(value: x, child: Text(x.name)))
          .toList(),
      onChanged: (value) {
        setState(() {
          data.otherType = value.code;
          // details.removeWhere((e) =>
          //     e.kodeTypeTunjangan == value.code &&
          //     e.claimDate == data.claimDate);
        });
      });

  onChangeOther(String value, BusinessTripClaimDetail data) {
    try {
      String val = value.replaceAll('.', '');
      data.nominal = int.parse(val == '' ? "0" : val);
    } catch (e) {
      data.nominal = 0;
    }

    setState(() {});
  }

  List<DataRow> _createRows(List<BusinessTripClaimDetail> data) {
    return List<DataRow>.generate(
      data.length,
      (index) => DataRow(
        cells: [
          DataCell(drpDate(data[index])),
          DataCell(drpType(data[index])),
          DataCell(TextFormField(
            // ignore: prefer_null_aware_operators
            initialValue: data[index].description,
            maxLines: 5,
            onChanged: (val) {
              setState(() {
                data[index].description = val;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Desc',
              hintStyle: TextStyle(fontWeight: FontWeight.normal),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.transparent,
                ),
              ),
            ),
          )),
          DataCell(TextFormField(
            // ignore: prefer_null_aware_operators
            initialValue: data[index].nominal == null
                ? null
                : data[index].nominal.toString(),
            inputFormatters: [
              CurrencyTextInputFormatter(
                  decimalDigits: 0, locale: 'id', symbol: '')
            ],
            keyboardType: TextInputType.number,
            maxLines: 1,
            onChanged: (val) {
              onChangeOther(val, data[index]);
            },
            decoration: const InputDecoration(
              hintText: 'Cost',
              hintStyle: TextStyle(fontWeight: FontWeight.normal),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.transparent,
                ),
              ),
            ),
          ))
        ],
      ),
    );
  }

  Widget tableOther() => SizedBox(
        width: MediaQuery.of(context).size.width,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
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
                  label: Text(
                'Tipe',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              )),
              DataColumn(
                  label: Text(
                'Deskripsi',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              )),
              DataColumn(
                  label: Text('Nominal',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black))),
            ],
            rows: _createRows(details),
          ),
        ),
      );

  Widget btnAdd() => InkWell(
        onTap: () {
          details.add(BusinessTripClaimDetail(
              kodeTypeTunjangan: typeClaim.tunjanganLainLain, type: 'other'));
          setState(() {});
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.1),
                    offset: const Offset(-6.0, -6.0),
                    blurRadius: 16.0,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    offset: const Offset(6.0, 6.0),
                    blurRadius: 16.0,
                  ),
                ],
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Center(
                child: Row(
                  children: const [
                    Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Tambah Biaya',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: btnAdd(),
          ),
          tableOther(),
          const SizedBox(height: 50),
          Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: button(
                  text: 'Simpan',
                  textColor: Colors.white,
                  color: kPrimaryColor,
                  btnCallback: () {
                    widget.bloc.insertBulkClaimDetail(details);
                    widget.callBack();
                  }),
            ),
          ),
        ],
      ),
    );
  }
}
