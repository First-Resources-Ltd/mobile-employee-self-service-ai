import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class CustomRow {
  final String no;
  final String tujuan;
  final String tglBerangkat;

  CustomRow({this.no, this.tujuan, this.tglBerangkat});
}

class CustomRow2 {
  final String no;
  final String tujuan;
  final String tglBerangkat;
  final String paraf;
  final String capPerusahaan;

  CustomRow2(
      {this.no,
      this.tujuan,
      this.tglBerangkat,
      this.paraf,
      this.capPerusahaan});
}

class CustomModelMedical {
  final String text1;
  final String text2;

  CustomModelMedical({this.text1, this.text2});
}

class PdfBusinessTripController {
  Future<File> storeFile(List<int> bytes) async {
    const fileName = 'attachment';
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  pw.Expanded itemHeaderTrip(List<CustomModelMedical> elements) {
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

  pw.Padding tripTypeWidget({bool value = false, String name = ''}) {
    return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 3),
        child: pw.Row(
          children: [
            pw.Checkbox(value: value, name: name, activeColor: PdfColors.grey),
            pw.SizedBox(width: 5),
            pw.Text(name,
                textAlign: pw.TextAlign.left,
                style: const pw.TextStyle(fontSize: 10)),
          ],
        ));
  }

  // String checkRute(BusinessTripRoute rute) {
  //   if (rute.locationFromName != null && rute.locationToName != null) {
  //     return '${rute.locationFromName} - ${rute.locationToName}';
  //   }
  //   if (rute.cityFrom != null && rute.cityTo != null) {
  //     return '${rute.cityFrom} - ${rute.cityTo}';
  //   }
  //   return '-';
  // }

