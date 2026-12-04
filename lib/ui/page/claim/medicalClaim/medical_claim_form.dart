// ignore_for_file: prefer_null_aware_operators, unrelated_type_equality_checks

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/medicalClaim/family_form.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class MedicalClaimForm extends StatefulWidget {
  const MedicalClaimForm(
      {Key key, this.medicalDetail, this.medicalType, this.bloc})
      : super(key: key);
  final MedicalClaimDetail medicalDetail;
  final MedicalTypeModel medicalType;
  final MedicalClaimBloc bloc;

  @override
  _MedicalClaimFormState createState() => _MedicalClaimFormState();
}

class _MedicalClaimFormState extends State<MedicalClaimForm> {
  final _formKey = GlobalKey<FormState>();
  PlafonMedical plafon = PlafonMedical();
  bool showBalancePlafon = false;
  List<String> klasifikasiPenyakit = [
    "Gigi",
    "Penyakit Umum",
    "Penyakit Dalam"
  ];
  List<MedicalTypeModel> persalinanType = [];
  List<MedicalTypeModel> lensType = [];
  MedicalTypeModel selectedPersalinan = MedicalTypeModel();
  MedicalTypeModel selectedLens = MedicalTypeModel();
  List<FamilyModel> lsFamily = [];

  MedicalClaimDetail detailClaim = MedicalClaimDetail();

  @override
  void initState() {
    super.initState();
    initForm();
    Future.delayed(const Duration(milliseconds: 500), () async {
      initViewData();
      initGetFamily();
    });
  }

  initViewData() async {
    if (detailClaim.medicalDate != null) {
      await showDialog(
          context: context,
          builder: (context) => FutureProgressDialog(
                getMedicalBalanceEdit(detailClaim.medicalDate),
                message: Text(
                  'Check Saldo, Silahkan Tunggu ...',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
              ));
    }
  }

  initGetFamily() async {
    await showDialog(
        context: context,
        builder: (context) => FutureProgressDialog(
              getFamily(),
              message: Text(
                'Cek Data, Silahkan Tunggu ...',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * appData.fontValue()),
              ),
            ));
  }

  getFamily() async {
    try {
      lsFamily = await widget.bloc.getFamily();
    } catch (e) {
      lsFamily = [];
    }
    setState(() {});
  }

  initForm() async {
    detailClaim.medicalDate = widget.medicalDetail.medicalDate;
    detailClaim.klasifikasiPenyakit = widget.medicalDetail.klasifikasiPenyakit;
    detailClaim.claimForFamily = widget.medicalDetail.claimForFamily;
    detailClaim.kodeHubunganKeluarga =
        widget.medicalDetail.kodeHubunganKeluarga;
    detailClaim.namaKeluarga = widget.medicalDetail.namaKeluarga;
    detailClaim.costPerNight = widget.medicalDetail.costPerNight;
    detailClaim.reason = widget.medicalDetail.reason;
    detailClaim.totalClaim = widget.medicalDetail.totalClaim;
    detailClaim.totalPaidByCompany = widget.medicalDetail.totalPaidByCompany;
    detailClaim.totalPaidByEmployee = widget.medicalDetail.totalPaidByEmployee;
    if (widget.medicalType.code == 'MT05' ||
        widget.medicalType.code == 'MT06') {
      persalinanType.add(MedicalTypeModel(
          code: 'MT05',
          name: 'PERSALINAN NORMAL',
          iconUrl: 'assets/icon/medical_claim/persalinan_normal.png',
          claimForFamily: true));
      persalinanType.add(MedicalTypeModel(
          code: 'MT06',
          name: 'PERSALINAN SESAR',
          iconUrl: 'assets/icon/medical_claim/persalinan_caecar.png',
          claimForFamily: true));
    }
    if (widget.medicalType.code == 'MT03' ||
        widget.medicalType.code == 'MT04') {
      lensType.add(MedicalTypeModel(
          code: 'MT03',
          name: 'KACAMATA',
          iconUrl: 'assets/icon/medical_claim/frame_lens.png',
          claimForFamily: false));
      lensType.add(MedicalTypeModel(
          code: 'MT04',
          name: 'HANYA LENSA',
          iconUrl: 'assets/icon/medical_claim/lens.png',
          claimForFamily: false));
    }
    setState(() {});
  }

