import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class CustomModelClaim {
  final String text1;
  final String text2;

  CustomModelClaim({this.text1, this.text2});
}

class CustomRow {
  final String date;
  final String desc;
  final String total;

  CustomRow({this.date, this.desc, this.total});
}

class CustomRowRincianKlaim {
  DateTime tanggal;
  String jam;
  int makanPagi;
  int makanSiang;
  int makanMalam;
  int uangSaku;
  int total;

  CustomRowRincianKlaim(
      {this.tanggal,
      this.jam,
      this.makanPagi,
      this.makanSiang,
      this.makanMalam,
      this.uangSaku,
      this.total});
}

class PdfTripClaimController {
  Future<File> storeFile(List<int> bytes) async {
    const fileName = 'attachment';
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  pw.Expanded itemHeaderTripClaim(List<CustomModelClaim> elements) {
    return pw.Expanded(
        child: pw.Padding(
      padding: const pw.EdgeInsets.only(top: 3),
      child: pw.Column(
        children: [
          for (var element in elements)
            pw.Padding(
                padding: const pw.EdgeInsets.only(top: 3),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                        child: pw.Text(element.text1,
                            textAlign: pw.TextAlign.left,
                            style: const pw.TextStyle(fontSize: 10))),
                    pw.Text(':  '),
                    pw.Expanded(
                        child: pw.Text(element.text2,
                            textAlign: pw.TextAlign.left,
                            style: const pw.TextStyle(fontSize: 10))),
                  ],
                ))
        ],
      ),
    ));
  }

  pw.Padding itemDetailTripClaim(List<CustomModelClaim> elements) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 3),
      child: pw.Column(
        children: [
          for (var element in elements)
            pw.Padding(
                padding: const pw.EdgeInsets.only(top: 3),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                        child: pw.Text(element.text1,
                            textAlign: pw.TextAlign.left,
                            style: const pw.TextStyle(fontSize: 10))),
                    pw.Text(':  '),
                    pw.Expanded(
                        child: pw.Text(element.text2,
                            textAlign: pw.TextAlign.left,
                            style: const pw.TextStyle(fontSize: 10))),
                  ],
                ))
        ],
      ),
    );
  }

  pw.Column itemColumn(List<CustomRow> elements) {
    return pw.Column(
      children: [
        for (var element in elements)
          pw.Row(
            children: [
              pw.Expanded(
                  child: pw.Text(element.date, textAlign: pw.TextAlign.left)),
              pw.Expanded(
                  child: pw.Text(element.desc, textAlign: pw.TextAlign.right)),
              pw.Expanded(
                  child: pw.Text(element.total, textAlign: pw.TextAlign.right)),
            ],
          )
      ],
    );
  }

  Future<Uint8List> bTripClaimCustomPdf(BusinessTripClaimModel data) async {
    final pdf = pw.Document();
    List<CustomRow> claimDetails = [];
    List<CustomRowRincianKlaim> rincianClaimDetails = [];
    TypeClaim typeClaim = TypeClaim();

    final List<String> headerTable = ['Tanggal', 'Uraian', 'Jumlah'];
    final List<String> headerRincianKlaim = [
      'Tanggal',
      'Jam Berangkat/ \n Jam Kepulangan',
      'Makan Pagi',
      'Makan Siang',
      'Makan Malam',
      'Uang Saku',
      'Paraf Staff \n di lokasi kunjungan',
      'Keterangan'
    ];
    final List<CustomModelClaim> elements1 = [
      CustomModelClaim(text1: "NIK", text2: data.requesterNIK),
      CustomModelClaim(text1: "Nama", text2: appData.user.nama),
      CustomModelClaim(
          text1: "Gol", text2: appData.user.currentJob.kodeTingkatJabatan),
    ];
    final List<CustomModelClaim> elements2 = [
      CustomModelClaim(
          text1: "Jabatan", text2: appData.user.currentJob.namaJabatan),
      CustomModelClaim(
          text1: "Bagian", text2: appData.user.currentJob.namaOrganisasi),
      CustomModelClaim(
          text1: "Lokasi", text2: appData.user.currentJob.namaLokasi),
    ];

    final List<CustomModelClaim> elements3 = [
      CustomModelClaim(
          text1: "Tempat Tujuan",
          text2: data.businessTrip.routes.first.locationFromName ??
              data.businessTrip.routes.first.cityFrom),
      CustomModelClaim(
          text1: "Tgl Berangkat",
          text2: DateFormat('dd-MM-yyyy')
              .format(data.businessTrip.routes.first.dateStart)),
      CustomModelClaim(
          text1: "Tgl Kembali",
          text2: DateFormat('dd-MM-yyyy')
              .format(data.businessTrip.routes.last.dateStart)),
      CustomModelClaim(
          text1: "Keperluan",
          text2: data.businessTrip.routes.first.purpose ?? '-'),
    ];

    // GROUPING CLAIM DETAIL BY DATE
    List<DateTime> lsDates =
        data.details.map((e) => e.claimDate).toList().toSet().toList();
    for (var x in lsDates) {
      int tunjMakan = 0;
      int tunjSaku = 0;
      for (var y in data.details) {
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganMakanPagi) {
          tunjMakan += y.nominal;
        }
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganMakanSiang) {
          tunjMakan += y.nominal;
        }
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganMakanMalam) {
          tunjMakan += y.nominal;
        }
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganUangSaku) {
          tunjSaku += y.nominal;
        }
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganLainLain) {
          claimDetails.add(CustomRow(
              date: DateFormat('dd-MM-yyyy').format(x),
              desc: y.description,
              total: NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(y.nominal)));
        }
      }
      claimDetails.add(CustomRow(
          date: DateFormat('dd-MM-yyyy').format(x),
          desc: 'Uang Makan',
          total: NumberFormat.currency(
                  locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
              .format(tunjMakan)));
      claimDetails.add(CustomRow(
          date: DateFormat('dd-MM-yyyy').format(x),
          desc: 'Uang Saku',
          total: NumberFormat.currency(
                  locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
              .format(tunjSaku)));
    }
    final dataDetails =
        claimDetails.map((e) => [e.date, e.desc, e.total]).toList();

    final image = (await rootBundle.load("assets/images/ESS_Logo.png"))
        .buffer
        .asUint8List();

    for (var x in lsDates) {
      CustomRowRincianKlaim rincian = CustomRowRincianKlaim();
      rincian.tanggal = x;
      // CHECK JAM KEBERANGKATAN
      BusinessTripRoute bTrip = data.businessTrip.routes.firstWhere(
          (e) =>
              DateFormat('yyyy-MM-dd').format(e.dateStart) ==
              DateFormat('yyyy-MM-dd').format(x),
          orElse: () => null);
      if (bTrip != null) {
        rincian.jam = bTrip.boardingTime01;
      } else {
        rincian.jam = "";
      }
      // CHECK UANG MAKAN
      for (var y in data.details) {
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganMakanPagi) {
          rincian.makanPagi = y.nominal;
        }
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganMakanSiang) {
          rincian.makanSiang = y.nominal;
        }
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganMakanMalam) {
          rincian.makanMalam = y.nominal;
        }
        if (x == y.claimDate &&
            y.kodeTypeTunjangan == typeClaim.tunjanganUangSaku) {
          rincian.uangSaku = y.nominal;
        }
      }
      rincianClaimDetails.add(rincian);
    }
    final rincianClaim = rincianClaimDetails
        .map((e) => [
              DateFormat('dd-MMM-yyyy').format(e.tanggal),
              e.jam,
              e.makanPagi ?? 'X',
              e.makanSiang ?? 'X',
              e.makanMalam ?? 'X',
              e.uangSaku ?? 'X',
              '',
              ''
            ])
        .toList();

    pdf.addPage(
      pw.MultiPage(
        orientation: pw.PageOrientation.portrait,
        footer: (c) => pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text('Page: ${c.pageNumber}/${c.pagesCount}')),
        build: (context) => [
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.start,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Image(
                  pw.MemoryImage(image),
                  width: 70,
                  height: 100,
                ),
                pw.SizedBox(width: 15),
                pw.Expanded(
                    child: pw.Container(
                        height: 100,
                        child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('First Resources',
                                  style: const pw.TextStyle(fontSize: 25)),
                              pw.Center(
                                  child: pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.center,
                                      children: [
                                    pw.Text(
                                        'LAPORAN PERTANGGUNGJAWABAN PERJALANAN DINAS',
                                        style: pw.TextStyle(
                                            fontSize: 11,
                                            fontWeight: pw.FontWeight.bold)),
                                    pw.SizedBox(height: 3),
                                    pw.Text('Nomor : ${data.businessTripId}',
                                        style: const pw.TextStyle(fontSize: 9))
                                  ]))
                            ])))
              ]),
          pw.SizedBox(height: 50),
          pw.Row(children: [
            itemHeaderTripClaim(elements1),
            pw.SizedBox(width: 20),
            itemHeaderTripClaim(elements2),
          ]),
          pw.Divider(color: PdfColors.black),
          pw.Text('Informasi Perjalanan Dinas',
              style:
                  pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic)),
          pw.SizedBox(height: 10),
          itemDetailTripClaim(elements3),
          pw.Divider(color: PdfColors.black),
          pw.Text('Perincian Biaya Perjalanan Dinas',
              style:
                  pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: headerTable,
            data: dataDetails,
            headerStyle:
                pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 10),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
                'Total Pengeluaran : ${NumberFormat.currency(locale: 'id', symbol: 'Rp. ', decimalDigits: 0).format(data.grandTotalIDR)} + ${NumberFormat.currency(locale: 'id', symbol: 'Rp. ', decimalDigits: 0).format(data.grandTotalUSD)}',
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 15),
          pw.Text('This transaction has been approved by system (*)',
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  fontStyle: pw.FontStyle.italic)),
        ],
      ),
    );

    pdf.addPage(
      pw.MultiPage(
        orientation: pw.PageOrientation.landscape,
        footer: (c) => pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text('Page: ${c.pageNumber}/${c.pagesCount}')),
        build: (context) => [
          pw.Center(
            child: pw.Text(
                'Checklist Perhitungan Uang Makan dan Uang Saku Perjalanan DInas',
                style:
                    pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 50),
          pw.Row(children: [
            itemHeaderTripClaim(elements1),
            pw.SizedBox(width: 20),
            itemHeaderTripClaim(elements2),
          ]),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: headerRincianKlaim,
            data: rincianClaim,
            headerStyle:
                pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 10),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
                'Total Uang Makan : ${NumberFormat.currency(locale: 'id', symbol: 'Rp. ', decimalDigits: 0).format(data.totalTunjanganMakan)}',
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
                'Total Uang Saku : ${NumberFormat.currency(locale: 'id', symbol: 'Rp. ', decimalDigits: 0).format(data.totalTunjanganSakuIDR)} + ${NumberFormat.currency(locale: 'id', symbol: 'Rp. ', decimalDigits: 0).format(data.totalTunjanganSakuIDR)}',
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 15),
          pw.Text('This transaction has been approved by system (*)',
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  fontStyle: pw.FontStyle.italic)),
        ],
      ),
    );

    return pdf.save();
  }
}