  Future<Uint8List> businessTripCustomPDF(
      BusinessTripModel data, List<String> kodeTipeDinas) async {
    final pdf = pw.Document();
    List<CanvasModel> tripType = [];
    List<CustomRow> ruteDetails = [];
    List<CustomRow2> emptyRow = [];

    tripType.add(CanvasModel(code: 'DP', name: 'Dinas Dalam Provinsi'));
    tripType.add(CanvasModel(code: 'LP', name: 'Dinas Luar Provinsi'));
    tripType.add(CanvasModel(code: 'LN', name: 'Dinas Luar Negeri'));

    final List<String> headerTable = ['No', 'Tujuan', 'Tgl Berangkat'];
    final List<String> headerEmptyTable = [
      'No',
      'Tujuan',
      'Tgl Berangkat',
      'Paraf',
      'Cap Perusahaan'
    ];

    final List<CustomModelMedical> elements1 = [
      CustomModelMedical(text1: "NIK", text2: data.requesterNIK),
      CustomModelMedical(text1: "Nama", text2: appData.user.nama),
      CustomModelMedical(
          text1: "Golongan", text2: appData.user.currentJob.kodeTingkatJabatan),
      CustomModelMedical(
          text1: "Department", text2: appData.user.currentJob.groupOrganisasi),
    ];
    final List<CustomModelMedical> elements2 = [
      CustomModelMedical(
          text1: "Jabatan", text2: appData.user.currentJob.namaJabatan),
      CustomModelMedical(
          text1: "PT", text2: appData.user.currentJob.namaPerusahaan),
      CustomModelMedical(
          text1: "Lokasi", text2: appData.user.currentJob.namaLokasi),
      CustomModelMedical(
          text1: "Sub Department",
          text2: appData.user.currentJob.namaOrganisasi),
    ];

    for (var i = 0; i < data.routes.length; i++) {
      ruteDetails.add(CustomRow(
          no: '${i + 1}',
          tujuan: data.routes[i].tujuan,
          tglBerangkat:
              '${DateFormat('dd MMM yyyy').format(data.routes[i].dateStart)}  ${data.routes[i].boardingTime01 == null ? "" : data.routes[i].boardingTime01.substring(0, 5)}'));
    }

    for (var i = 0; i <= 5; i++) {
      emptyRow.add(CustomRow2(
          no: '', tujuan: '', tglBerangkat: '', paraf: '', capPerusahaan: ''));
    }

    final dataDetails =
        ruteDetails.map((e) => [e.no, e.tujuan, e.tglBerangkat]).toList();
    final dataEmptyRow = emptyRow
        .map((e) => [e.no, e.tujuan, e.tglBerangkat, e.paraf, e.capPerusahaan])
        .toList();

    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) => <pw.Widget>[
          pw.Wrap(children: [
            pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text('No : ${data.id}')),
            pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                    'Tanggal : ${DateFormat('dd MMMM yyyy').format(data.requestedAt ?? DateTime.now())}')),
            pw.SizedBox(height: 20),
            pw.Center(
                child: pw.Text('SURAT PERINTAH PERJALANAN DINAS',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 15))),
            pw.SizedBox(height: 30),
            // TIPE PERJALANAN DINAS
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
              tripTypeWidget(
                  value: kodeTipeDinas.firstWhere((e) => e == tripType[0].code,
                              orElse: () => null) !=
                          null
                      ? true
                      : false,
                  name: tripType[0].name),
              pw.SizedBox(width: 15),
              tripTypeWidget(
                  value: kodeTipeDinas.firstWhere((e) => e == tripType[1].code,
                              orElse: () => null) !=
                          null
                      ? true
                      : false,
                  name: tripType[1].name),
              pw.SizedBox(width: 15),
              tripTypeWidget(
                  value: kodeTipeDinas.firstWhere((e) => e == tripType[2].code,
                              orElse: () => null) !=
                          null
                      ? true
                      : false,
                  name: tripType[2].name),
            ]),
            pw.SizedBox(height: 15),
            pw.Row(children: [
              itemHeaderTrip(elements1),
              pw.SizedBox(width: 20),
              itemHeaderTrip(elements2),
            ]),
            pw.Divider(color: PdfColors.black),
            pw.Text('Informasi Perjalanan Dinas',
                style:
                    pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic)),
            pw.SizedBox(height: 10),

            // TABLE RUTE PERJALANAN
            pw.Table.fromTextArray(
              headers: headerTable,
              data: dataDetails,
              cellAlignment: pw.Alignment.center,
              headerStyle:
                  pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 10),
            ),
            pw.SizedBox(height: 10),
            pw.Divider(color: PdfColors.black),
            pw.Text('Informasi Perjalanan Dinas',
                style:
                    pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic)),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              cellHeight: 40,
              headers: headerEmptyTable,
              data: dataEmptyRow,
              headerStyle:
                  pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 10),
            ),
            pw.SizedBox(height: 20),
            pw.Text(
                'Transaksi ini telah disetujui melalui sistem oleh ${data.approverName ?? "-"} (${DateFormat('dd MMMM yyyy').format(data.approvedAt ?? DateTime.now())})',
                style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    fontStyle: pw.FontStyle.italic)),
          ]),
        ],
      ),

      // pw.Page(
      //   pageFormat: PdfPageFormat.a4,
      //   build: (pw.Context context) {
      //     return pw.Column(
      //       crossAxisAlignment: pw.CrossAxisAlignment.start,
      //       mainAxisAlignment: pw.MainAxisAlignment.start,
      //       children: [
      //         pw.Align(
      //             alignment: pw.Alignment.centerRight,
      //             child: pw.Text('No : ${data.id}')),
      //         pw.Align(
      //             alignment: pw.Alignment.centerRight,
      //             child: pw.Text(
      //                 'Tanggal : ${DateFormat('dd MMMM yyyy').format(data.requestedAt ?? DateTime.now())}')),
      //         pw.SizedBox(height: 20),
      //         pw.Center(
      //             child: pw.Text('SURAT PERINTAH PERJALANAN DINAS',
      //                 style: pw.TextStyle(
      //                     fontWeight: pw.FontWeight.bold, fontSize: 15))),
      //         pw.SizedBox(height: 30),
      //         // TIPE PERJALANAN DINAS
      //         pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
      //           tripTypeWidget(
      //               value: kodeTipeDinas.firstWhere(
      //                           (e) => e == tripType[0].code,
      //                           orElse: () => null) !=
      //                       null
      //                   ? true
      //                   : false,
      //               name: tripType[0].name),
      //           pw.SizedBox(width: 15),
      //           tripTypeWidget(
      //               value: kodeTipeDinas.firstWhere(
      //                           (e) => e == tripType[1].code,
      //                           orElse: () => null) !=
      //                       null
      //                   ? true
      //                   : false,
      //               name: tripType[1].name),
      //           pw.SizedBox(width: 15),
      //           tripTypeWidget(
      //               value: kodeTipeDinas.firstWhere(
      //                           (e) => e == tripType[2].code,
      //                           orElse: () => null) !=
      //                       null
      //                   ? true
      //                   : false,
      //               name: tripType[2].name),
      //         ]),
      //         pw.SizedBox(height: 15),
      //         pw.Row(children: [
      //           itemHeaderTrip(elements1),
      //           pw.SizedBox(width: 20),
      //           itemHeaderTrip(elements2),
      //         ]),
      //         pw.Divider(color: PdfColors.black),
      //         pw.Text('Informasi Perjalanan Dinas',
      //             style: pw.TextStyle(
      //                 fontSize: 10, fontStyle: pw.FontStyle.italic)),
      //         pw.SizedBox(height: 10),

      //         // TABLE RUTE PERJALANAN
      //         pw.Table.fromTextArray(
      //           headers: headerTable,
      //           data: dataDetails,
      //           cellAlignment: pw.Alignment.center,
      //           headerStyle:
      //               pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      //           cellStyle: const pw.TextStyle(fontSize: 10),
      //         ),
      //         pw.Table.fromTextArray(
      //           headers: headerTable,
      //           data: dataDetails,
      //           cellAlignment: pw.Alignment.center,
      //           headerStyle:
      //               pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      //           cellStyle: const pw.TextStyle(fontSize: 10),
      //         ),
      //         pw.Table.fromTextArray(
      //           headers: headerTable,
      //           data: dataDetails,
      //           cellAlignment: pw.Alignment.center,
      //           headerStyle:
      //               pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      //           cellStyle: const pw.TextStyle(fontSize: 10),
      //         ),
      //         pw.Table.fromTextArray(
      //           headers: headerTable,
      //           data: dataDetails,
      //           cellAlignment: pw.Alignment.center,
      //           headerStyle:
      //               pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      //           cellStyle: const pw.TextStyle(fontSize: 10),
      //         ),
      //         pw.SizedBox(height: 10),
      //         pw.Divider(color: PdfColors.black),
      //         pw.Text('Informasi Perjalanan Dinas',
      //             style: pw.TextStyle(
      //                 fontSize: 10, fontStyle: pw.FontStyle.italic)),
      //         pw.SizedBox(height: 10),
      //         pw.Table.fromTextArray(
      //           cellHeight: 40,
      //           headers: headerEmptyTable,
      //           data: dataEmptyRow,
      //           headerStyle:
      //               pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      //           cellStyle: const pw.TextStyle(fontSize: 10),
      //         ),
      //         pw.SizedBox(height: 20),
      //         pw.Text(
      //             'Transaksi ini telah disetujui melalui sistem oleh ${data.approverName ?? "-"} (${DateFormat('dd MMMM yyyy').format(data.approvedAt ?? DateTime.now())})',
      //             style: pw.TextStyle(
      //                 fontSize: 10,
      //                 fontWeight: pw.FontWeight.bold,
      //                 fontStyle: pw.FontStyle.italic)),
      //       ],
      //     );
      //   },
      // ),
    );
    return pdf.save();
  }
}
