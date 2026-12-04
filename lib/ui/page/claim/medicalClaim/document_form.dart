import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/preview_attachment.dart';
import 'package:mobile_employee_self_service/widget/button.dart';

class DocumentForm extends StatefulWidget {
  const DocumentForm(
      {Key key,
      this.medicalTypeCode,
      this.medicalDetail,
      this.canvasModel,
      this.bloc})
      : super(key: key);
  final String medicalTypeCode;
  final MedicalClaimDetail medicalDetail;
  final CanvasModel canvasModel;
  final MedicalClaimBloc bloc;
  @override
  _DocumentFormState createState() => _DocumentFormState();
}

class _DocumentFormState extends State<DocumentForm> {
  List<DocumentModel> lsDocuments = [];
  List<MedicalClaimDocument> lsMedicalClaimDocument = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      loadingInitData();
    });
  }

  loadingInitData() async {
    await showDialog(
        context: context,
        builder: (context) => FutureProgressDialog(
              getData(),
              message: Text(
                'Mengambil data document, Silahkan Tunggu ...',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * appData.fontValue()),
              ),
            ));
  }

  getData() async {
    lsDocuments = await widget.bloc.getDocumentByCode(widget.medicalTypeCode);
    widget.medicalDetail.documents ??= [];
    lsMedicalClaimDocument = widget.medicalDetail.documents;

    setState(() {});
  }

  Future openFilePicker(DocumentModel document) async {
    FilePickerResult result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg'],
    );
    if (result != null) {
      MedicalClaimDocument medicalClaimDocument = MedicalClaimDocument();
      File filePdf = File(result.paths[0]);
      List<int> fileBytes = filePdf.readAsBytesSync();
      medicalClaimDocument.base64Document = base64Encode(fileBytes);
      medicalClaimDocument.fileName = result.names[0];
      medicalClaimDocument.documentCode = document.documentCode;
      medicalClaimDocument.documentName = document.documentName;
      lsMedicalClaimDocument.add(medicalClaimDocument);
    }
  }

  _imgFromCamera(DocumentModel document) async {
    XFile result = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 100,
      maxWidth: 780,
      maxHeight: 780,
    );

    if (result != null) {
      MedicalClaimDocument medicalClaimDocument = MedicalClaimDocument();
      File filePdf = File(result.path);
      List<int> fileBytes = filePdf.readAsBytesSync();
      medicalClaimDocument.base64Document = base64Encode(fileBytes);
      medicalClaimDocument.fileName = result.name;
      medicalClaimDocument.documentCode = document.documentCode;
      medicalClaimDocument.documentName = document.documentName;
      lsMedicalClaimDocument.add(medicalClaimDocument);
    }
  }

  browseImage(DocumentModel document) {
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
                title: Text('Kamera',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue())),
                onTap: () async {
                  await _imgFromCamera(document);
                  setState(() {});
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder, color: Colors.amber),
                title: Text('Galeri',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue())),
                onTap: () async {
                  await openFilePicker(document);
                  setState(() {});
                  Navigator.pop(context);
                },
              ),
            ],
          );
        });
  }

  void deleteImage(String image) {
    int idxDocument = widget.medicalDetail.documents
        .indexWhere((e) => e.base64Document == image || e.urlDocument == image);
    if (idxDocument >= 0) {
      if (widget.medicalDetail.documents[idxDocument].id == null) {
        widget.medicalDetail.documents.removeAt(idxDocument);
      } else {
        widget.medicalDetail.documents[idxDocument].remove = true;
      }
    }

    setState(() {});
  }

  Widget documentWidget(DocumentModel document) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                document.documentName,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * appData.fontValue()),
              ),
              if (document.required ?? false)
                Text(
                  ' (*)',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                      fontSize: 13 * appData.fontValue()),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: const BoxDecoration(
                    color: Colors.transparent,
                    // borderRadius: const BorderRadius.all(Radius.circular(10)),
                    // border: Border.all(color: Colors.grey, width: 0.5),
                    border: Border(
                        bottom: BorderSide(color: Colors.grey, width: 0.5))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          List<MedicalClaimDocument> medicalDocument =
                              lsMedicalClaimDocument
                                  .where((e) =>
                                      e.documentCode == document.documentCode)
                                  .toList();

                          if (medicalDocument.isNotEmpty) {
                            await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => PreviewAttachment(
                                          lsDocuments: medicalDocument,
                                          deleteCallBack: (image) {
                                            deleteImage(image);
                                          },
                                        )));
                          }
                        },
                        child: Text(
                          '${lsMedicalClaimDocument.where((e) => e.documentCode == document.documentCode && !e.remove ?? false).toList().length.toString()} File Selected',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 13 * appData.fontValue()),
                        ),
                      ),
                    ),
                    button(
                        text: 'Browse',
                        color: kPrimaryColor,
                        textColor: Colors.white,
                        icon: const Icon(
                          Icons.attach_file,
                          color: Colors.white,
                          size: 15,
                        ),
                        btnCallback: () async {
                          browseImage(document);

                          setState(() {});
                        }),
                  ],
                ),
              ),
            ],
          ),
        ],
      );

  Widget documentForm() => Align(
        alignment: Alignment.center,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                            height: 50,
                            decoration: BoxDecoration(
                                color: kPrimaryColor,
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(15),
                                    topRight: Radius.circular(15))),
                            child: Center(
                              child: Text(
                                widget.canvasModel.name,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20 * appData.fontValue(),
                                    fontWeight: FontWeight.bold),
                              ),
                            )),
                        Positioned(
                            top: 5,
                            bottom: 5,
                            right: 10,
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.black,
                                    size: 15,
                                  )),
                            ))
                      ],
                    ),
                    MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: lsDocuments.length,
                        itemBuilder: (BuildContext context, int index) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                            child: documentWidget(lsDocuments[index]),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20)
                  ],
                ),
                Column(
                  children: [
                    InkWell(
                      onTap: () {
                        bool validate = false;
                        widget.medicalDetail.documents = lsMedicalClaimDocument;
                        // get required file
                        List<DocumentModel> lsRequiredDocument =
                            lsDocuments.where((e) => e.required).toList();
                        for (var x in lsRequiredDocument) {
                          MedicalClaimDocument uploaded =
                              widget.medicalDetail.documents.firstWhere(
                                  (e) => e.documentCode == x.documentCode,
                                  orElse: () => null);
                          if (uploaded == null) {
                            validate = true;
                          }
                        }

                        if (!validate) {
                          Navigator.pop(context, widget.canvasModel);
                        } else {
                          Fluttertoast.showToast(
                              msg: "Please Upload Required Documents");
                        }
                      },
                      child: Container(
                        height: 60,
                        decoration: const BoxDecoration(
                            color: Color(0xFF187A95),
                            borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(15),
                                bottomRight: Radius.circular(15))),
                        child: Center(
                          child: Text(
                            'SIMPAN',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20 * appData.fontValue(),
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return documentForm();
  }
}