  Future saveForm() async {
    widget.medicalDetail.medicalDate = detailClaim.medicalDate;
    widget.medicalDetail.klasifikasiPenyakit = detailClaim.klasifikasiPenyakit;
    widget.medicalDetail.claimForFamily = detailClaim.claimForFamily;
    widget.medicalDetail.kodeHubunganKeluarga =
        detailClaim.kodeHubunganKeluarga;
    widget.medicalDetail.namaKeluarga = detailClaim.namaKeluarga;
    widget.medicalDetail.costPerNight = detailClaim.costPerNight;
    widget.medicalDetail.reason = detailClaim.reason;
    widget.medicalDetail.totalClaim = detailClaim.totalClaim;
    widget.medicalDetail.totalPaidByCompany = detailClaim.totalPaidByCompany;
    widget.medicalDetail.totalPaidByEmployee = detailClaim.totalPaidByEmployee;
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future getMedicalBalanceEdit(DateTime medicalDate) async {
    if (widget.medicalType.code == "MT05" ||
        widget.medicalType.code == "MT06") {
      selectedPersalinan = widget.medicalType;
    }
    if (widget.medicalType.code == "MT03" ||
        widget.medicalType.code == "MT04") {
      selectedLens = widget.medicalType;
    }
    plafon = await widget.bloc
        .getRemainingplafonByCode(widget.medicalType.code, medicalDate);
    showBalancePlafon = true;
    setState(() {});
  }

  Future getMedicalBalance(DateTime medicalDate) async {
    if (widget.medicalType.code == "MT03" ||
        widget.medicalType.code == "MT04") {
      plafon = await widget.bloc
          .getRemainingplafonByCode(selectedLens.code, medicalDate);
    } else if (widget.medicalType.code == "MT05" ||
        widget.medicalType.code == "MT06") {
      plafon = await widget.bloc
          .getRemainingplafonByCode(selectedPersalinan.code, medicalDate);
    } else {
      plafon = await widget.bloc
          .getRemainingplafonByCode(widget.medicalType.code, medicalDate);
    }
    showBalancePlafon = true;
    setState(() {});
  }

  onChangeTotalBill(String value, MedicalClaimDetail detail) {
    try {
      String val = value.replaceAll('.', '');
      detail.totalClaim = int.parse(val);
    } catch (e) {
      detail.totalClaim = 0;
    }
    // hitung total paid by company
    if (widget.medicalType.code != 'MT02') {
      detail.totalPaidByCompany = detail.totalClaim;
    } else {
      if (detail.costPerNight > plafon.maxPlafonHarian) {
        double total =
            plafon.maxPlafonHarian / detail.costPerNight * detail.totalClaim;
        detail.totalPaidByCompany = total.round();
      } else {
        detail.totalPaidByCompany = detail.totalClaim;
      }
    }

    // hitung total paid by company jika plafond < total claim
    if (widget.medicalType.code == 'MT01' ||
        widget.medicalType.code == 'MT02') {
      if (plafon.plafonRemaining < detail.totalPaidByCompany) {
        detail.totalPaidByEmployee =
            detail.totalPaidByCompany - plafon.plafonRemaining;
        detail.totalPaidByCompany = plafon.plafonRemaining;
      } else {
        detail.totalPaidByEmployee = 0;
      }
    } else {
      plafon.plafon ??= 0;
      if (plafon.plafon < detail.totalPaidByCompany) {
        detail.totalPaidByEmployee = detail.totalPaidByCompany - plafon.plafon;
        detail.totalPaidByCompany = plafon.plafon;
      } else {
        detail.totalPaidByEmployee = 0;
      }
    }
    setState(() {});
  }

  onChangeJenisKlaim(MedicalClaimDetail detail) {
    if (widget.medicalType.code != 'MT02') {
      detail.totalPaidByCompany = detail.totalClaim;
    } else {
      if (detail.costPerNight > plafon.maxPlafonHarian) {
        double total =
            plafon.maxPlafonHarian / detail.costPerNight * detail.totalClaim;
        detail.totalPaidByCompany = total.toInt();
      } else {
        detail.totalPaidByCompany = detail.totalClaim;
      }
    }

    // hitung total paid by company jika plafond < total claim
    if (widget.medicalType.code == 'MT01' ||
        widget.medicalType.code == 'MT02') {
      if (plafon.plafonRemaining < detail.totalPaidByCompany) {
        detail.totalPaidByEmployee =
            detail.totalPaidByCompany - plafon.plafonRemaining;
        detail.totalPaidByCompany = plafon.plafonRemaining;
      } else {
        detail.totalPaidByEmployee = 0;
      }
    } else {
      plafon.plafon ??= 0;
      if (plafon.plafon < detail.totalPaidByCompany) {
        detail.totalPaidByEmployee = detail.totalPaidByCompany - plafon.plafon;
        detail.totalPaidByCompany = plafon.plafon;
      } else {
        detail.totalPaidByEmployee = 0;
      }
    }
    setState(() {});
  }

  onChangeTotalCostNight(String value, MedicalClaimDetail detail) {
    try {
      String val = value.replaceAll('.', '');
      detail.costPerNight = int.parse(val);
    } catch (e) {
      detail.costPerNight = 0;
    }

    // hitung total paid by company
    if (widget.medicalType.code == 'MT02') {
      if (detail.costPerNight > plafon.maxPlafonHarian) {
        detail.totalClaim ??= 0;
        double total =
            plafon.maxPlafonHarian / detail.costPerNight * detail.totalClaim;
        detail.totalPaidByCompany = total.toInt();
      } else {
        detail.totalPaidByCompany = detail.totalClaim ?? 0;
      }
    }

    // hitung total paid by company jika plafond < total claim
    if (plafon.plafonRemaining < detail.totalPaidByCompany) {
      detail.totalPaidByEmployee =
          detail.totalPaidByCompany - plafon.plafonRemaining;
      detail.totalPaidByCompany = plafon.plafonRemaining;
    } else {
      detail.totalPaidByEmployee = 0;
    }

    setState(() {});
  }

  Widget medicalDateWidget() => SizedBox(
        height: MediaQuery.of(context).size.height * 0.3,
        child: SfDateRangePicker(
            minDate: DateTime(DateTime.now().year, DateTime.now().month,
                DateTime.now().day - 29),
            maxDate: DateTime.now(),
            onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
              detailClaim.medicalDate = args.value;
              setState(() {});
            },
            selectionMode: DateRangePickerSelectionMode.single),
      );

