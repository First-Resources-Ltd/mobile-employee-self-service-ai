import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/document_form.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/medical_claim.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/medical_claim_form.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/preview_attachment.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/indicator_align.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';

class MedicalClaimRequest extends StatefulWidget {
  const MedicalClaimRequest(
      {Key key, this.medicalClaimModel, this.editAttachment = false})
      : super(key: key);
  final MedicalClaimModel medicalClaimModel;
  final bool editAttachment;

  @override
  _MedicalClaimRequestState createState() => _MedicalClaimRequestState();
}

class _MedicalClaimRequestState extends State<MedicalClaimRequest> {
  MedicalClaimBloc medicalClaimBloc = MedicalClaimBloc();
  List<MedicalTypeModel> lsMedicalType = [];
  List<CanvasModel> lsInstituion = [];
  List<CanvasModel> lsDocument = [];
  List<CanvasModel> lsPayment = [];
  MedicalTypeModel selectedType = MedicalTypeModel();
  MedicalClaimDetail medicalClaimDetail = MedicalClaimDetail();
  CanvasModel selectedDocument = CanvasModel();
  PageController controller;
  GlobalKey<PageContainerState> key = GlobalKey();
  LinearGradient unselectGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      const Color(0xFF78ffd6).withOpacity(0.1),
      const Color(0xFF007991),
    ],
  );
  LinearGradient selectedGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFf2fcfe),
      Color(0xFF1c92d2),
    ],
  );

  LinearGradient disableGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color.fromARGB(255, 145, 169, 174),
      Color.fromARGB(255, 97, 103, 110),
    ],
  );

  @override
  void initState() {
    super.initState();
    lsMedicalType.add(MedicalTypeModel(
        code: 'MT01',
        name: 'RAWAT JALAN',
        iconUrl: 'assets/icon/medical_claim/rawat_jalan.png',
        claimForFamily: true));
    lsMedicalType.add(MedicalTypeModel(
        code: 'MT02',
        name: 'RAWAT INAP',
        iconUrl: 'assets/icon/medical_claim/rawat_inap.png',
        claimForFamily: true));
    lsMedicalType.add(MedicalTypeModel(
        code: 'MT03',
        name: 'KACAMATA',
        iconUrl: 'assets/icon/medical_claim/frame_lens.png',
        claimForFamily: false));
    // lsMedicalType.add(MedicalTypeModel(
    //     code: 'MT04',
    //     name: 'LENS',
    //     iconUrl: 'assets/icon/medical_claim/lens.png',
    //     claimForFamily: false));
    lsMedicalType.add(MedicalTypeModel(
        code: 'MT05',
        name: 'PERSALINAN',
        iconUrl: 'assets/icon/medical_claim/persalinan_normal.png',
        claimForFamily: true));
    // lsMedicalType.add(MedicalTypeModel(
    //     code: 'MT06',
    //     name: 'PERSALINAN CAECAR',
    //     iconUrl: 'assets/icon/medical_claim/persalinan_caecar.png',
    //     claimForFamily: true));
    lsDocument.add(CanvasModel(
        code: 'D01',
        name: 'Unggah Dokumen',
        imgUrl: 'assets/icon/medical_claim/bill.png',
        width: 80));
    if (widget.medicalClaimModel != null) {
      initEdit();
    }
  }

  initEdit() async {
    List<MedicalClaimDetail> detailsEdit = await appData
        .copyObjectWithoutReference(widget.medicalClaimModel.medicalDetail);
    medicalClaimDetail = detailsEdit[0];
    if (widget.medicalClaimModel.medicalTypeCode == 'MT06') {
      selectedType = MedicalTypeModel(
          code: 'MT06',
          name: 'PERSALINAN CAECAR',
          iconUrl: 'assets/icon/medical_claim/persalinan_caecar.png',
          claimForFamily: true);
    } else if (widget.medicalClaimModel.medicalTypeCode == 'MT04') {
      selectedType = MedicalTypeModel(
          code: 'MT04',
          name: 'LENS',
          iconUrl: 'assets/icon/medical_claim/lens.png',
          claimForFamily: false);
    } else {
      selectedType = lsMedicalType.firstWhere(
          (e) => e.code == widget.medicalClaimModel.medicalTypeCode,
          orElse: () => MedicalTypeModel());
    }

    if (widget.medicalClaimModel.medicalDetail[0].documents.isNotEmpty) {
      selectedDocument = CanvasModel(
          code: 'D01',
          name: 'Unggah Dokumen',
          imgUrl: 'assets/icon/medical_claim/bill.png',
          width: 80);
    }
    setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
  }

  void saveMedical() async {
    MedicalClaimModel medicalClaimModel = MedicalClaimModel();
    if (widget.medicalClaimModel != null) {
      medicalClaimModel.id = widget.medicalClaimModel.id;
    }
    medicalClaimModel.medicalDetail = []; // initialize array medical detail
    medicalClaimModel.requesterNIK = appData.user.nik;
    medicalClaimModel.requesterName = appData.user.nama;
    medicalClaimModel.requesterJobTitle = appData.user.currentJob.kodeJabatan;
    medicalClaimModel.requesterJobLevel =
        appData.user.currentJob.kodeTingkatJabatan;
    medicalClaimModel.medicalTypeCode = selectedType.code;
    medicalClaimModel.medicalTypeName = selectedType.name;
    medicalClaimModel.latitude = appData.latitude.toString();
    medicalClaimModel.longitude = appData.longitude.toString();

    medicalClaimModel.medicalDetail.add(medicalClaimDetail);

    bool doSave = await confirmDialog(medicalClaimModel);
    if (doSave ?? false) {
      try {
        bool successSave = false;
        if (widget.medicalClaimModel == null) {
          successSave = await showDialog(
            context: context,
            builder: (context) => FutureProgressDialog(
                medicalClaimBloc.saveMedicalClaim(medicalClaimModel)),
          );
        } else {
          successSave = await showDialog(
            context: context,
            builder: (context) => FutureProgressDialog(
                medicalClaimBloc.addAttachment(medicalClaimModel)),
          );
        }
        if (successSave) {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.SUCCES,
            animType: AnimType.BOTTOMSLIDE,
            title: 'Informasi',
            desc: widget.editAttachment
                ? 'Sukses ubah dokumen'
                : 'Sukses mengajukan klaim kesehatan, menunggu persetujuan atasan',
            btnOkColor: kPrimaryColor,
            btnOkOnPress: () {
              selectedType = MedicalTypeModel();
              selectedDocument = CanvasModel();
              medicalClaimDetail = MedicalClaimDetail();
              setState(() {});
              if (widget.medicalClaimModel != null) {
                Navigator.pop(context, true);
              }
            },
          ).show();
        } else {
          if (appData.message == '') {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.ERROR,
              animType: AnimType.BOTTOMSLIDE,
              title: 'Informasi',
              desc: 'Gagal mengajukan klaim kesehatan',
              btnOkColor: kPrimaryColor,
              btnOkOnPress: () {},
            ).show();
          } else {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.ERROR,
              animType: AnimType.BOTTOMSLIDE,
              title: 'Informasi',
              desc: '${appData.message}.',
              btnOkColor: kPrimaryColor,
              btnOkOnPress: () {
                appData.message = '';
              },
            ).show();
          }
        }
      } catch (e) {
        Fluttertoast.showToast(msg: 'Gagal');
      }
    }
  }

  Widget leftRightDocument(String left, String right, Function callback) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              left,
              maxLines: 2,
              style: TextStyle(fontSize: 13 * appData.fontValue()),
            ),
          ),
          Expanded(
              flex: 1,
              child: InkWell(
                onTap: () {
                  callback();
                },
                child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      right,
                      maxLines: 5,
                      style: TextStyle(
                          color: Colors.blue,
                          fontSize: 13 * appData.fontValue()),
                    )),
              ))
        ],
      );

  Widget confirmMedical(MedicalClaimDetail medicalClaimDetail) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          leftRightString(
              'Tanggal Pengobatan',
              DateFormat('dd MMM yyyy').format(medicalClaimDetail.medicalDate),
              Icons.calendar_today,
              Colors.black),
          leftRightString('Jenis Klaim', selectedType.name,
              Icons.lens_blur_sharp, Colors.black),
          if (medicalClaimDetail.kodeHubunganKeluarga != null)
            leftRightString('Nama Keluarga', medicalClaimDetail.namaKeluarga,
                Icons.family_restroom, Colors.black),
          if (medicalClaimDetail.reason != null)
            leftRightString('Diagnosa', medicalClaimDetail.reason, Icons.notes,
                Colors.black),
          if (medicalClaimDetail.costPerNight != null)
            leftRightString(
                'Biaya kamar',
                NumberFormat.currency(
                        locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                    .format(medicalClaimDetail.costPerNight ?? 0),
                Icons.money,
                Colors.black),
          leftRightString(
              'Total Claim',
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(medicalClaimDetail.totalClaim ?? 0),
              Icons.money,
              Colors.black),
          leftRightString(
              'Total dibayarkan oleh perusahaan',
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                  .format(medicalClaimDetail.totalPaidByCompany),
              Icons.money,
              Colors.black),
          Text(
            'Dokumen',
            style: TextStyle(
                color: Colors.black, fontSize: 18 * appData.fontValue()),
          ),
          const SizedBox(
            height: 10,
          ),
          MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: medicalClaimDetail.documents.length,
              itemBuilder: (BuildContext context, int index) {
                if (medicalClaimDetail.documents[index].remove) {
                  return Container();
                }
                return leftRightDocument(
                    medicalClaimDetail.documents[index].documentName,
                    'Lihat File', () async {
                  List<MedicalClaimDocument> medicalDocument = [];
                  medicalDocument.add(medicalClaimDetail.documents[index]);

                  if (medicalDocument.isNotEmpty) {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PreviewAttachment(
                                  lsDocuments: medicalDocument,
                                  deleteCallBack: (image) {},
                                )));
                  }

                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //       builder: (context) => ImageViewer(
                  //             image: medicalClaimDetail
                  //                 .documents[index].base64Document,
                  //           )),
                  // );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> confirmDialog(MedicalClaimModel medicalClaimModel) async {
    return await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.all(10),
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
                      Container(
                          height: 50,
                          decoration: BoxDecoration(
                              color: kPrimaryColor,
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(15),
                                  topRight: Radius.circular(15))),
                          child: Center(
                            child: Text(
                              'KONFIRMASI PENGAJUAN',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20 * appData.fontValue(),
                                  fontWeight: FontWeight.bold),
                            ),
                          )),
                      confirmMedical(medicalClaimModel.medicalDetail[0])
                    ],
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context, false);
                            },
                            child: Container(
                              height: 60,
                              decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.8),
                                  borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(15))),
                              child: Center(
                                child: Text(
                                  'Ubah',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20 * appData.fontValue(),
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context, true);
                            },
                            child: Container(
                              height: 60,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF187A95),
                                  borderRadius: BorderRadius.only(
                                      bottomRight: Radius.circular(15))),
                              child: Center(
                                child: Text(
                                  'Ajukan',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20 * appData.fontValue(),
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
              .animate(anim),
          child: child,
        );
      },
    );
  }

  Future medicalTypeDialog(MedicalTypeModel medicalType) async {
    MedicalTypeModel type = await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return MedicalClaimForm(
            medicalDetail: medicalClaimDetail,
            bloc: medicalClaimBloc,
            medicalType: medicalType);
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
              .animate(anim),
          child: child,
        );
      },
    );
    if (type != null) {
      if (selectedType.code != null) {
        if (selectedType.code != type.code) {
          selectedDocument = CanvasModel();
          medicalClaimDetail.documents = [];
        }
      }
      selectedType = type;
    }
  }

  Future documentDialog(CanvasModel canvasModel) async {
    CanvasModel document = await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return DocumentForm(
          medicalTypeCode: selectedType.code,
          medicalDetail: medicalClaimDetail,
          bloc: medicalClaimBloc,
          canvasModel: canvasModel,
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, -1), end: const Offset(0, 0))
              .animate(anim),
          child: child,
        );
      },
    );
    if (document != null) selectedDocument = document;
  }

  Gradient gradient(MedicalTypeModel medicalTypeModel) {
    if (selectedType.code != null) {
      if ((selectedType.code == 'MT05' || selectedType.code == 'MT06') &&
          medicalTypeModel.code == "MT05") {
        return selectedGradient;
      }
      if ((selectedType.code == 'MT03' || selectedType.code == 'MT04') &&
          medicalTypeModel.code == "MT03") {
        return selectedGradient;
      }
      if (selectedType.code == medicalTypeModel.code) {
        return selectedGradient;
      }
      if (selectedType.code != medicalTypeModel.code) {
        return disableGradient;
      }
    }
    return unselectGradient;
  }

  Widget cardMedicalTypeWidget(MedicalTypeModel medicalType) => InkWell(
        onTap: () async {
          if ((selectedType.code == 'MT05' || selectedType.code == 'MT06') &&
              medicalType.code == "MT05") {
            await medicalTypeDialog(selectedType);
            setState(() {});
            return;
          }
          if ((selectedType.code == 'MT03' || selectedType.code == 'MT04') &&
              medicalType.code == "MT03") {
            await medicalTypeDialog(selectedType);
            setState(() {});
            return;
          }

          if (selectedType.code != null &&
              selectedType.code != medicalType.code) {
            return;
          }

          if (widget.medicalClaimModel == null) {
            await medicalTypeDialog(medicalType);
            setState(() {});
          }
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: gradient(medicalType),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (medicalType.code == selectedType.code)
                const BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              if (medicalType.code != selectedType.code)
                const BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(child: Image.asset(medicalType.iconUrl)),
              Text(
                medicalType.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 10 * appData.fontValue()),
              )
            ],
          ),
        ),
      );

  Widget cardDocuments(CanvasModel document) => InkWell(
        onTap: () async {
          if (selectedType.code != null) {
            await documentDialog(document);
            setState(() {});
          } else {
            Fluttertoast.showToast(msg: 'Pilih tipe terlebih dahulu');
          }
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: selectedDocument.code == document.code
                ? selectedGradient
                : unselectGradient,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: [
              if (selectedDocument.code == document.code)
                const BoxShadow(
                    color: Colors.white54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              if (selectedDocument.code != document.code)
                const BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(child: Image.asset(document.imgUrl)),
              Text(
                document.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 10 * appData.fontValue()),
              )
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
        child: Container(
      height: MediaQuery.of(context).size.height,
      decoration: lightDecoration,
      child: Column(
        children: [
          CustomAppBar(
              title: 'Klaim Kesehatan',
              iconButton: widget.medicalClaimModel == null
                  ? IconButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const MedicalClaim()));
                      },
                      icon: const Icon(
                        Icons.history,
                        color: Colors.white,
                      ))
                  : const IconButton(
                      onPressed: null,
                      icon: Icon(
                        Icons.abc,
                        color: Colors.transparent,
                      ))),
          Expanded(
            child: appData.user.currentJob.kodeTingkatJabatan.contains('A') ||
                    appData.user.currentJob.kodeTingkatJabatan.contains('B')
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: Center(
                        child: Text(
                      'Maaf, anda tidak memiliki akses untuk menu ini',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15 * appData.fontValue()),
                    )),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        Column(
                          children: [
                            Text('TIPE KLAIM',
                                style: TextStyle(
                                    color: Colors.yellow,
                                    fontSize: 20 * appData.fontValue(),
                                    fontWeight: FontWeight.normal)),
                            const SizedBox(height: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    cardMedicalTypeWidget(lsMedicalType[0]),
                                    const SizedBox(width: 20),
                                    cardMedicalTypeWidget(lsMedicalType[1]),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    cardMedicalTypeWidget(lsMedicalType[2]),
                                    const SizedBox(width: 20),
                                    cardMedicalTypeWidget(lsMedicalType[3]),
                                  ],
                                )
                              ],
                            )
                          ],
                        ),
                        const SizedBox(height: 20),
                        Column(
                          children: [
                            Text('DOKUMEN',
                                style: TextStyle(
                                    color: Colors.yellow,
                                    fontSize: 20 * appData.fontValue(),
                                    fontWeight: FontWeight.normal)),
                            const SizedBox(height: 10),
                            Wrap(
                                direction: Axis.horizontal,
                                children: List.generate(
                                    lsDocument.length,
                                    (index) =>
                                        AnimationConfiguration.staggeredList(
                                            position: index,
                                            duration:
                                                const Duration(seconds: 1),
                                            child: SlideAnimation(
                                                verticalOffset: 44.0,
                                                child: FadeInAnimation(
                                                    child: cardDocuments(
                                                        lsDocument[index])))))),
                          ],
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: InkWell(
                            onTap: () async {
                              medicalClaimDetail.documents ?? [];
                              if (selectedType.code == null) {
                                Fluttertoast.showToast(msg: 'Pilih Tipe Klaim');
                                return;
                              }
                              if (medicalClaimDetail.documents == null) {
                                Fluttertoast.showToast(msg: 'Pilih Dokumen');
                                return;
                              }
                              if (medicalClaimDetail.documents.isEmpty) {
                                Fluttertoast.showToast(msg: 'Pilih Dokumen');
                                return;
                              }
                              saveMedical();
                            },
                            child: Container(
                              margin: const EdgeInsets.fromLTRB(30, 100, 30, 0),
                              padding:
                                  const EdgeInsets.only(top: 15, bottom: 15),
                              decoration: const BoxDecoration(
                                  color: Colors.cyan,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(10))),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.save,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Ajukan Sekarang',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16 * appData.fontValue(),
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (medicalClaimDetail.medicalDate != null)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: InkWell(
                              onTap: () async {
                                setState(() {
                                  selectedType = MedicalTypeModel();
                                  selectedDocument = CanvasModel();
                                  medicalClaimDetail = MedicalClaimDetail();
                                });
                              },
                              child: Container(
                                margin:
                                    const EdgeInsets.fromLTRB(30, 10, 30, 10),
                                padding:
                                    const EdgeInsets.only(top: 15, bottom: 15),
                                decoration: const BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10))),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Hapus',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16 * appData.fontValue(),
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          )
        ],
      ),
    ));
  }
}
