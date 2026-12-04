import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/work_outside_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/work_outside_model.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';

class WorkOutsideApproveRejectHistory extends StatefulWidget {
  const WorkOutsideApproveRejectHistory({Key key}) : super(key: key);

  @override
  _WorkOutsideApproveRejectHistoryState createState() =>
      _WorkOutsideApproveRejectHistoryState();
}

class _WorkOutsideApproveRejectHistoryState
    extends State<WorkOutsideApproveRejectHistory> {
  final WorkOutsideBloc _bloc = WorkOutsideBloc();

  @override
  void initState() {
    super.initState();
    _bloc.getApproveRejectLeaveHistory();
  }

  Widget workOutsideWidget(WorkOutsideModel data) => Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: rowText(
                icon: CupertinoIcons.person_alt,
                textLeft: 'Karyawan',
                textRight: data.requesterName),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: rowText(
                icon: Icons.airplane_ticket,
                textLeft: 'Tanggal',
                textRight: DateFormat('dd-MMM-yyyy').format(data.requestedAt)),
          ),
          rowText(
              textLeft: 'Jam Awal',
              textRight: data.timeStart,
              icon: Icons.history),
          rowText(
              textLeft: 'Jam Akhir',
              textRight: data.timeEnd,
              icon: Icons.history),
          rowText(
              textLeft: 'Deskripsi', textRight: data.reason, icon: Icons.note),
        ],
      ));

  Widget lsWorkOutside(List<WorkOutsideModel> data) => MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ListView.builder(
          itemCount: data.length,
          itemBuilder: (BuildContext context, int index) {
            return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 500),
                child: SlideAnimation(
                    verticalOffset: 44.0,
                    child:
                        ScaleAnimation(child: workOutsideWidget(data[index]))));
          },
        ),
      );

  Widget bTripList() => Container(
        padding: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<WorkOutsideModel>>(
          stream: _bloc.lsApproveRejectHistoryStream,
          // ignore: missing_return
          builder: (BuildContext context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            } else {
              if (snapshot.data.isEmpty) {
                return Center(
                    child: Text(
                  'Tidak ada data',
                  style: TextStyle(
                      color: Colors.white, fontSize: 13 * appData.fontValue()),
                ));
              }
              return lsWorkOutside(snapshot.data);
            }
          },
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
            const CustomAppBar(title: 'Riwayat '),
            Expanded(child: bTripList())
          ],
        ),
      ),
    );
  }
}
