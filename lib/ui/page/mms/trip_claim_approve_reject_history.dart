import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/business_trip_claim_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/ui/page/claim/businessTripClaim/business_trip_claim_view_detail.dart';
import 'package:mobile_employee_self_service/widget/animated_page_routes.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class TripClaimApproveRejectHistory extends StatefulWidget {
  const TripClaimApproveRejectHistory({Key key}) : super(key: key);

  @override
  _TripClaimApproveRejectHistoryState createState() =>
      _TripClaimApproveRejectHistoryState();
}

class _TripClaimApproveRejectHistoryState
    extends State<TripClaimApproveRejectHistory> {
  final BusinessTripClaimBloc _bloc = BusinessTripClaimBloc();

  @override
  void initState() {
    super.initState();
    _bloc.getApproveRejectTripClaimHistory();
  }

  Widget rowText(
          {String textLeft,
          String textRight,
          FontWeight fontWeightLeft,
          FontWeight fontWeightRight,
          IconData icon}) =>
      Row(
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: kPrimaryColor,
                size: 20,
              ),
              const SizedBox(
                width: 5,
              ),
              Text(
                '$textLeft :  ',
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: fontWeightLeft ?? FontWeight.normal,
                    color: Colors.black),
              ),
            ],
          ),
          Expanded(
            child: Text(
              textRight,
              maxLines: 3,
              style: TextStyle(
                fontSize: 15 * appData.fontValue(),
                fontWeight: fontWeightRight ?? FontWeight.normal,
              ),
            ),
          )
        ],
      );

  String textGrandTotal(BusinessTripClaimModel data) {
    if (data.grandTotalIDR > 0 && data.grandTotalUSD > 0) {
      return '${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.grandTotalIDR ?? 0)} +  ${NumberFormat.currency(locale: 'en_US', symbol: 'USD ', decimalDigits: 0).format(data.grandTotalUSD ?? 0)}';
    }
    if (data.grandTotalIDR > 0) {
      return '${NumberFormat.currency(locale: 'id', symbol: 'Rp.', decimalDigits: 0).format(data.grandTotalIDR ?? 0)} ';
    }
    return NumberFormat.currency(
            locale: 'en_US', symbol: 'USD ', decimalDigits: 0)
        .format(data.grandTotalUSD ?? 0);
  }

  Widget businessTripClaimWidget(BusinessTripClaimModel data) => InkWell(
        onTap: () {
          Navigator.push(context,
              AnimatedPageRoutes(BusinessTripClaimViewDetail(data: data)));
        },
        child: Container(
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
                      textRight: data.requesterName,
                      fontWeightLeft: FontWeight.bold,
                      fontWeightRight: FontWeight.bold),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: rowText(
                      icon: Icons.airplane_ticket,
                      textLeft: 'Trip No',
                      textRight: data.businessTrip.id),
                ),
                if (data.rejecterNik != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: rowText(
                        icon: Icons.note,
                        textLeft: 'Catatan',
                        textRight: data.rejectNotes ?? '-'),
                  ),
                rowText(
                    icon: CupertinoIcons.money_dollar,
                    textLeft: 'Total klaim',
                    textRight: textGrandTotal(data),
                    fontWeightRight: FontWeight.bold),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Ketuk untuk lihat detail >>>',
                      style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * appData.fontValue()),
                    ),
                  ],
                ),
              ],
            )),
      );

  Widget lsBusinessTripClaim(List<BusinessTripClaimModel> data) =>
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
                        child: businessTripClaimWidget(data[index]))));
          },
        ),
      );

  Widget bTripList() => Container(
        padding: const EdgeInsets.only(top: 10),
        child: StreamBuilder<List<BusinessTripClaimModel>>(
          stream: _bloc.lsApproveRejectHistoryStream,
          // ignore: missing_return
          builder: (BuildContext context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            } else {
              if (snapshot.data.isEmpty) {
                return const Center(
                    child: Text(
                  'Tidak ada data',
                  style: TextStyle(color: Colors.white),
                ));
              }
              return lsBusinessTripClaim(snapshot.data);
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