  Future calendarDialog() async {
    return await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.center,
          child: Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            height: MediaQuery.of(context).size.height * 0.4,
            child: SizedBox.expand(
                child: Column(
              children: [
                medicalDateWidget(),
                Align(
                  alignment: Alignment.bottomRight,
                  child: button(
                      text: 'SIMPAN',
                      color: kPrimaryColor,
                      textColor: Colors.white,
                      icon: const Icon(
                        Icons.save,
                        color: Colors.white,
                      ),
                      btnCallback: () {
                        Navigator.pop(context, true);

                        setState(() {});
                      }),
                )
              ],
            )),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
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

  Future familyDialog() async {
    MedicalClaimDetail keluarga = await showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: context,
      pageBuilder: (_, __, ___) {
        return FamilyForm(
          bloc: widget.bloc,
          detailKeluarga: detailClaim,
          medicalType: widget.medicalType,
          lsFamily: lsFamily,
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
    if (keluarga != null) {
      detailClaim.claimForFamily = keluarga.claimForFamily;
      detailClaim.namaKeluarga = keluarga.namaKeluarga;
      detailClaim.kodeHubunganKeluarga = keluarga.kodeHubunganKeluarga;
    }
  }

  Widget claimForFamilyWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'Klaim Untuk Keluarga ?',
            style: TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 12 * appData.fontValue()),
          ),
          CupertinoSwitch(
            value: detailClaim.claimForFamily ?? false,
            onChanged: (value) async {
              if (value) {
                await familyDialog();
              } else {
                detailClaim.claimForFamily = value;
                detailClaim.kodeHubunganKeluarga = null;
                detailClaim.namaKeluarga = null;
              }

              setState(() {});
            },
          ),
        ],
      );

  Widget dateWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tanggal Pengobatan',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: InkWell(
                  onTap: () async {
                    if (selectedLens == null &&
                        widget.medicalType.code == 'MT03') {
                      Fluttertoast.showToast(msg: 'Silahkan pilih tipe klaim');
                      return;
                    }

                    if (selectedPersalinan == null &&
                        widget.medicalType.code == 'MT05') {
                      Fluttertoast.showToast(msg: 'Silahkan pilih tipe klaim');
                      return;
                    }

                    bool val = await calendarDialog();
                    if (val ?? false) {
                      await showDialog(
                          context: context,
                          builder: (context) => FutureProgressDialog(
                                getMedicalBalance(detailClaim.medicalDate),
                                message: Text(
                                  'Check Saldo, Silahkan Tunggu ...',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13 * appData.fontValue()),
                                ),
                              ));
                    }
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(5))),
                    child: TextFormField(
                      validator: (value) => detailClaim.medicalDate == null
                          ? 'Wajib diisi'
                          : null,
                      enabled: false,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                          // hintText: dateDisplay ?? 'Please select date',
                          hintText: detailClaim.medicalDate == null
                              ? 'Pilih tanggal'
                              : DateFormat('dd MMM yyyy')
                                  .format(detailClaim.medicalDate)
                                  .toString(),
                          hintStyle: TextStyle(
                              fontWeight: FontWeight.normal,
                              color: detailClaim.medicalDate == null
                                  ? Colors.grey
                                  : Colors.black),
                          errorStyle: const TextStyle(color: Colors.red),
                          icon: const Icon(Icons.calendar_today),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.grey[400],
                            ),
                          )),
                    ),
                  ),
                ),
              ),
              if (appData.user.jenisKelamin == 'L' &&
                  widget.medicalType.claimForFamily &&
                  lsFamily.isNotEmpty)
                Expanded(flex: 1, child: claimForFamilyWidget())
            ],
          ),
        ],
      );

  Widget drpPersalinan() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Jenis Klaim',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13 * appData.fontValue()),
            ),
            DropdownButtonFormField<MedicalTypeModel>(
                decoration: InputDecoration(
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[300]),
                  ),
                ),
                validator: (value) => value == null ? 'Wajib diisi' : null,
                isExpanded: true,
                value: persalinanType.firstWhere(
                    (e) => e.code == selectedPersalinan.code,
                    orElse: () => null),
                hint: Text(
                  "Pilih jenis klaim ...",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 13 * appData.fontValue()),
                ),
                items: persalinanType
                    .map((x) => DropdownMenuItem(
                        value: x,
                        child: Text(x.name,
                            style:
                                TextStyle(fontSize: 13 * appData.fontValue()))))
                    .toList(),
                onChanged: (value) async {
                  setState(() {
                    selectedPersalinan = value;
                  });

                  if (detailClaim.medicalDate != null) {
                    await showDialog(
                        context: context,
                        builder: (context) => FutureProgressDialog(
                              getMedicalBalance(detailClaim.medicalDate),
                              message: Text(
                                'Check Saldo, Silahkan Tunggu ...',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * appData.fontValue()),
                              ),
                            ));
                    onChangeJenisKlaim(detailClaim);
                  }
                }),
          ],
        ),
      );

  Widget drpLens() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Jenis Klaim',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13 * appData.fontValue()),
            ),
            DropdownButtonFormField<MedicalTypeModel>(
                decoration: InputDecoration(
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[300]),
                  ),
                ),
                validator: (value) => value == null ? 'Wajib diisi' : null,
                isExpanded: true,
                value: lensType.firstWhere((e) => e.code == selectedLens.code,
                    orElse: () => null),
                hint: Text(
                  "Pilih jenis klaim ...",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 13 * appData.fontValue()),
                ),
                items: lensType
                    .map((x) => DropdownMenuItem(
                        value: x,
                        child: Text(x.name,
                            style:
                                TextStyle(fontSize: 13 * appData.fontValue()))))
                    .toList(),
                onChanged: (value) async {
                  setState(() {
                    selectedLens = value;
                  });

                  if (detailClaim.medicalDate != null) {
                    await showDialog(
                        context: context,
                        builder: (context) => FutureProgressDialog(
                              getMedicalBalance(detailClaim.medicalDate),
                              message: Text(
                                'Check Saldo, Silahkan Tunggu ...',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13 * appData.fontValue()),
                              ),
                            ));
                    onChangeJenisKlaim(detailClaim);
                  }
                }),
          ],
        ),
      );

  Widget familyWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Keluarga',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          FractionallySizedBox(
            widthFactor: 1,
            child: Container(
              alignment: Alignment.centerLeft,
              margin: const EdgeInsets.only(top: 5),
              padding: const EdgeInsets.only(left: 5),
              height: 40,
              color: Colors.grey[300],
              child: Text(detailClaim.namaKeluarga ?? '',
                  style: TextStyle(fontSize: 13 * appData.fontValue())),
            ),
          )
        ],
      );

  Widget costPerNightWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Biaya kamar per malam',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          InkWell(
            onTap: () {
              if (detailClaim.medicalDate == null) {
                Fluttertoast.showToast(
                    msg: "Pilih tanggal pengobatan terlebih dahulu");
                return;
              }
            },
            child: TextFormField(
              validator: (value) {
                if (widget.medicalType.code == "MT02" &&
                    detailClaim.costPerNight == null) {
                  return 'Wajib diisi';
                }
                if (widget.medicalType.code == "MT02" &&
                    detailClaim.costPerNight <= 0) {
                  return 'Biaya kamar harus lebih besar dari 0';
                }
                return null;
              },
              enabled: detailClaim.medicalDate != null ? true : false,
              initialValue: detailClaim.costPerNight == null
                  ? null
                  : detailClaim.costPerNight.toString(),
              inputFormatters: [
                CurrencyTextInputFormatter(
                    decimalDigits: 0, locale: 'id', symbol: '')
              ],
              keyboardType: TextInputType.number,
              maxLines: 1,
              onChanged: (val) {
                onChangeTotalCostNight(val, detailClaim);
              },
              decoration: InputDecoration(
                hintText: 'Nominal',
                hintStyle: const TextStyle(fontWeight: FontWeight.normal),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  Widget penyakitWidget(String text) => InkWell(
        onTap: () {
          detailClaim.klasifikasiPenyakit = text;
          setState(() {});
        },
        child: Container(
          margin: const EdgeInsets.only(right: 10, top: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: text == detailClaim.klasifikasiPenyakit
                  ? const Color(0xFF187A95).withOpacity(0.5)
                  : Colors.white,
              border: Border.all(color: Colors.grey),
              borderRadius: const BorderRadius.all(Radius.circular(5))),
          child: Text(
            text,
            style: TextStyle(
                color: text == detailClaim.klasifikasiPenyakit
                    ? Colors.white
                    : Colors.black,
                fontSize: 13 * appData.fontValue()),
          ),
        ),
      );

  Widget reasonWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Klasifikasi & Diagnosa',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          Wrap(
              direction: Axis.horizontal,
              children: List.generate(klasifikasiPenyakit.length,
                  (index) => penyakitWidget(klasifikasiPenyakit[index]))),
          InkWell(
            onTap: () {
              if (detailClaim.medicalDate == null) {
                Fluttertoast.showToast(
                    msg: "Pilih tanggal pengobatan terlebih dahulu");
                return;
              }
            },
            child: TextFormField(
              validator: (value) => detailClaim.reason == null
                  ? 'Wajib diisi'
                  : detailClaim.reason.trim().isEmpty
                      ? 'Wajib diisi'
                      : null,
              enabled: detailClaim.medicalDate != null ? true : false,
              key: Key(detailClaim.reason),
              initialValue: detailClaim.reason,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 1,
              onChanged: (val) {
                detailClaim.reason = val;
                // setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Diagnosa',
                hintStyle: const TextStyle(fontWeight: FontWeight.normal),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  Widget totalWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Klaim',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          InkWell(
            onTap: () {
              if (detailClaim.medicalDate == null) {
                Fluttertoast.showToast(
                    msg: "Pilih tanggal pengobatan terlebih dahulu");
                return;
              }
            },
            child: TextFormField(
              validator: (value) => detailClaim.totalClaim == null
                  ? 'Wajib diisi'
                  : detailClaim.totalClaim <= 0
                      ? 'Total klaim harus lebih besar dari 0'
                      : null,
              enabled: detailClaim.medicalDate != null ? true : false,
              inputFormatters: [
                CurrencyTextInputFormatter(
                    decimalDigits: 0, locale: 'id', symbol: '')
              ],
              initialValue: detailClaim.totalClaim == null
                  ? null
                  : detailClaim.totalClaim.toString(),
              keyboardType: TextInputType.number,
              maxLines: 1,
              onChanged: (val) {
                onChangeTotalBill(val, detailClaim);

                // setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Total Klaim',
                hintStyle: const TextStyle(fontWeight: FontWeight.normal),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  Widget totalPaidByCompanyWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total dibayar oleh perusahaan',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          FractionallySizedBox(
            widthFactor: 1,
            child: Container(
              alignment: Alignment.centerLeft,
              margin: const EdgeInsets.only(top: 5),
              padding: const EdgeInsets.only(left: 5),
              height: 40,
              color: Colors.grey[300],
              child: Text(
                NumberFormat.currency(
                        locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                    .format(detailClaim.totalPaidByCompany ?? 0),
                style: TextStyle(fontSize: 13 * appData.fontValue()),
              ),
            ),
          )
        ],
      );

  Widget totalPaidByEmployeeWidget(MedicalClaimDetail detail) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total dibayar oleh karyawan',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          FractionallySizedBox(
            widthFactor: 1,
            child: Container(
              alignment: Alignment.centerLeft,
              margin: const EdgeInsets.only(top: 5),
              padding: const EdgeInsets.only(left: 5),
              height: 40,
              color: Colors.grey[300],
              child: Text(
                NumberFormat.currency(
                        locale: 'id', symbol: 'Rp. ', decimalDigits: 0)
                    .format(detail.totalPaidByEmployee ?? 0),
                style: TextStyle(fontSize: 13 * appData.fontValue()),
              ),
            ),
          )
        ],
      );

  Widget header() {
    if (widget.medicalType.code == 'MT01' ||
        widget.medicalType.code == 'MT02') {
      return Padding(
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
        child: Text(
          'Sisa saldo: ${NumberFormat.currency(locale: 'id', symbol: 'Rp. ', decimalDigits: 0).format(plafon.plafonRemaining ?? 0)}',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              fontSize: 17 * appData.fontValue()),
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
        child: Text(
          'Maksimal Klaim: ${NumberFormat.currency(locale: 'id', symbol: 'Rp. ', decimalDigits: 0).format(plafon == null ? 0 : plafon.plafon ?? 0)}',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              fontSize: 17 * appData.fontValue()),
        ),
      );
    }
  }

  Widget medicalTypeForm() => Align(
        alignment: Alignment.center,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                        height: 50,
                        decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(5),
                                topRight: Radius.circular(5))),
                        child: Center(
                          child: Text(
                            widget.medicalType.name,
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
                                  shape: BoxShape.circle, color: Colors.white),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.black,
                                size: 15,
                              )),
                        ))
                  ],
                ),
                if (showBalancePlafon) header(),
                if (widget.medicalType.code == 'MT05' ||
                    widget.medicalType.code == 'MT06')
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                    child: drpPersalinan(),
                  ),
                if (widget.medicalType.code == 'MT03' ||
                    widget.medicalType.code == 'MT04')
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                    child: drpLens(),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                  child: dateWidget(),
                ),
                if (detailClaim.kodeHubunganKeluarga != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                    child: familyWidget(),
                  ),
                if (widget.medicalType.code == 'MT02')
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                    child: costPerNightWidget(),
                  ),
                if (widget.medicalType.code == 'MT02' ||
                    widget.medicalType.code == 'MT01')
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                    child: reasonWidget(),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                  child: totalWidget(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 8, 15, 3),
                  child: totalPaidByCompanyWidget(),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () async {
                    if ((widget.medicalType.code == "MT05" ||
                            widget.medicalType.code == "MT06") &&
                        appData.user.jenisKelamin == "L" &&
                        detailClaim.namaKeluarga == null) {
                      Fluttertoast.showToast(
                          msg:
                              "Tidak bisa melakukan klaim untuk diri sendiri, silahkan isi klaim untuk keluarga");
                      return;
                    }

                    if (_formKey.currentState.validate()) {
                      if (plafon.plafonRemaining == 0 &&
                          (widget.medicalType.code == 'MT02' ||
                              widget.medicalType.code == 'MT01')) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.ERROR,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Jumlah plafon anda = 0',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {},
                        ).show();
                        return;
                      }
                      if (detailClaim.klasifikasiPenyakit == null &&
                          (widget.medicalType.code == 'MT02' ||
                              widget.medicalType.code == 'MT01')) {
                        Fluttertoast.showToast(
                            msg: 'Pilih klasifikasi & diagnosa penyakit');
                        return;
                      }
                      await saveForm();
                      // jika persalinan dan kacamata, kembalikan medical type code sesuai yang di select
                      if (widget.medicalType.code == "MT05" ||
                          widget.medicalType.code == "MT06") {
                        Navigator.pop(context, selectedPersalinan);
                        return;
                      }
                      if (widget.medicalType.code == "MT03" ||
                          widget.medicalType.code == "MT04") {
                        Navigator.pop(context, selectedLens);
                        return;
                      }

                      Navigator.pop(context, widget.medicalType);
                    }
                  },
                  child: Container(
                    height: 60,
                    decoration: const BoxDecoration(
                        color: Color(0xFF187A95),
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(5),
                            bottomRight: Radius.circular(5))),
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
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: Colors.transparent,
            body: Form(key: _formKey, child: medicalTypeForm())));
  }
}
