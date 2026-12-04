import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/work_outside_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/work_outside_model.dart';
import 'package:mobile_employee_self_service/ui/page/work_outside/work_outside.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';

class WorkOutsideRequest extends StatefulWidget {
  const WorkOutsideRequest({Key key}) : super(key: key);

  @override
  State<WorkOutsideRequest> createState() => _WorkOutsideRequestState();
}

class _WorkOutsideRequestState extends State<WorkOutsideRequest> {
  WorkOutsideModel model = WorkOutsideModel();
  TimeOfDay timeStart;
  TimeOfDay timeEnd;
  final _formKey = GlobalKey<FormState>();
  final WorkOutsideBloc _bloc = WorkOutsideBloc();

  Future saveWorkOutside() async {
    bool successSave = false;

    model.requesterNIK = appData.user.nik;
    model.requesterName = appData.user.nama;
    model.requesterJobTitle = appData.user.currentJob.kodeJabatan;
    model.latitude = appData.latitude.toString();
    model.longitude = appData.longitude.toString();
    model.requestedAt = DateTime.now();
    model.ip = appData.wifiIP ?? "";

    successSave = await showDialog(
      context: context,
      builder: (context) => FutureProgressDialog(_bloc.saveWorkOutside(model)),
    );
    if (successSave) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.SUCCES,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Informasi',
        desc: 'Pengajuan kerja luar kantor telah sukses, menunggu approval',
        btnOkColor: kPrimaryColor,
        btnOkOnPress: () {
          timeStart == null;
          timeEnd == null;
          model = WorkOutsideModel();
          setState(() {});
        },
      ).show();
    } else {
      if (appData.message == '') {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.ERROR,
          animType: AnimType.BOTTOMSLIDE,
          title: 'Informasi',
          desc: 'Pengajuan kerja luar kantor anda gagal',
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

  Widget timeStartWidget() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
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
                  timeStart =
                      TimeOfDay(hour: result.hour, minute: result.minute);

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
        ),
      );

  Widget timeEndWidget() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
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
                        : DateTime(
                            DateTime.now().year,
                            DateTime.now().month,
                            DateTime.now().day,
                            timeEnd.hour,
                            timeEnd.minute,
                            0));
                if (result != null) {
                  timeEnd = TimeOfDay(hour: result.hour, minute: result.minute);

                  model.timeEnd = appData.format24Hour(timeEnd);
                }

                setState(() {});
              },
              child: TextFormField(
                key: Key(model.timeStart ?? ""),
                validator: (value) =>
                    model.timeEnd == null ? 'Wajib diisi' : null,
                enabled: false,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: model.timeEnd ?? 'Silahkan Isi Jam',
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
        ),
      );

  Widget reasonWidget() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jelaskan keperluan anda ',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15 * appData.fontValue())),
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
              decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.black),
                  borderRadius: BorderRadius.circular(5)),
              child: TextFormField(
                key: Key(model.reason ?? ''),
                initialValue: model.reason,
                maxLines: 5,
                onChanged: (value) => model.reason = value,
                validator: (value) =>
                    model.reason == null ? 'Wajib diisi' : null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    errorStyle: const TextStyle(color: Colors.red),
                    hintText: 'Deskripsi',
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.grey[300],
                      ),
                    )),
              ),
            ),
          ],
        ),
      );

  Widget confirmBody() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            leftRightString(
                'Tanggal',
                DateFormat('dd MMM yyyy').format(DateTime.now()),
                Icons.calendar_month,
                Colors.black),
            leftRightString(
                'Jam Awal', model.timeStart, Icons.history, Colors.black),
            leftRightString(
                'Jam Akhir', model.timeEnd, Icons.history, Colors.black),
            leftRightString(
                'Deskripsi', model.reason, Icons.note, Colors.black),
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

  Future<bool> confirmDialog() async {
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
                              color: const Color(0xFF187A95).withOpacity(0.7),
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
                      confirmBody()
                    ],
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: Row(
                      children: [btnEdit(), btnApply()],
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

  int diferentTime(TimeOfDay time1, TimeOfDay time2) {
    int t1 = (time1.hour * 60 + time1.minute);
    int t2 = (time2.hour * 60 + time2.minute);
    int dif = t2 - t1;
    return dif;
  }

  Widget saveButton() => Align(
        alignment: Alignment.bottomCenter,
        child: InkWell(
          onTap: () async {
            if (diferentTime(timeStart, timeEnd) <= 0) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.ERROR,
                animType: AnimType.BOTTOMSLIDE,
                title: 'Informasi',
                desc: 'Jam akhir tidak valid',
                btnOkColor: kPrimaryColor,
                btnOkOnPress: () {},
              ).show();
              return;
            }
            if (model.timeStart == null) {
              Fluttertoast.showToast(msg: "Jam awal tidak boleh kosong");
              return;
            }
            if (model.timeEnd == null) {
              Fluttertoast.showToast(msg: 'Jam akhit tidak boleh kosong');
            }

            if (_formKey.currentState.validate()) {
              bool res = await confirmDialog();
              if (res ?? false) {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.INFO,
                  animType: AnimType.BOTTOMSLIDE,
                  title: 'Konfirmasi',
                  desc: 'Anda yakin ingin mengajukan tugas luar kantor ?',
                  btnCancelOnPress: () {},
                  btnOkColor: kPrimaryColor,
                  btnOkOnPress: () async {
                    await saveWorkOutside();
                  },
                ).show();
              }
            }
          },
          child: Container(
            margin: const EdgeInsets.fromLTRB(30, 100, 30, 30),
            padding: const EdgeInsets.only(top: 15, bottom: 15),
            decoration: const BoxDecoration(
                color: Colors.cyan,
                borderRadius: BorderRadius.all(Radius.circular(10))),
            child: Center(
              child: Text(
                'Ajukan Sekarang',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Container(
          height: MediaQuery.of(context).size.height,
          decoration: lightDecoration,
          child: Column(
            children: [
              CustomAppBar(
                title: 'Tugas Luar Kantor',
                iconButton: IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const WorkOutside()));
                    },
                    icon: const Icon(
                      Icons.history,
                      color: Colors.white,
                    )),
              ),
              Expanded(
                  child: SingleChildScrollView(
                child: Container(
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        timeStartWidget(),
                        timeEndWidget(),
                        reasonWidget(),
                        saveButton()
                      ],
                    ),
                  ),
                ),
              ))
            ],
          ),
        ),
      ),
    );
  }
}
