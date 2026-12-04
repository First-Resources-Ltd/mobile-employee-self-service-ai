import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class CustomRow {
  final String date;
  final String desc;
  final String total;

  CustomRow({this.date, this.desc, this.total});
}

class CustomModelMedical {
  final String text1;
  final String text2;

  CustomModelMedical({this.text1, this.text2});
}

class PdfMedicalClaimController {
  // Future<File> storeFile(List<int> bytes) async {
  //   const fileName = 'attachment';
  //   final dir = await getApplicationDocumentsDirectory();
  //   final file = File('${dir.path}/$fileName.pdf');
  //   await file.writeAsBytes(bytes);
  //   return file;
  // }

  // FOR ANDROID 6
  Future<File> storeFile(List<int> bytes) async {
    Directory directory;

    directory = await getExternalStorageDirectory();
    String newPath = "";
    List<String> paths = directory.path.split("/");
    for (int x = 1; x < paths.length; x++) {
      String folder = paths[x];
      if (folder != "Android") {
        newPath += "/" + folder;
      } else {
        break;
      }
    }
    newPath = newPath + "/Download/ESS/DOCUMENT";
    directory = Directory(newPath);

    if (!await directory.exists()) {
      directory = await directory.create(recursive: true);
    }

    final file = File('${directory.path}/medical.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  pw.Expanded itemHeaderMedical(List<CustomModelMedical> elements) {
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

  pw.Padding itemDetailMedical(List<CustomModelMedical> elements) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 3),
      child: pw.Column(
        children: [
          for (var element in elements)
            if (element.text2 != null)
              pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 3),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                          flex: 1,
                          child: pw.Text(element.text1,
                              textAlign: pw.TextAlign.left,
                              style: const pw.TextStyle(fontSize: 10))),
                      pw.Expanded(
                          flex: 2,
                          child: pw.Text(':  ' + element.text2,
                              textAlign: pw.TextAlign.left,
                              style: const pw.TextStyle(fontSize: 10))),
                    ],
                  ))
        ],
      ),
    );
  }

  pw.Padding hubunganPasien(String text, String hubunganPasien) {
    return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 3),
        child: pw.Row(
          children: [
            pw.Text(text,
                textAlign: pw.TextAlign.left,
                style: const pw.TextStyle(fontSize: 10)),
            pw.Text('  :  '),
            pw.Text(hubunganPasien ?? ' - ',
                textAlign: pw.TextAlign.left,
                style: const pw.TextStyle(fontSize: 10)),
          ],
        ));
  }

  Future<Uint8List> medicalCustomPDF(
      MedicalClaimModel data, List<HubunganKeluarga> lsHubungan) async {
    final pdf = pw.Document();
    String statusHubungan;
    if (data.medicalDetail[0].kodeHubunganKeluarga != null) {
      statusHubungan = lsHubungan
          .firstWhere(
              (e) =>
                  e.kodeHubunganKeluarga ==
                  data.medicalDetail[0].kodeHubunganKeluarga,
              orElse: () => null)
          .statusHubunganKeluarga;
    }
    List<String> document = data.medicalDetail[0].documents
        .map((e) => e.documentName)
        .toList()
        .toSet()
        .toList();

    final List<CustomModelMedical> elements1 = [
      CustomModelMedical(text1: "NIK", text2: data.requesterNIK),
      CustomModelMedical(text1: "Nama Karyawan", text2: appData.user.nama),
      CustomModelMedical(
          text1: "PT", text2: appData.user.currentJob.namaPerusahaan),
      CustomModelMedical(
          text1: "Tgl Klaim",
          text2: DateFormat('dd MMMM yyyy').format(data.requestedAt)),
    ];
    final List<CustomModelMedical> elements2 = [
      CustomModelMedical(
          text1: "Golongan", text2: appData.user.currentJob.kodeTingkatJabatan),
      CustomModelMedical(
          text1: "Jabatan", text2: appData.user.currentJob.namaJabatan),
      CustomModelMedical(
          text1: "Nama Pasien",
          text2: data.medicalDetail[0].claimForFamily
              ? data.medicalDetail[0].namaKeluarga
              : appData.user.nama),
      CustomModelMedical(text1: "Hubungan pasien", text2: statusHubungan),
    ];

    final List<CustomModelMedical> elements3 = [
      CustomModelMedical(
          text1: "Tgl Pengobatan",
          text2: DateFormat('dd MMMM yyyy')
              .format(data.medicalDetail[0].medicalDate)),
      CustomModelMedical(
          text1: "Jenis Pengobatan", text2: data.medicalTypeName),
      CustomModelMedical(
          text1: "Diagnosa", text2: data.medicalDetail[0].reason),
      CustomModelMedical(
          text1: "Jumlah Tagihan",
          text2: NumberFormat.currency(
                  locale: 'id', symbol: 'Rp.', decimalDigits: 0)
              .format(data.medicalDetail[0].totalClaim)),
      CustomModelMedical(
          text1: "Penggantian Sesuai Ketentuan",
          text2: NumberFormat.currency(
                  locale: 'id', symbol: 'Rp.', decimalDigits: 0)
              .format(data.medicalDetail[0].totalPaidByCompany)),
    ];

    final icons =
        (await rootBundle.load("assets/icon/check.png")).buffer.asUint8List();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.start,
            children: [
              pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text('No Klaim : ${data.id}')),
              pw.SizedBox(height: 20),
              pw.Center(
                  child: pw.Text('FORMULIR KLAIM PENGOBATAN KARYAWAN',
                      style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold, fontSize: 15))),
              pw.SizedBox(height: 50),
              pw.Row(children: [
                itemHeaderMedical(elements1),
                pw.SizedBox(width: 20),
                itemHeaderMedical(elements2),
              ]),
              pw.SizedBox(height: 10),
              pw.Text('Informasi Pengobatan',
                  style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline)),
              itemDetailMedical(elements3),
              pw.SizedBox(height: 20),
              pw.Text('Lampiran',
                  style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline)),
              pw.SizedBox(height: 5),
              for (var x in document)
                pw.Row(children: [
                  pw.Image(
                    pw.MemoryImage(icons),
                    width: 14,
                    height: 18,
                  ),
                  pw.SizedBox(width: 10),
                  pw.Padding(
                      padding: const pw.EdgeInsets.only(top: 3),
                      child: pw.Text(x)),
                ]),
              pw.SizedBox(height: 20),
              pw.Text(
                  'Transaksi ini telah disetujui melalui sistem oleh ${data.approverName ?? "-"} (${DateFormat('dd MMMM yyyy').format(data.approvedAt ?? DateTime.now())})',
                  style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      fontStyle: pw.FontStyle.italic)),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }
}
