import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/bloc/medical_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';

class FamilyForm extends StatefulWidget {
  const FamilyForm(
      {Key key,
      this.bloc,
      this.medicalType,
      this.lsFamily,
      this.detailKeluarga})
      : super(key: key);
  final MedicalClaimBloc bloc;
  final MedicalTypeModel medicalType;
  final List<FamilyModel> lsFamily;
  final MedicalClaimDetail detailKeluarga;
  @override
  _FamilyFormState createState() => _FamilyFormState();
}

class _FamilyFormState extends State<FamilyForm> {
  FamilyModel wife;
  List<FamilyModel> lsChildren = [];
  MedicalClaimDetail detailKeluarga = MedicalClaimDetail();
  bool isLoading = true;
  @override
  void initState() {
    getFamily();

    super.initState();
  }

  Future getFamily() async {
    detailKeluarga.namaKeluarga = widget.detailKeluarga.namaKeluarga;
    detailKeluarga.kodeHubunganKeluarga =
        widget.detailKeluarga.kodeHubunganKeluarga;
    if (widget.lsFamily.isNotEmpty) {
      wife = widget.lsFamily
          .firstWhere((e) => e.flagStatus == "ISTRI", orElse: () => null);
      if (widget.medicalType.code != "MT05" &&
          widget.medicalType.code != "MT06") {
        lsChildren =
            widget.lsFamily.where((e) => e.flagStatus == "ANAK").toList();
      }
    }

    isLoading = false;
    setState(() {});
  }

  Widget familyWidget(FamilyModel familyModel) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                familyModel.nama,
                maxLines: 2,
                style: TextStyle(
                    color: Colors.black, fontSize: 13 * appData.fontValue()),
              )
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: SizedBox(
            height: 25,
            child: Center(
              child: Transform.scale(
                scale: 0.7,
                child: CupertinoSwitch(
                  value: detailKeluarga.kodeHubunganKeluarga ==
                      familyModel.kodeHubunganKeluarga,
                  onChanged: (value) async {
                    if (value) {
                      detailKeluarga.kodeHubunganKeluarga =
                          familyModel.kodeHubunganKeluarga;
                      detailKeluarga.namaKeluarga = familyModel.nama;
                    } else {
                      detailKeluarga.kodeHubunganKeluarga = null;
                      detailKeluarga.namaKeluarga = null;
                    }

                    setState(() {});
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget wifeWidget() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 5, 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Istri',
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 17 * appData.fontValue(),
                    fontWeight: FontWeight.bold)),
            familyWidget(wife)
          ],
        ),
      );

  Widget lsChildrenWidget() => MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 5, 5, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Anak',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 17 * appData.fontValue(),
                          fontWeight: FontWeight.bold)),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Colors.grey,
                    size: 18,
                  ),
                  Text(' Maksimal usia : 23 Tahun',
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14 * appData.fontValue())),
                ],
              ),
              ListView.builder(
                shrinkWrap: true,
                itemCount: lsChildren.length,
                itemBuilder: (BuildContext context, int index) {
                  return familyWidget(lsChildren[index]);
                },
              ),
            ],
          ),
        ),
      );

  Widget familyFormWidget() => Align(
        alignment: Alignment.center,
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.all(10),
            width: MediaQuery.of(context).size.width * 0.95,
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
                                'Pilih Keluarga',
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
                                detailKeluarga.kodeHubunganKeluarga = null;
                                detailKeluarga.namaKeluarga = null;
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
                    if (widget.lsFamily.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Center(
                            child: Text(
                          'Tidak ada data',
                          style: TextStyle(fontSize: 13 * appData.fontValue()),
                        )),
                      ),
                    if (wife != null) wifeWidget(),
                    if (lsChildren.isNotEmpty) lsChildrenWidget(),
                    if (isLoading)
                      Container(
                          margin: const EdgeInsets.only(top: 20, bottom: 20),
                          child: const CircularProgressIndicator())
                  ],
                ),
                Column(
                  children: [
                    InkWell(
                      onTap: () {
                        if (detailKeluarga.kodeHubunganKeluarga != null) {
                          detailKeluarga.claimForFamily = true;
                          Navigator.pop(context, detailKeluarga);
                        } else {
                          Fluttertoast.showToast(
                              msg:
                                  'Silahkan pilih satu keluarga yang akan di claim');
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
    return familyFormWidget();
  }
}
