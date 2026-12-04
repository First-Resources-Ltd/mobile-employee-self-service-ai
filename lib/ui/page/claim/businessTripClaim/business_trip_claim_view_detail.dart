import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';

class BusinessTripClaimViewDetail extends StatefulWidget {
  const BusinessTripClaimViewDetail({Key key, this.data}) : super(key: key);
  final BusinessTripClaimModel data;

  @override
  State<BusinessTripClaimViewDetail> createState() =>
      _BusinessTripClaimViewDetailState();
}

class _BusinessTripClaimViewDetailState
    extends State<BusinessTripClaimViewDetail> {
  List<DateTime> claimDate = [];
  TypeClaim typeClaim = TypeClaim();
  @override
  void initState() {
    claimDate =
        widget.data.details.map((e) => e.claimDate).toList().toSet().toList();
    super.initState();
  }

  List<DataRow> _createRows1(List<DateTime> date) {
    return List<DataRow>.generate(
      date.length,
      (index) => DataRow(
        cells: [
          DataCell(Text(DateFormat('dd MMM').format(date[index]),
              style: const TextStyle(fontSize: 12))),
          DataCell(Text(NumberFormat.currency(
                  locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
              .format(widget.data.details
                      .firstWhere(
                          (e) =>
                              e.claimDate == date[index] &&
                              e.nominal != null &&
                              e.kodeTypeTunjangan ==
                                  typeClaim.tunjanganMakanPagi,
                          orElse: () => BusinessTripClaimDetail())
                      .nominal ??
                  0))),
          DataCell(Text(NumberFormat.currency(
                  locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
              .format(widget.data.details
                      .firstWhere(
                          (e) =>
                              e.claimDate == date[index] &&
                              e.nominal != null &&
                              e.kodeTypeTunjangan ==
                                  typeClaim.tunjanganMakanSiang,
                          orElse: () => BusinessTripClaimDetail())
                      .nominal ??
                  0))),
          DataCell(Text(NumberFormat.currency(
                  locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
              .format(widget.data.details
                      .firstWhere(
                          (e) =>
                              e.claimDate == date[index] &&
                              e.nominal != null &&
                              e.kodeTypeTunjangan ==
                                  typeClaim.tunjanganMakanMalam,
                          orElse: () => BusinessTripClaimDetail())
                      .nominal ??
                  0))),
        ],
      ),
    );
  }

  Widget tableUangMakan1() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          columnSpacing: 30,
          showBottomBorder: true,
          columns: const [
            DataColumn(
                label: Text(
              'Tanggal',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            )),
            DataColumn(
                label: Text('Makan Pagi',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black))),
            DataColumn(
                label: Text('Makan Siang',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black))),
            DataColumn(
                label: Text('Makan Malam',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black))),
          ],
          rows: _createRows1(claimDate),
        ),
      );

  List<DataRow> _createRowsUangSaku(List<BusinessTripClaimDetail> data) {
    return List<DataRow>.generate(
      data.length,
      (index) => DataRow(
        cells: [
          DataCell(Text(DateFormat('dd MMM').format(data[index].claimDate),
              style: const TextStyle(fontSize: 12))),
          if (data[index].currency == 'IDR')
            DataCell(Text(NumberFormat.currency(
                    locale: 'id', symbol: 'Rp.', decimalDigits: 0)
                .format(data[index].nominal)))
          else
            DataCell(Text(NumberFormat.currency(
                    locale: 'in_US', symbol: 'USD ', decimalDigits: 0)
                .format(data[index].nominal)))
        ],
      ),
    );
  }

  Widget tableUangSaku() => SizedBox(
        width: MediaQuery.of(context).size.width,
        child: DataTable(
          showCheckboxColumn: false,
          showBottomBorder: true,
          columns: const [
            DataColumn(
                label: Text(
              'Tanggal',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            )),
            DataColumn(
                label: Text('Uang Saku',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black))),
          ],
          rows: _createRowsUangSaku(widget.data.details
              .where((e) => e.kodeTypeTunjangan == typeClaim.tunjanganUangSaku)
              .toList()),
        ),
      );

  List<DataRow> _createRowsOther(List<BusinessTripClaimDetail> data) {
    return List<DataRow>.generate(
      data.length,
      (index) => DataRow(
        cells: [
          DataCell(Text(DateFormat('dd MMM').format(data[index].claimDate),
              style: const TextStyle(fontSize: 12))),
          DataCell(Text(data[index].description,
              style: const TextStyle(fontSize: 12))),
          DataCell(Text(
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(data[index].nominal),
              style: const TextStyle(fontSize: 12)))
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
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              )),
              DataColumn(
                  label: Text(
                'Deskripsi',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              )),
              DataColumn(
                  label: Text('Nominal',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black))),
            ],
            rows: _createRowsOther(widget.data.details
                .where(
                    (e) => e.kodeTypeTunjangan == typeClaim.tunjanganLainLain)
                .toList()),
          ),
        ),
      );

  Widget uangMakanDetailWidget() => Container(
        margin: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detail Uang Makan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            tableUangMakan1(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Sub Total : ',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text(
                    NumberFormat.currency(
                            locale: 'id', symbol: 'Rp.', decimalDigits: 0)
                        .format(widget.data.totalTunjanganMakan ?? 0),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      );

  Widget uangSakuDetailWidget() => Container(
        margin: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detail Uang Saku',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            tableUangSaku(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Tunjangan Menginap : ',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text(
                    NumberFormat.currency(
                            locale: 'id', symbol: 'Rp.', decimalDigits: 0)
                        .format(widget.data.totalTunjanganMenginap ?? 0),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Sub Total : ',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                if (widget.data.totalTunjanganSakuIDR > 0 &&
                    widget.data.totalTunjanganSakuUSD > 0)
                  Text(
                      "${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format((widget.data.totalTunjanganSakuIDR ?? 0) + widget.data.totalTunjanganMenginap ?? 0)} + ${NumberFormat.currency(locale: 'en_US', symbol: 'USD ', decimalDigits: 0).format((widget.data.totalTunjanganSakuUSD ?? 0) + widget.data.totalTunjanganMenginap ?? 0)}",
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold)),
                if (widget.data.totalTunjanganSakuIDR > 0)
                  Text(
                      NumberFormat.currency(
                              locale: 'id', symbol: 'Rp.', decimalDigits: 0)
                          .format((widget.data.totalTunjanganSakuIDR ?? 0) +
                                  widget.data.totalTunjanganMenginap ??
                              0),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold)),
                if (widget.data.totalTunjanganSakuUSD > 0)
                  Text(
                      NumberFormat.currency(
                              locale: 'en_US', symbol: 'USD ', decimalDigits: 0)
                          .format((widget.data.totalTunjanganSakuUSD ?? 0) +
                                  widget.data.totalTunjanganMenginap ??
                              0),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      );

  Widget otherDetailWidget() => Container(
        margin: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tunjangan Lain Lain',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            tableOther(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Sub Total : ',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text(
                    NumberFormat.currency(
                            locale: 'id', symbol: 'Rp.', decimalDigits: 0)
                        .format(widget.data.totalTunjanganlainLain ?? 0),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      );

  Widget textGrandTotal(BusinessTripClaimModel data) {
    if (data.grandTotalIDR > 0 && data.grandTotalUSD > 0) {
      return Text(
        'Grand Total : ${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.grandTotalIDR ?? 0)} +  ${NumberFormat.currency(locale: 'en_US', symbol: 'USD ', decimalDigits: 0).format(data.grandTotalUSD ?? 0)}',
        style: const TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      );
    }
    if (data.grandTotalIDR > 0) {
      return Text(
        'Grand Total : ${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.grandTotalIDR ?? 0)} ',
        style: const TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      );
    }
    return Text(
      'Grand Total : ${NumberFormat.currency(locale: 'en_US', symbol: 'USD ', decimalDigits: 0).format(data.grandTotalUSD ?? 0)}',
      style: const TextStyle(
          color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget grandTotal() => Container(
        margin: const EdgeInsets.only(top: 10),
        color: kPrimaryColor,
        height: 50,
        width: MediaQuery.of(context).size.width,
        child: Center(child: textGrandTotal(widget.data)),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        elevation: 0,
        title: const Text(
          'Details',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          uangMakanDetailWidget(),
          if (!appData.user.currentJob.kodeTingkatJabatan.contains("G") ||
              !appData.user.currentJob.kodeTingkatJabatan.contains("I"))
            uangSakuDetailWidget(),
          otherDetailWidget(),
          grandTotal()
        ],
      )),
    ));
  }
}
