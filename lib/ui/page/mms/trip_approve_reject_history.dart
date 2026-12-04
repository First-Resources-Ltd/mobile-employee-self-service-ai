import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/left_right_string.dart';
import 'package:mobile_employee_self_service/widget/row_text_widget.dart';

class TripApproveRejectHistory extends StatefulWidget {
  const TripApproveRejectHistory({Key key}) : super(key: key);

  @override
  _TripApproveRejectHistoryState createState() =>
      _TripApproveRejectHistoryState();
}

class _TripApproveRejectHistoryState extends State<TripApproveRejectHistory> {
  final BusinessTripBloc _businessTripBloc = BusinessTripBloc();

  @override
  void initState() {
    super.initState();
    _businessTripBloc.getApproveRejectTripHistory();
  }

  IconData colorIcon(BusinessTripHotelModel hotel) {
    if (hotel.approvedby != null) {
      return Icons.done;
    }
    if (hotel.rejectedBy != null) {
      return Icons.close;
    }
    return Icons.pending;
  }

  Widget hotelList(List<BusinessTripHotelModel> lsHotel) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: lsHotel.length,
      itemBuilder: (BuildContext context, int index) {
        return leftRightString(
            lsHotel[index].hotelName,
            lsHotel[index].dateRangeHotel,
            colorIcon(lsHotel[index]),
            Colors.black);
      },
    );
  }

  Widget routeNote(BusinessTripRoute route) => Container(
      padding: const EdgeInsets.only(left: 5, right: 5),
      child: Column(
        children: [
          if (route.cityFrom != null)
            leftRightString(
                'Kota', route.tujuan, Icons.airplane_ticket, Colors.black),
          leftRightString(
              'Tanggal', route.dateRange, Icons.calendar_today, Colors.black),
          if (route.boardingTime01 != null)
            leftRightString('Jam', route.boardingTime01.substring(0, 5),
                Icons.history, Colors.black),
          leftRightString(
              'Keperluan', route.purpose, Icons.notes, Colors.black),
          leftRightString('Transportasi', route.transportation,
              Icons.emoji_transportation, Colors.black),
          if (route.hotels.isNotEmpty)
            Align(
              alignment: Alignment.center,
              child: Text(
                'Hotel',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
          hotelList(route.hotels),
        ],
      ));

  Widget routeNoteList(List<BusinessTripRoute> lsRoute) => ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: lsRoute.length,
        separatorBuilder: (BuildContext context, int index) {
          return const Divider(
            color: Colors.grey,
          );
        },
        itemBuilder: (BuildContext context, int index) {
          return routeNote(lsRoute[index]);
        },
      );

  Widget businessTripWidget(BusinessTripModel businessTripModel) => Container(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bussiness Trip Request',
                  style: TextStyle(
                      fontSize: 18 * appData.fontValue(),
                      fontWeight: FontWeight.bold),
                ),
                Text(
                    DateFormat(
                      'yyyy/MM/dd',
                    ).format(businessTripModel.requestedAt),
                    style: TextStyle(
                        fontSize: 14 * appData.fontValue(),
                        fontWeight: FontWeight.bold,
                        color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            rowText(
                textLeft: 'Karyawan',
                textRight: businessTripModel.requesterName),
            rowText(
                textLeft: 'Catatan',
                textRight: businessTripModel.description ?? '-'),
            if (businessTripModel.approvedAt != null)
              rowText(
                  textLeft: 'Disetujui pada',
                  textRight: DateFormat('dd MMM yyyy')
                      .format(businessTripModel.approvedAt)),
            if (businessTripModel.rejectedAt != null)
              rowText(
                  textLeft: 'Ditolak pada',
                  textRight: DateFormat('dd MMM yyyy')
                      .format(businessTripModel.rejectedAt)),
            rowText(
                textLeft: 'Status',
                textRight:
                    businessTripModel.status == 1 ? 'Disetujui' : 'Ditolak',
                textRightStyle: TextStyle(
                    color: businessTripModel.status == 1
                        ? Colors.green
                        : Colors.red,
                    fontWeight: FontWeight.bold)),
            Align(
              alignment: Alignment.center,
              child: Text(
                'Detail',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.bold),
              ),
            ),
            routeNoteList(businessTripModel.routes),
          ],
        ),
      );

  Widget lsBusinessTrip(List<BusinessTripModel> data) =>
      MediaQuery.removePadding(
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
                    child: ScaleAnimation(
                        child: businessTripWidget(data[index]))));
          },
        ),
      );

  Widget bTripList() => Container(
        padding: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<BusinessTripModel>>(
          stream: _businessTripBloc.lsApproveRejectHistoryStream,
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
              return lsBusinessTrip(snapshot.data);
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
