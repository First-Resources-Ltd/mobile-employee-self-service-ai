import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({Key key, this.data}) : super(key: key);
  final BusinessTripModel data;

  Widget routeWidget(BusinessTripRoute route) => Text(route.tujuan,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold));

  Widget header() => Container(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Trip No ',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  'Rute ',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                )
              ],
            ),
            const SizedBox(
              width: 5,
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  ':',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  ':',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                )
              ],
            ),
            const SizedBox(
              width: 5,
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.id,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                routeWidget(data.routes[0])
              ],
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return header();
  }
}
