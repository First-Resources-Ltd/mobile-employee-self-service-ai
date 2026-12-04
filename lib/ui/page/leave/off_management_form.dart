import 'dart:convert';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/leave_balance_model.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/ui/page/leave/off_management_request.dart';
import 'package:mobile_employee_self_service/ui/page/leave/preview_document.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:mobile_employee_self_service/widget/pdf_viewer_page.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';

class OffManagementForm extends StatefulWidget {
  const OffManagementForm(
      {Key key, this.leaveType, this.isEdit = false, this.bloc})
      : super(key: key);
  final LeaveTypeCanvas leaveType;
  final bool isEdit;
  final LeaveBloc bloc;

  @override
  _OffManagementFormState createState() => _OffManagementFormState();
}

class _OffManagementFormState extends State<OffManagementForm> {
  final _formKey = GlobalKey<FormState>();
  TransLeaveModel model = TransLeaveModel();
  final ImagePicker _picker = ImagePicker();
  CustomType selectedRelationShip;
  CustomType selectedMelahirkan;
  String fileName;
  String base64File;
  LeaveBalanceModel leaveBalance = LeaveBalanceModel();
  int maxDayLeave;
  TimeOfDay timeStart;
  TimeOfDay timeEnd;
  int pinjamCuti = 0;
  int potongGaji = 0;
  bool allowPinjamCuti = false;

  List<CustomType> kedukaanType = [];
  List<CustomType> melahirkanType = [];

  @override
  void initState() {
    super.initState();
    initDate();
    Future.delayed(const Duration(milliseconds: 500), () {
      loadingInitData();
    });
  }

  initDate() {
    List<DateTime> dates = [];
    dates.add(DateTime.now());
    if (widget.leaveType.code == "I01") {
      model.leaveDate = dates;
    }
  }

  List<DateTime> calculateDates(DateTime startDate, DateTime endDate) {
    List<DateTime> days = [];
    for (int i = 0; i <= endDate.difference(startDate).inDays; i++) {
      days.add(startDate.add(Duration(days: i)));
    }
    return days;
  }

