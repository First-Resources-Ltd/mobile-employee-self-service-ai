import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:native_pdf_view/native_pdf_view.dart';

class UserManualViewer extends StatefulWidget {
  const UserManualViewer({Key key, this.title, this.pdfUrl}) : super(key: key);
  final String title;
  final String pdfUrl;

  @override
  State<UserManualViewer> createState() => _UserManualViewerState();
}

class _UserManualViewerState extends State<UserManualViewer> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        elevation: 0,
        title: Text(
          widget.title,
          style: TextStyle(
              color: Colors.white, fontSize: 13 * appData.fontValue()),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: PdfView(
          controller: PdfController(
        document: PdfDocument.openAsset(widget.pdfUrl),
      )),
    ));
  }
}
