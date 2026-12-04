import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/other_form.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/uang_makan_form.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/uang_saku_form.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class TunjanganDinas extends StatefulWidget {
  const TunjanganDinas(
      {Key key,
      this.tunjanganPerjalananDinas,
      this.canvas,
      this.details,
      this.bloc})
      : super(key: key);
  final CanvasModel canvas;
  final List<BusinessTripClaimDetail> details;
  final List<TunjanganPerjalananDinas> tunjanganPerjalananDinas;
  final BusinessTripClaimBloc bloc;
  @override
  State<TunjanganDinas> createState() => _TunjanganDinasState();
}

class _TunjanganDinasState extends State<TunjanganDinas>
    with SingleTickerProviderStateMixin {
  TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Klaim Perjalanan Dinas'),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
              child: IgnorePointer(
                child: TabBar(
                  isScrollable: true,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: const TextStyle(fontSize: 16.0),
                  labelColor: Colors.white,
                  indicatorColor: Colors.white,
                  tabs: const [
                    Tab(
                      text: 'Uang Makan',
                    ),
                    Tab(
                      text: 'Tunjangan',
                    ),
                    Tab(
                      text: 'Lain-lain',
                    )
                  ],
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // ignore: avoid_unnecessary_containers
                  Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            topRight: Radius.circular(15)),
                        color: Colors.white,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Expanded(
                              child: UangMakanForm(
                                canvas: widget.canvas,
                                tunjanganPerjalananDinas:
                                    widget.tunjanganPerjalananDinas,
                                bloc: widget.bloc,
                                callBack: () {
                                  _tabController.animateTo(1);
                                },
                              ),
                            ),
                          ],
                        ),
                      )),
                  Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            topRight: Radius.circular(15)),
                        color: Colors.white,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Expanded(
                              child: UangSakuForm(
                                canvas: widget.canvas,
                                tunjanganPerjalananDinas:
                                    widget.tunjanganPerjalananDinas,
                                bloc: widget.bloc,
                                callBack: () {
                                  _tabController.animateTo(2);
                                },
                              ),
                            ),
                          ],
                        ),
                      )),
                  Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            topRight: Radius.circular(15)),
                        color: Colors.white,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Expanded(
                              child: OtherForm(
                                canvas: widget.canvas,
                                tunjanganPerjalananDinas:
                                    widget.tunjanganPerjalananDinas,
                                bloc: widget.bloc,
                                callBack: () {
                                  Navigator.pop(context, true);
                                },
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
                controller: _tabController,
              ),
            )
          ],
        ),
      ),
    );
  }
}