  loadingInitData() async {
    if (widget.leaveType.code == 'C06') {
      kedukaanType.add(CustomType(
          leaveCode: 'C06', leaveName: 'Orang Tua / Mertua', limit: 2));
      kedukaanType
          .add(CustomType(leaveCode: 'C06', leaveName: 'Anak', limit: 2));
      kedukaanType.add(
          CustomType(leaveCode: 'C06', leaveName: 'Suami / istri', limit: 2));
      kedukaanType.add(CustomType(
          leaveCode: 'C09', leaveName: 'Keluarga satu rumah', limit: 1));
    }
    if (widget.leaveType.code == 'C02') {
      melahirkanType.add(
          CustomType(leaveCode: 'C02', leaveName: 'Melahirkan', limit: 90));
      melahirkanType
          .add(CustomType(leaveCode: 'C10', leaveName: 'Keguguran', limit: 45));
    }
    if (widget.leaveType.code != 'I02') {
      await showDialog(
          context: context,
          builder: (context) => FutureProgressDialog(
                getData(),
                message: Text(
                  'Mengambil data master, Silahkan Tunggu ...',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
              ));
    }
  }

  Future getData() async {
    if (widget.leaveType.code == "C01") {
      leaveBalance = await widget.bloc.getLeaveBalance();
      leaveBalance ??= LeaveBalanceModel();
    } else {
      maxDayLeave = await widget.bloc.getMaxLeaveType(widget.leaveType.code);
    }

    setState(() {});
  }

  Widget aggrementPinjamCuti(bool confirmed) => Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          Text(
            'Sisa cuti anda tidak cukup',
            style: TextStyle(
                fontSize: 15 * appData.fontValue(),
                fontWeight: FontWeight.bold),
          ),
          CheckboxListTile(
              contentPadding: const EdgeInsets.all(0),
              controlAffinity: ListTileControlAffinity.leading,
              title: RichText(
                  textAlign: TextAlign.justify,
                  text: TextSpan(children: <InlineSpan>[
                    TextSpan(
                        text:
                            'Dengan ini saya menyetujui bahwa cuti saya di tahun berikutnya akan dipotong sebanyak ',
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 12 * appData.fontValue())),
                    TextSpan(
                        text: '$pinjamCuti hari ',
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 12 * appData.fontValue(),
                            fontWeight: FontWeight.bold)),
                    TextSpan(
                        text: 'dan potong gaji sebanyak ',
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 12 * appData.fontValue())),
                    TextSpan(
                        text: '$potongGaji hari ',
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 12 * appData.fontValue(),
                            fontWeight: FontWeight.bold)),
                    TextSpan(
                        text: 'sesuai dengan ketentuan yang berlaku ',
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 12 * appData.fontValue())),
                  ])),
              value: confirmed,
              onChanged: (val) {
                widget.bloc.changeConfirmed(val);
                allowPinjamCuti = val;
              })
        ],
      ));

  Widget warningInfo() => Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          Text(
            'Sisa cuti anda tidak cukup',
            style: TextStyle(
                fontSize: 15 * appData.fontValue(),
                fontWeight: FontWeight.bold),
          ),
          Text(
            'Cuti potong gaji anda sudah melebihi batas yang ditentukan, periksa kembali tanggal cuti anda. Terimakasih',
            maxLines: 5,
            textAlign: TextAlign.justify,
            style: TextStyle(fontSize: 13 * appData.fontValue()),
          ),
        ],
      ));

  Widget warning(int totalPinjamCuti, bool confirmed) {
    int maxPinjamCuti = 0;
    int maxPotongGaji = 0;

    maxPinjamCuti = 3 - leaveBalance.pinjamCuti;
    maxPotongGaji = 6 - leaveBalance.potongGaji;

    if (maxPinjamCuti > 0) {
      if (totalPinjamCuti < maxPinjamCuti) {
        pinjamCuti = totalPinjamCuti;
      } else {
        pinjamCuti = maxPinjamCuti;
      }
    }
    if (maxPotongGaji > 0) {
      potongGaji = (totalPinjamCuti - pinjamCuti).abs();
    }
    return aggrementPinjamCuti(confirmed);
  }

  Widget warning2() {
    return warningInfo();
  }

  Widget confirmLeave(TransLeaveModel model, int totalDaysLeave, bool confirmed,
          bool needConfirmation) =>
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            leftRightString(
                'Tipe ', model.leavesName, Icons.description, Colors.black),
            leftRightString(
                'Tanggal', model.dateRange, Icons.calendar_today, Colors.black),
            if (widget.leaveType.code != "I01")
              leftRightString('Total hari', '$totalDaysLeave hari',
                  Icons.history, Colors.black,
                  fontWeight: FontWeight.bold),
            if (widget.leaveType.code == "I01")
              leftRightString(
                  'Jam', model.timeRange, Icons.history, Colors.black,
                  fontWeight: FontWeight.bold),
            leftRightString(
                'Deskripsi', model.leavesNotes, Icons.note, Colors.black),
            if (needConfirmation &&
                leaveBalance.pinjamCuti +
                        (totalDaysLeave - leaveBalance.remainingLeave) +
                        leaveBalance.potongGaji <=
                    9)
              warning(
                  totalDaysLeave - leaveBalance.remainingLeave ?? 0, confirmed),
            if (needConfirmation &&
                leaveBalance.pinjamCuti +
                        (totalDaysLeave - leaveBalance.remainingLeave) +
                        leaveBalance.potongGaji >
                    9)
              warning2()
          ],
        ),
      );

  btnEdit() => Expanded(
        flex: 1,
        child: InkWell(
          onTap: () {
            Navigator.pop(context, false);
          },
          child: Container(
            height: 60,
            decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.8),
                borderRadius:
                    const BorderRadius.only(bottomLeft: Radius.circular(15))),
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
      );

  btnApply() => Expanded(
        flex: 1,
        child: InkWell(
          onTap: () {
            Navigator.pop(context, true);
            widget.bloc.changeConfirmed(false);
          },
          child: Container(
            height: 60,
            decoration: const BoxDecoration(
                color: Color(0xFF187A95),
                borderRadius:
                    BorderRadius.only(bottomRight: Radius.circular(15))),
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
      );

  Widget checkButtonApply(bool needConfirmation, bool confirmed) {
    if (!needConfirmation) {
      return btnApply();
    } else {
      if (confirmed) {
        return btnApply();
      }
    }
    return Container();
  }

  Future<bool> confirmDialog(TransLeaveModel model, int totalDayLeave) async {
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
            child: StreamBuilder<bool>(
                stream: widget.bloc.needConfirmationStream,
                builder: (context, snapshotNeedConfirmation) {
                  return StreamBuilder<bool>(
                      stream: widget.bloc.confirmedStream,
                      builder: (context, snapshotConfirmed) {
                        snapshotConfirmed ?? false;
                        return Container(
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
                                          color: const Color(0xFF187A95)
                                              .withOpacity(0.7),
                                          borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(15),
                                              topRight: Radius.circular(15))),
                                      child: Center(
                                        child: Text(
                                          'KONFIRMASI PENGAJUAN',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize:
                                                  20 * appData.fontValue(),
                                              fontWeight: FontWeight.bold),
                                        ),
                                      )),
                                  confirmLeave(
                                      model,
                                      totalDayLeave,
                                      snapshotConfirmed.data ?? false,
                                      snapshotNeedConfirmation.data ?? false)
                                ],
                              ),
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.9,
                                child: Row(
                                  children: [
                                    btnEdit(),
                                    checkButtonApply(
                                        snapshotNeedConfirmation.data ?? false,
                                        snapshotConfirmed.data ?? false)
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      });
                }),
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

  void saveOffManagement() async {
    model.requesterNIK = appData.user.nik;
    model.requesterName = appData.user.nama;
    model.requesterKodeWilayah = appData.user.currentJob.kodeWilayah;
    model.requesterJobTitle = appData.user.currentJob.kodeJabatan;

    if (widget.leaveType.code == 'C06') {
      model.leavesCode = selectedRelationShip.leaveCode;
    } else if (widget.leaveType.code == 'C02') {
      model.leavesCode = selectedMelahirkan.leaveCode;
    } else {
      model.leavesCode = widget.leaveType.code;
    }
    if (widget.leaveType.code == 'C02') {
      model.leavesName = selectedMelahirkan.leaveName;
    } else {
      model.leavesName = widget.leaveType.name;
    }

    if (selectedRelationShip == null) {
      model.family = null;
    } else {
      model.family = selectedRelationShip.leaveName;
    }
    model.latitude = appData.latitude.toString();
    model.longitude = appData.longitude.toString();
    model.ip = appData.wifiIP;
    model.requestedAt = DateTime.now();
    model.attachmentName = fileName;
    model.attachment = base64File;
    try {
      bool successSave = false;
      // if keyboard acrive then close keyboard
      FocusScopeNode currentFocus = FocusScope.of(context);
      if (!currentFocus.hasPrimaryFocus) {
        currentFocus.unfocus();
      }
      int totalDaysLeave = await showDialog(
          context: context,
          builder: (context) => FutureProgressDialog(
                widget.bloc.checkTotalDaysLeave(model),
                message: Text(
                  'Memeriksa Data ...',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
              ));

      bool doSave = false;
      if (widget.leaveType.code == "C01" &&
              totalDaysLeave > leaveBalance.remainingLeave ??
          0) {
        widget.bloc.changeNeedConfirmation(true);
      } else {
        widget.bloc.changeNeedConfirmation(false);
      }

      doSave = await confirmDialog(model, totalDaysLeave);
      if (allowPinjamCuti) {
        model.leavesDeduction = pinjamCuti;
        model.salaryDeduction = potongGaji;
      }
      model.isPinjamCuti = allowPinjamCuti;

      if (doSave) {
        if (model.leavesCode == 'C01') {
          if (widget.isEdit) {
            successSave = await showDialog(
              context: context,
              builder: (context) =>
                  FutureProgressDialog(widget.bloc.editTransLeave(model)),
            );
          } else {
            successSave = await showDialog(
              context: context,
              builder: (context) =>
                  FutureProgressDialog(widget.bloc.saveTransLeave(model)),
            );
          }
        } else {
          if (widget.isEdit) {
            successSave = await showDialog(
              context: context,
              builder: (context) =>
                  FutureProgressDialog(widget.bloc.editTransLeave(model)),
            );
          } else {
            successSave = await showDialog(
              context: context,
              builder: (context) =>
                  FutureProgressDialog(widget.bloc.saveTransLeave(model)),
            );
          }
        }
        if (successSave) {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.SUCCES,
            animType: AnimType.BOTTOMSLIDE,
            title: 'Informasi',
            desc: 'Pengajuan sukses, menunggu approval',
            btnOkColor: kPrimaryColor,
            btnOkOnPress: () {
              Navigator.pop(context, successSave);
            },
          ).show();
        } else {
          if (appData.message == '') {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.ERROR,
              animType: AnimType.BOTTOMSLIDE,
              title: 'Informasi',
              desc: 'Pengajuan gagal',
              btnOkColor: kPrimaryColor,
              btnOkOnPress: () {},
            ).show();
          } else {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.ERROR,
              animType: AnimType.BOTTOMSLIDE,
              title: 'Informasi',
              desc: '${appData.message} !',
              btnOkColor: kPrimaryColor,
              btnOkOnPress: () {
                appData.message = '';
              },
            ).show();
          }
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error Pengajuan Off Management');
    }
  }

  Widget calendar() => SizedBox(
        height: MediaQuery.of(context).size.height * 0.3,
        child: SfDateRangePicker(
            minDate: widget.leaveType.code == "I02"
                ? DateTime(DateTime.now().year, DateTime.now().month,
                    DateTime.now().day - 29)
                : DateTime.now(),
            showNavigationArrow: true,
            todayHighlightColor: Colors.white,
            navigationDirection: DateRangePickerNavigationDirection.vertical,
            initialSelectedRange: model.leaveDate == null
                ? null
                : PickerDateRange(model.leaveDate.first, model.leaveDate.last),
            onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
              model.leaveDate = calculateDates(args.value.startDate,
                  args.value.endDate ?? args.value.startDate);
            },
            selectionMode: DateRangePickerSelectionMode.range),
      );

  Widget timeStartWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jam Awal',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          InkWell(
            onTap: () async {
              DateTime result = await DatePicker.showTimePicker(context,
                  showSecondsColumn: false,
                  currentTime: timeStart == null
                      ? DateTime.now()
                      : DateTime(
                          DateTime.now().year,
                          DateTime.now().month,
                          DateTime.now().day,
                          timeStart.hour,
                          timeStart.minute,
                          0));
              if (result != null) {
                timeStart = TimeOfDay(hour: result.hour, minute: result.minute);

                model.timeStart = appData.format24Hour(timeStart);
              }

              setState(() {});
            },
            child: TextFormField(
              key: Key(model.timeStart ?? ""),
              validator: (value) =>
                  model.timeStart == null ? 'Wajib diisi' : null,
              enabled: false,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: model.timeStart ?? 'Silahkan Isi Jam',
                errorStyle: const TextStyle(color: Colors.red),
                hintStyle: const TextStyle(fontWeight: FontWeight.normal),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey[400],
                  ),
                ),
                suffixIcon: IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.timelapse_sharp, color: kPrimaryColor),
                  color: Colors.blue[400],
                ),
              ),
            ),
          ),
        ],
      );

  Widget timeEndWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jam Akhir',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13 * appData.fontValue()),
          ),
          InkWell(
            onTap: () async {
              DateTime result = await DatePicker.showTimePicker(context,
                  showSecondsColumn: false,
                  currentTime: timeEnd == null
                      ? DateTime.now()
                      : DateTime(DateTime.now().year, DateTime.now().month,
                          DateTime.now().day, timeEnd.hour, timeEnd.minute, 0));
              if (result != null) {
                timeEnd = TimeOfDay(hour: result.hour, minute: result.minute);
                if (appData.diferentTime(timeStart, timeEnd) > 240) {
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.ERROR,
                    animType: AnimType.BOTTOMSLIDE,
                    title: 'Informasi',
                    desc: 'Izin maksimal 4 Jam',
                    btnOkColor: kPrimaryColor,
                    btnOkOnPress: () {},
                  ).show();
                } else if (appData.diferentTime(timeStart, timeEnd) <= 0) {
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.ERROR,
                    animType: AnimType.BOTTOMSLIDE,
                    title: 'Informasi',
                    desc: 'Jam akhir tidak valid',
                    btnOkColor: kPrimaryColor,
                    btnOkOnPress: () {},
                  ).show();
                } else {
                  model.timeEnd = appData.format24Hour(timeEnd);
                }
              }

              setState(() {});
            },
            child: TextFormField(
              enabled: false,
              validator: (value) =>
                  model.timeEnd == null ? 'Wajib diisi' : null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: model.timeEnd ?? 'Silahkan pilih jam',
                hintStyle: const TextStyle(fontWeight: FontWeight.normal),
                errorStyle: const TextStyle(color: Colors.red),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey[400],
                  ),
                ),
                suffixIcon: IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.timelapse_sharp, color: kPrimaryColor),
                  color: Colors.blue[400],
                ),
              ),
            ),
          ),
        ],
      );

  Widget descriptionWidget() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          validator: (value) => value.isEmpty ? 'Wajib diisi' : null,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 3,
          key: Key(model.leavesNotes),
          initialValue: model.leavesNotes,
          onChanged: (String val) {
            model.leavesNotes = val;
          },
          decoration: const InputDecoration(
            labelStyle: TextStyle(fontSize: 12),
            labelText: 'Silahkan input, untuk kebutuhan HR Informasi',
            focusedBorder:
                OutlineInputBorder(borderSide: BorderSide(color: Colors.blue)),
            border: OutlineInputBorder(borderSide: BorderSide()),
          ),
        ),
      );

  Widget relationshipWidget() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          validator: (value) =>
              selectedRelationShip.leaveName == "Keluarga 1 Rumah" &&
                      model.relation == null
                  ? 'Wajib diisi'
                  : null,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 1,
          key: Key(model.relation),
          initialValue: model.relation,
          onChanged: (String val) {
            model.relation = val;
          },
          decoration: InputDecoration(
            hintText: 'Relasi (ex: adik ipar)',
            hintStyle: const TextStyle(fontWeight: FontWeight.normal),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Colors.grey[400],
              ),
            ),
          ),
        ),
      );

  Widget familyNameWidget() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          validator: (value) =>
              selectedRelationShip != null && model.familyName == null
                  ? 'Wajib diisi'
                  : null,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 1,
          onChanged: (String val) {
            model.familyName = val;
          },
          decoration: InputDecoration(
            hintText: 'Nama Keluarga',
            hintStyle: const TextStyle(fontWeight: FontWeight.normal),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Colors.grey[400],
              ),
            ),
          ),
        ),
      );

  Widget drpKeluarga() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hubungan Keluarga',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13 * appData.fontValue()),
            ),
            DropdownButtonFormField<CustomType>(
                decoration: InputDecoration(
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[300]),
                  ),
                ),
                validator: (value) => value == null ? 'Wajib diisi' : null,
                isExpanded: true,
                value: selectedRelationShip,
                hint: Text(
                  "Pilih jenis hubungan ...",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 13 * appData.fontValue()),
                ),
                items: kedukaanType
                    .map((x) => DropdownMenuItem(
                        value: x,
                        child: Text(
                          x.leaveName,
                          style: TextStyle(fontSize: 13 * appData.fontValue()),
                        )))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedRelationShip = value;
                    maxDayLeave = selectedRelationShip.limit;
                  });
                }),
          ],
        ),
      );

  Widget drpMelahirkan() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tipe',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13 * appData.fontValue()),
            ),
            DropdownButtonFormField<CustomType>(
                decoration: InputDecoration(
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[300]),
                  ),
                ),
                validator: (value) => value == null ? 'Wajib diisi' : null,
                isExpanded: true,
                value: selectedMelahirkan,
                hint: Text(
                  "Pilih tipe ...",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 13 * appData.fontValue()),
                ),
                items: melahirkanType
                    .map((x) => DropdownMenuItem(
                        value: x,
                        child: Text(x.leaveName,
                            style:
                                TextStyle(fontSize: 13 * appData.fontValue()))))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMelahirkan = value;
                    maxDayLeave = selectedMelahirkan.limit;
                  });
                }),
          ],
        ),
      );

  browseImage() {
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
                  await _imgFromCamera();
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
                  await openFilePicker();
                  setState(() {});
                  Navigator.pop(context);
                },
              ),
            ],
          );
        });
  }

  Future openFilePicker() async {
    FilePickerResult result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg'],
    );
    File filePdf = File(result.paths[0]);
    List<int> fileBytes = filePdf.readAsBytesSync();
    base64File = base64Encode(fileBytes);
    fileName = result.names[0];
    setState(() {});
  }

  _imgFromCamera() async {
    XFile result = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 100,
      maxWidth: 780,
      maxHeight: 780,
    );

    if (result != null) {
      File filePdf = File(result.path);
      List<int> fileBytes = filePdf.readAsBytesSync();
      base64File = base64Encode(fileBytes);
      fileName = 'gambar${DateFormat('dd/MM/yyyy').format(DateTime.now())}.jpg';
      setState(() {});
    }
  }

  Future<File> storeFile(List<int> bytes) async {
    const fileName = 'attachment';
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file;
  }

  viewPdf() async {
    File pdfFile = await storeFile(base64Decode(base64File));
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => PdfViewerPage(
                  file: pdfFile,
                )));
  }

  Widget attachmentWidget() => InkWell(
        onTap: () {
          if (base64File != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => PreviewDocument(
                        base64Document: base64File,
                      )),
            );
          }
          // viewPdf();
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dokumen',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * appData.fontValue()),
              ),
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
                      child: Text(
                        fileName ?? 'Pilih pdf file',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 3,
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13 * appData.fontValue()),
                      ),
                    ),
                    button(
                        text: 'File',
                        color: kPrimaryColor,
                        textColor: Colors.white,
                        icon: const Icon(
                          Icons.attachment,
                          color: Colors.white,
                        ),
                        btnCallback: () {
                          browseImage();
                        }),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget info(String leaveType) {
    if (leaveType == "C01") {
      return Text(
        'Sisa Cuti : ${leaveBalance.remainingLeave ?? 0} hari',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15 * appData.fontValue(),
        ),
      );
    }
    return maxDayLeave == null
        ? Container()
        : Text(
            'Maksimum : $maxDayLeave hari',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15 * appData.fontValue(),
            ),
          );
  }

  Widget formWidget() => Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            info(widget.leaveType.code),
            const SizedBox(height: 10),
            if (widget.leaveType.code == 'C06') drpKeluarga(),
            if (widget.leaveType.code == 'C02') drpMelahirkan(),
            if (selectedRelationShip != null)
              if (selectedRelationShip.leaveName == "Keluarga satu rumah")
                relationshipWidget(),
            if (selectedRelationShip != null) familyNameWidget(),
            if (widget.leaveType.code != 'I01') calendar(),
            if (widget.leaveType.code == "I01") timeStartWidget(),
            if (widget.leaveType.code == "I01")
              const SizedBox(
                height: 10,
              ),
            if (widget.leaveType.code == "I01") timeEndWidget(),
            if (widget.leaveType.code == "I01")
              const SizedBox(
                height: 10,
              ),
            if (widget.leaveType.code == "I02") attachmentWidget(),
            descriptionWidget(),
          ],
        ),
      );

  Widget offManagementForm() => Align(
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.all(10),
          width: MediaQuery.of(context).size.width * 0.9,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: SingleChildScrollView(
            child: Column(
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
                            widget.leaveType.name,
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
                formWidget(),
                InkWell(
                  onTap: () async {
                    if (_formKey.currentState.validate()) {
                      if (model.leaveDate == null) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.ERROR,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Tanggal tidak boleh kosong',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {},
                        ).show();
                        return;
                      }
                      if (widget.leaveType.code == "I02" &&
                          base64File == null) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.ERROR,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc:
                              'Jika tidak ada surat sakit, silahkan input di Form Cuti Tahunan',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {},
                        ).show();
                        return;
                      }
                      saveOffManagement();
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
                        'Ajukan Sekarang',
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
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: true,
          body: Form(key: _formKey, child: offManagementForm())),
    );
  }
}
