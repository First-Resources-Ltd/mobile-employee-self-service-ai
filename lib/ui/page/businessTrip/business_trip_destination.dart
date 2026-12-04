import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/model/business_trip_model.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_modul_type.dart';
import 'package:mobile_employee_self_service/ui/page/businessTrip/business_trip_type.dart';

Future<CanvasModel> destinationDialog(
    BuildContext context, String lastLokasi) async {
  List<CanvasModel> destinationType = [];
  Destination lokasiOperasional = Destination.lokasiOperasional;
  Destination luarKota = Destination.luarKota;
  Destination luarNegeri = Destination.luarNegeri;
  destinationType.add(lokasiOperasional.destination);
  destinationType.add(luarKota.destination);
  destinationType.add(luarNegeri.destination);

  CanvasModel type = await showGeneralDialog(
    barrierLabel: "Barrier",
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 700),
    context: context,
    pageBuilder: (_, __, ___) {
      return BusinessTripType(
        tripType: destinationType,
        lastLokasi: lastLokasi,
      );
    },
    transitionBuilder: (ctx, anim1, anim2, child) => BackdropFilter(
      filter:
          ImageFilter.blur(sigmaX: 4 * anim1.value, sigmaY: 4 * anim1.value),
      child: FadeTransition(
        child: child,
        opacity: anim1,
      ),
    ),
  );
  return type;
}

Future<CanvasModel> modulTypeDialog(BuildContext context) async {
  List<CanvasModel> modulType = [];
  ModulType misi = ModulType.misi;
  ModulType dinas = ModulType.dinas;
  modulType.add(misi.type);
  modulType.add(dinas.type);

  CanvasModel type = await showGeneralDialog(
    barrierLabel: "Barrier",
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 700),
    context: context,
    pageBuilder: (_, __, ___) {
      return BusinessTripModulType(
        modulType: modulType,
      );
    },
    transitionBuilder: (ctx, anim1, anim2, child) => BackdropFilter(
      filter:
          ImageFilter.blur(sigmaX: 4 * anim1.value, sigmaY: 4 * anim1.value),
      child: FadeTransition(
        child: child,
        opacity: anim1,
      ),
    ),
  );
  return type;
}
