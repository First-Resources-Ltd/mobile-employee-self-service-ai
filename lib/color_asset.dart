import 'package:flutter/material.dart';

Color primarySwatchColor = const Color.fromRGBO(17, 148, 0, 1);
Color accentColor = const Color.fromRGBO(255, 176, 31, 1);
//   static final Color primarySwatchColor = Color(0x119400);
//   static final Color accentColor = Color(0xFFB01F);
Color primaryTextColor = Colors.grey;

Color kPrimaryColor = const Color(0xFF187A95);
const kPrimaryLightColor = Color(0xFFF1E6FF);

const Color offColor = Color(0xffE6FB04);
const Color attendColor = Color(0xFF00FF00);
const Color bTripColor = Color(0xFF00FFFF);
const Color absentColor = Color(0xFF757575);
const Color lateColor = Color(0xFFef5350);
const Color holidayColor = Color.fromARGB(255, 21, 10, 232);
const Color workOutsideColor = Color.fromARGB(255, 244, 130, 9);

BoxDecoration globalDecoration = const BoxDecoration(
    gradient: LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [Color(0xFF414141), Color(0xFF000000)],
));

BoxDecoration lightDecoration = const BoxDecoration(
  gradient: LinearGradient(
      colors: [Color(0xFF0C3C48), Color(0xFF187A95), Color(0xFF094450)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter),
);
