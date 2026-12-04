import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/sop_perusahaan_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/sop_perusahaan_model.dart';

class PreviewSOP extends StatefulWidget {
  const PreviewSOP({Key key, this.detailSOP}) : super(key: key);
  final DetailSOP detailSOP;
  @override
  State<PreviewSOP> createState() => _PreviewSOPState();
}

class _PreviewSOPState extends State<PreviewSOP> {
  SOPPerusahaanBloc bloc = SOPPerusahaanBloc();

  @override
  void initState() {
    super.initState();
    bloc.getSOPPerusahaanByCode(widget.detailSOP.kodeSOP);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text(''),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text(
              widget.detailSOP.namaSOP,
              style: TextStyle(
                  fontSize: 20 * appData.fontValue(),
                  fontWeight: FontWeight.w600,
                  color: kPrimaryColor),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  color: kPrimaryColor,
                ),
                const SizedBox(width: 5),
                Text(
                  DateFormat('dd MMM yyyy  /')
                      .format(widget.detailSOP.createdAt),
                  style: const TextStyle(color: Colors.grey),
                ),
                Icon(
                  Icons.person,
                  color: kPrimaryColor,
                ),
                const SizedBox(width: 5),
                Text(
                  widget.detailSOP.creatorName,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 20),
            StreamBuilder<File>(
              stream: bloc.fileSOPStream, // async work
              builder: (BuildContext context, AsyncSnapshot<File> snapshot) {
                switch (snapshot.connectionState) {
                  case ConnectionState.waiting:
                    return const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  default:
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else {
                      return Expanded(
                        child: PDFView(
                          filePath: snapshot.data.path,
                          enableSwipe: true,
                          swipeHorizontal: false,
                          autoSpacing: true,
                          pageFling: true,
                          fitEachPage: false,
                          fitPolicy: FitPolicy.BOTH,
                        ),
                      );
                    }
                }
              },
            )
          ],
        ),
      ),
    );
  }
}
